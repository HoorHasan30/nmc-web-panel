import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:nmc_panel/features/authentication/models/app_user.dart';

const _msgBadCredentials =
    'The email or password is incorrect. Please try again.';
const _msgInactive =
    'This account is inactive. Contact your administrator to restore access.';
const _msgNoAccess = 'This account does not have access to the staff portal.';
const _msgTooMany =
    'Too many attempts. Please wait a few minutes or reset your password.';
const _msgNetwork = 'Network error. Check your connection and try again.';
const _msgGeneric = 'Something went wrong. Please try again.';

class PortalAccessException implements Exception {
  PortalAccessException(this.message);
  final String message;
}

/// Signing in with Firebase Auth is not enough: customers share the project.
/// After authenticating we check the role and the active `staff/{uid}` record.
class AuthController extends ChangeNotifier {
  AuthController({FirebaseAuth? auth, FirebaseFirestore? db})
    : _auth = auth ?? FirebaseAuth.instance,
      _db = db ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;
  StreamSubscription<User?>? _sub;
  bool _signingIn = false;

  AppUser? user;
  String? errorMessage;
  bool highlightFields = false;
  bool busy = false;

  bool get isSignedIn => user != null;

  /// Call once before runApp so a restored session is resolved up front.
  Future<void> init() async {
    final first = await _auth.authStateChanges().first;
    await _onAuthChanged(first);
    _sub = _auth.authStateChanges().listen(_onAuthChanged);
  }

  Future<void> _onAuthChanged(User? fbUser) async {
    if (_signingIn) return; // signIn() handles its own validation

    if (fbUser == null) {
      user = null;
      notifyListeners();
      return;
    }
    if (user?.uid == fbUser.uid) return;

    try {
      user = await _loadAccess(fbUser);
    } on PortalAccessException catch (e) {
      errorMessage = e.message;
      user = null;
      await _auth.signOut();
    } catch (_) {
      errorMessage = _msgGeneric;
      user = null;
      await _auth.signOut();
    }
    notifyListeners();
  }

  /// Returns true when the user ended up signed in with panel access.
  Future<bool> signIn(String email, String password) async {
    busy = true;
    errorMessage = null;
    highlightFields = false;
    _signingIn = true;
    notifyListeners();

    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      user = await _loadAccess(cred.user!);
      return true;
    } on FirebaseAuthException catch (e) {
      errorMessage = _mapAuthError(e);
      highlightFields = _isCredentialError(e.code);
    } on PortalAccessException catch (e) {
      errorMessage = e.message;
      await _auth.signOut();
    } catch (_) {
      errorMessage = _msgGeneric;
      await _auth.signOut();
    } finally {
      _signingIn = false;
      busy = false;
      notifyListeners();
    }
    return false;
  }

  Future<void> signOut() async {
    user = null;
    notifyListeners();
    await _auth.signOut();
  }

  void clearError() {
    if (errorMessage == null && !highlightFields) return;
    errorMessage = null;
    highlightFields = false;
    notifyListeners();
  }

  // ---- password reset / account setup
  Future<void> sendResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') return; // don't reveal if account exists
      rethrow;
    }
  }

  Future<String> verifyResetCode(String code) =>
      _auth.verifyPasswordResetCode(code);

  Future<void> confirmReset(String code, String newPassword) =>
      _auth.confirmPasswordReset(code: code, newPassword: newPassword);

  // ---- internals
  Future<AppUser> _loadAccess(User fbUser) async {
    final userSnap = await _db.collection('users').doc(fbUser.uid).get();
    final data = userSnap.data();
    if (data == null) throw PortalAccessException(_msgNoAccess);

    // users.role is the id of a userRoles document: 'customer' | 'staff' | 'admin'
    final role = PortalRole.fromName(data['role'] as String?);
    if (role == null) throw PortalAccessException(_msgNoAccess);

    // staff/{uid} holds branchId + isActive for both staff and admins.
    final staffSnap = await _db.collection('staff').doc(fbUser.uid).get();
    final staff = staffSnap.data();
    if (staff == null) throw PortalAccessException(_msgNoAccess);
    if (staff['isActive'] != true) throw PortalAccessException(_msgInactive);

    final branchId = staff['branchId'] as String?;
    String? branchName;
    if (branchId != null && branchId.isNotEmpty) {
      final branchSnap = await _db.collection('branches').doc(branchId).get();
      branchName = branchSnap.data()?['name'] as String?;
    }

    return AppUser(
      uid: fbUser.uid,
      firstName: (data['firstName'] as String?) ?? '',
      lastName: (data['lastName'] as String?) ?? '',
      email: (data['email'] as String?) ?? fbUser.email ?? '',
      phone: (data['phone'] as String?) ?? '',
      role: role,
      branchId: branchId,
      branchName: branchName,
    );
  }

  bool _isCredentialError(String code) => const {
    'invalid-credential',
    'wrong-password',
    'user-not-found',
    'invalid-email',
  }.contains(code);

  String _mapAuthError(FirebaseAuthException e) {
    if (_isCredentialError(e.code)) return _msgBadCredentials;
    switch (e.code) {
      case 'user-disabled':
        return _msgInactive;
      case 'too-many-requests':
        return _msgTooMany;
      case 'network-request-failed':
        return _msgNetwork;
      default:
        return _msgGeneric;
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}

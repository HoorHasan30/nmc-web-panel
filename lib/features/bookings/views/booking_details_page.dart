import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nmc_panel/common/widgets/app_large_btn.dart';
import 'package:nmc_panel/common/widgets/app_small_btn.dart';
import 'package:nmc_panel/common/widgets/info_row.dart';
import 'package:nmc_panel/features/authentication/controllers/auth_controller.dart';
import 'package:nmc_panel/features/authentication/models/app_user.dart';
import 'package:nmc_panel/data/repositories/booking_repository.dart';
import 'package:nmc_panel/data/repositories/lookup_repository.dart';
import 'package:nmc_panel/features/bookings/models/booking.dart';
import 'package:nmc_panel/common/widgets/booking_dialogs.dart';
import 'package:nmc_panel/common/widgets/status_chip.dart';
import 'package:nmc_panel/util/constants/app_colors.dart';
import 'package:nmc_panel/util/constants/panel_colors.dart';
import 'package:nmc_panel/util/formatters/booking_formatter.dart';
import 'package:nmc_panel/util/formatters/date_formatter.dart';
import 'package:provider/provider.dart';

class BookingDetailPage extends StatefulWidget {
  const BookingDetailPage({super.key, required this.type, required this.id});

  final BookingType type;
  final String id;

  @override
  State<BookingDetailPage> createState() => _BookingDetailPageState();
}

class _BookingDetailPageState extends State<BookingDetailPage> {
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _sub;
  BookingView? _view;
  String _branchName = '';
  Map<String, dynamic>? _record;
  String? _footer;
  String? _error;
  bool _loading = true;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _listen();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  AppUser get _me => context.read<AuthController>().user!;

  void _listen() {
    final lookups = context.read<LookupRepository>();
    final repo = context.read<BookingRepository>();
    final me = _me;

    _sub = FirebaseFirestore.instance
        .collection(widget.type.collection)
        .doc(widget.id)
        .snapshots()
        .listen((snap) async {
      if (!snap.exists) {
        if (mounted) {
          setState(() {
            _loading = false;
            _error = 'This booking was not found.';
          });
        }
        return;
      }
      final b = Booking.fromDoc(widget.type, snap);
      final view = await lookups.enrich(b);
      final branch = await lookups.branch(b.branchId);
      final record = (b.type == BookingType.service && b.status == BookingStatus.completed)
          ? await repo.serviceRecord(b.id)
          : null;
      final footer = await _footerFor(b, lookups, me);
      if (!mounted) return;
      setState(() {
        _view = view;
        _branchName = branch?.name ?? me.branchName ?? '';
        _record = record;
        _footer = footer;
        _loading = false;
        _error = null;
      });
    }, onError: (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = "You don't have access to this booking.";
        });
      }
    });
  }

  /// "Cancelled by Yusuf Salman · Sitra · 26 Nov 2026, 11:04 AM"
  Future<String?> _footerFor(Booking b, LookupRepository lookups, AppUser me) async {
    if (b.status != BookingStatus.cancelled && b.status != BookingStatus.completed) {
      return null;
    }
    final verb = b.status == BookingStatus.cancelled ? 'Cancelled' : 'Completed';
    final by = b.updatedBy;
    String who;
    if (by == null) {
      who = 'staff';
    } else if (by == b.userId) {
      who = 'the customer';
    } else {
      final p = await lookups.customer(by);
      who = p.name.isEmpty ? 'Booking staff' : p.name;
    }
    final at = b.updatedAt;
    return [
      '$verb by $who',
      if (by != b.userId && me.branchName != null) me.branchName!,
      if (at != null) '${formatDate(at)}, ${formatTime12(at)}',
    ].join(' · ');
  }

  // ---------------------------------------------------------------- actions
  void _toast(String msg, {bool error = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: error ? TAppColors.cancel : TAppColors.primary,
    ));
  }

  Future<void> _run(Future<void> Function() action, String done) async {
    if (!mounted) return;
    setState(() => _busy = true);
    try {
      await action();
      _toast(done);
    } on BookingException catch (e) {
      _toast(e.message, error: true);
    } on FirebaseException catch (e) {
      _toast(
          e.code == 'permission-denied'
              ? 'You are not allowed to do this.'
              : 'Could not save. Please try again.',
          error: true);
    } catch (_) {
      _toast('Something went wrong. Please try again.', error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _primary(BookingView v) async {
    final repo = context.read<BookingRepository>();
    final me = _me;
    if (v.booking.status == BookingStatus.pending) {
      final ok = await showConfirmBookingDialog(context, v);
      if (ok == true) await _run(() => repo.confirm(v, me), 'Booking confirmed');
    } else {
      final input = await showCompleteBookingDialog(context, v);
      if (input != null) {
        await _run(
          () => repo.complete(v, me,
              mileage: input.mileage, cost: input.cost, notes: input.notes),
          'Booking marked as completed',
        );
      }
    }
  }

  Future<void> _cancel(BookingView v) async {
    final repo = context.read<BookingRepository>();
    final me = _me;
    final reason = await showCancelBookingDialog(context, v);
    if (reason != null) await _run(() => repo.cancel(v, me, reason), 'Booking cancelled');
  }

  Future<void> _reschedule(BookingView v) async {
    final ok = await showRescheduleDialog(context, v);
    if (ok == true) _toast('Booking rescheduled');
  }

  // ------------------------------------------------------------------ build
  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Padding(
        padding: EdgeInsets.only(top: 80),
        child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
      );
    }
    final v = _view;
    if (v == null) {
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        TextButton(
            onPressed: () => context.go('/staff/bookings'),
            child: const Text('← Back to bookings')),
        const SizedBox(height: 8),
        Text(_error ?? 'Booking not found.',
            style: const TextStyle(fontSize: 13, color: TPanelColors.muted)),
      ]);
    }

    final b = v.booking;
    final r = _record;
    final mileage = (r?['mileage'] as num?)?.toInt();
    final cost = (r?['cost'] as num?)?.toDouble();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [
          IconButton(
            onPressed: () => context.go('/staff/bookings'),
            icon: const Icon(Icons.chevron_left),
            tooltip: 'Back to bookings',
          ),
          Text('${b.type.label} Booking ${b.ref}',
              style: const TextStyle(
                  fontSize: 20, fontWeight: FontWeight.w700, color: TAppColors.primary)),
          const SizedBox(width: 8),
          StatusChip(b.status),
        ]),
        const SizedBox(height: 16),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(color: TPanelColors.border),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Details',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              InfoRow('Customer', v.customerName),
              InfoRow('Phone', v.phone),
              InfoRow('Vehicle', v.vehicleLine),
              InfoRow('Appointment', v.appointmentDetail),
              InfoRow('Branch', _branchName),
              InfoRow('Date & time', formatSlotRange(b.scheduledAt)),
              if ((b.staffNotes ?? '').isNotEmpty) InfoRow('Staff notes', b.staffNotes!),
              if (r != null) ...[
                InfoRow('Mileage', mileage == null ? '' : '$mileage km'),
                InfoRow('Cost', cost == null ? '' : 'BHD ${cost.toStringAsFixed(3)}'),
                InfoRow('Notes', (r['notes'] as String?) ?? ''),
              ],
            ]),
          ),
        ),
        const SizedBox(height: 16),
        if (b.status.isOpen)
          Row(children: [
            SizedBox(
              width: b.status == BookingStatus.pending ? 130 : 185,
              child: AppSmallButton(
                label: b.status == BookingStatus.pending ? 'Confirm' : 'Complete booking',
                loading: _busy,
                onPressed: () => _primary(v),
              ),
            ),
            const SizedBox(width: 12),
            SizedBox(
              width: 130,
              child: AppSmallButton(
                label: 'Reschedule',
                type: AppButtonType.outlined,
                onPressed: _busy ? null : () => _reschedule(v),
              ),
            ),
            const SizedBox(width: 12),
            SizedBox(
              width: 150,
              child: AppSmallButton(
                label: 'Cancel Booking',
                type: AppButtonType.outlined,
                color: TAppColors.cancel,
                onPressed: _busy ? null : () => _cancel(v),
              ),
            ),
          ]),
        if (_footer != null) ...[
          const SizedBox(height: 12),
          Text(_footer!, style: const TextStyle(fontSize: 11, color: TPanelColors.muted)),
        ],
      ],
    );
  }
}
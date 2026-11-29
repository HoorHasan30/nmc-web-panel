enum PortalRole {
  staff,
  admin;

  static PortalRole? fromName(String? name) {
    switch (name?.trim().toLowerCase()) {
      case 'staff':
        return PortalRole.staff;
      case 'admin':
        return PortalRole.admin;
      default:
        return null; // customer or unknown -> no panel access
    }
  }

  String get homePath => this == PortalRole.admin ? '/admin' : '/staff/bookings';
  String get label => this == PortalRole.admin ? 'Administrator' : 'Booking staff';
}

class AppUser {
  const AppUser({
    required this.uid,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phone,
    required this.role,
    this.branchId,
    this.branchName,
  });

  final String uid;
  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final PortalRole role;
  final String? branchId;
  final String? branchName;

  String get fullName => '$firstName $lastName'.trim();

  String get roleSummary {
    final branch = branchName;
    if (branch == null || branch.isEmpty) return role.label;
    return '${role.label} · $branch branch';
  }
}
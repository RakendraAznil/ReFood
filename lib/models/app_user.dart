enum UserRole { tenant, buyer, admin }

enum TenantApprovalStatus { pending, approved, rejected }

extension UserRoleLabel on UserRole {
  String get label => switch (this) {
    UserRole.tenant => 'Kantin',
    UserRole.buyer => 'Pembeli',
    UserRole.admin => 'Admin',
  };
}

class AppUser {
  const AppUser({
    required this.name,
    required this.email,
    required this.role,
    this.phone,
    this.storeName,
    this.location,
    this.approvalStatus = TenantApprovalStatus.approved,
  });

  final String name;
  final String email;
  final UserRole role;
  final String? phone;
  final String? storeName;
  final String? location;
  final TenantApprovalStatus approvalStatus;
}

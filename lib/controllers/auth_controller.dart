import 'package:flutter/foundation.dart';

import '../models/app_user.dart';

class AuthController extends ChangeNotifier {
  AppUser? currentUser;
  final Map<String, _LocalAccount> _accounts = <String, _LocalAccount>{};

  AuthController() {
    final admin = AppUser(
      name: 'Admin ReFood',
      email: 'admin@refood.test',
      role: UserRole.admin,
    );
    _accounts[admin.email] = _LocalAccount(user: admin, password: 'admin123');
  }

  List<AppUser> get pendingTenants => _accounts.values
      .map((account) => account.user)
      .where(
        (user) =>
            user.role == UserRole.tenant &&
            user.approvalStatus == TenantApprovalStatus.pending,
      )
      .toList(growable: false);

  AppUser signIn({
    required String email,
    required String password,
    required UserRole role,
  }) {
    final normalizedEmail = _normalizeEmail(email);
    final account = _accounts[normalizedEmail];
    if (account == null ||
        account.password != password ||
        account.user.role != role) {
      throw const AuthException('Email, password, atau tipe akun tidak cocok.');
    }
    if (role == UserRole.tenant &&
        account.user.approvalStatus != TenantApprovalStatus.approved) {
      final message =
          account.user.approvalStatus == TenantApprovalStatus.pending
          ? 'Pendaftaran gerai masih menunggu persetujuan admin.'
          : 'Pendaftaran gerai ditolak. Hubungi admin untuk informasi lanjut.';
      throw AuthException(message);
    }
    currentUser = account.user;
    notifyListeners();
    return currentUser!;
  }

  AppUser register({
    required String name,
    required String email,
    required String password,
    required UserRole role,
    String? phone,
    String? storeName,
    String? location,
  }) {
    final normalizedEmail = _normalizeEmail(email);
    if (_accounts.containsKey(normalizedEmail)) {
      throw const AuthException('Email sudah terdaftar. Silakan masuk.');
    }
    if (role == UserRole.admin) {
      throw const AuthException('Pendaftaran akun admin tidak tersedia.');
    }
    final user = AppUser(
      name: name.trim(),
      email: normalizedEmail,
      role: role,
      phone: phone?.trim(),
      storeName: storeName?.trim(),
      location: location?.trim(),
      approvalStatus: role == UserRole.tenant
          ? TenantApprovalStatus.pending
          : TenantApprovalStatus.approved,
    );
    _accounts[normalizedEmail] = _LocalAccount(user: user, password: password);
    if (role == UserRole.buyer) currentUser = user;
    notifyListeners();
    return user;
  }

  void reviewTenant(String email, {required bool approve}) {
    final normalizedEmail = _normalizeEmail(email);
    final account = _accounts[normalizedEmail];
    if (account == null || account.user.role != UserRole.tenant) {
      throw const AuthException('Akun tenant tidak ditemukan.');
    }
    if (account.user.approvalStatus != TenantApprovalStatus.pending) {
      throw const AuthException('Pendaftaran tenant sudah pernah ditinjau.');
    }

    final reviewedUser = AppUser(
      name: account.user.name,
      email: account.user.email,
      role: account.user.role,
      phone: account.user.phone,
      storeName: account.user.storeName,
      location: account.user.location,
      approvalStatus: approve
          ? TenantApprovalStatus.approved
          : TenantApprovalStatus.rejected,
    );
    _accounts[normalizedEmail] = _LocalAccount(
      user: reviewedUser,
      password: account.password,
    );
    notifyListeners();
  }

  static String _normalizeEmail(String email) => email.trim().toLowerCase();

  void logout() {
    currentUser = null;
    notifyListeners();
  }
}

class _LocalAccount {
  const _LocalAccount({required this.user, required this.password});

  final AppUser user;
  final String password;
}

class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

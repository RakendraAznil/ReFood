import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'admin_api_config.dart';

class AdminApiException implements Exception {
  const AdminApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

class AdminApiService {
  AdminApiService({http.Client? client, String? baseUrl, String? bearerToken})
    : _client = client ?? http.Client(),
      _baseUrlOverride = baseUrl,
      _tokenOverride = bearerToken;

  final http.Client _client;
  final String? _baseUrlOverride;
  final String? _tokenOverride;

  String get _baseUrl => (_baseUrlOverride ?? AdminApiConfig.baseUrl)
      .replaceAll(RegExp(r'/+$'), '');

  String get _token => (_tokenOverride ?? AdminApiConfig.bearerToken).trim();

  Map<String, String> get _headers => {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
    if (_token.isNotEmpty) 'Authorization': 'Bearer $_token',
  };

  Uri _buildUri(String path, [Map<String, String>? queryParams]) {
    final normalizedPath = path.startsWith('/') ? path : '/$path';
    final uri = Uri.parse('$_baseUrl$normalizedPath');
    if (queryParams == null || queryParams.isEmpty) return uri;

    final filtered = <String, String>{};
    for (final entry in queryParams.entries) {
      if (entry.value.trim().isNotEmpty) {
        filtered[entry.key] = entry.value.trim();
      }
    }
    return filtered.isEmpty ? uri : uri.replace(queryParameters: filtered);
  }

  Future<Map<String, dynamic>> getJson(
    String path, {
    Map<String, String>? queryParams,
  }) async {
    try {
      final response = await _client
          .get(_buildUri(path, queryParams), headers: _headers)
          .timeout(const Duration(seconds: 15));
      return _decodeResponse(response);
    } on SocketException {
      throw const AdminApiException(
        'Tidak dapat terhubung ke server API. Pastikan backend Laravel sedang berjalan.',
      );
    } on TimeoutException {
      throw const AdminApiException(
        'Koneksi ke server API melebihi batas waktu.',
      );
    }
  }

  Future<Map<String, dynamic>> patchJson(
    String path, {
    Map<String, dynamic>? body,
  }) async {
    try {
      final response = await _client
          .patch(
            _buildUri(path),
            headers: _headers,
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(const Duration(seconds: 15));
      return _decodeResponse(response);
    } on SocketException {
      throw const AdminApiException(
        'Tidak dapat terhubung ke server API. Pastikan backend Laravel sedang berjalan.',
      );
    } on TimeoutException {
      throw const AdminApiException(
        'Koneksi ke server API melebihi batas waktu.',
      );
    }
  }

  Map<String, dynamic> _decodeResponse(http.Response response) {
    Map<String, dynamic> payload = <String, dynamic>{};
    if (response.body.isNotEmpty) {
      final dynamic decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        payload = decoded;
      }
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return payload;
    }

    final serverMessage = payload['message'] as String?;

    if (response.statusCode == 401) {
      throw AdminApiException(
        serverMessage ??
            'Token autentikasi tidak valid atau belum diatur (401 Unauthorized).',
        statusCode: 401,
      );
    }

    if (response.statusCode == 403) {
      throw AdminApiException(
        serverMessage ??
            'Akses ditolak. Endpoint ini khusus untuk Admin Teknis (403 Forbidden).',
        statusCode: 403,
      );
    }

    throw AdminApiException(
      serverMessage ?? 'Terjadi kesalahan server (${response.statusCode}).',
      statusCode: response.statusCode,
    );
  }

  Future<Map<String, dynamic>> fetchMonitoringOverview() =>
      getJson('/admin/monitoring/overview');

  Future<Map<String, dynamic>> fetchTenantFoods(int tenantId) =>
      getJson('/admin/monitoring/tenants/$tenantId/foods');

  Future<Map<String, dynamic>> fetchTenants({String? status, String? search}) =>
      getJson(
        '/admin/tenants',
        queryParams: {
          if (status != null && status.isNotEmpty) 'status': status,
          if (search != null && search.isNotEmpty) 'search': search,
        },
      );

  Future<Map<String, dynamic>> fetchTenantDetail(int tenantId) =>
      getJson('/admin/tenants/$tenantId');

  Future<Map<String, dynamic>> approveTenant(int tenantId) =>
      patchJson('/admin/tenants/$tenantId/approve');

  Future<Map<String, dynamic>> rejectTenant(int tenantId) =>
      patchJson('/admin/tenants/$tenantId/reject');

  Future<Map<String, dynamic>> fetchUsers({String? role, String? search}) =>
      getJson(
        '/admin/users',
        queryParams: {
          if (role != null && role.isNotEmpty) 'role': role,
          if (search != null && search.isNotEmpty) 'search': search,
        },
      );
}

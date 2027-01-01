class AdminApiConfig {
  static const String _envBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8000/api',
  );

  static const String _envToken = String.fromEnvironment(
    'ADMIN_TOKEN',
    defaultValue: '',
  );

  static String? _runtimeBaseUrl;
  static String? _runtimeToken;

  static String get baseUrl =>
      (_runtimeBaseUrl ?? _envBaseUrl).replaceAll(RegExp(r'/+$'), '');

  static String get bearerToken => (_runtimeToken ?? _envToken).trim();

  static void configure({String? baseUrl, String? bearerToken}) {
    if (baseUrl != null) _runtimeBaseUrl = baseUrl;
    if (bearerToken != null) _runtimeToken = bearerToken;
  }
}

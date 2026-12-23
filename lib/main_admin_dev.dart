import 'package:flutter/material.dart';

import 'views/page_admin.dart';

/// Entry point khusus testing lokal untuk peran Admin Teknis.
///
/// Jalankan dengan:
/// flutter run -t lib/main_admin_dev.dart \
///   --dart-define=API_BASE_URL=http://10.0.2.2:8000/api \
///   --dart-define=ADMIN_TOKEN=<TOKEN_DARI_PHP_ARTISAN_TINKER>
void main() {
  runApp(const ReFoodAdminDevApp());
}

class ReFoodAdminDevApp extends StatelessWidget {
  const ReFoodAdminDevApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ReFood Admin (Dev)',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF9FAFB),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF27AE60)),
        fontFamily: 'Roboto',
      ),
      home: MainPage(),
    );
  }
}

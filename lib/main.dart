import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'core/config/app_config.dart';
import 'core/theme/app_theme.dart';
import 'screens/admin_dashboard_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    if (AppConfig.isConfigured) {
      await Supabase.initialize(
        url: AppConfig.supabaseUrl,
        publishableKey: AppConfig.supabaseAnonKey,
      );
    }
  } catch (e) {
    debugPrint('[Main] Supabase init warning: $e');
  }
  runApp(const OmAstroAdminApp());
}

class OmAstroAdminApp extends StatelessWidget {
  const OmAstroAdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'OmAstro Admin - Astrologer Management',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const AdminDashboardScreen(),
    );
  }
}

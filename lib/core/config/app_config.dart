class AppConfig {
  // Supabase Configuration
  static const String supabaseUrl = 'https://ptuzewebbzvxlibtrvth.supabase.co';
  static const String supabaseAnonKey =
      'sb_publishable_8a5qC9r6bDZB_0TwnO5EtQ_rMlpyPKy';

  // Optional: Supabase Service Role Key (from Supabase Dashboard -> Settings -> API)
  // When provided, automatically bypasses email confirmation and rate limits
  static String supabaseServiceRoleKey = '';

  // Firebase Configuration (from google-services.json)
  static const String firebaseApiKey = 'AIzaSyABys7lFHDfQ5eCs5rh9wZeXhM3KzZCHdM';
  static const String firebaseProjectId = 'omastro-42ea9';

  static bool get isConfigured =>
      supabaseUrl.isNotEmpty &&
      supabaseAnonKey.isNotEmpty &&
      !supabaseAnonKey.startsWith('your_');
}

/// Build-time configuration. Override with --dart-define.
/// The publishable (anon) key is safe to ship; NEVER put a service_role key in the app.
class Env {
  static const supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://ghcfnnrdcibqqsbqtubw.supabase.co',
  );
  static const supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: 'sb_publishable_s1Ljyh25LSNKBnbByzYEDQ_VX6_VqNT',
  );

  /// Google "Web application" OAuth client ID (also registered first in Supabase > Auth > Google).
  static const googleWebClientId = String.fromEnvironment(
    'GOOGLE_WEB_CLIENT_ID',
    defaultValue: '209846891386-ouns0lup04gvdhf7af0j61qpo1v6mejt.apps.googleusercontent.com',
  );

  /// iOS OAuth client ID (iOS only).
  static const googleIosClientId = String.fromEnvironment('GOOGLE_IOS_CLIENT_ID');

  static bool get googleConfigured => googleWebClientId.isNotEmpty;
}

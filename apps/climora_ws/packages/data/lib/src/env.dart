/// القيم تُمرَّر بـ --dart-define أو --dart-define-from-file ولا تُكتب في الكود.
/// ممنوع وضع service_role في أي تطبيق أو مستودع.
abstract final class Env {
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabasePublishableKey =
      String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');

  static bool get isConfigured =>
      supabaseUrl.isNotEmpty && supabasePublishableKey.isNotEmpty;

  static void assertConfigured() {
    if (!isConfigured) {
      throw StateError(
        'SUPABASE_URL / SUPABASE_PUBLISHABLE_KEY غير مضبوطين. '
        'شغّل بـ --dart-define-from-file=env/dev.json',
      );
    }
  }
}

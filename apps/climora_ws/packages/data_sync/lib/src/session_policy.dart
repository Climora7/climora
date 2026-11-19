/// سياسة الجلسة أوفلاين (القسم 5-8): العمل حتى 7 أيام بعد آخر تسجيل دخول ناجح.
abstract final class SessionPolicy {
  static const offlineGrace = Duration(days: 7);

  static bool canWorkOffline({
    required DateTime lastSuccessfulLogin,
    required DateTime now,
  }) =>
      now.difference(lastSuccessfulLogin) <= offlineGrace;
}

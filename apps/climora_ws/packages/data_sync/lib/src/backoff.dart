import 'dart:math';

/// تراجع أسّي عند فشل إرسال outbox: 2s, 4s, 8s ... حتى 5 دقائق.
Duration outboxBackoff(int attempt, {Duration base = const Duration(seconds: 2), Duration cap = const Duration(minutes: 5)}) {
  if (attempt < 0) attempt = 0;
  final ms = base.inMilliseconds * pow(2, min(attempt, 20)).toInt();
  return Duration(milliseconds: min(ms, cap.inMilliseconds));
}

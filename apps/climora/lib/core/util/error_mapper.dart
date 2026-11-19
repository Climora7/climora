import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../l10n/strings.dart';

/// Turns any exception into a friendly Arabic message. Never leaks raw errors.
String friendlyError(Object e) {
  if (e is TimeoutException || e.runtimeType.toString().contains('SocketException')) {
    return S.errNetwork;
  }
  if (e is AuthRetryableFetchException) return S.errNetwork;
  if (e is PostgrestException) {
    final m = e.message.toLowerCase();
    if (e.code == '23505' || m.contains('duplicate key')) return S.errAccountExists;
    if (m.contains('full_name_four_parts')) return S.errNameFull;
  }
  if (e is AuthException) {
    final code = (e.code ?? '').toLowerCase();
    final msg = e.message.toLowerCase();
    if (code == 'invalid_credentials' || msg.contains('invalid login')) {
      return S.errInvalidCredentials;
    }
    if (code == 'email_not_confirmed' || msg.contains('not confirmed')) {
      return S.errEmailNotConfirmed;
    }
    if (msg.contains('database error saving new user')) return S.errAccountExists;
    if (code == 'user_already_exists' || msg.contains('already registered')) {
      return S.errAlreadyRegistered;
    }
    if (code.contains('rate_limit') || e.statusCode == '429' || msg.contains('rate limit')) {
      return S.errRateLimit;
    }
    if (code == 'otp_expired' || msg.contains('expired') || msg.contains('invalid') && msg.contains('token')) {
      return S.errCodeInvalid;
    }
    if (code == 'weak_password') return S.errWeakPassword;
    if (code == 'same_password') return S.errSamePassword;
    if (msg.contains('network') || msg.contains('failed host lookup')) return S.errNetwork;
  }
  return S.errUnknown;
}

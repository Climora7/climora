import 'dart:async';
import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../l10n/strings.dart';
import '../theme/colors.dart';

/// One place for ALL unexpected errors. The user never sees a red screen or a stack trace.
/// Hook Sentry / Firebase Crashlytics inside [report] later.
abstract final class AppErrorHandler {
  static void report(Object error, StackTrace? stack, {String where = ''}) {
    if (kDebugMode) {
      debugPrint('[AppError]${where.isEmpty ? '' : ' ($where)'} $error');
      if (stack != null) debugPrintStack(stackTrace: stack, maxFrames: 12);
    }
    // TODO(prod): send to crash reporting service.
  }

  /// Wraps the whole app: Flutter framework errors, platform errors and zone errors.
  static void run(Future<void> Function() body) {
    runZonedGuarded(() async {
      WidgetsFlutterBinding.ensureInitialized();

      FlutterError.onError = (details) =>
          report(details.exception, details.stack, where: details.library ?? 'flutter');
      PlatformDispatcher.instance.onError = (error, stack) {
        report(error, stack, where: 'platform');
        return true; // handled
      };
      // Replaces the red "build failed" screen (debug) and the grey box (release).
      ErrorWidget.builder = (details) {
        report(details.exception, details.stack, where: 'build');
        return const AppErrorWidget();
      };

      await body();
    }, (error, stack) => report(error, stack, where: 'zone'));
  }
}

/// Small, calm replacement for any widget that failed to build.
class AppErrorWidget extends StatelessWidget {
  const AppErrorWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Icon(Icons.sync_problem_rounded, size: 34, color: CColors.muted),
              SizedBox(height: 10),
              Text(
                S.errUnknown,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.6,
                  color: CColors.muted,
                  decoration: TextDecoration.none,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

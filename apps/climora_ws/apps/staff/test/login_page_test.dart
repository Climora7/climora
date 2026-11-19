import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kit_ui/kit_ui.dart';
import 'package:staff/features/auth/login_page.dart';
import 'package:staff/l10n/app_localizations.dart';

Widget app(Locale locale, double textScale) => ProviderScope(
      child: MaterialApp(
        theme: ClimoraTheme.light(),
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: const LoginPage(),
      ),
    );

void main() {
  const sizes = <String, Size>{
    'موبايل 360x800': Size(360, 800),
    'تابلت 768x1024': Size(768, 1024),
    'ويب 1366x768': Size(1366, 768),
    'ويب واسع 1920x1080': Size(1920, 1080),
  };

  for (final entry in sizes.entries) {
    for (final scale in [1.0, 1.3]) {
      for (final locale in const [Locale('ar'), Locale('en')]) {
        testWidgets('الدخول بلا تجاوز: ${entry.key} · تكبير $scale · ${locale.languageCode}',
            (t) async {
          t.view.physicalSize = entry.value;
          t.view.devicePixelRatio = 1;
          addTearDown(t.view.reset);

          await t.pumpWidget(app(locale, scale));
          await t.pump(const Duration(milliseconds: 700));

          expect(t.takeException(), isNull);
          expect(find.byType(TextFormField), findsNWidgets(2));
          expect(find.byType(FilledButton), findsOneWidget);
        });
      }
    }
  }
}

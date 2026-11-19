import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kit_ui/kit_ui.dart';
import 'package:staff/app/locale.dart';
import 'package:staff/l10n/app_localizations.dart';

/// مبدّل اللغة AR | EN.
class LanguageToggle extends ConsumerWidget {
  const LanguageToggle({super.key, this.onDark = false});
  final bool onDark;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final current = ref.watch(localeProvider).languageCode;

    final border = onDark ? Colors.white38 : const Color(0x33153B49);
    final bg = onDark ? Colors.white12 : Colors.white;
    final fg = onDark ? Colors.white : ClimoraColors.deepNavy;
    final activeBg = onDark ? Colors.white : ClimoraColors.deepNavy;
    final activeFg = onDark ? ClimoraColors.deepNavy : Colors.white;

    Widget seg(String code) {
      final active = current == code;
      return Semantics(
        button: true,
        selected: active,
        label: code == 'ar' ? 'العربية' : 'English',
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: () => ref.read(localeProvider.notifier).state = Locale(code),
          child: Container(
            constraints: const BoxConstraints(minWidth: 48, minHeight: 42),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: active ? activeBg : Colors.transparent,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              code.toUpperCase(),
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: active ? activeFg : fg,
              ),
            ),
          ),
        ),
      );
    }

    return Semantics(
      container: true,
      label: l.switchLanguage,
      child: Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: border),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [seg('ar'), seg('en')]),
      ),
    );
  }
}

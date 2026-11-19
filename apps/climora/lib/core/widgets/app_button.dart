import 'package:flutter/material.dart';

import '../theme/colors.dart';

enum AppButtonStyle { primary, secondary, soft, text }

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.style = AppButtonStyle.primary,
    this.loading = false,
    this.icon,
    this.height = 54,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonStyle style;
  final bool loading;
  final Widget? icon;
  final double height;

  @override
  Widget build(BuildContext context) {
    final (bg, fg, side) = switch (style) {
      AppButtonStyle.primary => (CColors.tealDark, Colors.white, BorderSide.none),
      AppButtonStyle.secondary =>
        (Colors.white, CColors.navy, const BorderSide(color: CColors.border, width: 1.5)),
      AppButtonStyle.soft => (CColors.mint, CColors.navy, BorderSide.none),
      AppButtonStyle.text => (Colors.transparent, CColors.tealDark, BorderSide.none),
    };
    final disabled = onPressed == null || loading;

    return SizedBox(
      width: double.infinity,
      height: height,
      child: Semantics(
        button: true,
        enabled: !disabled,
        label: label,
        child: FilledButton(
          onPressed: disabled ? null : onPressed,
          style: FilledButton.styleFrom(
            backgroundColor: bg,
            foregroundColor: fg,
            disabledBackgroundColor:
                style == AppButtonStyle.primary ? CColors.tealDark.withValues(alpha: 0.6) : bg,
            disabledForegroundColor: fg.withValues(alpha: 0.7),
            elevation: 0,
            side: side,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 180),
            child: loading
                ? SizedBox(
                    key: const ValueKey('l'),
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.4,
                      color: style == AppButtonStyle.primary ? Colors.white : CColors.tealDark,
                    ),
                  )
                : Row(
                    key: const ValueKey('t'),
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (icon != null) ...[icon!, const SizedBox(width: 10)],
                      Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

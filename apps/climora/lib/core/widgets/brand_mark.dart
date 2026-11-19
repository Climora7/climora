import 'package:flutter/material.dart';

import '../../l10n/strings.dart';
import '../theme/colors.dart';

class BrandIcon extends StatelessWidget {
  const BrandIcon({super.key, this.size = 34});
  final double size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.26),
        child: Image.asset('assets/images/app_icon.png', width: size, height: size, fit: BoxFit.cover),
      ),
    );
  }
}

/// Small header lockup: icon + CLIMORA wordmark.
class BrandLockup extends StatelessWidget {
  const BrandLockup({super.key, this.light = false});
  final bool light;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const BrandIcon(),
        const SizedBox(width: 8),
        Text(
          S.appName,
          textDirection: TextDirection.ltr,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            letterSpacing: 1,
            color: light ? Colors.white : CColors.navy,
          ),
        ),
      ],
    );
  }
}

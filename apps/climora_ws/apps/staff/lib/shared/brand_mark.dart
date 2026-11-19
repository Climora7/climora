import 'package:flutter/material.dart';
import 'package:kit_ui/kit_ui.dart';

/// اسم العلامة المرسوم (CLIMORA) بنبض القلب داخل الـ A والعلامة الطبية داخل الـ O.
class ClimoraWordmark extends StatelessWidget {
  const ClimoraWordmark({super.key, this.height = 32, this.onDark = true});
  final double height;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      onDark ? 'assets/brand/wordmark_white.png' : 'assets/brand/wordmark_dark.png',
      height: height,
      semanticLabel: 'CLIMORA',
      filterQuality: FilterQuality.high,
      errorBuilder: (_, __, ___) => Text(
        'CLIMORA',
        style: TextStyle(
          fontSize: height * 0.6,
          fontWeight: FontWeight.w700,
          letterSpacing: 1,
          color: onDark ? Colors.white : ClimoraColors.deepNavy,
        ),
      ),
    );
  }
}

/// الأيقونة + اسم العلامة (القائمة الجانبية).
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 36, this.onDark = true, this.showName = true});
  final double size;
  final bool onDark;
  final bool showName;

  @override
  Widget build(BuildContext context) {
    final color = onDark ? Colors.white : ClimoraColors.deepNavy;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(size * 0.24),
          child: Image.asset(
            'assets/brand/app_icon.png',
            width: size,
            height: size,
            semanticLabel: 'CLIMORA',
            errorBuilder: (_, __, ___) => Icon(Icons.local_hospital_rounded, size: size, color: color),
          ),
        ),
        if (showName) ...[
          SizedBox(width: size * 0.3),
          ClimoraWordmark(height: size * 0.5, onDark: onDark),
        ],
      ],
    );
  }
}

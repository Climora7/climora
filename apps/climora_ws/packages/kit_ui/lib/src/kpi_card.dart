import 'package:flutter/material.dart';
import 'package:kit_ui/src/colors.dart';
import 'package:kit_ui/src/sparkline.dart';

/// بطاقة مؤشر: أيقونة وعنوان ورقم كبير، وخط اتجاه اختياري يختفي في العرض الضيق.
class KpiCard extends StatelessWidget {
  const KpiCard({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.unit,
    this.series,
  });

  final IconData icon;
  final String label;
  final String value;
  final String? unit;
  final List<double>? series;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return MergeSemantics(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: LayoutBuilder(
            builder: (context, c) {
              final showSpark = series != null && c.maxWidth >= 220;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: ClimoraColors.softMint,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(icon, color: ClimoraColors.darkTeal, size: 22),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          label,
                          style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        value,
                        style: t.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: ClimoraColors.deepNavy,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      if (unit != null) ...[
                        const SizedBox(width: 6),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Text(unit!, style: t.bodyMedium),
                        ),
                      ],
                      if (showSpark)
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsetsDirectional.only(start: 16),
                            child: Sparkline(values: series!),
                          ),
                        ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// شبكة مؤشرات: 4 أعمدة في العرض الواسع، وعمودان في الباقي.
class KpiGrid extends StatelessWidget {
  const KpiGrid({super.key, required this.children, this.spacing = 12});
  final List<Widget> children;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final w = c.maxWidth;
        final cols = (w >= 900 && children.length >= 4) ? 4 : 2;
        final itemW = (w - spacing * (cols - 1)) / cols;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final child in children) SizedBox(width: itemW, child: child),
          ],
        );
      },
    );
  }
}

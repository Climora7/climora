import 'package:flutter/material.dart';

class InfoRow extends StatelessWidget {
  const InfoRow({super.key, required this.label, required this.value, this.ltr = false});
  final String label;
  final String value;
  final bool ltr;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    Widget v = Text(value, style: t.bodyLarge?.copyWith(fontWeight: FontWeight.w600));
    if (ltr) {
      v = Directionality(
        textDirection: TextDirection.ltr,
        child: Align(alignment: AlignmentDirectional.centerStart, child: v),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.start,
        spacing: 16,
        runSpacing: 2,
        children: [
          SizedBox(width: 150, child: Text(label, style: t.bodyMedium)),
          ConstrainedBox(constraints: const BoxConstraints(maxWidth: 420), child: v),
        ],
      ),
    );
  }
}

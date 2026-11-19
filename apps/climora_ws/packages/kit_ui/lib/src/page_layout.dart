import 'package:flutter/material.dart';
import 'package:kit_ui/src/colors.dart';

class PageHeader extends StatelessWidget {
  const PageHeader({super.key, required this.title, this.subtitle, this.actions});
  final String title;
  final String? subtitle;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text(
                  title,
                  style: t.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: ClimoraColors.deepNavy,
                  ),
                ),
              ),
              if (subtitle != null) Text(subtitle!, style: t.bodyMedium),
            ],
          ),
        ),
        if (actions != null) Wrap(spacing: 8, children: actions!),
      ],
    );
  }
}

/// جسم الصفحة: تمرير رأسي بهوامش متجاوبة وتباعد موحّد بين الأقسام.
class PageBody extends StatelessWidget {
  const PageBody({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final h = c.maxWidth >= 600 ? 24.0 : 16.0;
        return ListView.separated(
          padding: EdgeInsets.symmetric(horizontal: h, vertical: 20),
          itemCount: children.length,
          separatorBuilder: (_, __) => const SizedBox(height: 16),
          itemBuilder: (_, i) => children[i],
        );
      },
    );
  }
}

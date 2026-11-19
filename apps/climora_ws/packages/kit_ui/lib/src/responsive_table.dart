import 'package:flutter/material.dart';
import 'package:kit_ui/src/colors.dart';

class TableColumn<T> {
  const TableColumn({
    required this.label,
    required this.cell,
    this.flex = 1,
    this.width,
  });

  final String label;
  final Widget Function(BuildContext context, T row) cell;
  final int flex;

  /// عرض ثابت بدل flex (مثلًا لعمود الرقم).
  final double? width;
}

/// جدول في العرض الواسع، وبطاقات في العرض الضيق (حسب عرض الحاوية نفسها).
class ResponsiveTable<T> extends StatelessWidget {
  const ResponsiveTable({
    super.key,
    required this.columns,
    required this.rows,
    required this.mobileBuilder,
    this.onRowTap,
    this.mobileBreakpoint = 560,
  });

  final List<TableColumn<T>> columns;
  final List<T> rows;
  final Widget Function(BuildContext context, T row) mobileBuilder;
  final void Function(T row)? onRowTap;
  final double mobileBreakpoint;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        if (c.maxWidth < mobileBreakpoint) {
          return Column(
            children: [
              for (var i = 0; i < rows.length; i++) ...[
                if (i > 0) const Divider(),
                InkWell(
                  onTap: onRowTap == null ? null : () => onRowTap!(rows[i]),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 64),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: mobileBuilder(context, rows[i]),
                    ),
                  ),
                ),
              ],
            ],
          );
        }
        final t = Theme.of(context).textTheme;
        Widget cellBox(TableColumn<T> col, Widget child) => col.width != null
            ? SizedBox(width: col.width, child: child)
            : Expanded(flex: col.flex, child: child);

        return Column(
          children: [
            Container(
              color: ClimoraColors.cloudWhite,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                children: [
                  for (final col in columns)
                    cellBox(
                      col,
                      Text(
                        col.label,
                        style: t.labelMedium?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                ],
              ),
            ),
            for (var i = 0; i < rows.length; i++) ...[
              const Divider(),
              InkWell(
                hoverColor: ClimoraColors.softMint,
                onTap: onRowTap == null ? null : () => onRowTap!(rows[i]),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 56),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Row(
                      children: [
                        for (final col in columns)
                          cellBox(
                            col,
                            Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: col.cell(context, rows[i]),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

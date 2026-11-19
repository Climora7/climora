import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kit_ui/kit_ui.dart';

void main() {
  test('الأرقام الغربية والفواصل', () {
    expect(toWesternDigits('١٤ نوفمبر ٢٠٢٦'), '14 نوفمبر 2026');
    expect(formatThousands(4300), '4,300');
    expect(formatThousands(999), '999');
    expect(formatThousands(1234567), '1,234,567');
    expect(formatHm(DateTime(2026, 1, 1, 9, 5)), '09:05');
  });

  Widget host(double width, Widget child) => Directionality(
        textDirection: TextDirection.rtl,
        child: MaterialApp(
          theme: ClimoraTheme.light(),
          home: Scaffold(
            body: Center(child: SizedBox(width: width, child: child)),
          ),
        ),
      );

  testWidgets('ResponsiveTable: جدول عريض وبطاقات ضيقة', (t) async {
    final table = ResponsiveTable<String>(
      columns: [
        TableColumn<String>(label: 'الاسم', cell: (_, r) => Text(r)),
      ],
      rows: const ['أ', 'ب'],
      mobileBuilder: (_, r) => Text('موبايل $r'),
    );
    await t.pumpWidget(host(800, table));
    expect(find.text('الاسم'), findsOneWidget);
    expect(find.text('موبايل أ'), findsNothing);

    await t.pumpWidget(host(400, table));
    expect(find.text('الاسم'), findsNothing);
    expect(find.text('موبايل أ'), findsOneWidget);
  });

  testWidgets('KpiCard يعرض القيمة والعنوان', (t) async {
    await t.pumpWidget(host(
      300,
      const KpiCard(icon: Icons.groups_rounded, label: 'مواعيد اليوم', value: '24'),
    ));
    expect(find.text('24'), findsOneWidget);
    expect(find.text('مواعيد اليوم'), findsOneWidget);
  });
}

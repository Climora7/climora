import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kit_ui/kit_ui.dart';

void main() {
  test('windowClassOf يطابق نقاط الانقسام في القسم 6', () {
    expect(windowClassOf(359), WindowClass.compact);
    expect(windowClassOf(599.9), WindowClass.compact);
    expect(windowClassOf(600), WindowClass.medium);
    expect(windowClassOf(839.9), WindowClass.medium);
    expect(windowClassOf(840), WindowClass.expanded);
    expect(windowClassOf(1199.9), WindowClass.expanded);
    expect(windowClassOf(1200), WindowClass.large);
    expect(windowClassOf(1920), WindowClass.large);
  });

  Widget host(Size size, int destinationCount) {
    return MediaQuery(
      data: MediaQueryData(size: size),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: MaterialApp(
          theme: ClimoraTheme.light(),
          home: AdaptiveScaffold(
            destinations: [
              for (var i = 0; i < destinationCount; i++)
                AdaptiveDestination(
                  icon: Icons.circle_outlined,
                  selectedIcon: Icons.circle,
                  label: 'عنصر $i',
                ),
            ],
            selectedIndex: 0,
            onDestinationSelected: (_) {},
            body: const Text('body'),
          ),
        ),
      ),
    );
  }

  testWidgets('compact: شريط سفلي، و6 عناصر تعرض 4 + المزيد', (t) async {
    t.view.physicalSize = const Size(360, 800);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(host(const Size(360, 800), 6));
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationDestination), findsNWidgets(5));
    expect(find.text('More'), findsOneWidget);
  });

  testWidgets('medium: NavigationRail', (t) async {
    t.view.physicalSize = const Size(768, 1024);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(host(const Size(768, 1024), 5));
    expect(find.byType(NavigationRail), findsOneWidget);
  });

  testWidgets('expanded: قائمة جانبية بلا NavigationBar', (t) async {
    t.view.physicalSize = const Size(1366, 768);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(host(const Size(1366, 768), 5));
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.byType(NavigationRail), findsNothing);
    expect(find.text('CLIMORA'), findsOneWidget);
  });
}

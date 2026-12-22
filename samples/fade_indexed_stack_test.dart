// Excerpt from fixin for Android's private source, shown for illustration. Trimmed in places.
// © 2026 AM Solutions, LLC. All rights reserved; see LICENSE in the repository root.

Widget _app(int index, {bool disableAnimations = false}) => MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: disableAnimations),
        child: FadeIndexedStack(
          index: index,
          children: const [_Counter('home'), _Counter('history')],
        ),
      ),
    );

double _opacityAbove(WidgetTester tester, String text) => tester
    .widget<FadeTransition>(find
        .ancestor(of: find.text(text), matching: find.byType(FadeTransition))
        .first)
    .opacity
    .value;

void main() {
  testWidgets("keeps each tab's state across switches", (tester) async {
    await tester.pumpWidget(_app(0));
    await tester.tap(find.text('home 0'));
    await tester.pump();

    await tester.pumpWidget(_app(1));
    await tester.pumpAndSettle();
    expect(find.text('history 0'), findsOneWidget);
    expect(find.text('home 1'), findsNothing, reason: 'Home is offstage');

    await tester.pumpWidget(_app(0));
    await tester.pumpAndSettle();
    expect(find.text('home 1'), findsOneWidget, reason: 'its tap was kept');
  });

  testWidgets('fades the new tab in over the old one', (tester) async {
    await tester.pumpWidget(_app(0));
    await tester.pumpWidget(_app(1));
    await tester.pump(const Duration(milliseconds: 100));

    // Both show halfway through; the new one is part-way in.
    expect(find.text('home 0'), findsOneWidget);
    expect(find.text('history 0'), findsOneWidget);
    final midway = _opacityAbove(tester, 'history 0');
    expect(midway, greaterThan(0));
    expect(midway, lessThan(1));
    expect(_opacityAbove(tester, 'home 0'), 1,
        reason: 'the old tab stays solid underneath');

    await tester.pumpAndSettle();
    expect(find.text('home 0'), findsNothing);
    expect(_opacityAbove(tester, 'history 0'), 1);
  });

  testWidgets('only the selected tab takes taps, even mid-fade',
      (tester) async {
    await tester.pumpWidget(_app(1));
    await tester.pumpWidget(_app(0));
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('history 0').hitTestable(), findsNothing);
    expect(find.text('home 0').hitTestable(), findsOneWidget);
  });

  testWidgets('switches at once with animations turned off', (tester) async {
    await tester.pumpWidget(_app(0, disableAnimations: true));
    await tester.pumpWidget(_app(1, disableAnimations: true));
    await tester.pump();

    expect(find.text('home 0'), findsNothing);
    expect(_opacityAbove(tester, 'history 0'), 1);
  });
}

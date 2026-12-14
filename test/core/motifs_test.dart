import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gujarat_safar/core/widgets/gs_save_icon.dart';
import 'package:gujarat_safar/core/widgets/motifs/abhla.dart';
import 'package:gujarat_safar/core/widgets/motifs/craft_bands.dart';
import 'package:gujarat_safar/core/widgets/motifs/garba_loader.dart';
import 'package:gujarat_safar/core/widgets/motifs/kite_refresh.dart';
import 'package:gujarat_safar/core/widgets/motifs/toran.dart';

Widget _host(Widget child, {bool reduceMotion = false}) => MediaQuery(
  data: MediaQueryData(disableAnimations: reduceMotion),
  child: MaterialApp(home: Scaffold(body: child)),
);

void main() {
  testWidgets('every craft band and the toran paint at phone widths', (
    WidgetTester tester,
  ) async {
    for (final double width in <double>[320, 412, 800]) {
      await tester.pumpWidget(
        _host(
          SizedBox(
            width: width,
            child: Column(
              children: <Widget>[
                const GSToran(),
                for (final CraftPattern p in CraftPattern.values)
                  GSCraftBand(pattern: p),
                const GSKairi(),
                const GSAbhla(),
              ],
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('decorations are hidden from screen readers', (
    WidgetTester tester,
  ) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _host(
        const Column(
          children: <Widget>[
            GSToran(),
            GSCraftBand(pattern: CraftPattern.patola),
            GSGarbaLoader(),
          ],
        ),
      ),
    );
    expect(find.bySemanticsLabel(RegExp('.+')), findsNothing);
    handle.dispose();
  });

  testWidgets('the toran drops in, then reports it is done', (
    WidgetTester tester,
  ) async {
    bool done = false;
    await tester.pumpWidget(
      _host(GSToran(animate: true, onDone: () => done = true)),
    );
    await tester.pump(const Duration(milliseconds: 500));
    expect(done, isFalse);
    await tester.pumpAndSettle();
    expect(done, isTrue);
  });

  testWidgets('with reduce motion the toran is hung at once', (
    WidgetTester tester,
  ) async {
    bool done = false;
    await tester.pumpWidget(
      _host(
        GSToran(animate: true, onDone: () => done = true),
        reduceMotion: true,
      ),
    );
    await tester.pump();
    expect(done, isTrue);
  });

  testWidgets('the garba loader turns, and holds still with reduce motion', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _host(const GSGarbaLoader(semanticsLabel: 'Loading')),
    );
    expect(tester.hasRunningAnimations, isTrue);
    expect(find.bySemanticsLabel('Loading'), findsOneWidget);

    await tester.pumpWidget(_host(const GSGarbaLoader(), reduceMotion: true));
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('pulling down flies the kite and refreshes', (
    WidgetTester tester,
  ) async {
    int refreshed = 0;
    await tester.pumpWidget(
      _host(
        GSKiteRefresh(
          onRefresh: () async => refreshed++,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: List<Widget>.generate(
              30,
              (int i) => SizedBox(height: 100, child: Text('item $i')),
            ),
          ),
        ),
      ),
    );
    await tester.fling(find.text('item 1'), const Offset(0, 300), 1000);
    await tester.pump();
    expect(find.byType(GSKiteRefresh), findsOneWidget);
    for (int i = 0; i < 3; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    expect(refreshed, 1);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('saving an item makes the mirror glint', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_host(const GSSaveIcon(saved: false)));
    await tester.pumpWidget(_host(const GSSaveIcon(saved: true)));
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pumpAndSettle();
    expect(find.byType(GSMirrorShine), findsOneWidget);
  });
}

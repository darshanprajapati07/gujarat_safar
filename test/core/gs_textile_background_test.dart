import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gujarat_safar/core/widgets/gs_textile_background.dart';
import 'package:gujarat_safar/core/widgets/textile/textile_tile.dart';

void main() {
  test('thread pitch snaps to whole device pixels', () {
    expect(TextileTile.physicalPitch(1), 3);
    expect(TextileTile.physicalPitch(2), 6);
    expect(TextileTile.physicalPitch(3), 9);
    expect(TextileTile.physicalPitch(2.625), 8);
  });

  testWidgets('shows its child with every option enabled', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: GSTextileBackground(
          showPattern: true,
          showBorder: true,
          textureOpacity: 0.8,
          child: Center(child: Text('hello')),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('hello'), findsOneWidget);
  });
}

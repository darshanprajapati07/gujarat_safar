import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gujarat_safar/features/food/presentation/food_art.dart';
import 'package:gujarat_safar/features/food/presentation/kitchen_art.dart';
import 'package:gujarat_safar/models/food_info.dart';
import 'package:gujarat_safar/services/firebase/content_mappers.dart';

const String out = 'C:/Users/ddpra/AppData/Local/Temp/claude/s/689046741219/scratchpad/';
void main() {
  testWidgets('art', (tester) async {
    final List<dynamic> all = (jsonDecode(File('tools/admin/drafts/foods.json').readAsStringSync()) as Map)['culture'] as List;
    final Map<FoodLook, FoodInfo> seen = {};
    for (final d in all) {
      final FoodInfo f = ContentMappers.food(Map<String, dynamic>.from(d as Map));
      seen.putIfAbsent(f.look!, () => f);
    }
    for (final l in FoodLook.values) { seen.putIfAbsent(l, () => FoodInfo(look: l, colour: FoodColour.golden)); }
    tester.view.physicalSize = const Size(1000, 1230);
    tester.view.devicePixelRatio = 1;
    final GlobalKey key = GlobalKey();
    await tester.pumpWidget(MediaQuery(data: const MediaQueryData(disableAnimations: true), child: Directionality(textDirection: TextDirection.ltr, child: RepaintBoundary(key: key, child: Column(children: [
      SizedBox(height: 300, child: Row(children: [const SizedBox(width: 500, child: GSKitchenScene()), Expanded(child: ColoredBox(color: Colors.white, child: Center(child: GSMasalaDabbo(levels: [.9,.5,.2,1,.6,.1,.8], size: 260))))])),
      Wrap(children: [for (final e in seen.values) SizedBox(width: 200 * 5 / 6, height: 154, child: Padding(padding: const EdgeInsets.all(2), child: GSDishScene(info: e)))]),
    ])))));
    await tester.pump(const Duration(seconds: 2));
    await tester.runAsync(() async {
      final b = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final ui.Image img = await b.toImage(pixelRatio: 1.6);
      final png = await img.toByteData(format: ui.ImageByteFormat.png);
      File('${out}art.png').writeAsBytesSync(png!.buffer.asUint8List());
    });
  });
}

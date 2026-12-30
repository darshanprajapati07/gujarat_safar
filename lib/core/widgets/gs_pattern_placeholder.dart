import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'motifs/craft_bands.dart';

/// Stands in for a missing photo: rows of a Gujarati textile pattern behind a
/// soft cream glow, with the item's first letter. The pattern is picked from
/// the title, so the same item always looks the same.
class GSPatternPlaceholder extends StatelessWidget {
  const GSPatternPlaceholder({super.key, required this.title, this.rows = 6});

  final String title;
  final int rows;

  static CraftPattern patternFor(String title) {
    const List<CraftPattern> all = CraftPattern.values;
    final int h = title.runes.fold<int>(
      0,
      (int a, int r) => (a * 31 + r) & 0x7fffffff,
    );
    return all[h % all.length];
  }

  @override
  Widget build(BuildContext context) {
    final String t = title.trim();
    final String letter = t.isEmpty ? '' : String.fromCharCode(t.runes.first);
    final CraftPattern pattern = patternFor(t);
    return ExcludeSemantics(
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          Column(
            children: <Widget>[
              for (int i = 0; i < rows; i++)
                Expanded(
                  child: GSCraftBand(pattern: pattern, height: double.infinity),
                ),
            ],
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                colors: <Color>[
                  AppColors.cream.withValues(alpha: 0.95),
                  AppColors.cream.withValues(alpha: 0.4),
                ],
                stops: const <double>[0.3, 1],
              ),
            ),
          ),
          Center(
            child: LayoutBuilder(
              builder: (BuildContext context, BoxConstraints c) {
                final double size = c.biggest.shortestSide * 0.42;
                return Text(
                  letter,
                  textScaler: TextScaler.noScaling,
                  style: TextStyle(
                    fontSize: size,
                    height: 1,
                    fontWeight: FontWeight.w700,
                    color: AppColors.maroon.withValues(alpha: 0.75),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

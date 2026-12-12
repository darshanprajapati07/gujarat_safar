import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_radius.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_text_styles.dart';
import '../core/theme/app_decorations.dart';
import '../core/theme/components/app_button_styles.dart';
import '../core/widgets/gs_textile_background.dart';
import '../l10n/app_localizations.dart';

/// TEMPORARY test harness for Phase 1. Strings are hard-coded on purpose:
/// this file is deleted when the Splash Screen is built in Phase 2.
class DesignSystemPreview extends StatefulWidget {
  const DesignSystemPreview({super.key});

  @override
  State<DesignSystemPreview> createState() => _DesignSystemPreviewState();
}

class _DesignSystemPreviewState extends State<DesignSystemPreview> {
  int _navIndex = 0;
  bool _showPattern = true;
  bool _showBorder = true;
  String _selectedChip = 'હસ્તકલા';

  static const List<String> _chips = <String>['હસ્તકલા', 'પરંપરાગત', 'પાટણ'];

  static const List<(String, Color)> _swatches = <(String, Color)>[
    ('Maroon', AppColors.maroon),
    ('Dark Maroon', AppColors.darkMaroon),
    ('Terracotta', AppColors.terracotta),
    ('Gold', AppColors.gold),
    ('Green', AppColors.green),
    ('Blue', AppColors.blue),
    ('Cream', AppColors.cream),
    ('Warm White', AppColors.warmWhite),
    ('Light Maroon', AppColors.lightMaroon),
    ('Light Gold', AppColors.lightGold),
    ('Deep Brown', AppColors.deepBrown),
    ('Muted Brown', AppColors.mutedBrown),
    ('Border', AppColors.border),
  ];

  @override
  Widget build(BuildContext context) {
    final List<(String, TextStyle)> scale = <(String, TextStyle)>[
      ('Display 32', AppTextStyles.display),
      ('H1 28', AppTextStyles.h1),
      ('H2 24', AppTextStyles.h2),
      ('H3 20', AppTextStyles.h3),
      ('Title 18', AppTextStyles.title),
      ('Body Large 16', AppTextStyles.bodyLarge),
      ('Body 14', AppTextStyles.body),
      ('Body Small 13', AppTextStyles.bodySmall),
      ('Caption 12', AppTextStyles.caption),
      ('Overline 11', AppTextStyles.overline),
    ];

    return GSTextileBackground(
      showPattern: _showPattern,
      showBorder: _showBorder,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: Text(AppLocalizations.of(context).appName)),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenHorizontal,
            AppSpacing.md,
            AppSpacing.screenHorizontal,
            AppSpacing.xxl,
          ),
          children: <Widget>[
            _Section(
              title: 'Background',
              child: Column(
                children: <Widget>[
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Corner pattern'),
                    value: _showPattern,
                    onChanged: (bool v) => setState(() => _showPattern = v),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Woven border'),
                    value: _showBorder,
                    onChanged: (bool v) => setState(() => _showBorder = v),
                  ),
                ],
              ),
            ),
            _Section(
              title: 'Heritage headings (serif)',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('પટોળું', style: AppTextStyles.heritageDisplay),
                  Text('ગુજરાતને ફરીથી શોધો', style: AppTextStyles.heritageH2),
                ],
              ),
            ),
            _Section(
              title: 'Type scale',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  for (final (String name, TextStyle style) in scale)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                      child: Text('$name · ગુજરાતની ઓળખ', style: style),
                    ),
                ],
              ),
            ),
            _Section(
              title: 'Colours',
              child: Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: <Widget>[
                  for (final (String name, Color color) in _swatches)
                    _Swatch(name: name, color: color),
                ],
              ),
            ),
            _Section(
              title: 'Buttons',
              child: Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: <Widget>[
                  FilledButton(onPressed: () {}, child: const Text('Primary')),
                  OutlinedButton(
                    onPressed: () {},
                    child: const Text('Secondary'),
                  ),
                  FilledButton(
                    style: AppButtonStyles.gold,
                    onPressed: () {},
                    child: const Text('Gold CTA'),
                  ),
                  TextButton(onPressed: () {}, child: const Text('Text')),
                  const FilledButton(onPressed: null, child: Text('Disabled')),
                ],
              ),
            ),
            _Section(
              title: 'Chips',
              child: Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: <Widget>[
                  for (final String label in _chips)
                    ChoiceChip(
                      label: Text(label),
                      selected: _selectedChip == label,
                      onSelected: (_) => setState(() => _selectedChip = label),
                    ),
                  const Chip(label: Text('Handwoven')),
                ],
              ),
            ),
            _Section(
              title: 'Input',
              child: Column(
                children: <Widget>[
                  const TextField(
                    decoration: InputDecoration(
                      hintText: 'શોધો…',
                      prefixIcon: Icon(Icons.search_rounded),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  TextField(
                    decoration: InputDecoration(
                      labelText: 'Name',
                      errorText: 'Error state',
                      errorBorder: Theme.of(context)
                          .inputDecorationTheme
                          .errorBorder,
                    ),
                  ),
                ],
              ),
            ),
            _Section(
              title: 'Card + shadow',
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: AppDecorations.card(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text('પટોળું', style: AppTextStyles.heritageH3),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      'Sample card · placeholder, not cultural content',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.mutedBrown,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text('આ ફક્ત નમૂનો લખાણ છે.', style: AppTextStyles.body),
                  ],
                ),
              ),
            ),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _navIndex,
          onDestinationSelected: (int i) => setState(() => _navIndex = i),
          destinations: const <NavigationDestination>[
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.explore_outlined),
              selectedIcon: Icon(Icons.explore_rounded),
              label: 'Explore',
            ),
            NavigationDestination(
              icon: Icon(Icons.route_outlined),
              selectedIcon: Icon(Icons.route_rounded),
              label: 'Journey',
            ),
            NavigationDestination(
              icon: Icon(Icons.bookmark_border_rounded),
              selectedIcon: Icon(Icons.bookmark_rounded),
              label: 'Saved',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline_rounded),
              selectedIcon: Icon(Icons.person_rounded),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            title.toUpperCase(),
            style: AppTextStyles.overline.copyWith(color: AppColors.mutedBrown),
          ),
          const SizedBox(height: AppSpacing.sm),
          child,
        ],
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({required this.name, required this.color});

  final String name;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 88,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            height: 48,
            decoration: BoxDecoration(
              color: color,
              borderRadius: AppRadius.smallBorder,
              border: Border.all(color: AppColors.border),
            ),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(name, style: AppTextStyles.caption),
        ],
      ),
    );
  }
}

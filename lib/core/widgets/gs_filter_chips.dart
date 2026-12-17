import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

/// One choice in a row of filters.
class GSChoice extends StatelessWidget {
  const GSChoice({
    super.key,
    required this.label,
    required this.on,
    required this.onTap,
  });

  final String label;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(right: AppSpacing.xs),
    child: ChoiceChip(
      label: Text(label),
      selected: on,
      onSelected: (_) => onTap(),
      showCheckmark: false,
      selectedColor: AppColors.maroon,
      backgroundColor: AppColors.warmWhite,
      side: BorderSide(color: on ? AppColors.maroon : AppColors.border),
      labelStyle: AppTextStyles.bodySmall.copyWith(
        color: on ? AppColors.warmWhite : AppColors.deepBrown,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}

/// A filter that opens a menu of [options], with "all" on top.
class GSMenuChip<T extends Object> extends StatelessWidget {
  const GSMenuChip({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
    required this.options,
    required this.labelOf,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final T? value;
  final List<T> options;
  final String Function(T) labelOf;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) {
    final T? v = value;
    final bool on = v != null;
    return Padding(
      padding: const EdgeInsets.only(right: AppSpacing.xs),
      child: MenuAnchor(
        menuChildren: <Widget>[
          MenuItemButton(
            onPressed: () => onChanged(null),
            child: Text(AppLocalizations.of(context).danceAllChip),
          ),
          for (final T o in options)
            MenuItemButton(
              onPressed: () => onChanged(o),
              trailingIcon: o == v ? const Icon(Icons.check_rounded) : null,
              child: Text(labelOf(o)),
            ),
        ],
        builder: (BuildContext context, MenuController menu, _) => FilterChip(
          avatar: Icon(
            icon,
            size: 18,
            color: on ? AppColors.warmWhite : AppColors.maroon,
          ),
          label: Text(on ? '$title: ${labelOf(v)}' : title),
          // Says that this one opens a menu.
          deleteIcon: const Icon(Icons.arrow_drop_down_rounded, size: 20),
          deleteIconColor: on ? AppColors.warmWhite : AppColors.deepBrown,
          deleteButtonTooltipMessage: '',
          onDeleted: () => menu.isOpen ? menu.close() : menu.open(),
          selected: on,
          showCheckmark: false,
          selectedColor: AppColors.green,
          backgroundColor: AppColors.warmWhite,
          side: BorderSide(color: on ? AppColors.green : AppColors.border),
          labelStyle: AppTextStyles.bodySmall.copyWith(
            color: on ? AppColors.warmWhite : AppColors.deepBrown,
            fontWeight: FontWeight.w600,
          ),
          onSelected: (_) => menu.isOpen ? menu.close() : menu.open(),
        ),
      ),
    );
  }
}

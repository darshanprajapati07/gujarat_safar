import 'package:flutter/material.dart';

import '../theme/app_text_styles.dart';
import 'motifs/craft_bands.dart';

class GSSectionHeader extends StatelessWidget {
  const GSSectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final String? label = actionLabel;
    final VoidCallback? action = onAction;
    return Row(
      children: <Widget>[
        // A kairi (mango) bud marks every section, like a motif on a border.
        const GSKairi(size: 18),
        const SizedBox(width: 8),
        Expanded(
          child: Semantics(
            header: true,
            child: Text(title, style: AppTextStyles.heritageH3),
          ),
        ),
        if (label != null && action != null)
          TextButton(onPressed: action, child: Text(label)),
      ],
    );
  }
}

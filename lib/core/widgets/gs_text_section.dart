import 'package:flutter/material.dart';

import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

/// A serif heading followed by a body paragraph.
class GSTextSection extends StatelessWidget {
  const GSTextSection({super.key, required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Semantics(
          header: true,
          child: Text(title, style: AppTextStyles.heritageH3),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(body, style: AppTextStyles.bodyLarge),
      ],
    );
  }
}

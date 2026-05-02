import 'package:flutter/material.dart';

import '../theme/app_text_styles.dart';

class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.eyebrow,
    this.crossAxisAlignment = CrossAxisAlignment.start,
  });

  final String title;
  final String? eyebrow;
  final CrossAxisAlignment crossAxisAlignment;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: crossAxisAlignment,
      children: [
        if (eyebrow != null) ...[
          Text(eyebrow!.toUpperCase(), style: AppText.eyebrow),
          const SizedBox(height: 8),
        ],
        Text(title, style: AppText.sectionHeader),
      ],
    );
  }
}

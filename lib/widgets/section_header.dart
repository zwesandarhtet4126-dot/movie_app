import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_text_styles.dart';

class SectionHeader extends StatelessWidget {
  final String title;
  final String? trailingText;
  final VoidCallback? onTrailingTap;

  const SectionHeader({
    super.key,
    required this.title,
    this.trailingText,
    this.onTrailingTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: AppTextStyles.sectionTitle.copyWith(
              color: AppColors.text(context),
            ),
          ),
        ),
        if (trailingText != null)
          TextButton(
            onPressed: onTrailingTap,
            child: Text(
              trailingText!,
              style: AppTextStyles.caption.copyWith(
                color: AppColors.muted(context),
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
      ],
    );
  }
}

import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_text_styles.dart';

class MetaPill extends StatelessWidget {
  final String text;
  final bool isPrimary;

  const MetaPill({
    super.key,
    required this.text,
    this.isPrimary = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: isPrimary ? AppColors.primaryRed : AppColors.surface(context),
        borderRadius: BorderRadius.circular(AppSpacing.chipRadius),
      ),
      child: Text(
        text,
        style: AppTextStyles.caption.copyWith(
          color: isPrimary ? AppColors.onPrimary : AppColors.text(context),
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

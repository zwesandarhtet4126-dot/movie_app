import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_text_styles.dart';

class AppActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isActive;
  final bool filled;
  final double height;

  const AppActionButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.isActive = false,
    this.filled = false,
    this.height = 54,
  });

  @override
  Widget build(BuildContext context) {
    final isFilled = filled || isActive;

    return InkWell(
      borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
      onTap: onTap,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          color: isFilled ? AppColors.primaryRed : AppColors.surface(context),
          borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
          border: Border.all(color: isFilled ? AppColors.primaryRed : AppColors.border(context)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: isFilled ? AppColors.onPrimary : AppColors.primaryRed, size: 21),
            const SizedBox(width: AppSpacing.smallGap),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.button.copyWith(
                  color: isFilled ? AppColors.onPrimary : AppColors.text(context),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

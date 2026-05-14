import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_text_styles.dart';

class EmptyStateView extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final bool useCircle;

  const EmptyStateView({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.useCircle = true,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.pagePadding),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                color: AppColors.primaryRed.withValues(alpha: 0.09),
                shape: useCircle ? BoxShape.circle : BoxShape.rectangle,
                borderRadius: useCircle ? null : BorderRadius.circular(AppSpacing.cardRadius),
              ),
              child: Icon(icon, color: AppColors.primaryRed, size: 82),
            ),
            const SizedBox(height: 22),
            Text(
              title,
              textAlign: TextAlign.center,
              style: AppTextStyles.sectionTitle.copyWith(color: AppColors.text(context)),
            ),
            const SizedBox(height: AppSpacing.smallGap),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyStrong.copyWith(color: AppColors.muted(context)),
            ),
          ],
        ),
      ),
    );
  }
}

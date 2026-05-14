import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_text_styles.dart';

class LoadingWidget extends StatelessWidget {
  final String message;

  const LoadingWidget({
    super.key,
    this.message = 'Loading movies...',
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.pagePadding),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(color: AppColors.primaryRed),
            const SizedBox(height: AppSpacing.cardPadding),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyStrong.copyWith(color: AppColors.text(context)),
            ),
          ],
        ),
      ),
    );
  }
}

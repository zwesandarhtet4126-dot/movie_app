import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_text_styles.dart';
import '../providers/app_theme_provider.dart';
import '../widgets/app_screen_shell.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<AppThemeProvider>();

    return AppScreenShell(
      selectedIndex: 4,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.pagePadding,
          22,
          AppSpacing.pagePadding,
          AppSpacing.bottomContentPadding,
        ),
        child: Column(
          children: [
            Text('Profile', style: AppTextStyles.screenTitle.copyWith(color: AppColors.text(context))),
            const SizedBox(height: 28),
            CircleAvatar(
              radius: 44,
              backgroundColor: AppColors.primaryRed.withValues(alpha: 0.15),
              child: const Icon(Icons.person, color: AppColors.primaryRed, size: 44),
            ),
            const SizedBox(height: 16),
            Text('Antonio Renders', style: AppTextStyles.cardTitle.copyWith(color: AppColors.text(context))),
            const SizedBox(height: 6),
            Text('@renders.antonio', style: AppTextStyles.caption.copyWith(color: AppColors.muted(context))),
            const SizedBox(height: 34),
            _ProfileCard(
              children: [
                _ProfileRow(icon: Icons.person_outline, title: 'My Profile'),
                _ProfileRow(icon: Icons.notifications_none, title: 'Notification'),
                _ProfileRow(icon: Icons.history_rounded, title: 'History'),
                _ProfileRow(icon: Icons.workspace_premium_outlined, title: 'My Subscription'),
                _ProfileRow(
                  icon: Icons.dark_mode_outlined,
                  title: 'Dark Mode',
                  trailing: Switch(
                    value: themeProvider.isDarkMode,
                    activeColor: AppColors.primaryRed,
                    onChanged: themeProvider.toggleTheme,
                  ),
                ),
                _ProfileRow(icon: Icons.settings_outlined, title: 'Setting'),
                _ProfileRow(icon: Icons.help_outline, title: 'Help'),
                _ProfileRow(icon: Icons.logout_rounded, title: 'Logout'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  final List<Widget> children;

  const _ProfileCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.card(context),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(children: children),
    );
  }
}

class _ProfileRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final Widget? trailing;

  const _ProfileRow({required this.icon, required this.title, this.trailing});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      minVerticalPadding: AppSpacing.itemGap,
      leading: CircleAvatar(
        backgroundColor: AppColors.primaryRed.withValues(alpha: 0.12),
        child: Icon(icon, color: AppColors.primaryRed),
      ),
      title: Text(title, style: AppTextStyles.bodyStrong.copyWith(color: AppColors.text(context))),
      trailing: trailing ?? Icon(Icons.chevron_right_rounded, color: AppColors.muted(context)),
      onTap: () {},
    );
  }
}

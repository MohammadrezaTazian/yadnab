import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:education_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:education_app/features/auth/presentation/bloc/auth_state.dart';
import 'package:education_app/l10n/app_localizations.dart';
import 'package:education_app/shared/theme/app_colors.dart';
import 'package:go_router/go_router.dart';
import 'package:education_app/core/routes/app_routes.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorScheme = Theme.of(context).colorScheme;
    final isContentManager = context.select<AuthBloc, bool>((bloc) {
      final state = bloc.state;
      return state is AuthAuthenticated &&
          state.user.roles.contains('ContentManager');
    });

    return Drawer(
      backgroundColor: colorScheme.surface,
      child: Column(
        children: [
          // Drawer Header with Gradient
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 60, 20, 24),
            decoration: BoxDecoration(
              gradient: isDark
                  ? AppColors.headerGradientDark
                  : AppColors.headerGradientLight,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.onPrimary.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: ClipOval(
                    child: Image.asset(
                      'assets/images/logos/yadnab_logo.png',
                      width: 80,
                      height: 80,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  t?.appTitle ?? 'Yadnab | یادناب',
                  style: TextStyle(
                    color: AppColors.onPrimary,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'بهترین راه یادگیری',
                  style: TextStyle(
                    color: AppColors.onPrimary.withValues(alpha: 0.8),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),

          // Navigation Items
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                _buildNavItem(
                  context,
                  icon: Icons.home_rounded,
                  title: t?.home ?? 'خانه',
                  onTap: () {
                    Navigator.pop(context);
                    context.go('/home');
                  },
                ),
                _buildNavItem(
                  context,
                  icon: Icons.person_rounded,
                  title: t?.profile ?? 'پروفایل',
                  onTap: () {
                    Navigator.pop(context);
                    context.go('/profile');
                  },
                ),
                _buildNavItem(
                  context,
                  icon: Icons.settings_rounded,
                  title: t?.settings ?? 'تنظیمات',
                  onTap: () {
                    Navigator.pop(context);
                    context.go('/settings');
                  },
                ),
                if (isContentManager)
                  _buildNavItem(
                    context,
                    icon: Icons.dashboard_customize_rounded,
                    title: 'مدیریت محتوا',
                    onTap: () {
                      final currentPath = GoRouterState.of(context).uri.path;
                      Navigator.pop(context);
                      context.go(
                        AppRoutes.contentManagement,
                        extra: currentPath,
                      );
                    },
                  ),
                if (isContentManager)
                  _buildNavItem(
                    context,
                    icon: Icons.add_photo_alternate_rounded,
                    title: 'آپلود تصویر',
                    onTap: () {
                      final currentPath = GoRouterState.of(context).uri.path;
                      context.go('/upload', extra: currentPath);
                    },
                  ),
                const Divider(height: 32),
                _buildNavItem(
                  context,
                  icon: Icons.help_outline_rounded,
                  title: 'راهنما',
                  onTap: () {
                    Navigator.pop(context);
                    // TODO: Navigate to help page
                  },
                ),
              ],
            ),
          ),

          // Footer
          Container(
            padding: const EdgeInsets.all(16),
            child: Text(
              'نسخه 1.0.0',
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      child: ListTile(
        leading: Icon(icon, color: colorScheme.primary),
        title: Text(title, style: Theme.of(context).textTheme.titleMedium),
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        hoverColor: colorScheme.primary.withValues(alpha: 0.08),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      ),
    );
  }
}

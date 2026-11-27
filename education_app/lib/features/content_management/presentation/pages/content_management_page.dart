import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:education_app/core/routes/app_routes.dart';
import 'package:education_app/features/content_management/presentation/bloc/content_management_bloc.dart';
import 'package:education_app/features/content_management/presentation/bloc/content_management_event.dart';
import 'package:education_app/features/content_management/presentation/bloc/content_management_state.dart';

class ContentManagementPage extends StatelessWidget {
  const ContentManagementPage({super.key});
  void _goBack(BuildContext context) {
    final from = GoRouterState.of(context).extra as String?;

    if (from != null && from.isNotEmpty) {
      context.go(from);
    } else {
      context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return PopScope(
      canPop: defaultTargetPlatform != TargetPlatform.android,
      onPopInvokedWithResult: (didPop, result) {
        debugPrint(
          'CONTENT MANAGEMENT BACK: didPop=$didPop, '
          'platform=$defaultTargetPlatform',
        );

        if (!didPop && defaultTargetPlatform == TargetPlatform.android) {
          context.go('/home');
        }
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => _goBack(context),
          ),
          title: const Text('مدیریت محتوا'),
          centerTitle: true,
        ),
        body: BlocBuilder<ContentManagementBloc, ContentManagementState>(
          builder: (context, state) {
            if (state.status == ContentManagementStatus.loading ||
                state.status == ContentManagementStatus.initial) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state.status == ContentManagementStatus.error) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.error_outline, size: 48),
                      const SizedBox(height: 12),
                      Text(
                        state.errorMessage ?? 'دریافت اطلاعات با خطا مواجه شد.',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        onPressed: () {
                          context.read<ContentManagementBloc>().add(
                            LoadContentManagementDataEvent(),
                          );
                        },
                        icon: const Icon(Icons.refresh),
                        label: const Text('تلاش مجدد'),
                      ),
                    ],
                  ),
                ),
              );
            }

            return ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  'چه محتوایی می‌خواهید ثبت کنید؟',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'نوع محتوا را انتخاب کنید تا وارد فرم ثبت آن شوید.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 24),
                _ManagementCard(
                  icon: Icons.quiz_outlined,
                  title: 'ثبت سؤال',
                  description: 'ثبت سؤال چهارگزینه‌ای، گزینه‌ها و پاسخ صحیح',
                  color: colorScheme.primary,
                  onTap: () => context.go(AppRoutes.createQuestion),
                ),
                const SizedBox(height: 14),
                _ManagementCard(
                  icon: Icons.menu_book_outlined,
                  title: 'ثبت پاسخ تشریحی',
                  description: 'افزودن پاسخ تشریحی برای سؤال‌های موجود',
                  color: colorScheme.tertiary,
                  onTap: () => context.go(AppRoutes.createDetailedAnswer),
                ),
                const SizedBox(height: 14),
                _ManagementCard(
                  icon: Icons.school_outlined,
                  title: 'ثبت محتوای آموزشی',
                  description: 'ایجاد درس با متن، فرمول، تصویر و ویدئو',
                  color: colorScheme.secondary,
                  onTap: () => context.go(AppRoutes.createEducationContent),
                ),

                const SizedBox(height: 32),
                const Divider(),
                const SizedBox(height: 16),
                Text(
                  'مدیریت محتوای ثبت‌شده',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'مشاهده، جستجو و ویرایش محتوایی که قبلاً ثبت کرده‌اید.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 20),
                _ManagementCard(
                  icon: Icons.school_outlined,
                  title: 'مدیریت محتوای آموزشی',
                  description: 'جستجو، مشاهده و ویرایش محتوای آموزشی ثبت‌شده',
                  color: colorScheme.secondary,
                  onTap: () => context.go(AppRoutes.educationContentsGrid),
                ),
                const SizedBox(height: 14),
                _ManagementCard(
                  icon: Icons.quiz_outlined,
                  title: 'مدیریت سؤالات',
                  description: 'جستجو، مشاهده و ویرایش سؤالات ثبت‌شده',
                  color: colorScheme.primary,
                  onTap: () => context.go(AppRoutes.questionsGrid),
                ),
                const SizedBox(height: 14),
                _ManagementCard(
                  icon: Icons.menu_book_outlined,
                  title: 'مدیریت پاسخ‌های تشریحی',
                  description: 'جستجو، مشاهده و ویرایش پاسخ‌های تشریحی',
                  color: colorScheme.tertiary,
                  onTap: () => context.go(AppRoutes.detailedAnswersGrid),
                ),
                const SizedBox(height: 24),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Icon(
                          Icons.inventory_2_outlined,
                          color: colorScheme.primary,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'بسته‌های آموزشی: ${state.packages.length}',
                            style: theme.textTheme.titleMedium,
                          ),
                        ),
                        Icon(
                          Icons.signal_cellular_alt,
                          color: colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'سطوح دشواری: ${state.difficultyLevels.length}',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ManagementCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final Color color;
  final VoidCallback onTap;

  const _ManagementCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: color, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      description,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Directionality(
                textDirection: TextDirection.ltr,
                child: Icon(Icons.chevron_left),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ContentManagementPlaceholderPage extends StatelessWidget {
  final String title;

  const ContentManagementPlaceholderPage({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            final from = GoRouterState.of(context).extra as String?;

            if (from != null && from.isNotEmpty) {
              context.go(from);
            } else {
              context.go(AppRoutes.contentManagement);
            }
          },
        ),
        title: Text(title),
      ),
      body: const Center(
        child: Text('این فرم در مرحله بعدی پیاده‌سازی می‌شود.'),
      ),
    );
  }
}

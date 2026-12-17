import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:education_app/features/topics/presentation/bloc/topic_bloc.dart';
import 'package:education_app/features/topics/presentation/bloc/topic_event.dart';
import 'package:education_app/features/topics/presentation/bloc/topic_state.dart';
import 'package:education_app/features/topics/domain/entities/topic.dart';
import 'package:education_app/injection_container.dart';
import 'package:education_app/shared/theme/app_colors.dart';
import 'package:education_app/shared/widgets/app_search.dart';
import 'package:go_router/go_router.dart';
import 'package:education_app/features/topics/presentation/widgets/topic_tree_view.dart';

class TopicsPage extends StatelessWidget {
  final int packageId;
  final String title;

  const TopicsPage({super.key, required this.packageId, required this.title});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<TopicBloc>()..add(LoadTopics(packageId)),
      child: _TopicsPageContent(packageId: packageId, title: title),
    );
  }
}

class _TopicsPageContent extends StatefulWidget {
  final int packageId;
  final String title;

  const _TopicsPageContent({required this.packageId, required this.title});

  @override
  State<_TopicsPageContent> createState() => _TopicsPageContentState();
}

class _TopicsPageContentState extends State<_TopicsPageContent>
    with SingleTickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  late AnimationController _animationController;
  late Animation<double> _searchBarAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _searchBarAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BlocConsumer<TopicBloc, TopicState>(
      listenWhen: (previous, current) {
        if (previous is TopicLoaded && current is TopicLoaded) {
          return previous.isSearching != current.isSearching;
        }
        return current is TopicLoaded && current.isSearching;
      },
      listener: (context, state) {
        if (state is TopicLoaded) {
          if (state.isSearching) {
            _animationController.forward();
            Future.delayed(const Duration(milliseconds: 200), () {
              _searchFocusNode.requestFocus();
            });
          } else {
            _animationController.reverse();
            _searchController.clear();
            _searchFocusNode.unfocus();
          }
        }
      },
      builder: (context, state) {
        final isSearching = state is TopicLoaded && state.isSearching;
        final searchQuery = state is TopicLoaded ? state.searchQuery : '';
        final expandedTopicIds = state is TopicLoaded
            ? state.expandedTopicIds
            : <int>{};

        return PopScope(
          canPop: defaultTargetPlatform != TargetPlatform.android,
          onPopInvokedWithResult: (didPop, result) {
            debugPrint(
              'TOPICS BACK: didPop=$didPop, platform=$defaultTargetPlatform',
            );

            if (!didPop && defaultTargetPlatform == TargetPlatform.android) {
              context.go('/home');
            }
          },
          child: Scaffold(
            body: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: isDark
                      ? [
                          AppColors.backgroundDark,
                          AppColors.surfaceDark,
                          AppColors.backgroundDeepDark,
                        ]
                      : [
                          AppColors.backgroundGradientStartLight,
                          AppColors.surfaceLight,
                        ],
                ),
              ),
              child: CustomScrollView(
                slivers: [
                  SliverAppBar(
                    expandedHeight: 150.0,
                    floating: false,
                    pinned: true,
                    leading: IconButton(
                      icon: Icon(
                        Icons.arrow_back,
                        color: isDark
                            ? AppColors.textPrimaryDark
                            : AppColors.onPrimary,
                      ),
                      onPressed: () {
                        if (context.canPop()) {
                          context.pop();
                        } else {
                          context.go('/home');
                        }
                      },
                    ),
                    actions: [
                      SearchAppBarAction(
                        isSearching: isSearching,
                        color: isDark
                            ? AppColors.textPrimaryDark
                            : AppColors.onPrimary,
                        onPressed: () {
                          context.read<TopicBloc>().add(
                            ToggleSearchVisibility(),
                          );
                        },
                      ),
                      const SizedBox(width: 4),
                    ],
                    flexibleSpace: FlexibleSpaceBar(
                      title: Text(
                        widget.title,
                        style: TextStyle(
                          color: isDark
                              ? AppColors.textPrimaryDark
                              : AppColors.onPrimary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      background: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: isDark
                                ? [AppColors.surfaceDark, AppColors.cardDark]
                                : [
                                    AppColors.appBarGradientStartLight,
                                    AppColors.appBarGradientEndLight,
                                  ],
                          ),
                        ),
                        child: Center(
                          child: Center(
                            child: Image.asset(
                              'assets/images/logos/yadnab_logo.png',
                              width: 80,
                              height: 80,
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  // ---- Search Bar ----
                  SliverAppSearchBar(
                    controller: _searchController,
                    focusNode: _searchFocusNode,
                    animation: _searchBarAnimation,
                    hasQuery: searchQuery.isNotEmpty,
                    hintText: 'جستجوی سرفصل‌ها...',
                    onChanged: (query) {
                      context.read<TopicBloc>().add(SearchTopics(query));
                    },
                    onClear: () {
                      context.read<TopicBloc>().add(ClearSearch());
                    },
                  ),
                  if (state is TopicLoading)
                    const SliverFillRemaining(
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (state is TopicError)
                    SliverFillRemaining(
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.error_outline,
                                size: 60,
                                color: AppColors.errorIcon,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'خطا در بارگذاری سرفصل‌ها',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: isDark
                                      ? AppColors.textSecondaryDark
                                      : AppColors.textPrimaryLight,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                state.message,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: isDark
                                      ? AppColors.textTertiaryDark
                                      : AppColors.textSecondaryLight,
                                ),
                              ),
                              const SizedBox(height: 16),
                              ElevatedButton.icon(
                                onPressed: () {
                                  context.read<TopicBloc>().add(
                                    LoadTopics(widget.packageId),
                                  );
                                },
                                icon: const Icon(Icons.refresh),
                                label: const Text('تلاش مجدد'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  else if (state is TopicLoaded)
                    if (state.filteredTopics.isEmpty && searchQuery.isNotEmpty)
                      SliverSearchEmptyState(
                        query: searchQuery,
                        subtitle: '«$searchQuery» در سرفصل‌ها پیدا نشد',
                      )
                    else
                      SliverPadding(
                        padding: const EdgeInsets.all(16.0),
                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate((
                            context,
                            index,
                          ) {
                            final topic = state.filteredTopics[index];
                            return TopicTreeItem(
                              topic: topic,
                              index: index,
                              isDark: isDark,
                              searchQuery: searchQuery,
                              expandedTopicIds: expandedTopicIds,
                              onLeafTap: (t) => _showContentSelectionSheet(
                                context,
                                t,
                                isDark,
                              ),
                            );
                          }, childCount: state.filteredTopics.length),
                        ),
                      )
                  else
                    const SliverFillRemaining(
                      child: Center(child: Text('داده‌ای یافت نشد')),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showContentSelectionSheet(
    BuildContext context,
    Topic topic,
    bool isDark,
  ) async {
    final result = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => Material(
        color: Colors.transparent,
        child: Container(
          decoration: BoxDecoration(
            color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'انتخاب نوع محتوا',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isDark
                      ? AppColors.onPrimary
                      : AppColors.textPrimaryLight,
                ),
              ),
              const SizedBox(height: 24),
              Material(
                color: Colors.transparent,
                child: ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.educationIconBackground,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.school, color: AppColors.info),
                  ),
                  title: Text(
                    'آموزش',
                    style: TextStyle(
                      color: isDark
                          ? AppColors.onPrimary
                          : AppColors.textPrimaryLight,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(
                    'مشاهده ویدیوها و درس‌نامه‌ها',
                    style: TextStyle(
                      color: isDark
                          ? AppColors.sheetSubtitleDark
                          : AppColors.sheetSubtitleLight,
                    ),
                  ),
                  onTap: () => Navigator.pop(sheetContext, 'education'),
                ),
              ),
              const SizedBox(height: 12),
              Material(
                color: Colors.transparent,
                child: ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.quizIconBackground,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.quiz, color: AppColors.success),
                  ),
                  title: Text(
                    'آزمون',
                    style: TextStyle(
                      color: isDark
                          ? AppColors.onPrimary
                          : AppColors.textPrimaryLight,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(
                    'حل سوالات تستی و تمرین',
                    style: TextStyle(
                      color: isDark
                          ? AppColors.sheetSubtitleDark
                          : AppColors.sheetSubtitleLight,
                    ),
                  ),
                  onTap: () => Navigator.pop(sheetContext, 'quiz'),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );

    if (!context.mounted || result == null) return;

    if (result == 'education') {
      final uri = Uri(
        path: '/education-content',
        queryParameters: {
          'topicId': '${topic.id}',
          'topicTitle': topic.title,
          'packageId': '${widget.packageId}',
          'packageTitle': widget.title,
        },
      ).toString();
      context.go(
        uri,
        extra: {
          'topicId': topic.id,
          'topicTitle': topic.title,
          'packageId': widget.packageId,
          'packageTitle': widget.title,
        },
      );
    } else if (result == 'quiz') {
      final uri = Uri(
        path: '/quiz-list',
        queryParameters: {
          'topicId': '${topic.id}',
          'topicTitle': topic.title,
          'packageId': '${widget.packageId}',
          'packageTitle': widget.title,
        },
      ).toString();
      context.go(uri);
    }
  }
}

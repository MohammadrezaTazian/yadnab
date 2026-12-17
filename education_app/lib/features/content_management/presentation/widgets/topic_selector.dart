import 'package:education_app/features/topics/domain/entities/topic.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:education_app/injection_container.dart';
import 'package:education_app/features/content_management/presentation/bloc/content_management_bloc.dart';
import 'package:education_app/features/content_management/presentation/bloc/content_management_event.dart';
import 'package:education_app/features/content_management/presentation/bloc/content_management_state.dart';
import 'package:education_app/features/topics/presentation/bloc/topic_bloc.dart';
import 'package:education_app/features/topics/presentation/bloc/topic_event.dart';
import 'package:education_app/features/topics/presentation/bloc/topic_state.dart';
import 'package:education_app/features/topics/presentation/widgets/topic_tree_view.dart';
import 'package:education_app/shared/widgets/app_search.dart';

class TopicSelector extends StatefulWidget {
  const TopicSelector({super.key});

  @override
  State<TopicSelector> createState() => _TopicSelectorState();
}

class _TopicSelectorState extends State<TopicSelector>
    with SingleTickerProviderStateMixin {
  late final TextEditingController _searchController;
  late final FocusNode _searchFocusNode;
  late final AnimationController _searchAnimation;

  @override
  void initState() {
    super.initState();

    _searchController = TextEditingController();
    _searchFocusNode = FocusNode();

    _searchAnimation = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
      value: 1,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    _searchAnimation.dispose();
    super.dispose();
  }

  void _onPackageChanged(BuildContext blocContext, int? packageId) {
    if (packageId == null) return;

    _searchController.clear();
    _searchFocusNode.unfocus();

    blocContext.read<ContentManagementBloc>().add(
      SelectContentPackageEvent(packageId),
    );

    blocContext.read<TopicBloc>().add(LoadTopics(packageId));
  }

  void _onTopicSelected(Topic topic) {
    context.read<ContentManagementBloc>().add(
      SelectContentTopicEvent(topic.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<TopicBloc>(
      create: (context) {
        final bloc = getIt<TopicBloc>();
        final selectedPackageId = context
            .read<ContentManagementBloc>()
            .state
            .selectedPackageId;

        if (selectedPackageId != null) {
          bloc.add(LoadTopics(selectedPackageId));
        }

        return bloc;
      },
      child: BlocBuilder<ContentManagementBloc, ContentManagementState>(
        builder: (context, contentState) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildPackageDropdown(context, contentState),
              const SizedBox(height: 16),
              if (contentState.selectedPackageId != null)
                SizedBox(height: 420, child: _buildTopics(contentState)),
            ],
          );
        },
      ),
    );
  }

  Topic? _findTopicById(List<Topic> topics, int id) {
    for (final topic in topics) {
      if (topic.id == id) {
        return topic;
      }

      final result = _findTopicById(topic.children, id);

      if (result != null) {
        return result;
      }
    }

    return null;
  }

  Widget _buildPackageDropdown(
    BuildContext blocContext,
    ContentManagementState state,
  ) {
    final isLoading =
        state.status == ContentManagementStatus.loading &&
        state.packages.isEmpty;

    return InputDecorator(
      decoration: const InputDecoration(
        labelText: 'پکیج آموزشی',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.folder_outlined),
      ),
      child: isLoading
          ? const LinearProgressIndicator()
          : DropdownButtonHideUnderline(
              child: DropdownButton<int>(
                isExpanded: true,
                value:
                    state.packages.any(
                      (package) => package.id == state.selectedPackageId,
                    )
                    ? state.selectedPackageId
                    : null,
                hint: const Text('انتخاب پکیج'),
                items: state.packages.map((package) {
                  return DropdownMenuItem<int>(
                    value: package.id,
                    child: Text(package.title, overflow: TextOverflow.ellipsis),
                  );
                }).toList(),
                onChanged: state.packages.isEmpty
                    ? null
                    : (packageId) => _onPackageChanged(blocContext, packageId),
              ),
            ),
    );
  }

  Widget _buildTopics(ContentManagementState contentState) {
    return BlocBuilder<TopicBloc, TopicState>(
      builder: (context, topicState) {
        if (topicState is TopicInitial || topicState is TopicLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (topicState is TopicError) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, color: Colors.red, size: 36),
                const SizedBox(height: 12),
                Text(topicState.message, textAlign: TextAlign.center),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: () {
                    final packageId = contentState.selectedPackageId;
                    if (packageId != null) {
                      context.read<TopicBloc>().add(LoadTopics(packageId));
                    }
                  },
                  icon: const Icon(Icons.refresh),
                  label: const Text('تلاش مجدد'),
                ),
              ],
            ),
          );
        }

        if (topicState is! TopicLoaded) {
          return const SizedBox.shrink();
        }

        final isDark = Theme.of(context).brightness == Brightness.dark;
        final selectedTopicId = contentState.selectedTopicId;

        final selectedTopic = selectedTopicId == null
            ? null
            : _findTopicById(topicState.topics, selectedTopicId);

        return CustomScrollView(
          slivers: [
            if (selectedTopic != null)
              SliverToBoxAdapter(
                child: Card(
                  margin: const EdgeInsets.only(top: 12, bottom: 8),
                  color: Theme.of(context).colorScheme.primaryContainer,
                  child: ListTile(
                    leading: Icon(
                      Icons.check_circle,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    title: Text(
                      selectedTopic.title,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: const Text('مبحث انتخاب‌شده'),
                  ),
                ),
              ),
            SliverAppSearchBar(
              controller: _searchController,
              focusNode: _searchFocusNode,
              animation: _searchAnimation,
              hasQuery: topicState.searchQuery.isNotEmpty,
              hintText: 'جستجوی سرفصل‌ها...',
              onChanged: (query) {
                context.read<TopicBloc>().add(SearchTopics(query));
              },
              onClear: () {
                _searchController.clear();
                context.read<TopicBloc>().add(ClearSearch());
              },
            ),
            if (topicState.filteredTopics.isEmpty)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(child: Text('مبحثی با این عنوان پیدا نشد.')),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.only(top: 12, bottom: 24),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final topic = topicState.filteredTopics[index];

                    return TopicTreeItem(
                      topic: topic,
                      index: index,
                      isDark: isDark,
                      searchQuery: topicState.searchQuery,
                      expandedTopicIds: topicState.expandedTopicIds,
                      onLeafTap: _onTopicSelected,
                      selectedTopicId: selectedTopicId,
                    );
                  }, childCount: topicState.filteredTopics.length),
                ),
              ),
          ],
        );
      },
    );
  }
}

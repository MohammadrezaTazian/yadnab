import 'package:material_ui/material_ui.dart';
import 'package:education_app/features/topics/domain/entities/topic.dart';
import 'package:education_app/shared/theme/app_colors.dart';
import 'package:education_app/shared/widgets/app_search.dart';

// ---------------------------------------------------------------------------
// _TopicTreeItem
// ---------------------------------------------------------------------------

/// ویجت بازگشتی برای نمایش هر گره در درخت سرفصل‌ها.
///
/// از [ExpansibleController] استفاده می‌کند تا بتواند در [didUpdateWidget]
/// به تغییر [expandedTopicIds] واکنش نشان دهد و گره را باز یا بسته کند.
/// این روش مشکل [initiallyExpanded] را حل می‌کند، چون [initiallyExpanded]
/// فقط یک‌بار هنگام ساخت اولیه ویجت اعمال می‌شود.
class TopicTreeItem extends StatefulWidget {
  final Topic topic;
  final int index;
  final bool isDark;
  final String searchQuery;
  final Set<int> expandedTopicIds;
  final int? selectedTopicId;
  final void Function(Topic topic) onLeafTap;

  const TopicTreeItem({
    super.key,
    required this.topic,
    required this.index,
    required this.isDark,
    required this.searchQuery,
    required this.expandedTopicIds,
    required this.onLeafTap,
    this.selectedTopicId,
  });

  @override
  State<TopicTreeItem> createState() => _TopicTreeItemState();
}

class _TopicTreeItemState extends State<TopicTreeItem> {
  // ExpansibleController جایگزین ExpansionTileController در Flutter 3.31+
  final ExpansibleController _controller = ExpansibleController();

  static const List<Color> _colors = [
    Colors.blue,
    Colors.purple,
    Colors.orange,
    Colors.green,
    Colors.red,
    Colors.teal,
    Colors.pink,
    Colors.indigo,
    Colors.amber,
  ];

  bool get _shouldBeExpanded =>
      widget.expandedTopicIds.contains(widget.topic.id);

  @override
  void didUpdateWidget(covariant TopicTreeItem oldWidget) {
    super.didUpdateWidget(oldWidget);

    final wasExpanded = oldWidget.expandedTopicIds.contains(oldWidget.topic.id);
    final nowExpanded = _shouldBeExpanded;

    // فقط در صورت تغییر وضعیت، expand/collapse را اعمال کن
    if (wasExpanded != nowExpanded) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (nowExpanded) {
          _controller.expand();
        } else {
          _controller.collapse();
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _colors[widget.index % _colors.length];

    if (widget.topic.children.isNotEmpty) {
      return _buildParentNode(color);
    } else {
      return _buildLeafNode(color);
    }
  }

  /// گره والد با ExpansionTile و کنترلر
  Widget _buildParentNode(Color color) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      color: widget.isDark ? AppColors.cardDark : AppColors.cardLight,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: widget.isDark
            ? BorderSide(color: color.withValues(alpha: 0.3))
            : BorderSide.none,
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          controller: _controller,
          // initiallyExpanded فقط برای اولین بار اعمال می‌شود؛
          // تغییرات بعدی توسط کنترلر در didUpdateWidget مدیریت می‌شوند.
          initiallyExpanded: _shouldBeExpanded,
          leading: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(Icons.folder_open, color: color),
          ),
          title: HighlightedText(
            text: widget.topic.title,
            query: widget.searchQuery,
          ),
          childrenPadding: const EdgeInsets.only(left: 16, bottom: 8),
          children: widget.topic.children
              .asMap()
              .entries
              .map(
                (entry) => TopicTreeItem(
                  topic: entry.value,
                  index: entry.key,
                  isDark: widget.isDark,
                  searchQuery: widget.searchQuery,
                  expandedTopicIds: widget.expandedTopicIds,
                  onLeafTap: widget.onLeafTap,
                  selectedTopicId: widget.selectedTopicId,
                ),
              )
              .toList(),
        ),
      ),
    );
  }

  /// گره برگ (بدون فرزند)
  Widget _buildLeafNode(Color color) {
    final isSelected = widget.selectedTopicId == widget.topic.id;
    final colorScheme = Theme.of(context).colorScheme;

    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 300 + (widget.index * 100)),
      tween: Tween(begin: 0.0, end: 1.0),
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, 20 * (1 - value)),
          child: Opacity(opacity: value, child: child),
        );
      },
      child: Card(
        margin: const EdgeInsets.only(bottom: 12),
        elevation: isSelected ? 4 : 3,
        color: isSelected
            ? colorScheme.primaryContainer
            : (widget.isDark ? AppColors.cardDark : AppColors.cardLight),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: isSelected
              ? BorderSide(color: colorScheme.primary, width: 2)
              : (widget.isDark
                    ? BorderSide(color: color.withValues(alpha: 0.3), width: 1)
                    : BorderSide.none),
        ),
        child: InkWell(
          onTap: () => widget.onLeafTap(widget.topic),
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Center(
                    child:
                        widget.topic.imageUrl != null &&
                            widget.topic.imageUrl!.isNotEmpty
                        ? Image.asset(
                            widget.topic.imageUrl!,
                            width: 30,
                            errorBuilder: (context, error, stackTrace) {
                              return Icon(
                                Icons.image_not_supported_outlined,
                                color: color.withValues(alpha: 0.5),
                                size: 30,
                              );
                            },
                          )
                        : Text(
                            '${widget.index + 1}',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: color,
                            ),
                          ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: HighlightedText(
                    text: widget.topic.title,
                    query: widget.searchQuery,
                  ),
                ),
                Icon(
                  isSelected ? Icons.check_circle : Icons.arrow_forward_ios,
                  color: isSelected
                      ? colorScheme.primary
                      : (widget.isDark
                            ? AppColors.textTertiaryDark
                            : AppColors.textSecondaryLight),
                  size: 18,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

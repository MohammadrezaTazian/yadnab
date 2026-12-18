import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:pluto_grid/pluto_grid.dart';
import 'package:education_app/shared/widgets/selectable_pluto_cell.dart';
import 'package:education_app/core/routes/app_routes.dart';
import 'package:education_app/core/utils/persian_date_helper.dart';
import 'package:education_app/features/content_management/data/models/education_content_grid_item_model.dart';
import 'package:education_app/features/content_management/data/models/education_content_grid_query_model.dart';
import 'package:education_app/features/content_management/data/models/education_content_grid_response_model.dart';
import 'package:education_app/features/content_management/presentation/bloc/education_content_grid/education_content_grid_bloc.dart';
import 'package:education_app/features/content_management/presentation/bloc/content_review/content_review_bloc.dart';
import 'package:education_app/features/content_management/presentation/bloc/content_review/content_review_event.dart';
import 'package:education_app/features/content_management/presentation/bloc/content_review/content_review_state.dart';
import 'package:education_app/injection_container.dart';

class EducationContentGridPage extends StatelessWidget {
  const EducationContentGridPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<EducationContentGridBloc>(),
      child: const _EducationContentGridView(),
    );
  }
}

class _EducationContentGridView extends StatefulWidget {
  const _EducationContentGridView();

  @override
  State<_EducationContentGridView> createState() =>
      _EducationContentGridViewState();
}

class _EducationContentGridViewState extends State<_EducationContentGridView> {
  final TextEditingController _searchController = TextEditingController();

  String? _activeSearch;
  int _activeReviewStatusId = 1;
  int _gridVersion = 0;

  static const int _pageSize = 20;
  Widget _buildReviewStatusFilter() {
    return SizedBox(
      width: 190,
      child: DropdownButtonFormField<int>(
        initialValue: _activeReviewStatusId,
        isExpanded: true,
        decoration: const InputDecoration(
          labelText: 'وضعیت بررسی',
          border: OutlineInputBorder(),
          isDense: true,
        ),
        items: const [
          DropdownMenuItem(value: 0, child: Text('همه وضعیت‌ها')),
          DropdownMenuItem(value: 1, child: Text('بررسی نشده')),
          DropdownMenuItem(value: 2, child: Text('تأیید شده')),
          DropdownMenuItem(value: 3, child: Text('دارای ایراد')),
        ],
        onChanged: (value) {
          if (value == null) return;

          setState(() {
            _activeReviewStatusId = value;
            _gridVersion++;
          });
        },
      ),
    );
  }

  Future<PlutoLazyPaginationResponse> _fetchPage(
    PlutoLazyPaginationRequest request,
  ) async {
    final sortColumn = request.sortColumn;

    final sortBy = sortColumn == null || sortColumn.sort == PlutoColumnSort.none
        ? 'createdAt'
        : sortColumn.field;

    final sortDirection = sortColumn?.sort == PlutoColumnSort.ascending
        ? 'ASC'
        : 'DESC';

    final query = EducationContentGridQueryModel(
      page: request.page,
      pageSize: _pageSize,
      search: _activeSearch,
      reviewStatusId: _activeReviewStatusId,
      sortBy: sortBy,
      sortDirection: sortDirection,
    );

    try {
      final EducationContentGridResponseModel? response = await context
          .read<EducationContentGridBloc>()
          .loadEducationContents(query);

      debugPrint('GRID DEBUG: response is null = ${response == null}');

      if (response == null) {
        return PlutoLazyPaginationResponse(totalPage: 1, rows: []);
      }
      debugPrint('GRID DEBUG: items count = ${response.items.length}');
      debugPrint('GRID DEBUG: total count = ${response.totalCount}');
      final rows = response.items.map(_toPlutoRow).toList();
      debugPrint('GRID DEBUG: Pluto rows count = ${rows.length}');

      final pageSize = response.pageSize > 0 ? response.pageSize : _pageSize;

      final totalPage = response.totalCount == 0
          ? 1
          : (response.totalCount / pageSize).ceil();

      return PlutoLazyPaginationResponse(totalPage: totalPage, rows: rows);
    } catch (error) {
      debugPrint('GRID DEBUG ERROR: $error');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('دریافت اطلاعات با خطا مواجه شد.')),
        );
      }

      return PlutoLazyPaginationResponse(totalPage: 1, rows: []);
    }
  }

  PlutoRow _toPlutoRow(EducationContentGridItemModel item) {
    return PlutoRow(
      cells: {
        'packageName': PlutoCell(value: item.packageName),
        'topicTitle': PlutoCell(value: item.topicTitle),
        'title': PlutoCell(value: item.title),
        'teacherName': PlutoCell(value: item.teacherName ?? '—'),
        'createdAt': PlutoCell(value: PersianDateHelper.format(item.createdAt)),
        'contentCode': PlutoCell(value: item.contentCode),
        'reviewStatusId': PlutoCell(value: item.reviewStatusId),
        'reviewNote': PlutoCell(value: item.reviewNote ?? ''),
        'view': PlutoCell(value: item),
        'actions': PlutoCell(value: item),
      },
    );
  }

  void _applySearch() {
    final search = _searchController.text.trim();

    setState(() {
      _activeSearch = search.isEmpty ? null : search;
      _gridVersion++;
    });
  }

  void _refreshGrid() {
    setState(() {
      _gridVersion++;
    });
  }

  Future<void> _editItem(EducationContentGridItemModel item) async {
    final result = await context.push<bool>(
      AppRoutes.educationContentGridEdit.replaceFirst(
        ':id',
        item.educationContentId.toString(),
      ),
      extra: item,
    );

    if (!mounted) return;

    if (result == true) {
      _refreshGrid();
    }
  }

  Future<void> _openItem(EducationContentGridItemModel item) async {
    final uri = Uri(
      path: AppRoutes.educationContentDetail,
      queryParameters: {
        'contentId': item.educationContentId.toString(),
        'topicId': item.topicId.toString(),
      },
    );

    await context.push(uri.toString());
  }

  String _reviewStatusLabel(int status) {
    switch (status) {
      case 1:
        return 'بررسی نشده';
      case 2:
        return 'تأیید شده';
      case 3:
        return 'دارای ایراد';
      default:
        return 'نامشخص';
    }
  }

  Future<void> _reviewItem({
    required EducationContentGridItemModel item,
    required int status,
    String? note,
  }) async {
    final reviewBloc = context.read<ContentReviewBloc>();

    if (reviewBloc.state.status == ContentReviewStatus.submitting) {
      return;
    }

    reviewBloc.add(
      ReviewContentEvent(
        contentType: 'EducationContent',
        contentId: item.educationContentId,
        status: status,
        note: note,
      ),
    );
  }

  Future<void> _rejectItem(EducationContentGridItemModel item) async {
    final controller = TextEditingController();

    try {
      final note = await showDialog<String>(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            title: const Text('رد محتوای آموزشی'),
            content: TextField(
              controller: controller,
              maxLength: 1000,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'یادداشت بررسی (اختیاری)',
                hintText: 'دلیل رد محتوا را وارد کنید...',
                border: OutlineInputBorder(),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('انصراف'),
              ),
              FilledButton(
                onPressed: () =>
                    Navigator.pop(dialogContext, controller.text.trim()),
                child: const Text('ثبت رد'),
              ),
            ],
          );
        },
      );

      if (!mounted || note == null) return;

      await _reviewItem(
        item: item,
        status: 3,
        note: note.isEmpty ? null : note,
      );
    } finally {
      controller.dispose();
    }
  }

  List<PlutoColumn> _buildColumns() {
    final columns = <PlutoColumn>[
      PlutoColumn(
        title: 'بسته آموزشی',
        field: 'packageName',
        type: PlutoColumnType.text(),
        width: 180,
        minWidth: 130,
        textAlign: PlutoColumnTextAlign.right,
        titleTextAlign: PlutoColumnTextAlign.right,
        enableEditingMode: false,
        renderer: buildSelectablePlutoCell,
      ),
      PlutoColumn(
        title: 'عنوان مبحث',
        field: 'topicTitle',
        type: PlutoColumnType.text(),
        width: 180,
        minWidth: 130,
        textAlign: PlutoColumnTextAlign.right,
        titleTextAlign: PlutoColumnTextAlign.right,
        enableEditingMode: false,
        renderer: buildSelectablePlutoCell,
      ),
      PlutoColumn(
        title: 'عنوان محتوا',
        field: 'title',
        type: PlutoColumnType.text(),
        width: 230,
        minWidth: 150,
        textAlign: PlutoColumnTextAlign.right,
        titleTextAlign: PlutoColumnTextAlign.right,
        enableEditingMode: false,
        renderer: buildSelectablePlutoCell,
      ),
      PlutoColumn(
        title: 'مدرس',
        field: 'teacherName',
        type: PlutoColumnType.text(),
        width: 150,
        minWidth: 100,
        textAlign: PlutoColumnTextAlign.right,
        titleTextAlign: PlutoColumnTextAlign.right,
        enableEditingMode: false,
        renderer: buildSelectablePlutoCell,
      ),
      PlutoColumn(
        title: 'کد محتوا',
        field: 'contentCode',
        type: PlutoColumnType.text(),
        width: 120,
        minWidth: 100,
        textAlign: PlutoColumnTextAlign.center,
        titleTextAlign: PlutoColumnTextAlign.center,
        enableEditingMode: false,
        renderer: buildSelectablePlutoCell,
      ),
      PlutoColumn(
        title: 'وضعیت بررسی',
        field: 'reviewStatusId',
        type: PlutoColumnType.number(),
        width: 140,
        minWidth: 120,
        textAlign: PlutoColumnTextAlign.center,
        titleTextAlign: PlutoColumnTextAlign.center,
        enableEditingMode: false,
        renderer: (rendererContext) {
          final status = rendererContext.cell.value as int;

          return Text(
            _reviewStatusLabel(status),
            style: TextStyle(
              color: switch (status) {
                2 => Colors.green,
                3 => Colors.red,
                _ => Colors.orange,
              },
              fontWeight: FontWeight.w600,
            ),
          );
        },
      ),
      PlutoColumn(
        title: 'یادداشت بررسی',
        field: 'reviewNote',
        type: PlutoColumnType.text(),
        width: 220,
        minWidth: 150,
        textAlign: PlutoColumnTextAlign.right,
        titleTextAlign: PlutoColumnTextAlign.right,
        enableEditingMode: false,
        renderer: buildSelectablePlutoCell,
      ),
      PlutoColumn(
        title: 'تاریخ ثبت',
        field: 'createdAt',
        type: PlutoColumnType.text(),
        width: 140,
        minWidth: 120,
        sort: PlutoColumnSort.descending,
        textAlign: PlutoColumnTextAlign.center,
        titleTextAlign: PlutoColumnTextAlign.center,
        enableEditingMode: false,
        renderer: buildSelectablePlutoCell,
      ),
      PlutoColumn(
        title: 'مشاهده',
        field: 'view',
        type: PlutoColumnType.text(),
        width: 80,
        minWidth: 70,
        enableSorting: false,
        enableFilterMenuItem: false,
        enableEditingMode: false,
        enableContextMenu: false,
        textAlign: PlutoColumnTextAlign.center,
        titleTextAlign: PlutoColumnTextAlign.center,
        renderer: (rendererContext) {
          final item =
              rendererContext.cell.value as EducationContentGridItemModel;

          return IconButton(
            tooltip: 'مشاهده',
            icon: const Icon(Icons.open_in_new),
            onPressed: () => _openItem(item),
          );
        },
      ),
      PlutoColumn(
        title: 'عملیات',
        field: 'actions',
        type: PlutoColumnType.text(),
        width: 170,
        minWidth: 160,
        enableSorting: false,
        enableFilterMenuItem: false,
        enableEditingMode: false,
        enableContextMenu: false,
        textAlign: PlutoColumnTextAlign.center,
        titleTextAlign: PlutoColumnTextAlign.center,
        renderer: (rendererContext) {
          final item =
              rendererContext.cell.value as EducationContentGridItemModel;

          final isSubmitting =
              context.watch<ContentReviewBloc>().state.status ==
              ContentReviewStatus.submitting;

          return Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                tooltip: 'ویرایش',
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => _editItem(item),
              ),
              if (item.reviewStatusId != 2)
                IconButton(
                  tooltip: 'تأیید',
                  icon: const Icon(
                    Icons.check_circle_outline,
                    color: Colors.green,
                  ),
                  onPressed: isSubmitting
                      ? null
                      : () => _reviewItem(item: item, status: 2),
                ),
              if (item.reviewStatusId != 3)
                IconButton(
                  tooltip: 'رد',
                  icon: const Icon(Icons.cancel_outlined, color: Colors.red),
                  onPressed: isSubmitting ? null : () => _rejectItem(item),
                ),
            ],
          );
        },
      ),
    ];

    const orderedFields = <String>[
      'actions',
      'view',
      'contentCode',
      'reviewStatusId',
      'createdAt',
      'reviewNote',
      'title',
      'teacherName',
      'packageName',
      'topicTitle',
    ];

    return [
      for (final field in orderedFields)
        columns.firstWhere((column) => column.field == field),
      ...columns.where((column) => !orderedFields.contains(column.field)),
    ];
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: defaultTargetPlatform != TargetPlatform.android,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && defaultTargetPlatform == TargetPlatform.android) {
          context.go(AppRoutes.contentManagement);
        }
      },
      child: BlocListener<ContentReviewBloc, ContentReviewState>(
        listenWhen: (previous, current) =>
            current.contentType == 'EducationContent' &&
            (current.status == ContentReviewStatus.success ||
                current.status == ContentReviewStatus.failure),
        listener: (context, state) {
          if (state.status == ContentReviewStatus.success) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('وضعیت بررسی محتوای آموزشی با موفقیت ثبت شد.'),
              ),
            );

            _refreshGrid();
          } else if (state.status == ContentReviewStatus.failure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  state.errorMessage ?? 'ثبت وضعیت بررسی با خطا مواجه شد.',
                ),
              ),
            );
          }
        },
        child: Scaffold(
          appBar: AppBar(
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => context.go(AppRoutes.contentManagement),
            ),
            title: const Text('مدیریت محتوای آموزشی'),
          ),
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        textInputAction: TextInputAction.search,
                        decoration: InputDecoration(
                          hintText: 'جست‌وجو در بسته، مبحث، محتوا و مدرس',
                          prefixIcon: const Icon(Icons.search),
                          suffixIcon: IconButton(
                            tooltip: 'پاک کردن جست‌وجو',
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              _applySearch();
                            },
                          ),
                          border: const OutlineInputBorder(),
                          isDense: true,
                        ),
                        onSubmitted: (_) => _applySearch(),
                      ),
                    ),
                    const SizedBox(width: 12),
                    _buildReviewStatusFilter(),
                    const SizedBox(width: 8),
                    IconButton.filled(
                      tooltip: 'جست‌وجو',
                      onPressed: _applySearch,
                      icon: const Icon(Icons.search),
                    ),
                    const SizedBox(width: 4),
                    IconButton(
                      tooltip: 'بارگذاری مجدد',
                      onPressed: _refreshGrid,
                      icon: const Icon(Icons.refresh),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: Directionality(
                    textDirection: TextDirection.rtl,
                    child: PlutoGrid(
                      key: ValueKey(_gridVersion),
                      columns: _buildColumns(),
                      rows: <PlutoRow>[],
                      mode: PlutoGridMode.readOnly,
                      onLoaded: (event) {
                        event.stateManager.setShowColumnFilter(false);
                      },
                      createFooter: (stateManager) {
                        return PlutoLazyPagination(
                          stateManager: stateManager,
                          fetch: _fetchPage,
                          pageSizeToMove: 1,
                        );
                      },
                      configuration: PlutoGridConfiguration(
                        enableMoveDownAfterSelecting: false,
                        enableMoveHorizontalInEditing: false,
                        shortcut: selectablePlutoGridShortcut,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

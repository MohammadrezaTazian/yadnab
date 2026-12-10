import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:pluto_grid/pluto_grid.dart';

import 'package:education_app/core/routes/app_routes.dart';
import 'package:education_app/core/utils/persian_date_helper.dart';
import 'package:education_app/features/content_management/data/models/education_content_grid_item_model.dart';
import 'package:education_app/features/content_management/data/models/education_content_grid_query_model.dart';
import 'package:education_app/features/content_management/data/models/education_content_grid_response_model.dart';
import 'package:education_app/features/content_management/presentation/bloc/education_content_grid/education_content_grid_bloc.dart';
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
  int _gridVersion = 0;

  static const int _pageSize = 20;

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

  List<PlutoColumn> _buildColumns() {
    return [
      PlutoColumn(
        title: 'بسته آموزشی',
        field: 'packageName',
        type: PlutoColumnType.text(),
        width: 180,
        minWidth: 130,
        textAlign: PlutoColumnTextAlign.right,
        titleTextAlign: PlutoColumnTextAlign.right,
        enableEditingMode: false,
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
        width: 90,
        minWidth: 80,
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
            tooltip: 'ویرایش',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => _editItem(item),
          );
        },
      ),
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
                    configuration: const PlutoGridConfiguration(
                      enableMoveDownAfterSelecting: false,
                      enableMoveHorizontalInEditing: false,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pluto_grid/pluto_grid.dart';
import 'package:go_router/go_router.dart';
import 'package:education_app/core/routes/app_routes.dart';

import 'package:education_app/core/utils/persian_date_helper.dart';
import 'package:education_app/features/content_management/data/models/question_grid_item_model.dart';
import 'package:education_app/features/content_management/data/models/question_grid_query_model.dart';
import 'package:education_app/features/content_management/data/models/question_grid_response_model.dart';
import 'package:education_app/features/content_management/presentation/bloc/question_grid/question_grid_bloc.dart';
import 'package:education_app/injection_container.dart';

class QuestionGridPage extends StatelessWidget {
  const QuestionGridPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<QuestionGridBloc>(),
      child: const _QuestionGridView(),
    );
  }
}

class _QuestionGridView extends StatefulWidget {
  const _QuestionGridView();

  @override
  State<_QuestionGridView> createState() => _QuestionGridViewState();
}

class _QuestionGridViewState extends State<_QuestionGridView> {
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

    final query = QuestionGridQueryModel(
      page: request.page,
      pageSize: _pageSize,
      search: _activeSearch,
      sortBy: sortBy,
      sortDirection: sortDirection,
    );

    try {
      final QuestionGridResponseModel? response = await context
          .read<QuestionGridBloc>()
          .loadQuestions(query);

      if (response == null) {
        return PlutoLazyPaginationResponse(totalPage: 1, rows: []);
      }

      final rows = response.items.map(_toPlutoRow).toList();

      final pageSize = response.pageSize > 0 ? response.pageSize : _pageSize;

      final totalPage = response.totalCount == 0
          ? 1
          : (response.totalCount / pageSize).ceil();

      return PlutoLazyPaginationResponse(totalPage: totalPage, rows: rows);
    } catch (error) {
      debugPrint('QUESTION GRID ERROR: $error');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('دریافت اطلاعات سؤالات با خطا مواجه شد.'),
          ),
        );
      }

      return PlutoLazyPaginationResponse(totalPage: 1, rows: []);
    }
  }

  PlutoRow _toPlutoRow(QuestionGridItemModel item) {
    return PlutoRow(
      cells: {
        'packageName': PlutoCell(value: item.packageName),
        'topicTitle': PlutoCell(value: item.topicTitle),
        'questionText': PlutoCell(value: item.questionText),
        'questionDesigner': PlutoCell(value: item.questionDesigner ?? '—'),
        'questionYear': PlutoCell(value: item.questionYear?.toString() ?? '—'),
        'difficultyLevelName': PlutoCell(
          value: item.difficultyLevelName ?? '—',
        ),
        'detailedAnswerCount': PlutoCell(value: item.detailedAnswerCount),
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

  Future<void> _editItem(QuestionGridItemModel item) async {
    final result = await context.push<bool>(
      AppRoutes.questionGridEdit.replaceFirst(
        ':id',
        item.questionId.toString(),
      ),
      extra: item.packageId,
    );

    if (!mounted) return;

    if (result == true) {
      _refreshGrid();
    }
  }

  Future<void> _openItem(QuestionGridItemModel item) async {
    final uri = Uri(
      path: AppRoutes.questionDetail,
      queryParameters: {
        'questionId': item.questionId.toString(),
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
        width: 170,
        minWidth: 130,
        textAlign: PlutoColumnTextAlign.right,
        titleTextAlign: PlutoColumnTextAlign.right,
        enableEditingMode: false,
      ),
      PlutoColumn(
        title: 'عنوان مبحث',
        field: 'topicTitle',
        type: PlutoColumnType.text(),
        width: 170,
        minWidth: 130,
        textAlign: PlutoColumnTextAlign.right,
        titleTextAlign: PlutoColumnTextAlign.right,
        enableEditingMode: false,
      ),
      PlutoColumn(
        title: 'متن سؤال',
        field: 'questionText',
        type: PlutoColumnType.text(),
        width: 280,
        minWidth: 180,
        textAlign: PlutoColumnTextAlign.right,
        titleTextAlign: PlutoColumnTextAlign.right,
        enableEditingMode: false,
      ),
      PlutoColumn(
        title: 'طراح سؤال',
        field: 'questionDesigner',
        type: PlutoColumnType.text(),
        width: 140,
        minWidth: 110,
        textAlign: PlutoColumnTextAlign.right,
        titleTextAlign: PlutoColumnTextAlign.right,
        enableEditingMode: false,
      ),
      PlutoColumn(
        title: 'سال سؤال',
        field: 'questionYear',
        type: PlutoColumnType.text(),
        width: 100,
        minWidth: 80,
        textAlign: PlutoColumnTextAlign.center,
        titleTextAlign: PlutoColumnTextAlign.center,
        enableEditingMode: false,
      ),
      PlutoColumn(
        title: 'سطح دشواری',
        field: 'difficultyLevelName',
        type: PlutoColumnType.text(),
        width: 130,
        minWidth: 100,
        textAlign: PlutoColumnTextAlign.center,
        titleTextAlign: PlutoColumnTextAlign.center,
        enableEditingMode: false,
      ),
      PlutoColumn(
        title: 'تعداد پاسخ تشریحی',
        field: 'detailedAnswerCount',
        type: PlutoColumnType.number(),
        width: 150,
        minWidth: 120,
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
          final item = rendererContext.cell.value as QuestionGridItemModel;

          return IconButton(
            tooltip: 'مشاهده',
            icon: const Icon(Icons.open_in_new),
            onPressed: () => _openItem(item),
          );
        },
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
          final item = rendererContext.cell.value as QuestionGridItemModel;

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
          title: const Text('مدیریت سؤالات'),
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
                        hintText: 'جست‌وجو در بسته، مبحث، متن سؤال و طراح',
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

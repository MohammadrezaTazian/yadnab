import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pluto_grid/pluto_grid.dart';

import 'package:education_app/core/utils/persian_date_helper.dart';
import 'package:education_app/features/content_management/data/models/detailed_answer_grid_item_model.dart';
import 'package:education_app/features/content_management/data/models/detailed_answer_grid_query_model.dart';
import 'package:education_app/features/content_management/data/models/detailed_answer_grid_response_model.dart';
import 'package:education_app/features/content_management/presentation/bloc/detailed_answer_grid/detailed_answer_grid_bloc.dart';
import 'package:education_app/injection_container.dart';
import 'package:go_router/go_router.dart';
import 'package:education_app/core/routes/app_routes.dart';

class DetailedAnswerGridPage extends StatelessWidget {
  const DetailedAnswerGridPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<DetailedAnswerGridBloc>(),
      child: const _DetailedAnswerGridView(),
    );
  }
}

class _DetailedAnswerGridView extends StatefulWidget {
  const _DetailedAnswerGridView();

  @override
  State<_DetailedAnswerGridView> createState() =>
      _DetailedAnswerGridViewState();
}

class _DetailedAnswerGridViewState extends State<_DetailedAnswerGridView> {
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

    final query = DetailedAnswerGridQueryModel(
      page: request.page,
      pageSize: _pageSize,
      search: _activeSearch,
      sortBy: sortBy,
      sortDirection: sortDirection,
    );

    try {
      final DetailedAnswerGridResponseModel? response = await context
          .read<DetailedAnswerGridBloc>()
          .loadDetailedAnswers(query);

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
      debugPrint('DETAILED ANSWER GRID ERROR: $error');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('دریافت اطلاعات پاسخ‌های تشریحی با خطا مواجه شد.'),
          ),
        );
      }

      return PlutoLazyPaginationResponse(totalPage: 1, rows: []);
    }
  }

  PlutoRow _toPlutoRow(DetailedAnswerGridItemModel item) {
    return PlutoRow(
      cells: {
        'detailedAnswerId': PlutoCell(value: item.detailedAnswerId),
        'questionId': PlutoCell(value: item.questionId),
        'packageName': PlutoCell(value: item.packageName),
        'topicTitle': PlutoCell(value: item.topicTitle),
        'questionText': PlutoCell(value: item.questionText),
        'answerText': PlutoCell(value: item.answerText ?? '—'),
        'answerAuthor': PlutoCell(value: item.answerAuthor ?? '—'),
        'answerYear': PlutoCell(value: item.answerYear?.toString() ?? '—'),
        'sourceCode': PlutoCell(value: item.sourceCode ?? '—'),
        'createdAt': PlutoCell(
          value: item.createdAt == null
              ? '—'
              : PersianDateHelper.format(item.createdAt!),
        ),
        'view': PlutoCell(value: item),
        'actions': PlutoCell(value: item),
      },
    );
  }

  Future<void> _editItem(DetailedAnswerGridItemModel item) async {
    final result = await context.push<bool>(
      AppRoutes.createDetailedAnswer,
      extra: {
        'questionId': item.questionId,
        'detailedAnswerId': item.detailedAnswerId,
      },
    );

    if (!mounted) return;

    if (result == true) {
      _refreshGrid();
    }
  }

  Future<void> _openItem(DetailedAnswerGridItemModel item) async {
    final uri = Uri(
      path: AppRoutes.questionDetail,
      queryParameters: {
        'questionId': item.questionId.toString(),
        'topicId': item.topicId.toString(),
      },
    );

    await context.push(uri.toString());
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

  List<PlutoColumn> _buildColumns() {
    return [
      PlutoColumn(
        title: 'شناسه پاسخ',
        field: 'detailedAnswerId',
        type: PlutoColumnType.number(),
        width: 110,
        minWidth: 90,
        textAlign: PlutoColumnTextAlign.center,
        titleTextAlign: PlutoColumnTextAlign.center,
        enableEditingMode: false,
      ),
      PlutoColumn(
        title: 'شناسه سؤال',
        field: 'questionId',
        type: PlutoColumnType.number(),
        width: 110,
        minWidth: 90,
        textAlign: PlutoColumnTextAlign.center,
        titleTextAlign: PlutoColumnTextAlign.center,
        enableEditingMode: false,
      ),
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
        title: 'پاسخ تشریحی',
        field: 'answerText',
        type: PlutoColumnType.text(),
        width: 280,
        minWidth: 180,
        textAlign: PlutoColumnTextAlign.right,
        titleTextAlign: PlutoColumnTextAlign.right,
        enableEditingMode: false,
      ),
      PlutoColumn(
        title: 'نویسنده پاسخ',
        field: 'answerAuthor',
        type: PlutoColumnType.text(),
        width: 150,
        minWidth: 110,
        textAlign: PlutoColumnTextAlign.right,
        titleTextAlign: PlutoColumnTextAlign.right,
        enableEditingMode: false,
      ),
      PlutoColumn(
        title: 'سال پاسخ',
        field: 'answerYear',
        type: PlutoColumnType.text(),
        width: 100,
        minWidth: 80,
        textAlign: PlutoColumnTextAlign.center,
        titleTextAlign: PlutoColumnTextAlign.center,
        enableEditingMode: false,
      ),
      PlutoColumn(
        title: 'کد منبع',
        field: 'sourceCode',
        type: PlutoColumnType.text(),
        width: 130,
        minWidth: 100,
        textAlign: PlutoColumnTextAlign.center,
        titleTextAlign: PlutoColumnTextAlign.center,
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
              rendererContext.cell.value as DetailedAnswerGridItemModel;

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
        textAlign: PlutoColumnTextAlign.center,
        titleTextAlign: PlutoColumnTextAlign.center,
        enableEditingMode: false,
        enableSorting: false,
        renderer: (rendererContext) {
          final item =
              rendererContext.cell.value as DetailedAnswerGridItemModel;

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
          title: const Text('مدیریت پاسخ‌های تشریحی'),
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
                        hintText:
                            'جستجو در بسته، مبحث، سؤال، پاسخ و نویسنده...',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: IconButton(
                          tooltip: 'پاک کردن جستجو',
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
                    tooltip: 'جستجو',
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

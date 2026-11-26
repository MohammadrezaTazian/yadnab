import 'detailed_answer_grid_item_model.dart';

class DetailedAnswerGridResponseModel {
  final List<DetailedAnswerGridItemModel> items;
  final int totalCount;
  final int page;
  final int pageSize;

  const DetailedAnswerGridResponseModel({
    required this.items,
    required this.totalCount,
    required this.page,
    required this.pageSize,
  });

  factory DetailedAnswerGridResponseModel.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] as List<dynamic>? ?? [];

    return DetailedAnswerGridResponseModel(
      items: rawItems
          .map(
            (item) => DetailedAnswerGridItemModel.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList(),
      totalCount: (json['totalCount'] as num?)?.toInt() ?? 0,
      page: (json['page'] as num?)?.toInt() ?? 1,
      pageSize: (json['pageSize'] as num?)?.toInt() ?? 20,
    );
  }
}

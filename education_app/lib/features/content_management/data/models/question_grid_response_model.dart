import 'question_grid_item_model.dart';

class QuestionGridResponseModel {
  final List<QuestionGridItemModel> items;
  final int totalCount;
  final int page;
  final int pageSize;

  const QuestionGridResponseModel({
    required this.items,
    required this.totalCount,
    required this.page,
    required this.pageSize,
  });

  factory QuestionGridResponseModel.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] as List<dynamic>? ?? [];

    return QuestionGridResponseModel(
      items: rawItems
          .map(
            (item) => QuestionGridItemModel.fromJson(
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

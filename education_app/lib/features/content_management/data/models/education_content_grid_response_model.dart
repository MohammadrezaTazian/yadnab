import 'education_content_grid_item_model.dart';

class EducationContentGridResponseModel {
  final List<EducationContentGridItemModel> items;
  final int totalCount;
  final int page;
  final int pageSize;

  const EducationContentGridResponseModel({
    required this.items,
    required this.totalCount,
    required this.page,
    required this.pageSize,
  });

  factory EducationContentGridResponseModel.fromJson(
    Map<String, dynamic> json,
  ) {
    final rawItems = json['items'] as List<dynamic>? ?? [];

    return EducationContentGridResponseModel(
      items: rawItems
          .map(
            (item) => EducationContentGridItemModel.fromJson(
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

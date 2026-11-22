import 'package:equatable/equatable.dart';
import 'package:education_app/features/content_management/data/models/education_content_grid_item_model.dart';
import 'package:education_app/features/content_management/data/models/education_content_grid_query_model.dart';

enum EducationContentGridStatus { initial, loading, success, failure }

class EducationContentGridState extends Equatable {
  final EducationContentGridStatus status;
  final List<EducationContentGridItemModel> items;
  final int totalCount;
  final EducationContentGridQueryModel query;
  final String? errorMessage;

  const EducationContentGridState({
    this.status = EducationContentGridStatus.initial,
    this.items = const [],
    this.totalCount = 0,
    this.query = const EducationContentGridQueryModel(),
    this.errorMessage,
  });

  EducationContentGridState copyWith({
    EducationContentGridStatus? status,
    List<EducationContentGridItemModel>? items,
    int? totalCount,
    EducationContentGridQueryModel? query,
    String? errorMessage,
    bool clearErrorMessage = false,
  }) {
    return EducationContentGridState(
      status: status ?? this.status,
      items: items ?? this.items,
      totalCount: totalCount ?? this.totalCount,
      query: query ?? this.query,
      errorMessage: clearErrorMessage
          ? null
          : errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, items, totalCount, query, errorMessage];
}

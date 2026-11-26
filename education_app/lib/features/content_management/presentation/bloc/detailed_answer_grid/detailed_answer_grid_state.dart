import 'package:equatable/equatable.dart';
import 'package:education_app/features/content_management/data/models/detailed_answer_grid_item_model.dart';
import 'package:education_app/features/content_management/data/models/detailed_answer_grid_query_model.dart';

enum DetailedAnswerGridStatus { initial, loading, success, failure }

class DetailedAnswerGridState extends Equatable {
  final DetailedAnswerGridStatus status;
  final List<DetailedAnswerGridItemModel> items;
  final int totalCount;
  final DetailedAnswerGridQueryModel query;
  final String? errorMessage;

  const DetailedAnswerGridState({
    this.status = DetailedAnswerGridStatus.initial,
    this.items = const [],
    this.totalCount = 0,
    this.query = const DetailedAnswerGridQueryModel(),
    this.errorMessage,
  });

  DetailedAnswerGridState copyWith({
    DetailedAnswerGridStatus? status,
    List<DetailedAnswerGridItemModel>? items,
    int? totalCount,
    DetailedAnswerGridQueryModel? query,
    String? errorMessage,
    bool clearErrorMessage = false,
  }) {
    return DetailedAnswerGridState(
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

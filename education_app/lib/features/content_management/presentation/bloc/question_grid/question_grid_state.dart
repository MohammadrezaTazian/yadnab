import 'package:equatable/equatable.dart';
import 'package:education_app/features/content_management/data/models/question_grid_item_model.dart';
import 'package:education_app/features/content_management/data/models/question_grid_query_model.dart';

enum QuestionGridStatus { initial, loading, success, failure }

class QuestionGridState extends Equatable {
  final QuestionGridStatus status;
  final List<QuestionGridItemModel> items;
  final int totalCount;
  final QuestionGridQueryModel query;
  final String? errorMessage;

  const QuestionGridState({
    this.status = QuestionGridStatus.initial,
    this.items = const [],
    this.totalCount = 0,
    this.query = const QuestionGridQueryModel(),
    this.errorMessage,
  });

  QuestionGridState copyWith({
    QuestionGridStatus? status,
    List<QuestionGridItemModel>? items,
    int? totalCount,
    QuestionGridQueryModel? query,
    String? errorMessage,
    bool clearErrorMessage = false,
  }) {
    return QuestionGridState(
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

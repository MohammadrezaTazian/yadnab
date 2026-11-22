import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:education_app/features/content_management/data/models/question_grid_query_model.dart';
import 'package:education_app/features/content_management/data/models/question_grid_response_model.dart';

abstract class QuestionGridEvent extends Equatable {
  const QuestionGridEvent();

  @override
  List<Object?> get props => [];
}

class LoadQuestionGridEvent extends QuestionGridEvent {
  final QuestionGridQueryModel query;
  final Completer<QuestionGridResponseModel?> completer;

  const LoadQuestionGridEvent({required this.query, required this.completer});

  @override
  List<Object?> get props => [query];
}

class RefreshQuestionGridEvent extends QuestionGridEvent {
  final QuestionGridQueryModel query;
  final Completer<QuestionGridResponseModel?> completer;

  const RefreshQuestionGridEvent({
    required this.query,
    required this.completer,
  });

  @override
  List<Object?> get props => [query];
}

import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:education_app/features/content_management/data/models/detailed_answer_grid_query_model.dart';
import 'package:education_app/features/content_management/data/models/detailed_answer_grid_response_model.dart';

abstract class DetailedAnswerGridEvent extends Equatable {
  const DetailedAnswerGridEvent();

  @override
  List<Object?> get props => [];
}

class LoadDetailedAnswerGridEvent extends DetailedAnswerGridEvent {
  final DetailedAnswerGridQueryModel query;
  final Completer<DetailedAnswerGridResponseModel?> completer;

  const LoadDetailedAnswerGridEvent({
    required this.query,
    required this.completer,
  });

  @override
  List<Object?> get props => [query];
}

class RefreshDetailedAnswerGridEvent extends DetailedAnswerGridEvent {
  final DetailedAnswerGridQueryModel query;
  final Completer<DetailedAnswerGridResponseModel?> completer;

  const RefreshDetailedAnswerGridEvent({
    required this.query,
    required this.completer,
  });

  @override
  List<Object?> get props => [query];
}

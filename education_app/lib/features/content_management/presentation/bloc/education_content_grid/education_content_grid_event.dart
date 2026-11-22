import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:education_app/features/content_management/data/models/education_content_grid_query_model.dart';
import 'package:education_app/features/content_management/data/models/education_content_grid_response_model.dart';

abstract class EducationContentGridEvent extends Equatable {
  const EducationContentGridEvent();

  @override
  List<Object?> get props => [];
}

class LoadEducationContentGridEvent extends EducationContentGridEvent {
  final EducationContentGridQueryModel query;
  final Completer<EducationContentGridResponseModel?> completer;

  const LoadEducationContentGridEvent({
    required this.query,
    required this.completer,
  });

  @override
  List<Object?> get props => [query];
}

class RefreshEducationContentGridEvent extends EducationContentGridEvent {
  final EducationContentGridQueryModel query;
  final Completer<EducationContentGridResponseModel?> completer;

  const RefreshEducationContentGridEvent({
    required this.query,
    required this.completer,
  });

  @override
  List<Object?> get props => [query];
}

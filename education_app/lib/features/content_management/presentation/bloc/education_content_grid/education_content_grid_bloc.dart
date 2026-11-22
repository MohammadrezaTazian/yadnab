import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:education_app/features/content_management/data/models/education_content_grid_query_model.dart';
import 'package:education_app/features/content_management/data/models/education_content_grid_response_model.dart';
import 'package:education_app/features/content_management/data/repositories/education_content_grid_repository_impl.dart';

import 'education_content_grid_event.dart';
import 'education_content_grid_state.dart';

class EducationContentGridBloc
    extends Bloc<EducationContentGridEvent, EducationContentGridState> {
  final EducationContentGridRepository repository;

  EducationContentGridBloc({required this.repository})
    : super(const EducationContentGridState()) {
    on<LoadEducationContentGridEvent>(_onLoad);
    on<RefreshEducationContentGridEvent>(_onRefresh);
  }

  Future<EducationContentGridResponseModel?> loadEducationContents(
    EducationContentGridQueryModel query,
  ) {
    final completer = Completer<EducationContentGridResponseModel?>();
    add(LoadEducationContentGridEvent(query: query, completer: completer));
    return completer.future;
  }

  Future<EducationContentGridResponseModel?> refreshEducationContents(
    EducationContentGridQueryModel query,
  ) {
    final completer = Completer<EducationContentGridResponseModel?>();
    add(RefreshEducationContentGridEvent(query: query, completer: completer));
    return completer.future;
  }

  Future<void> _onLoad(
    LoadEducationContentGridEvent event,
    Emitter<EducationContentGridState> emit,
  ) async {
    await _loadData(event.query, event.completer, emit);
  }

  Future<void> _onRefresh(
    RefreshEducationContentGridEvent event,
    Emitter<EducationContentGridState> emit,
  ) async {
    await _loadData(event.query, event.completer, emit);
  }

  Future<void> _loadData(
    EducationContentGridQueryModel query,
    Completer<EducationContentGridResponseModel?> completer,
    Emitter<EducationContentGridState> emit,
  ) async {
    emit(
      state.copyWith(
        status: EducationContentGridStatus.loading,
        query: query,
        clearErrorMessage: true,
      ),
    );

    try {
      final result = await repository.getEducationContents(query);

      result.fold(
        (failure) {
          emit(
            state.copyWith(
              status: EducationContentGridStatus.failure,
              errorMessage: failure.message,
            ),
          );

          if (!completer.isCompleted) {
            completer.complete(null);
          }
        },
        (response) {
          emit(
            state.copyWith(
              status: EducationContentGridStatus.success,
              items: response.items,
              totalCount: response.totalCount,
              query: query,
              clearErrorMessage: true,
            ),
          );

          if (!completer.isCompleted) {
            completer.complete(response);
          }
        },
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: EducationContentGridStatus.failure,
          errorMessage: error.toString(),
        ),
      );

      if (!completer.isCompleted) {
        completer.complete(null);
      }
    }
  }
}

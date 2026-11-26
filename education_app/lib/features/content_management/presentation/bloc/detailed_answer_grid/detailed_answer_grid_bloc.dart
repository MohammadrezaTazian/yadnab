import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:education_app/features/content_management/data/models/detailed_answer_grid_query_model.dart';
import 'package:education_app/features/content_management/data/models/detailed_answer_grid_response_model.dart';
import 'package:education_app/features/content_management/data/repositories/detailed_answer_grid_repository_impl.dart';

import 'detailed_answer_grid_event.dart';
import 'detailed_answer_grid_state.dart';

class DetailedAnswerGridBloc
    extends Bloc<DetailedAnswerGridEvent, DetailedAnswerGridState> {
  final DetailedAnswerGridRepository repository;

  DetailedAnswerGridBloc({required this.repository})
    : super(const DetailedAnswerGridState()) {
    on<LoadDetailedAnswerGridEvent>(_onLoad);
    on<RefreshDetailedAnswerGridEvent>(_onRefresh);
  }

  Future<DetailedAnswerGridResponseModel?> loadDetailedAnswers(
    DetailedAnswerGridQueryModel query,
  ) {
    final completer = Completer<DetailedAnswerGridResponseModel?>();

    add(LoadDetailedAnswerGridEvent(query: query, completer: completer));

    return completer.future;
  }

  Future<DetailedAnswerGridResponseModel?> refreshDetailedAnswers(
    DetailedAnswerGridQueryModel query,
  ) {
    final completer = Completer<DetailedAnswerGridResponseModel?>();

    add(RefreshDetailedAnswerGridEvent(query: query, completer: completer));

    return completer.future;
  }

  Future<void> _onLoad(
    LoadDetailedAnswerGridEvent event,
    Emitter<DetailedAnswerGridState> emit,
  ) async {
    await _loadData(event.query, event.completer, emit);
  }

  Future<void> _onRefresh(
    RefreshDetailedAnswerGridEvent event,
    Emitter<DetailedAnswerGridState> emit,
  ) async {
    await _loadData(event.query, event.completer, emit);
  }

  Future<void> _loadData(
    DetailedAnswerGridQueryModel query,
    Completer<DetailedAnswerGridResponseModel?> completer,
    Emitter<DetailedAnswerGridState> emit,
  ) async {
    emit(
      state.copyWith(
        status: DetailedAnswerGridStatus.loading,
        query: query,
        clearErrorMessage: true,
      ),
    );

    try {
      final result = await repository.getDetailedAnswers(query);

      result.fold(
        (failure) {
          emit(
            state.copyWith(
              status: DetailedAnswerGridStatus.failure,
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
              status: DetailedAnswerGridStatus.success,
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
          status: DetailedAnswerGridStatus.failure,
          errorMessage: error.toString(),
        ),
      );

      if (!completer.isCompleted) {
        completer.complete(null);
      }
    }
  }
}

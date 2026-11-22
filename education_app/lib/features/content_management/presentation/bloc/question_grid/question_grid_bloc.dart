import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:education_app/features/content_management/data/models/question_grid_query_model.dart';
import 'package:education_app/features/content_management/data/models/question_grid_response_model.dart';
import 'package:education_app/features/content_management/data/repositories/question_grid_repository_impl.dart';

import 'question_grid_event.dart';
import 'question_grid_state.dart';

class QuestionGridBloc extends Bloc<QuestionGridEvent, QuestionGridState> {
  final QuestionGridRepository repository;

  QuestionGridBloc({required this.repository})
    : super(const QuestionGridState()) {
    on<LoadQuestionGridEvent>(_onLoad);
    on<RefreshQuestionGridEvent>(_onRefresh);
  }

  Future<QuestionGridResponseModel?> loadQuestions(
    QuestionGridQueryModel query,
  ) {
    final completer = Completer<QuestionGridResponseModel?>();
    add(LoadQuestionGridEvent(query: query, completer: completer));
    return completer.future;
  }

  Future<QuestionGridResponseModel?> refreshQuestions(
    QuestionGridQueryModel query,
  ) {
    final completer = Completer<QuestionGridResponseModel?>();
    add(RefreshQuestionGridEvent(query: query, completer: completer));
    return completer.future;
  }

  Future<void> _onLoad(
    LoadQuestionGridEvent event,
    Emitter<QuestionGridState> emit,
  ) async {
    await _loadData(event.query, event.completer, emit);
  }

  Future<void> _onRefresh(
    RefreshQuestionGridEvent event,
    Emitter<QuestionGridState> emit,
  ) async {
    await _loadData(event.query, event.completer, emit);
  }

  Future<void> _loadData(
    QuestionGridQueryModel query,
    Completer<QuestionGridResponseModel?> completer,
    Emitter<QuestionGridState> emit,
  ) async {
    emit(
      state.copyWith(
        status: QuestionGridStatus.loading,
        query: query,
        clearErrorMessage: true,
      ),
    );

    try {
      final result = await repository.getQuestions(query);

      result.fold(
        (failure) {
          emit(
            state.copyWith(
              status: QuestionGridStatus.failure,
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
              status: QuestionGridStatus.success,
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
          status: QuestionGridStatus.failure,
          errorMessage: error.toString(),
        ),
      );

      if (!completer.isCompleted) {
        completer.complete(null);
      }
    }
  }
}

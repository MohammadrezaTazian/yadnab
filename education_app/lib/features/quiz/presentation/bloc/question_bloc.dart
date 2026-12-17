import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/error/failures.dart';
import '../../../../shared/utils/axiom_text_search_utils.dart';
import '../../domain/entities/question.dart';
import '../../domain/usecases/get_questions_by_topic.dart';
import 'question_event.dart';
import 'question_state.dart';

class QuestionBloc extends Bloc<QuestionEvent, QuestionState> {
  final GetQuestionsByTopic getQuestionsByTopic;

  QuestionBloc({required this.getQuestionsByTopic}) : super(QuestionInitial()) {
    on<GetQuestionsEvent>(_onGetQuestions);
    on<GetQuestionByIdEvent>(_onGetQuestionById);
    on<NavigateQuestionEvent>(_onNavigateQuestion);
    on<SearchQuestionsEvent>(_onSearchQuestions);
    on<ClearQuestionsSearchEvent>(_onClearQuestionsSearch);
    on<ToggleQuestionsSearchVisibilityEvent>(
      _onToggleQuestionsSearchVisibility,
    );
  }

  Future<void> _onGetQuestions(
    GetQuestionsEvent event,
    Emitter<QuestionState> emit,
  ) async {
    emit(QuestionLoading());

    final result = await getQuestionsByTopic(event.topicId);

    result.fold(
      (failure) => emit(QuestionError(_mapFailureToMessage(failure))),
      (questions) =>
          emit(QuestionLoaded(questions, filteredQuestions: questions)),
    );
  }

  Future<void> _onGetQuestionById(
    GetQuestionByIdEvent event,
    Emitter<QuestionState> emit,
  ) async {
    emit(QuestionDetailLoading());

    final result = await getQuestionsByTopic(event.topicId);

    result.fold(
      (failure) => emit(QuestionDetailError(_mapFailureToMessage(failure))),
      (questions) {
        final currentIndex = questions.indexWhere(
          (item) => item.id == event.questionId,
        );

        if (currentIndex == -1) {
          emit(const QuestionDetailError('Question not found'));
          return;
        }

        emit(
          QuestionDetailLoaded(
            questions[currentIndex],
            questions: questions,
            currentIndex: currentIndex,
          ),
        );
      },
    );
  }

  void _onNavigateQuestion(
    NavigateQuestionEvent event,
    Emitter<QuestionState> emit,
  ) {
    final currentState = state;

    if (currentState is! QuestionDetailLoaded) {
      return;
    }

    final nextIndex = currentState.currentIndex + event.direction;

    if (nextIndex < 0 || nextIndex >= currentState.questions.length) {
      return;
    }

    emit(
      currentState.copyWith(
        question: currentState.questions[nextIndex],
        currentIndex: nextIndex,
      ),
    );
  }

  void _onSearchQuestions(
    SearchQuestionsEvent event,
    Emitter<QuestionState> emit,
  ) {
    if (state is QuestionLoaded) {
      final currentState = state as QuestionLoaded;
      final query = event.query.trim().toLowerCase();
      final filtered = _filterQuestions(currentState.questions, query);

      emit(
        currentState.copyWith(filteredQuestions: filtered, searchQuery: query),
      );
    }
  }

  void _onClearQuestionsSearch(
    ClearQuestionsSearchEvent event,
    Emitter<QuestionState> emit,
  ) {
    if (state is QuestionLoaded) {
      final currentState = state as QuestionLoaded;

      emit(
        currentState.copyWith(
          filteredQuestions: currentState.questions,
          searchQuery: '',
        ),
      );
    }
  }

  void _onToggleQuestionsSearchVisibility(
    ToggleQuestionsSearchVisibilityEvent event,
    Emitter<QuestionState> emit,
  ) {
    if (state is QuestionLoaded) {
      final currentState = state as QuestionLoaded;
      final nextIsSearching = !currentState.isSearching;

      emit(
        currentState.copyWith(
          isSearching: nextIsSearching,
          filteredQuestions: nextIsSearching
              ? currentState.filteredQuestions
              : currentState.questions,
          searchQuery: nextIsSearching ? currentState.searchQuery : '',
        ),
      );
    }
  }

  List<Question> _filterQuestions(List<Question> questions, String query) {
    if (query.isEmpty) return questions;

    return questions.where((q) {
      final searchableText = AxiomTextSearchUtils.extractSearchableText(
        q.questionText,
      );

      return searchableText.toLowerCase().contains(query);
    }).toList();
  }

  String _mapFailureToMessage(Failure failure) {
    switch (failure) {
      case ServerFailure _:
        return 'Server Failure';
      case CacheFailure _:
        return 'Cache Failure';
      default:
        return 'Unexpected Error';
    }
  }
}

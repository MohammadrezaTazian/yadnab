import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:education_app/features/content_management/data/repositories/content_review_repository_impl.dart';

import 'content_review_event.dart';
import 'content_review_state.dart';

class ContentReviewBloc extends Bloc<ContentReviewEvent, ContentReviewState> {
  final ContentReviewRepository repository;

  ContentReviewBloc({required this.repository})
    : super(const ContentReviewState()) {
    on<ReviewContentEvent>(_onReviewContent);
  }

  Future<void> _onReviewContent(
    ReviewContentEvent event,
    Emitter<ContentReviewState> emit,
  ) async {
    if (state.status == ContentReviewStatus.submitting) {
      return;
    }
    emit(
      state.copyWith(
        status: ContentReviewStatus.submitting,
        contentType: event.contentType,
        contentId: event.contentId,
        clearErrorMessage: true,
      ),
    );

    final result = await repository.reviewContent(
      contentType: event.contentType,
      contentId: event.contentId,
      status: event.status,
      note: event.note,
    );

    result.fold(
      (failure) {
        emit(
          state.copyWith(
            status: ContentReviewStatus.failure,
            errorMessage: failure.message,
          ),
        );
      },
      (_) {
        emit(
          state.copyWith(
            status: ContentReviewStatus.success,
            clearErrorMessage: true,
          ),
        );
      },
    );
  }
}

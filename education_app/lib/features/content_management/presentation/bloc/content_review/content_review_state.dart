import 'package:equatable/equatable.dart';

enum ContentReviewStatus {
  initial,
  submitting,
  success,
  failure,
}

class ContentReviewState extends Equatable {
  final ContentReviewStatus status;
  final String? contentType;
  final int? contentId;
  final String? errorMessage;

  const ContentReviewState({
    this.status = ContentReviewStatus.initial,
    this.contentType,
    this.contentId,
    this.errorMessage,
  });

  ContentReviewState copyWith({
    ContentReviewStatus? status,
    String? contentType,
    int? contentId,
    String? errorMessage,
    bool clearErrorMessage = false,
  }) {
    return ContentReviewState(
      status: status ?? this.status,
      contentType: contentType ?? this.contentType,
      contentId: contentId ?? this.contentId,
      errorMessage: clearErrorMessage
          ? null
          : errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        contentType,
        contentId,
        errorMessage,
      ];
}

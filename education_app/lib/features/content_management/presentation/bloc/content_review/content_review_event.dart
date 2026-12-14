import 'package:equatable/equatable.dart';

abstract class ContentReviewEvent extends Equatable {
  const ContentReviewEvent();

  @override
  List<Object?> get props => [];
}

class ReviewContentEvent extends ContentReviewEvent {
  final String contentType;
  final int contentId;
  final int status;
  final String? note;

  const ReviewContentEvent({
    required this.contentType,
    required this.contentId,
    required this.status,
    this.note,
  });

  @override
  List<Object?> get props => [
        contentType,
        contentId,
        status,
        note,
      ];
}

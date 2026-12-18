import 'package:equatable/equatable.dart';

class DetailedAnswerGridQueryModel extends Equatable {
  final int page;
  final int pageSize;
  final int reviewStatusId;
  final String? search;
  final String? packageName;
  final String? topicTitle;
  final String? questionText;
  final String? answerText;
  final String? answerAuthor;
  final int? answerYear;
  final DateTime? createdFrom;
  final DateTime? createdTo;
  final String sortBy;
  final String sortDirection;

  const DetailedAnswerGridQueryModel({
    this.page = 1,
    this.pageSize = 20,
    this.reviewStatusId = 0,
    this.search,
    this.packageName,
    this.topicTitle,
    this.questionText,
    this.answerText,
    this.answerAuthor,
    this.answerYear,
    this.createdFrom,
    this.createdTo,
    this.sortBy = 'createdAt',
    this.sortDirection = 'DESC',
  });

  Map<String, dynamic> toQueryParameters() {
    return {
      'page': page,
      'pageSize': pageSize,
      'reviewStatusId': reviewStatusId,
      'search': search,
      'packageName': packageName,
      'topicTitle': topicTitle,
      'questionText': questionText,
      'answerText': answerText,
      'answerAuthor': answerAuthor,
      'answerYear': answerYear,
      'createdFrom': createdFrom?.toIso8601String(),
      'createdTo': createdTo?.toIso8601String(),
      'sortBy': sortBy,
      'sortDirection': sortDirection,
    }..removeWhere(
      (key, value) =>
          value == null || (value is String && value.trim().isEmpty),
    );
  }

  @override
  List<Object?> get props => [
    page,
    pageSize,
    reviewStatusId,
    search,
    packageName,
    topicTitle,
    questionText,
    answerText,
    answerAuthor,
    answerYear,
    createdFrom,
    createdTo,
    sortBy,
    sortDirection,
  ];
}

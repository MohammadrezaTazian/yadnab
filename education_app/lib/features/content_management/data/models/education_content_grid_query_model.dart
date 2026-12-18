import 'package:equatable/equatable.dart';

class EducationContentGridQueryModel extends Equatable {
  final int page;
  final int pageSize;
  final int reviewStatusId;
  final String? search;
  final String? packageName;
  final String? topicTitle;
  final String? title;
  final String? teacherName;
  final DateTime? createdFrom;
  final DateTime? createdTo;
  final String sortBy;
  final String sortDirection;

  const EducationContentGridQueryModel({
    this.page = 1,
    this.pageSize = 20,
    this.reviewStatusId = 0,
    this.search,
    this.packageName,
    this.topicTitle,
    this.title,
    this.teacherName,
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
      'title': title,
      'teacherName': teacherName,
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
    title,
    teacherName,
    createdFrom,
    createdTo,
    sortBy,
    sortDirection,
  ];
}

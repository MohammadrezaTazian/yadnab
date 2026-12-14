class EducationContentGridItemModel {
  final int educationContentId;
  final int packageId;
  final int topicId;
  final String packageName;
  final String topicTitle;
  final String title;
  final String? teacherName;
  final String? contentSummary;
  final String? createdByName;
  final DateTime? createdAt;
  final String contentCode;
  final int reviewStatusId;
  final String? reviewNote;

  const EducationContentGridItemModel({
    required this.educationContentId,
    required this.packageId,
    required this.topicId,
    required this.packageName,
    required this.topicTitle,
    required this.title,
    this.teacherName,
    this.contentSummary,
    this.createdByName,
    this.createdAt,
    required this.contentCode,
    required this.reviewStatusId,
    this.reviewNote,
  });

  factory EducationContentGridItemModel.fromJson(Map<String, dynamic> json) {
    return EducationContentGridItemModel(
      educationContentId: (json['educationContentId'] as num).toInt(),
      packageId: (json['packageId'] as num).toInt(),
      topicId: (json['topicId'] as num).toInt(),
      packageName: json['packageName'] as String? ?? '',
      topicTitle: json['topicTitle'] as String? ?? '',
      title: json['title'] as String? ?? '',
      teacherName: json['teacherName'] as String?,
      contentSummary: json['contentSummary'] as String?,
      createdByName: json['createdByName'] as String?,
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.tryParse(json['createdAt'].toString()),
      contentCode: json['contentCode'] as String,
      reviewStatusId: (json['reviewStatusId'] as num).toInt(),
      reviewNote: json['reviewNote'] as String?,
    );
  }
}

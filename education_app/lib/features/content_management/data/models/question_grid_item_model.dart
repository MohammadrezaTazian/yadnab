class QuestionGridItemModel {
  final int questionId;
  final int packageId;
  final int topicId;
  final String packageName;
  final String topicTitle;
  final String questionText;
  final String? questionDesigner;
  final int? questionYear;
  final int? difficultyLevelId;
  final String? difficultyLevelName;
  final String? difficultyLevelNameEn;
  final int detailedAnswerCount;
  final DateTime? createdAt;
  final String contentCode;
  final int reviewStatusId;
  final String? reviewNote;

  const QuestionGridItemModel({
    required this.questionId,
    required this.packageId,
    required this.topicId,
    required this.packageName,
    required this.topicTitle,
    required this.questionText,
    this.questionDesigner,
    this.questionYear,
    this.difficultyLevelId,
    this.difficultyLevelName,
    this.difficultyLevelNameEn,
    this.detailedAnswerCount = 0,
    this.createdAt,
    required this.contentCode,
    required this.reviewStatusId,
    this.reviewNote,
  });

  factory QuestionGridItemModel.fromJson(Map<String, dynamic> json) {
    return QuestionGridItemModel(
      questionId: (json['questionId'] as num).toInt(),
      packageId: (json['packageId'] as num).toInt(),
      topicId: (json['topicId'] as num).toInt(),
      packageName: json['packageName'] as String? ?? '',
      topicTitle: json['topicTitle'] as String? ?? '',
      questionText: json['questionText'] as String? ?? '',
      questionDesigner: json['questionDesigner'] as String?,
      questionYear: (json['questionYear'] as num?)?.toInt(),
      difficultyLevelId: (json['difficultyLevelId'] as num?)?.toInt(),
      difficultyLevelName: json['difficultyLevelName'] as String?,
      difficultyLevelNameEn: json['difficultyLevelNameEn'] as String?,
      detailedAnswerCount: (json['detailedAnswerCount'] as num?)?.toInt() ?? 0,
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.tryParse(json['createdAt'].toString()),
      contentCode: json['contentCode'] as String,
      reviewStatusId: (json['reviewStatusId'] as num).toInt(),
      reviewNote: json['reviewNote'] as String?,
    );
  }
}

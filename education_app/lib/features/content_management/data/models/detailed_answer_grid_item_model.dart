class DetailedAnswerGridItemModel {
  final int detailedAnswerId;
  final int questionId;
  final int packageId;
  final int topicId;
  final String packageName;
  final String topicTitle;
  final String questionText;
  final String? answerText;
  final String? answerAuthor;
  final int? answerYear;
  final String? sourceCode;
  final DateTime? createdAt;
  final String contentCode;
  final String questionContentCode;
  final int reviewStatusId;
  final String? reviewNote;

  const DetailedAnswerGridItemModel({
    required this.detailedAnswerId,
    required this.questionId,
    required this.packageId,
    required this.topicId,
    required this.packageName,
    required this.topicTitle,
    required this.questionText,
    this.answerText,
    this.answerAuthor,
    this.answerYear,
    this.sourceCode,
    this.createdAt,
    required this.contentCode,
    required this.questionContentCode,
    required this.reviewStatusId,
    this.reviewNote,
  });

  factory DetailedAnswerGridItemModel.fromJson(Map<String, dynamic> json) {
    return DetailedAnswerGridItemModel(
      detailedAnswerId: (json['detailedAnswerId'] as num).toInt(),
      questionId: (json['questionId'] as num).toInt(),
      packageId: (json['packageId'] as num).toInt(),
      topicId: (json['topicId'] as num).toInt(),
      packageName: json['packageName'] as String? ?? '',
      topicTitle: json['topicTitle'] as String? ?? '',
      questionText: json['questionText'] as String? ?? '',
      answerText: json['answerText'] as String?,
      answerAuthor: json['answerAuthor'] as String?,
      answerYear: (json['answerYear'] as num?)?.toInt(),
      sourceCode: json['sourceCode'] as String?,
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.tryParse(json['createdAt'].toString()),
      contentCode: json['contentCode'] as String,
      questionContentCode: json['questionContentCode'] as String,
      reviewStatusId: (json['reviewStatusId'] as num).toInt(),
      reviewNote: json['reviewNote'] as String?,
    );
  }
}

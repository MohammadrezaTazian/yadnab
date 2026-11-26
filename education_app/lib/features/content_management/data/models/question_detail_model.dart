import 'package:education_app/features/content_blocks/data/models/content_block_model.dart';
import 'package:education_app/features/content_blocks/data/models/content_image_model.dart';
import 'package:education_app/features/content_management/data/models/detailed_answer_detail_model.dart';

class QuestionDetailModel {
  final int id;
  final int topicId;
  final String questionText;
  final String option1;
  final String option2;
  final String option3;
  final String option4;
  final int correctOption;
  final List<ContentImageModel> questionImages;
  final List<ContentBlockModel> blocks;
  final List<DetailedAnswerDetailModel> detailedAnswers;
  final String? questionDesigner;
  final int questionYear;
  final int difficultyLevelId;
  final String? difficultyLevelName;

  const QuestionDetailModel({
    required this.id,
    required this.topicId,
    required this.questionText,
    required this.option1,
    required this.option2,
    required this.option3,
    required this.option4,
    required this.correctOption,
    this.questionImages = const [],
    this.blocks = const [],
    this.detailedAnswers = const [],
    this.questionDesigner,
    required this.questionYear,
    required this.difficultyLevelId,
    this.difficultyLevelName,
  });

  factory QuestionDetailModel.fromJson(Map<String, dynamic> json) {
    return QuestionDetailModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      topicId: (json['topicId'] as num?)?.toInt() ?? 0,
      questionText: json['questionText'] as String? ?? '',
      option1: json['option1'] as String? ?? '',
      option2: json['option2'] as String? ?? '',
      option3: json['option3'] as String? ?? '',
      option4: json['option4'] as String? ?? '',
      correctOption: (json['correctOption'] as num?)?.toInt() ?? 1,
      questionImages: (json['questionImages'] as List<dynamic>? ?? [])
          .map(
            (item) => ContentImageModel.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList(),
      blocks: (json['blocks'] as List<dynamic>? ?? [])
          .map(
            (item) => ContentBlockModel.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList(),
      detailedAnswers: (json['detailedAnswers'] as List<dynamic>? ?? [])
          .map(
            (item) => DetailedAnswerDetailModel.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList(),
      questionDesigner: json['questionDesigner'] as String?,
      questionYear: (json['questionYear'] as num?)?.toInt() ?? 0,
      difficultyLevelId: (json['difficultyLevelId'] as num?)?.toInt() ?? 0,
      difficultyLevelName: json['difficultyLevelName'] as String?,
    );
  }
}

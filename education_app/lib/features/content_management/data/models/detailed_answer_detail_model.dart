import 'package:education_app/features/content_blocks/data/models/content_block_model.dart';
import 'package:education_app/features/content_blocks/data/models/content_image_model.dart';

class DetailedAnswerDetailModel {
  final int id;
  final int questionId;
  final String answerText;
  final String? answerAuthor;
  final int answerYear;
  final List<ContentImageModel> answerImages;
  final List<ContentBlockModel> blocks;

  const DetailedAnswerDetailModel({
    required this.id,
    required this.questionId,
    required this.answerText,
    this.answerAuthor,
    required this.answerYear,
    this.answerImages = const [],
    this.blocks = const [],
  });

  factory DetailedAnswerDetailModel.fromJson(Map<String, dynamic> json) {
    return DetailedAnswerDetailModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      questionId: (json['questionId'] as num?)?.toInt() ?? 0,
      answerText: json['answerText'] as String? ?? '',
      answerAuthor: json['answerAuthor'] as String?,
      answerYear: (json['answerYear'] as num?)?.toInt() ?? 0,
      answerImages: (json['answerImages'] as List<dynamic>? ?? [])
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
    );
  }
}

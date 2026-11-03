import 'content_block_input_model.dart';
import 'content_image_input_model.dart';

class CreateDetailedAnswerModel {
  final int questionId;
  final String? answerText;
  final String? answerAuthor;
  final int? answerYear;
  final List<ContentImageInputModel> images;
  final List<ContentBlockInputModel> blocks;

  const CreateDetailedAnswerModel({
    required this.questionId,
    this.answerText,
    this.answerAuthor,
    this.answerYear,
    this.images = const [],
    this.blocks = const [],
  });

  Map<String, dynamic> toJson() => {
    'questionId': questionId,
    'answerText': answerText,
    'answerAuthor': answerAuthor,
    'answerYear': answerYear,
    'images': images.map((item) => item.toJson()).toList(),
    'blocks': blocks.map((item) => item.toJson()).toList(),
  };
}

import 'content_block_input_model.dart';
import 'content_image_input_model.dart';

class CreateQuestionModel {
  final int topicId;
  final String questionText;
  final String option1;
  final String option2;
  final String option3;
  final String option4;
  final int correctOption;
  final int difficultyLevelId;
  final String? questionDesigner;
  final int? questionYear;
  final List<ContentImageInputModel> images;
  final List<ContentBlockInputModel> blocks;

  const CreateQuestionModel({
    required this.topicId,
    required this.questionText,
    required this.option1,
    required this.option2,
    required this.option3,
    required this.option4,
    required this.correctOption,
    required this.difficultyLevelId,
    this.questionDesigner,
    this.questionYear,
    this.images = const [],
    this.blocks = const [],
  });

  Map<String, dynamic> toJson() => {
    'topicId': topicId,
    'questionText': questionText,
    'option1': option1,
    'option2': option2,
    'option3': option3,
    'option4': option4,
    'correctOption': correctOption,
    'difficultyLevelId': difficultyLevelId,
    'questionDesigner': questionDesigner,
    'questionYear': questionYear,
    'images': images.map((item) => item.toJson()).toList(),
    'blocks': blocks.map((item) => item.toJson()).toList(),
  };
}

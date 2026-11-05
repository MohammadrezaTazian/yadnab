
import '../../domain/entities/question.dart';
import 'detailed_answer_model.dart';
import '../../../content_blocks/data/models/content_image_model.dart';
import '../../../content_blocks/data/models/content_block_model.dart';

class QuestionModel extends Question {
  const QuestionModel({
    required super.id,
    required super.topicId,
    required super.questionText,
    required super.option1,
    required super.option2,
    required super.option3,
    required super.option4,
    required super.correctOption,
    super.questionFullImage,
    required List<ContentImageModel> questionImages,
    super.questionDesigner,
    required super.questionYear,
    required super.difficultyLevelId,
    super.difficultyLevelName,
    List<DetailedAnswerModel> detailedAnswers = const [],
    super.isLiked = false,
    super.blocks = const [],
  }) : super(
          questionImages: questionImages,
          detailedAnswers: detailedAnswers,
        );

  factory QuestionModel.fromJson(Map<String, dynamic> json) {
    final answersJson = json['detailedAnswers'] as List<dynamic>? ??
        (json['detailedAnswer'] != null
            ? [json['detailedAnswer']]
            : []);

    return QuestionModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      topicId: (json['topicId'] as num?)?.toInt() ?? 0,
      questionText: json['questionText'] as String? ?? '',
      option1: json['option1'] as String? ?? '',
      option2: json['option2'] as String? ?? '',
      option3: json['option3'] as String? ?? '',
      option4: json['option4'] as String? ?? '',
      correctOption: (json['correctOption'] as num?)?.toInt() ?? 0,
      questionFullImage: json['questionFullImage'] as String?,
      questionImages: (json['questionImages'] as List<dynamic>?)
              ?.map(
                (e) => e is ContentImageModel
                    ? e
                    : ContentImageModel.fromJson(
                        Map<String, dynamic>.from(e as Map),
                      ),
              )
              .toList() ??
          [],
      questionDesigner: json['questionDesigner'] as String?,
      questionYear: (json['questionYear'] as num?)?.toInt() ?? 0,
      difficultyLevelId:
          (json['difficultyLevelId'] as num?)?.toInt() ?? 0,
      difficultyLevelName: json['difficultyLevelName'] as String?,
      detailedAnswers: answersJson
          .map(
            (e) => e is DetailedAnswerModel
                ? e
                : DetailedAnswerModel.fromJson(
                    Map<String, dynamic>.from(e as Map),
                  ),
          )
          .toList(),
      isLiked: json['isLiked'] as bool? ?? false,
      blocks: (json['blocks'] as List<dynamic>?)
              ?.map(
                (e) => e is ContentBlockModel
                    ? e
                    : ContentBlockModel.fromJson(
                        Map<String, dynamic>.from(e as Map),
                      ),
              )
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'topicId': topicId,
      'questionText': questionText,
      'option1': option1,
      'option2': option2,
      'option3': option3,
      'option4': option4,
      'correctOption': correctOption,
      'questionFullImage': questionFullImage,
      'questionImages': questionImages
          .map(
            (e) => e is ContentImageModel
                ? e.toJson()
                : ContentImageModel(
                    id: e.id,
                    imageUrl: e.imageUrl,
                    displayOrder: e.displayOrder,
                    altText: e.altText,
                    imageTypeId: e.imageTypeId,
                  ).toJson(),
          )
          .toList(),
      'questionDesigner': questionDesigner,
      'questionYear': questionYear,
      'difficultyLevelId': difficultyLevelId,
      'difficultyLevelName': difficultyLevelName,
      'detailedAnswers': detailedAnswers
          .map(
            (answer) => answer is DetailedAnswerModel
                ? answer.toJson()
                : DetailedAnswerModel(
                    id: answer.id,
                    questionId: answer.questionId,
                    answerText: answer.answerText,
                    fullAnswerImage: answer.fullAnswerImage,
                    answerImages: answer.answerImages
                        .map(
                          (img) => img is ContentImageModel
                              ? img
                              : ContentImageModel(
                                  id: img.id,
                                  imageUrl: img.imageUrl,
                                  displayOrder: img.displayOrder,
                                  altText: img.altText,
                                  imageTypeId: img.imageTypeId,
                                ),
                        )
                        .toList(),
                    answerAuthor: answer.answerAuthor,
                    answerYear: answer.answerYear,
                    isLiked: answer.isLiked,
                    blocks: answer.blocks
                        .map(
                          (block) => block is ContentBlockModel
                              ? block
                              : ContentBlockModel(
                                  id: block.id,
                                  blockType: block.blockType,
                                  displayOrder: block.displayOrder,
                                  textContent: block.textContent,
                                  contentImageId: block.contentImageId,
                                  mediaUrl: block.mediaUrl,
                                ),
                        )
                        .toList(),
                  ).toJson(),
          )
          .toList(),
      'isLiked': isLiked,
      'blocks': blocks
          .map(
            (e) => e is ContentBlockModel
                ? e.toJson()
                : ContentBlockModel(
                    id: e.id,
                    blockType: e.blockType,
                    displayOrder: e.displayOrder,
                    textContent: e.textContent,
                    contentImageId: e.contentImageId,
                    mediaUrl: e.mediaUrl,
                  ).toJson(),
          )
          .toList(),
    };
  }
}

import 'content_block_input_model.dart';
import 'content_image_input_model.dart';

class CreateEducationContentModel {
  final int topicId;
  final String title;
  final String? contentText;
  final String? mediaUrl;
  final String? mediaType;
  final String? teacherName;
  final List<ContentImageInputModel> images;
  final List<ContentBlockInputModel> blocks;

  const CreateEducationContentModel({
    required this.topicId,
    required this.title,
    this.contentText,
    this.mediaUrl,
    this.mediaType,
    this.teacherName,
    this.images = const [],
    this.blocks = const [],
  });

  Map<String, dynamic> toJson() => {
    'topicId': topicId,
    'title': title,
    'contentText': contentText,
    'mediaUrl': mediaUrl,
    'mediaType': mediaType,
    'teacherName': teacherName,
    'images': images.map((item) => item.toJson()).toList(),
    'blocks': blocks.map((item) => item.toJson()).toList(),
  };
}

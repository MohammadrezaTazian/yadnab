import 'package:equatable/equatable.dart';
import '../../../content_blocks/domain/entities/content_image.dart';
import '../../../content_blocks/domain/entities/content_block.dart';

class EducationContent extends Equatable {
  final int id;
  final int topicId;
  final String title;
  final String contentText;
  final String? mediaUrl;
  final String mediaType;
  final String? teacherName;
  final String createdAt;
  final bool isLiked;
  final List<ContentImage> images;
  final List<ContentBlock> blocks;

  const EducationContent({
    required this.id,
    required this.topicId,
    required this.title,
    required this.contentText,
    this.mediaUrl,
    required this.mediaType,
    this.teacherName,
    required this.createdAt,
    this.isLiked = false,
    required this.images,
    this.blocks = const [],
  });

  EducationContent copyWith({
    int? id,
    int? topicId,
    String? title,
    String? contentText,
    String? mediaUrl,
    String? mediaType,
    String? teacherName,
    String? createdAt,
    bool? isLiked,
    List<ContentImage>? images,
    List<ContentBlock>? blocks,
  }) {
    return EducationContent(
      id: id ?? this.id,
      topicId: topicId ?? this.topicId,
      title: title ?? this.title,
      contentText: contentText ?? this.contentText,
      mediaUrl: mediaUrl ?? this.mediaUrl,
      mediaType: mediaType ?? this.mediaType,
      teacherName: teacherName ?? this.teacherName,
      createdAt: createdAt ?? this.createdAt,
      isLiked: isLiked ?? this.isLiked,
      images: images ?? this.images,
      blocks: blocks ?? this.blocks,
    );
  }

  @override
  List<Object?> get props => [
        id,
        topicId,
        title,
        contentText,
        mediaUrl,
        mediaType,
        teacherName,
        createdAt,
        isLiked,
        images,
        blocks,
      ];
}



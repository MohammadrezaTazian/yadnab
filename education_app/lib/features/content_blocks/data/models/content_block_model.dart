import '../../domain/entities/content_block.dart';

class ContentBlockModel extends ContentBlock {
  const ContentBlockModel({
    required super.id,
    required super.blockType,
    required super.displayOrder,
    super.textContent,
    super.contentImageId,
    super.mediaUrl,
  });

  factory ContentBlockModel.fromJson(Map<String, dynamic> json) {
    return ContentBlockModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      blockType: json['blockType'] as String? ?? '',
      displayOrder: (json['displayOrder'] as num?)?.toInt() ?? 0,
      textContent: json['textContent'] as String?,
      contentImageId: (json['contentImageId'] as num?)?.toInt(),
      mediaUrl: json['mediaUrl'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'blockType': blockType,
      'displayOrder': displayOrder,
      'textContent': textContent,
      'contentImageId': contentImageId,
      'mediaUrl': mediaUrl,
    };
  }
}

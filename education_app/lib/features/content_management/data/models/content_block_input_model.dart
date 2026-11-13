class ContentBlockInputModel {
  final String blockType;
  final int displayOrder;
  final String? textContent;
  final String? fileKey;
  final int? contentImageId;
  final String? imageUrl;
  final String? mediaUrl;

  const ContentBlockInputModel({
    required this.blockType,
    required this.displayOrder,
    this.textContent,
    this.fileKey,
    this.contentImageId,
    this.imageUrl,
    this.mediaUrl,
  });

  Map<String, dynamic> toJson() => {
    'blockType': blockType,
    'displayOrder': displayOrder,
    'textContent': textContent,
    'fileKey': fileKey,
    'contentImageId': contentImageId,
    'mediaUrl': mediaUrl,
  };
}
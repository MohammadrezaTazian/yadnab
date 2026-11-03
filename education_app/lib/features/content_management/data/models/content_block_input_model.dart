class ContentBlockInputModel {
  final String blockType;
  final int displayOrder;
  final String? textContent;
  final String? fileKey;
  final String? mediaUrl;

  const ContentBlockInputModel({
    required this.blockType,
    required this.displayOrder,
    this.textContent,
    this.fileKey,
    this.mediaUrl,
  });

  Map<String, dynamic> toJson() => {
    'blockType': blockType,
    'displayOrder': displayOrder,
    'textContent': textContent,
    'fileKey': fileKey,
    'mediaUrl': mediaUrl,
  };
}

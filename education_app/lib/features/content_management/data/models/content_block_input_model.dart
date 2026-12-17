class ContentBlockInputModel {
  static int _nextLocalId = 0;

  final String localId;
  final String blockType;
  final int displayOrder;
  final String? textContent;
  final String? fileKey;
  final int? contentImageId;
  final String? imageUrl;
  final String? mediaUrl;

  ContentBlockInputModel({
    String? localId,
    required this.blockType,
    required this.displayOrder,
    this.textContent,
    this.fileKey,
    this.contentImageId,
    this.imageUrl,
    this.mediaUrl,
  }) : localId =
           localId ??
           '${DateTime.now().microsecondsSinceEpoch}_${_nextLocalId++}';

  Map<String, dynamic> toJson() => {
    'blockType': blockType,
    'displayOrder': displayOrder,
    'textContent': textContent,
    'fileKey': fileKey,
    'contentImageId': contentImageId,
    'mediaUrl': mediaUrl,
  };
}

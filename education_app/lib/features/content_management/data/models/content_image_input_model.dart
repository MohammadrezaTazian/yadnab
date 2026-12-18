class ContentImageInputModel {
  final int? contentImageId;
  final String? fileKey;
  final String? altText;
  final int displayOrder;
  final int imageTypeId;

  const ContentImageInputModel({
    this.contentImageId,
    this.fileKey,
    this.altText,
    required this.displayOrder,
    this.imageTypeId = 6,
  });

  Map<String, dynamic> toJson() => {
    'contentImageId': contentImageId,
    'fileKey': fileKey,
    'altText': altText,
    'displayOrder': displayOrder,
    'imageTypeId': imageTypeId,
  };
}

class ContentImageInputModel {
  final String fileKey;
  final String? altText;
  final int displayOrder;
  final int imageTypeId;

  const ContentImageInputModel({
    required this.fileKey,
    this.altText,
    required this.displayOrder,
    this.imageTypeId = 6,
  });

  Map<String, dynamic> toJson() => {
    'fileKey': fileKey,
    'altText': altText,
    'displayOrder': displayOrder,
    'imageTypeId': imageTypeId,
  };
}

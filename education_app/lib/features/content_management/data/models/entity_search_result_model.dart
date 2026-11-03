class EntitySearchResultModel {
  final int id;
  final String title;
  final String? existingImageUrl;

  const EntitySearchResultModel({
    required this.id,
    required this.title,
    this.existingImageUrl,
  });

  factory EntitySearchResultModel.fromJson(Map<String, dynamic> json) {
    return EntitySearchResultModel(
      id: (json['id'] as num).toInt(),
      title: json['title'] as String? ?? '',
      existingImageUrl: json['existingImageUrl'] as String?,
    );
  }
}

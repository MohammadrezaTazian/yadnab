class DifficultyLevelModel {
  final int id;
  final String name;
  final String nameEn;

  const DifficultyLevelModel({
    required this.id,
    required this.name,
    required this.nameEn,
  });

  factory DifficultyLevelModel.fromJson(Map<String, dynamic> json) {
    return DifficultyLevelModel(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String? ?? '',
      nameEn: json['nameEn'] as String? ?? '',
    );
  }
}

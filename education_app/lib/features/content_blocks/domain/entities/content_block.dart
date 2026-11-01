import 'package:equatable/equatable.dart';

class ContentBlock extends Equatable {
  final int id;
  final String blockType;
  final int displayOrder;
  final String? textContent;
  final int? contentImageId;
  final String? mediaUrl;

  const ContentBlock({
    required this.id,
    required this.blockType,
    required this.displayOrder,
    this.textContent,
    this.contentImageId,
    this.mediaUrl,
  });

  @override
  List<Object?> get props => [
        id,
        blockType,
        displayOrder,
        textContent,
        contentImageId,
        mediaUrl,
      ];
}

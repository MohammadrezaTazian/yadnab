import 'package:material_ui/material_ui.dart';
import 'package:education_app/shared/utils/latex_delimiter_helper.dart';

import '../../domain/entities/content_block.dart';
import '../../domain/entities/content_image.dart';
import 'content_image_viewer.dart';
import 'axiom_aware_text_viewer.dart';
import 'content_text_viewer.dart';
import 'content_video_player.dart';

/// Renders content blocks in their configured display order.
///
/// This widget is presentation-only and does not depend on any feature BLoC.
class ContentBlocksRenderer extends StatelessWidget {
  final List<ContentBlock> blocks;
  final List<ContentImage> images;

  const ContentBlocksRenderer({
    super.key,
    required this.blocks,
    required this.images,
  });

  @override
  Widget build(BuildContext context) {
    if (blocks.isEmpty) {
      return const SizedBox.shrink();
    }

    final orderedBlocks = [...blocks]
      ..sort((a, b) => a.displayOrder.compareTo(b.displayOrder));

    final imagesById = <int, ContentImage>{
      for (final image in images) image.id: image,
    };

    final renderedWidgets = <Widget>[];

    for (final block in orderedBlocks) {
      final widget = _buildBlock(block, imagesById);

      if (widget != null) {
        if (renderedWidgets.isNotEmpty) {
          renderedWidgets.add(const SizedBox(height: 16));
        }

        renderedWidgets.add(widget);
      }
    }

    if (renderedWidgets.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: renderedWidgets,
    );
  }

  Widget? _buildBlock(ContentBlock block, Map<int, ContentImage> imagesById) {
    switch (block.blockType.trim().toLowerCase()) {
      case 'text':
        final textContent = block.textContent;

        if (textContent == null || textContent.trim().isEmpty) {
          return null;
        }

        return AxiomAwareTextViewer(content: textContent);

      case 'latex':
        final latexContent = block.textContent;

        if (latexContent == null || latexContent.trim().isEmpty) {
          return null;
        }

        return ContentTextViewer(content: wrapLatexForDisplay(latexContent));

      case 'image':
        final imageId = block.contentImageId;

        if (imageId == null) {
          return null;
        }

        final image = imagesById[imageId];

        if (image == null || image.imageUrl.trim().isEmpty) {
          return null;
        }

        return ContentImageViewer(image: image);

      case 'video':
        final mediaUrl = block.mediaUrl;

        if (mediaUrl == null || mediaUrl.trim().isEmpty) {
          return null;
        }

        return ContentVideoPlayer(videoUrl: mediaUrl);

      default:
        // Unknown block types are safely ignored.
        return null;
    }
  }
}

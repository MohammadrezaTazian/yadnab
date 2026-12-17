import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:education_app/core/utils/url_helper.dart';
import 'package:education_app/shared/widgets/dio_network_svg_image.dart';

import '../../domain/entities/content_image.dart';

/// Displays an image from an asset or a network URL.
///
/// Tapping the image opens a zoomable preview without depending on
/// feature-specific routes or BLoCs.
class ContentImageViewer extends StatelessWidget {
  final ContentImage image;
  final double height;
  final BoxFit fit;
  final BorderRadius borderRadius;

  const ContentImageViewer({
    super.key,
    required this.image,
    this.height = 280,
    this.fit = BoxFit.contain,
    this.borderRadius = const BorderRadius.all(Radius.circular(8)),
  });

  String get _resolvedPath {
    final path = image.imageUrl.trim();

    if (path.startsWith('assets/')) {
      return path;
    }

    return UrlHelper.resolve(path);
  }

  bool get _isSvg {
    final uri = Uri.tryParse(_resolvedPath);
    final path = (uri?.path ?? _resolvedPath).toLowerCase();

    return path.endsWith('.svg');
  }

  bool get _isAsset => _resolvedPath.startsWith('assets/');

  @override
  Widget build(BuildContext context) {
    final resolvedPath = _resolvedPath;

    if (resolvedPath.isEmpty) {
      return const SizedBox.shrink();
    }

    return ClipRRect(
      borderRadius: borderRadius,
      child: Material(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        child: InkWell(
          onTap: () => _showImagePreview(context),
          child: SizedBox(
            width: double.infinity,
            height: height,
            child: _buildImage(
              resolvedPath,
              height: height,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildImage(
    String path, {
    required double height,
  }) {
    if (_isSvg) {
      if (_isAsset) {
        return SvgPicture.asset(
          path,
          height: height,
          fit: fit,
          placeholderBuilder: (_) => _loadingPlaceholder(height),
        );
      }

      return DioNetworkSvgImage(
        imageUrl: path,
        height: height,
        fit: fit,
      );
    }

    if (_isAsset) {
      return Image.asset(
        path,
        height: height,
        width: double.infinity,
        fit: fit,
        errorBuilder: (_, _, _) => _errorPlaceholder(height),
      );
    }

    return Image.network(
      path,
      height: height,
      width: double.infinity,
      fit: fit,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) {
          return child;
        }

        return _loadingPlaceholder(height);
      },
      errorBuilder: (_, _, _) => _errorPlaceholder(height),
    );
  }

  Widget _loadingPlaceholder(double height) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: const Center(
        child: CircularProgressIndicator(),
      ),
    );
  }

  Widget _errorPlaceholder(double height) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: const Center(
        child: Icon(
          Icons.broken_image_outlined,
          size: 36,
        ),
      ),
    );
  }

  void _showImagePreview(BuildContext context) {
    final resolvedPath = _resolvedPath;

    if (resolvedPath.isEmpty) {
      return;
    }

    final screenSize = MediaQuery.sizeOf(context);
    final previewHeight = screenSize.height * 0.8;

    showDialog<void>(
      context: context,
      barrierColor: Colors.black87,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.all(16),
          child: Stack(
            alignment: Alignment.topRight,
            children: [
              SizedBox(
                width: screenSize.width,
                height: previewHeight,
                child: InteractiveViewer(
                  minScale: 1,
                  maxScale: 5,
                  child: Center(
                    child: _buildImage(
                      resolvedPath,
                      height: previewHeight,
                    ),
                  ),
                ),
              ),
              IconButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                icon: const Icon(
                  Icons.close,
                  color: Colors.white,
                ),
                tooltip: 'Close',
              ),
            ],
          ),
        );
      },
    );
  }
}

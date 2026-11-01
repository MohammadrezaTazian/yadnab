import 'package:flutter/material.dart';
import '../../../content_blocks/presentation/widgets/content_text_viewer.dart';

/// Backward-compatible wrapper for the shared content text viewer.
class EducationContentViewer extends StatelessWidget {
  final String content;
  final TextStyle? textStyle;

  const EducationContentViewer({
    super.key,
    required this.content,
    this.textStyle,
  });

  @override
  Widget build(BuildContext context) {
    return ContentTextViewer(
      content: content,
      textStyle: textStyle,
    );
  }
}
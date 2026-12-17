import 'dart:convert';

import 'package:axiomtext/axiomtext.dart';

import 'axiom_text_view.dart';
import 'package:material_ui/material_ui.dart';

import 'content_text_viewer.dart';

/// Displays AxiomText JSON documents and preserves legacy text rendering.
///
/// Version 1 storage format:
/// {
///   "_format": "axiomtext",
///   "_version": 1,
///   "document": { ... }
/// }
class AxiomAwareTextViewer extends StatelessWidget {
  final String content;
  final TextStyle? textStyle;

  /// Optional renderer for legacy content.
  ///
  /// When omitted, [ContentTextViewer] is used.
  /// This allows question text and options to preserve their previous
  /// LatexText rendering behavior.
  final Widget Function(
    BuildContext context,
    String content,
    TextStyle? textStyle,
  )?
  legacyBuilder;

  const AxiomAwareTextViewer({
    super.key,
    required this.content,
    this.textStyle,
    this.legacyBuilder,
  });

  AxiomContent? _decodeAxiomContent(String raw) {
    if (raw.trim().isEmpty) {
      return null;
    }

    try {
      final decoded = jsonDecode(raw);

      if (decoded is Map &&
          decoded['_format'] == 'axiomtext' &&
          decoded['_version'] == 1 &&
          decoded['document'] is Map) {
        final document = Map<String, Object?>.from(decoded['document'] as Map);

        return AxiomContent.json(document);
      }
    } catch (_) {
      // Invalid or legacy content is handled by the legacy renderer.
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    if (content.trim().isEmpty) {
      return const SizedBox.shrink();
    }

    final axiomContent = _decodeAxiomContent(content);

    if (axiomContent != null) {
      return YadnabAxiomTextView(
        content: axiomContent,
        style: textStyle,
        selectable: true,
      );
    }

    if (legacyBuilder != null) {
      return legacyBuilder!(context, content, textStyle);
    }

    return ContentTextViewer(content: content, textStyle: textStyle);
  }
}

import 'dart:convert';

/// Utilities for extracting searchable text from AxiomText documents.
class AxiomTextSearchUtils {
  AxiomTextSearchUtils._();

  /// Returns searchable text from an AxiomText v1 wrapper.
  ///
  /// Legacy content and invalid JSON are returned unchanged.
  static String extractSearchableText(String raw) {
    if (raw.trim().isEmpty) return raw;

    try {
      final decoded = jsonDecode(raw);

      if (decoded is! Map ||
          decoded['_format'] != 'axiomtext' ||
          decoded['_version'] != 1 ||
          decoded['document'] is! Map) {
        return raw;
      }
      final document = Map<String, Object?>.from(decoded['document'] as Map);
      final docNode = document['doc'];

      if (docNode is! Map) return raw;

      return _extractNodeText(Map<String, Object?>.from(docNode));
    } on FormatException {
      return raw;
    } on TypeError {
      return raw;
    }
  }

  /// Returns normalized plain text from AxiomText or legacy content.
  ///
  /// Converts line breaks and repeated whitespace into a single space.
  /// LaTeX expressions are preserved.
  static String extractPlainText(String raw) {
    final extracted = extractSearchableText(raw);

    return extracted.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  static String _extractNodeText(Map<String, Object?> node) {
    final type = node['type'];

    if (type == 'text') {
      return node['text']?.toString() ?? '';
    }

    if (type == 'math_inline' || type == 'math_block') {
      final attrs = node['attrs'];
      if (attrs is Map) {
        return attrs['latex']?.toString() ?? '';
      }
      return '';
    }

    if (type == 'hard_break') {
      return '\n';
    }

    final content = node['content'];
    if (content is! List) return '';

    return content.whereType<Map>().map((child) {
      return _extractNodeText(Map<String, Object?>.from(child));
    }).join();
  }
}

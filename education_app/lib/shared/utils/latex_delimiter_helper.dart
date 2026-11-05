/// Helpers for normalizing LaTeX delimiters at rendering boundaries.
String wrapLatexForDisplay(String content) {
  final value = content.trim();

  if (value.isEmpty) {
    return value;
  }

  for (final delimiter in [r'$$$', r'$$', r'$']) {
    if (value.startsWith(delimiter) &&
        value.endsWith(delimiter) &&
        value.length > delimiter.length * 2) {
      return value;
    }
  }

  return r'$$' + value + r'$$';
}


// Removes surrounding LaTeX delimiters before passing content to Math.tex.
String unwrapLatexDelimiters(String content) {
  final value = content.trim();

  if (value.isEmpty) {
    return value;
  }

  for (final delimiter in [r'$$$', r'$$', r'$']) {
    if (value.startsWith(delimiter) &&
        value.endsWith(delimiter) &&
        value.length > delimiter.length * 2) {
      return value
          .substring(delimiter.length, value.length - delimiter.length)
          .trim();
    }
  }

  return value;
}
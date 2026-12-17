import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:pluto_grid/pluto_grid.dart';

String? _selectedPlutoCellText;

/// Custom Ctrl+C action for selectable PlutoGrid cells.
class _CopySelectablePlutoTextAction extends PlutoGridShortcutAction {
  const _CopySelectablePlutoTextAction();

  @override
  void execute({
    required PlutoKeyManagerEvent keyEvent,
    required PlutoGridStateManager stateManager,
  }) {
    final selectedText = _selectedPlutoCellText;

    if (selectedText != null && selectedText.isNotEmpty) {
      Clipboard.setData(ClipboardData(text: selectedText));
      return;
    }

    // Preserve PlutoGrid's default cell-copy behavior.
    const PlutoGridActionCopyValues().execute(
      keyEvent: keyEvent,
      stateManager: stateManager,
    );
  }
}

/// Shared shortcut configuration for selectable PlutoGrid cells.
final selectablePlutoGridShortcut = PlutoGridShortcut(
  actions: {
    ...PlutoGridShortcut.defaultActions,
    LogicalKeySet(LogicalKeyboardKey.control, LogicalKeyboardKey.keyC):
        const _CopySelectablePlutoTextAction(),
  },
);

Widget buildSelectablePlutoCell(
  PlutoColumnRendererContext context, {
  TextStyle? style,
}) {
  final value = context.cell.value?.toString() ?? '';

  final alignment = switch (context.column.textAlign) {
    PlutoColumnTextAlign.start => AlignmentDirectional.centerStart,
    PlutoColumnTextAlign.left => Alignment.centerLeft,
    PlutoColumnTextAlign.center => Alignment.center,
    PlutoColumnTextAlign.right => Alignment.centerRight,
    PlutoColumnTextAlign.end => AlignmentDirectional.centerEnd,
  };

  return Align(
    alignment: alignment,
    child: SelectableText(
      value,
      textDirection: TextDirection.rtl,
      textAlign: context.column.textAlign.value,
      style: style ?? context.stateManager.configuration.style.cellTextStyle,
      maxLines: 1,
      onSelectionChanged: (selection, _) {
        if (selection.isCollapsed ||
            selection.start < 0 ||
            selection.end > value.length) {
          _selectedPlutoCellText = null;
          return;
        }

        _selectedPlutoCellText = value.substring(
          selection.start,
          selection.end,
        );
      },
    ),
  );
}

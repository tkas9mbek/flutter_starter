// Every keyboard edit shares the caret logic; splitting it would scatter one input model.
// ignore_for_file: class_size_warning

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Edits the text field under [field] the way a platform keyboard does, so input formatters see real edits.
///
/// Every edit is applied to the current formatted value and sent whole through `testTextInput.updateEditingValue`,
/// unlike `enterText`, which replaces the text and parks the caret at the end.
class FieldEditor {
  FieldEditor(this.tester, this.field);

  final WidgetTester tester;

  /// The field itself or any widget that contains exactly one [EditableText].
  final Finder field;

  String get text => _value.text;

  TextSelection get selection => _value.selection;

  Finder get _editableFinder => find.descendant(
    of: field,
    matching: find.byType(EditableText),
    matchRoot: true,
  );

  EditableTextState get _editable =>
      tester.state<EditableTextState>(_editableFinder);

  TextEditingValue get _value => _editable.textEditingValue;

  /// A field that never had a caret reports an invalid selection; a keyboard types at the end then.
  TextSelection get _caret => selection.isValid
      ? selection
      : TextSelection.collapsed(offset: text.length);

  /// Taps the field and opens the keyboard; the tap leaves the caret where a real tap would.
  Future<void> focus() async {
    await tester.tap(_editableFinder);
    await tester.showKeyboard(_editableFinder);
    await tester.pump();
  }

  Future<void> setCaret(int offset) async {
    await _ensureFocused();
    await _send(text, TextSelection.collapsed(offset: offset));
  }

  Future<void> select(int start, int end) async {
    await _ensureFocused();
    await _send(text, TextSelection(baseOffset: start, extentOffset: end));
  }

  /// Types [chars] one grapheme at a time, the first one replacing the selection.
  Future<void> type(String chars) async {
    await _ensureFocused();
    for (final char in chars.characters) {
      await _replaceSelection(char);
    }
  }

  /// Inserts [chars] in one edit, replacing the selection.
  Future<void> paste(String chars) async {
    await _ensureFocused();
    await _replaceSelection(chars);
  }

  /// Deletes the selection, else the grapheme before the caret; a no-op at the start.
  Future<void> backspace({int times = 1}) async {
    await _ensureFocused();
    for (var press = 0; press < times; press++) {
      final caret = _caret;

      if (!caret.isCollapsed) {
        await _replaceSelection('');
      } else if (caret.start > 0) {
        final before = text.substring(0, caret.start).characters.last;
        await _replace(caret.start - before.length, caret.start, '');
      }
    }
  }

  /// Deletes the selection, else the grapheme after the caret; a no-op at the end.
  Future<void> deleteForward({int times = 1}) async {
    await _ensureFocused();
    for (var press = 0; press < times; press++) {
      final caret = _caret;

      if (!caret.isCollapsed) {
        await _replaceSelection('');
      } else if (caret.end < text.length) {
        final after = text.substring(caret.end).characters.first;
        await _replace(caret.end, caret.end + after.length, '');
      }
    }
  }

  Future<void> clear() async {
    if (text.isEmpty) {
      return;
    }

    await select(0, text.length);
    await backspace();
  }

  /// Focuses before reading the caret, so an edit lands where the focusing tap left it.
  Future<void> _ensureFocused() async {
    if (!_editable.widget.focusNode.hasFocus) {
      await focus();
    }
  }

  Future<void> _replaceSelection(String replacement) {
    final caret = _caret;

    return _replace(caret.start, caret.end, replacement);
  }

  Future<void> _replace(int start, int end, String replacement) => _send(
    text.replaceRange(start, end, replacement),
    TextSelection.collapsed(offset: start + replacement.length),
  );

  Future<void> _send(String newText, TextSelection newSelection) async {
    tester.testTextInput.updateEditingValue(
      TextEditingValue(text: newText, selection: newSelection),
    );
    await tester.pump();
  }
}

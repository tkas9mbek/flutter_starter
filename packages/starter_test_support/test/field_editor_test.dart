import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:starter_test_support/field_editor.dart';

/// Pumps one digits-only field so every edit goes through a formatter.
Future<FieldEditor> _pumpDigitsField(WidgetTester tester) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: TextField(
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        ),
      ),
    ),
  );

  return FieldEditor(tester, find.byType(TextField));
}

void main() {
  testWidgets('type sends each character through the formatter', (
    tester,
  ) async {
    final editor = await _pumpDigitsField(tester);

    await editor.type('12a3');

    expect(editor.text, '123');
    expect(editor.selection, const TextSelection.collapsed(offset: 3));
  });

  testWidgets('backspace deletes before the caret, no-op at the start', (
    tester,
  ) async {
    final editor = await _pumpDigitsField(tester);
    await editor.type('123');

    await editor.backspace();
    expect(editor.text, '12');

    await editor.setCaret(0);
    await editor.backspace();
    expect(editor.text, '12');
  });

  testWidgets('paste inserts at the caret in one formatted edit', (
    tester,
  ) async {
    final editor = await _pumpDigitsField(tester);
    await editor.type('19');
    await editor.setCaret(1);

    await editor.paste('2x3');

    expect(editor.text, '1239');
  });

  testWidgets('setCaret moves the insertion point for the next type', (
    tester,
  ) async {
    final editor = await _pumpDigitsField(tester);
    await editor.type('15');

    await editor.setCaret(1);
    await editor.type('4');

    expect(editor.text, '145');
    expect(editor.selection, const TextSelection.collapsed(offset: 2));
  });

  testWidgets('select then type replaces the selection; clear empties', (
    tester,
  ) async {
    final editor = await _pumpDigitsField(tester);
    await editor.type('1234');

    await editor.select(1, 3);
    await editor.type('9');
    expect(editor.text, '194');

    await editor.clear();
    expect(editor.text, isEmpty);
  });

  testWidgets('deleteForward deletes after the caret, no-op at the end', (
    tester,
  ) async {
    final editor = await _pumpDigitsField(tester);
    await editor.type('123');

    await editor.deleteForward();
    expect(editor.text, '123');

    await editor.setCaret(0);
    await editor.deleteForward(times: 2);
    expect(editor.text, '3');
  });
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:starter_uikit/theme/app_radii.dart';
import 'package:starter_uikit/theme/theme_provider.dart';
import 'package:starter_uikit/widgets/form/decoration/text_field_visual_state.dart';

/// Clears an [OtpCodeField] from outside (e.g. on resend).
class OtpCodeFieldController {
  _OtpCodeFieldState? _state;

  void clear() => _state?.clearDigits();
}

/// Row of [length] single-digit boxes for entering a one-time code; focus
/// advances on input and retreats on deletion, and [onCompleted] fires once
/// every digit is filled. Clearable externally via [OtpCodeFieldController].
class OtpCodeField extends StatefulWidget {
  const OtpCodeField({
    required this.onCompleted,
    this.length = 4,
    this.hasError = false,
    this.controller,
    this.onChanged,
    super.key,
  });

  final int length;
  final bool hasError;
  final OtpCodeFieldController? controller;
  final ValueChanged<String> onCompleted;

  /// Called with the digits entered so far after every edit, before [onCompleted].
  final ValueChanged<String>? onChanged;

  @override
  State<OtpCodeField> createState() => _OtpCodeFieldState();
}

class _OtpCodeFieldState extends State<OtpCodeField> {
  late List<TextEditingController> _controllers;
  late List<FocusNode> _focusNodes;

  @override
  void initState() {
    super.initState();
    widget.controller?._state = this;
    _createBoxes();
  }

  void _createBoxes() {
    _controllers = List.generate(widget.length, (_) => TextEditingController());
    _focusNodes = List.generate(
      widget.length,
      (index) => FocusNode(onKeyEvent: (_, event) => _onKeyEvent(index, event)),
    );
  }

  void _disposeBoxes() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    for (final node in _focusNodes) {
      node.dispose();
    }
  }

  @override
  void didUpdateWidget(OtpCodeField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != oldWidget.controller) {
      oldWidget.controller?._state = null;
      widget.controller?._state = this;
    }
    if (widget.length != oldWidget.length) {
      _disposeBoxes();
      _createBoxes();
    }
  }

  @override
  void dispose() {
    widget.controller?._state = null;
    _disposeBoxes();
    super.dispose();
  }

  String get _code => _controllers.map((controller) => controller.text).join();

  void clearDigits() {
    for (final controller in _controllers) {
      controller.clear();
    }
    _focusNodes.first.requestFocus();
    widget.onChanged?.call(_code);
  }

  // An empty box gets no onChanged for Backspace, so the key itself moves back.
  KeyEventResult _onKeyEvent(int index, KeyEvent event) {
    final isBackspace =
        event is! KeyUpEvent &&
        event.logicalKey == LogicalKeyboardKey.backspace;

    if (!isBackspace || index == 0 || _controllers[index].text.isNotEmpty) {
      return KeyEventResult.ignored;
    }

    _controllers[index - 1].clear();
    _focusNodes[index - 1].requestFocus();
    widget.onChanged?.call(_code);

    return KeyEventResult.handled;
  }

  void _onDigitChanged(int index, String value) {
    if (value.isEmpty) {
      if (index > 0) {
        _focusNodes[index - 1].requestFocus();
      }
      widget.onChanged?.call(_code);

      return;
    }

    if (value.length == 1) {
      _advanceFrom(index);

      return;
    }

    final caret = _controllers[index].selection.baseOffset;

    // Two characters are a digit typed into a filled box: keep the new one.
    if (value.length == 2 && caret > 0) {
      _controllers[index].text = value[caret - 1];
      _advanceFrom(index);

      return;
    }

    final digits = value.split('').take(widget.length - index).toList();

    for (final (offset, digit) in digits.indexed) {
      _controllers[index + offset].text = digit;
    }

    _advanceFrom(index + digits.length - 1);
  }

  void _advanceFrom(int index) {
    final code = _code;
    widget.onChanged?.call(code);

    if (code.length == widget.length) {
      FocusScope.of(context).unfocus();
      widget.onCompleted(code);

      return;
    }

    if (index < widget.length - 1) {
      _focusNodes[index + 1].requestFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = ThemeProvider.of(context).theme;
    final textStyles = ThemeProvider.of(context).textStyles;
    final radius = BorderRadius.circular(AppRadii.control);

    OutlineInputBorder outline({required bool focused}) => OutlineInputBorder(
      borderRadius: radius,
      borderSide: BorderSide(
        color: TextFieldVisualState.resolve(
          enabled: true,
          focused: focused,
          hasError: widget.hasError,
        ).borderColor(theme),
      ),
    );

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        for (var i = 0; i < widget.length; i++) ...[
          SizedBox(
            width: 48,
            height: 52,
            child: TextField(
              controller: _controllers[i],
              focusNode: _focusNodes[i],
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              style: textStyles.mediumTitle24,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(
                filled: true,
                fillColor: theme.surface,
                border: outline(focused: false),
                enabledBorder: outline(focused: false),
                focusedBorder: outline(focused: true),
              ),
              onChanged: (value) => _onDigitChanged(i, value),
            ),
          ),
        ],
      ],
    );
  }
}

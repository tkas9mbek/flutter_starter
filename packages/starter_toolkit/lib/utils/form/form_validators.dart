import 'package:flutter/material.dart';
import 'package:starter_toolkit/l10n/generated/l10n.dart';

/// Reusable [FormFieldValidator]s with localized default messages.
class FormValidators {
  /// Returns a validator that fails when the value is null, empty, or a
  /// blank string. Empty lists are also rejected.
  static FormFieldValidator<T> required<T>(
    BuildContext context, {
    String? message,
  }) => (value) {
    if (value == null ||
        value.toString().trim().isEmpty ||
        (value is List && value.isEmpty)) {
      return message ?? ToolkitLocalizer.of(context).errorRequiredField;
    }

    return null;
  };

  /// Returns a validator that fails when the trimmed value is non-empty and is not an `http(s)://` URL whose
  /// host has a dot (any script); a port, path, query and fragment are allowed. Empty values pass.
  static FormFieldValidator<T> url<T>(
    BuildContext context, {
    String? message,
  }) => (value) {
    final text = value?.toString().trim() ?? '';

    if (text.isEmpty) {
      return null;
    }

    final urlPattern = RegExp(
      r'^https?://[\p{L}\p{N}-]+(\.[\p{L}\p{N}-]+)+(:\d{1,5})?([/?#].*)?$',
      caseSensitive: false,
      unicode: true,
    );

    if (!urlPattern.hasMatch(text)) {
      return message ?? ToolkitLocalizer.of(context).errorInvalidUrlFormat;
    }

    return null;
  };

  /// Returns a validator that fails when the value is non-empty and does
  /// not look like an email address. Empty values pass — combine with
  /// [required] to forbid them.
  static FormFieldValidator<String> email(
    BuildContext context, {
    String? message,
  }) => (value) {
    if (value == null || value.trim().isEmpty) {
      return null;
    }

    final emailPattern = RegExp(r'^[\w.+-]+@[a-zA-Z0-9-]+(\.[a-zA-Z0-9-]+)+$');

    if (!emailPattern.hasMatch(value.trim())) {
      return message ?? ToolkitLocalizer.of(context).errorInvalidEmailFormat;
    }

    return null;
  };

  /// Returns a validator that fails when the value is shorter than
  /// [minLength] (backend requires at least 6 characters). Empty values
  /// pass — combine with [required] to forbid them.
  static FormFieldValidator<String> passwordMinLength(
    BuildContext context, {
    int minLength = 6,
    String? message,
  }) => (value) {
    if (value == null || value.isEmpty) {
      return null;
    }

    if (value.length < minLength) {
      return message ??
          ToolkitLocalizer.of(context).errorPasswordMinLength(minLength);
    }

    return null;
  };

  /// Returns a validator that strips formatting characters and fails when
  /// the remaining digits do not match [pattern] (e.g. a remote-config
  /// country rule). Empty values pass — combine with [required].
  static FormFieldValidator<String> phonePattern(
    BuildContext context, {
    required String pattern,
    String? message,
  }) => (value) {
    if (value == null || value.trim().isEmpty) {
      return null;
    }

    final digits = value.replaceAll(RegExp('[^0-9]'), '');

    if (!RegExp(pattern).hasMatch(digits)) {
      return message ?? ToolkitLocalizer.of(context).errorInvalidPhoneFormat;
    }

    return null;
  };

  /// Returns a validator that fails when the value holds fewer than 10 or
  /// more than 15 digits (E.164), so masked input such as
  /// `+7 (123) 456-78-90` passes. Empty values pass — combine with [required].
  static FormFieldValidator<String> phone(
    BuildContext context, {
    String? message,
  }) => (value) {
    if (value == null || value.trim().isEmpty) {
      return null;
    }

    final digitCount = value.replaceAll(RegExp('[^0-9]'), '').length;

    if (digitCount < 10 || digitCount > 15) {
      return message ?? ToolkitLocalizer.of(context).errorInvalidPhoneFormat;
    }

    return null;
  };
}

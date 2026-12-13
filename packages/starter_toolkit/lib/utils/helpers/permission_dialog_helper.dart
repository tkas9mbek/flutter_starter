import 'dart:io';

import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

/// Builds a custom rationale dialog and resolves to the user's consent.
typedef PermissionDialogBuilder = Future<bool> Function(BuildContext context);

/// Coordinates platform permission requests with a custom rationale dialog.
/// Android shows the rationale before the OS prompt; iOS goes straight to it, as Apple forbids pre-prompting.
class PermissionDialogHelper {
  /// Shows the camera-permission rationale [dialogBuilder].
  static Future<bool> showCameraPermissionDialog({
    required BuildContext context,
    required PermissionDialogBuilder dialogBuilder,
  }) => _showDialog(context, dialogBuilder);

  /// Shows the location-permission rationale [dialogBuilder].
  static Future<bool> showLocationPermissionDialog({
    required BuildContext context,
    required PermissionDialogBuilder dialogBuilder,
  }) => _showDialog(context, dialogBuilder);

  /// Shows the photos-permission rationale [dialogBuilder].
  static Future<bool> showPhotosPermissionDialog({
    required BuildContext context,
    required PermissionDialogBuilder dialogBuilder,
  }) => _showDialog(context, dialogBuilder);

  /// Requests camera permission, showing the [dialogBuilder] rationale on
  /// Android first. Returns whether the OS ultimately granted access.
  static Future<bool> requestCameraPermissionWithDialog({
    required BuildContext context,
    required PermissionDialogBuilder dialogBuilder,
  }) => _requestWithDialog(Permission.camera, context, dialogBuilder);

  /// Requests photos permission, showing the [dialogBuilder] rationale on
  /// Android first. Limited ("selected photos") access counts as granted.
  static Future<bool> requestPhotosPermissionWithDialog({
    required BuildContext context,
    required PermissionDialogBuilder dialogBuilder,
  }) => _requestWithDialog(
    Permission.photos,
    context,
    dialogBuilder,
    acceptsLimited: true,
  );

  /// Requests location permission, showing the [dialogBuilder] rationale
  /// on Android first. Returns whether the OS ultimately granted access.
  static Future<bool> requestLocationPermissionWithDialog({
    required BuildContext context,
    required PermissionDialogBuilder dialogBuilder,
  }) => _requestWithDialog(Permission.location, context, dialogBuilder);

  static Future<bool> _showDialog(
    BuildContext context,
    PermissionDialogBuilder dialogBuilder,
  ) => context.mounted ? dialogBuilder(context) : Future.value(false);

  static Future<bool> _requestWithDialog(
    Permission permission,
    BuildContext context,
    PermissionDialogBuilder dialogBuilder, {
    bool acceptsLimited = false,
  }) async {
    bool isAllowed(PermissionStatus status) =>
        status.isGranted || (acceptsLimited && status.isLimited);

    final status = await permission.status;

    if (isAllowed(status)) {
      return true;
    }

    if (status.isPermanentlyDenied) {
      return false;
    }

    if (!Platform.isIOS) {
      if (!context.mounted) {
        return false;
      }

      final userConsent = await _showDialog(context, dialogBuilder);

      if (!userConsent) {
        return false;
      }
    }

    return isAllowed(await permission.request());
  }
}

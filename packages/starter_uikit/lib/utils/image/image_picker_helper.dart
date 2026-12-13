import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:starter_uikit/l10n/generated/l10n.dart';
import 'package:starter_uikit/theme/theme_provider.dart';

/// Picks a photo from the camera or the gallery and bakes its EXIF rotation
/// into the pixels, so the image is upright wherever it is shown.
class ImagePickerHelper {
  /// Asks for the source in an action sheet, then picks from it.
  /// Completes with `null` on cancel; a picker error reaches the caller.
  static Future<XFile?> showPickImageDialog(BuildContext context) async {
    final textStyles = ThemeProvider.of(context).textStyles;
    final source = await showCupertinoModalPopup<ImageSource>(
      context: context,
      builder: (BuildContext context) => CupertinoActionSheet(
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.pop(context),
          child: Text(
            UikitLocalizer.of(context).cancellation,
            style: textStyles.mediumTitle20,
          ),
        ),
        actions: <CupertinoActionSheetAction>[
          CupertinoActionSheetAction(
            onPressed: () => Navigator.pop(context, ImageSource.camera),
            child: Text(
              UikitLocalizer.of(context).camera,
              style: textStyles.regularTitle20,
            ),
          ),
          CupertinoActionSheetAction(
            onPressed: () => Navigator.pop(context, ImageSource.gallery),
            child: Text(
              UikitLocalizer.of(context).gallery,
              style: textStyles.regularTitle20,
            ),
          ),
        ],
      ),
    );

    return source == null ? null : pickImage(source: source);
  }

  /// Picks one image from [source], or `null` when the user backs out.
  /// Debug iOS builds use the gallery when [onlyGalleryOnIosDebug] is set.
  static Future<XFile?> pickImage({
    required ImageSource source,
    CameraDevice preferredCameraDevice = CameraDevice.rear,
    int imageQuality = 75,
    double? maxWidth = 480,
    double? maxHeight = 480,
    bool requestFullMetadata = true,
    bool onlyGalleryOnIosDebug = true,
  }) async {
    // The iOS simulator has no camera, so debug builds fall back to the gallery.
    final realSource = kDebugMode && Platform.isIOS && onlyGalleryOnIosDebug
        ? ImageSource.gallery
        : source;

    final image = await ImagePicker().pickImage(
      source: realSource,
      maxWidth: maxWidth,
      maxHeight: maxHeight,
      imageQuality: imageQuality,
      preferredCameraDevice: preferredCameraDevice,
      requestFullMetadata: requestFullMetadata,
    );

    if (image == null) {
      return null;
    }

    final orientedImage = await compute(_fixOrientation, (
      image.path,
      imageQuality,
    ));

    return XFile(orientedImage);
  }

  static Future<String> _fixOrientation((String, int) request) async {
    final (path, quality) = request;
    final file = File(path);
    final capturedImage = img.decodeImage(await file.readAsBytes());
    final orientation = capturedImage?.exif.imageIfd.orientation;
    // Re-encode in the file's own format so its extension still matches.
    final encoder = switch (img.findEncoderForNamedImage(path)) {
      img.JpegEncoder() => img.JpegEncoder(quality: quality),
      final other => other,
    };
    final upright = orientation == null || orientation == 1;

    if (capturedImage == null || encoder == null || upright) {
      return path;
    }

    await file.writeAsBytes(encoder.encode(img.bakeOrientation(capturedImage)));

    return path;
  }
}

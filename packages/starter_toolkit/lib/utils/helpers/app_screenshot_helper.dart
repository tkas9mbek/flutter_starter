import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// Captures PNG screenshots of widgets wrapped in a [RepaintBoundary], addressed by [GlobalKey].
class AppScreenshotHelper {
  /// Captures PNG bytes of the [RepaintBoundary] under [key], or null when it is not mounted.
  /// [pixelRatio] defaults to one read from [context] or the platform.
  Future<Uint8List?> captureScreenshot(
    GlobalKey key, {
    double? pixelRatio,
    BuildContext? context,
  }) async {
    final actualPixelRatio =
        pixelRatio ??
        (context != null
            ? MediaQuery.of(context).devicePixelRatio
            : ui.PlatformDispatcher.instance.views.first.devicePixelRatio);

    final boundary = key.currentContext?.findRenderObject();
    if (boundary is! RenderRepaintBoundary) {
      return null;
    }

    final image = await boundary.toImage(pixelRatio: actualPixelRatio);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();

    return byteData?.buffer.asUint8List();
  }
}

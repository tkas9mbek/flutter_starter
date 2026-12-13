import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:starter_uikit/utils/image/image_picker_helper.dart';

import '../../support/pump_app.dart';

const _channel = MethodChannel('plugins.flutter.io/image_picker');

void _mockPicker(Future<Object?> Function(MethodCall call) handler) =>
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, handler);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() => _mockPicker((_) async => null));

  group('ImagePickerHelper.showPickImageDialog', () {
    Future<Future<XFile?>> openSheet(WidgetTester tester) async {
      late Future<XFile?> result;

      await tester.pumpApp(
        Builder(
          builder: (context) => TextButton(
            onPressed: () =>
                result = ImagePickerHelper.showPickImageDialog(context),
            child: const Text('Open'),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      return result;
    }

    testWidgets('cancel closes the sheet with no image', (tester) async {
      final result = await openSheet(tester);

      await tester.tap(find.text(tester.uikitL10n.cancellation));
      await tester.pumpAndSettle();

      expect(find.text(tester.uikitL10n.camera), findsNothing);
      expect(await result, isNull);
    });

    testWidgets('a picker error closes the sheet and reaches the caller', (
      tester,
    ) async {
      _mockPicker((_) async => throw PlatformException(code: 'denied'));
      final result = await openSheet(tester);
      Object? error;
      result.then<void>((_) {}, onError: (Object e) => error = e).ignore();

      await tester.tap(find.text(tester.uikitL10n.camera));
      await tester.pumpAndSettle();

      expect(find.text(tester.uikitL10n.camera), findsNothing);
      expect(error, isA<PlatformException>());
    });
  });

  group('ImagePickerHelper.pickImage', () {
    late Directory dir;

    setUp(() => dir = Directory.systemTemp.createTempSync('picker_test'));
    tearDown(() => dir.deleteSync(recursive: true));

    test('leaves a picked PNG untouched', () async {
      final file = File('${dir.path}/photo.png')
        ..writeAsBytesSync(img.encodePng(img.Image(width: 2, height: 1)));
      final original = file.readAsBytesSync();
      _mockPicker((_) async => file.path);

      final picked = await ImagePickerHelper.pickImage(
        source: ImageSource.gallery,
      );

      expect(picked?.path, file.path);
      expect(file.readAsBytesSync(), original);
    });

    test('bakes the EXIF orientation into a JPEG', () async {
      final image = img.Image(width: 2, height: 1)
        ..exif.imageIfd.orientation = 6;
      final file = File('${dir.path}/photo.jpg')
        ..writeAsBytesSync(img.encodeJpg(image));
      _mockPicker((_) async => file.path);

      await ImagePickerHelper.pickImage(source: ImageSource.gallery);
      final result = img.decodeJpg(file.readAsBytesSync());

      expect((result?.width, result?.height), (1, 2));
    });
  });
}

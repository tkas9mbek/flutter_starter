import 'package:flutter_test/flutter_test.dart';
import 'package:starter_toolkit/data/exceptions/app_exception.dart';
import 'package:starter_toolkit/utils/helpers/url_launcher_helper.dart';
import 'package:url_launcher/url_launcher.dart';

void main() {
  final launched = <Uri>[];
  var accepts = true;

  setUp(() {
    launched.clear();
    accepts = true;
    UrlLauncherHelper.launcher =
        (uri, {mode = LaunchMode.platformDefault}) async {
          launched.add(uri);

          return accepts;
        };
  });

  tearDown(() => UrlLauncherHelper.launcher = launchUrl);

  test('throws UrlLaunchFailedException when the platform declines', () {
    accepts = false;

    expect(
      UrlLauncherHelper.launchWebUrl('https://example.com'),
      throwsA(isA<UrlLaunchFailedException>()),
    );
  });

  test('throws UrlLaunchFailedException when the platform throws', () {
    UrlLauncherHelper.launcher = (uri, {mode = LaunchMode.platformDefault}) =>
        throw StateError('no handler');

    expect(
      UrlLauncherHelper.launchPhone('+1234567890'),
      throwsA(isA<UrlLaunchFailedException>()),
    );
  });

  test('launchMessenger percent-encodes the message', () async {
    await UrlLauncherHelper.launchMessenger(
      'https://wa.me/',
      '79991234567',
      message: 'Tea & cake #1 + 2',
    );

    expect(launched.single.queryParameters['text'], 'Tea & cake #1 + 2');
    expect(launched.single.path, '/79991234567');
  });
}

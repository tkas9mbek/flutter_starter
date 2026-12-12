import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:starter/features/profile/data/api_profile_data_source.dart';
import 'package:starter_test_support/mock_json_api.dart';
import 'package:starter_test_support/recorded_request.dart';
import 'package:starter_toolkit/data/client/http_method.dart';
import 'package:starter_toolkit/data/exceptions/app_exception.dart';

import '../model/profile_mock_models.dart';

void main() {
  late MockJsonApi api;
  late ApiProfileDataSource dataSource;

  setUp(() {
    api = MockJsonApi(mapErrors: true);
    dataSource = ApiProfileDataSource(api.apiClient);
  });

  group('getUserProfile', () {
    test('GETs /profile and runs the real User.fromJson', () async {
      api.reply('/profile', ProfileMockModels.rawUser);

      final result = await dataSource.getUserProfile();

      expect(result, ProfileMockModels.user);
      expect(result.birthday, DateTime(1990));
      expect(api.requests, [
        isA<RecordedRequest>()
            .having((r) => r.method, 'method', HttpMethod.get)
            .having((r) => r.path, 'path', '/profile'),
      ]);
    });

    test('a server error surfaces as the mapped AppException', () async {
      api.fail('/profile');

      await expectLater(
        dataSource.getUserProfile(),
        throwsA(
          isA<DioException>().having(
            (e) => e.error,
            'error',
            isA<InternalServerErrorException>(),
          ),
        ),
      );
    });
  });
}

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:request_logger/controller/request_logger.dart';
import 'package:request_logger/interceptor/dio_log_interceptor.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:starter/core/connectivity/data/mock/mock_connectivity_data_source.dart';
import 'package:starter/core/connectivity/data/plus_connectivity_data_source.dart';
import 'package:starter/core/connectivity/domain/connectivity_data_source.dart';
import 'package:starter/core/connectivity/domain/connectivity_repository.dart';
import 'package:starter/core/dev_tools/ui/dev_menu/widget/dev_menu_sheet.dart';
import 'package:starter/core/di/app_configurator.dart';
import 'package:starter/core/environment/domain/environment_repository.dart';
import 'package:starter/core/environment/model/app_environment.dart';
import 'package:starter/core/global/global_variables.dart';
import 'package:starter/core/global/instance_names.dart';
import 'package:starter/core/notifications/data/api_push_token_data_source.dart';
import 'package:starter/core/notifications/data/mock/mock_messaging_data_source.dart';
import 'package:starter/core/notifications/data/mock/mock_push_token_data_source.dart';
import 'package:starter/core/notifications/domain/messaging_data_source.dart';
import 'package:starter/core/notifications/domain/push_navigation_resolver.dart';
import 'package:starter/core/notifications/domain/push_notification_repository.dart';
import 'package:starter/core/notifications/domain/push_token_data_source.dart';
import 'package:starter/core/notifications/domain/push_token_repository.dart';
import 'package:starter/core/preferences/domain/settings_repository.dart';
import 'package:starter/core/remote_config/data/mock/mock_remote_config_data_source.dart';
import 'package:starter/core/remote_config/domain/remote_config_data_source.dart';
import 'package:starter/core/remote_config/domain/remote_config_registry.dart';
import 'package:starter/core/remote_config/domain/remote_config_repository.dart';
import 'package:starter/core/remote_config/model/remote_general_settings.dart';
import 'package:starter/core/remote_config/model/remote_phone_codes.dart';
import 'package:starter/core/remote_config/ui/config/bloc/remote_configs_bloc.dart';
import 'package:starter/features/account/domain/profile_repository.dart';
import 'package:starter/features/account/ui/profile/bloc/user_bloc.dart';
import 'package:starter/features/auth/domain/auth_repository.dart';
import 'package:starter/features/auth/ui/login/bloc/login_bloc.dart';
import 'package:starter/features/auth/ui/otp/bloc/otp_bloc.dart';
import 'package:starter/features/auth/ui/register/bloc/registration_bloc.dart';
import 'package:starter/features/note/data/api_note_data_source.dart';
import 'package:starter/features/note/data/device_attachment_picker_data_source.dart';
import 'package:starter/features/note/data/mock/mock_attachment_picker_data_source.dart';
import 'package:starter/features/note/data/mock/mock_note_data_source.dart';
import 'package:starter/features/note/domain/attachment_picker_data_source.dart';
import 'package:starter/features/note/domain/note_data_source.dart';
import 'package:starter/features/note/domain/note_repository.dart';
import 'package:starter/features/note/ui/details/bloc/note_details_bloc.dart';
import 'package:starter/features/note/ui/editor/bloc/link_preview_bloc.dart';
import 'package:starter/features/note/ui/editor/bloc/note_attachments_bloc.dart';
import 'package:starter/features/note/ui/editor/bloc/note_editor_bloc.dart';
import 'package:starter/features/note/ui/feed/bloc/notes_feed_bloc.dart';
import 'package:starter/features/task/domain/task_repository.dart';
import 'package:starter/features/task/ui/calendar/bloc/calendar_bloc.dart';
import 'package:starter/features/task/ui/common/bloc/task_delete_bloc.dart';
import 'package:starter/features/task/ui/create/bloc/task_creation_bloc.dart';
import 'package:starter/features/task/ui/list/bloc/tasks_list_bloc.dart';
import 'package:starter/features/task/ui/search/bloc/tasks_search_bloc.dart';
import 'package:starter_toolkit/data/repository_cache/repository_cache.dart';

void main() {
  setUp(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      ..setMockMethodCallHandler(
        const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
        (call) async => null,
      )
      ..setMockMethodCallHandler(
        const MethodChannel('dev.fluttercommunity.plus/package_info'),
        (call) async => const {
          'appName': 'starter',
          'packageName': 'com.example.starter',
          'version': '1.0.0',
          'buildNumber': '1',
        },
      );

    await sl.reset();
    await AppConfigurator.configure();
  });

  tearDown(() async => sl.reset());

  test('core and feature repositories resolve', () {
    expect(sl<AuthRepository>(), isA<AuthRepository>());
    expect(sl<SettingsRepository>(), isA<SettingsRepository>());
    expect(sl<ProfileRepository>(), isA<ProfileRepository>());
    expect(sl<TaskRepository>(), isA<TaskRepository>());
    expect(sl<NoteRepository>(), isA<NoteRepository>());
    expect(sl<RemoteConfigRepository>(), isA<RemoteConfigRepository>());
    expect(sl<PushNotificationRepository>(), isA<PushNotificationRepository>());
    expect(sl<PushTokenRepository>(), isA<PushTokenRepository>());
    expect(sl<EnvironmentRepository>(), isA<EnvironmentRepository>());
    expect(sl<ConnectivityRepository>(), isA<ConnectivityRepository>());
  });

  test('notification and remote-config services resolve to mock twins', () {
    expect(sl<PushNavigationResolver>(), isA<PushNavigationResolver>());
    expect(sl<MessagingDataSource>(), isA<MockMessagingDataSource>());
    expect(sl<PushTokenDataSource>(), isA<MockPushTokenDataSource>());
    expect(sl<RemoteConfigRegistry>(), isA<RemoteConfigRegistry>());
    expect(sl<RemoteConfigDataSource>(), isA<MockRemoteConfigDataSource>());
    expect(sl<ConnectivityDataSource>(), isA<MockConnectivityDataSource>());
  });

  test('note data source is the mock twin; the cache resolves', () {
    expect(sl<NoteDataSource>(), isA<MockNoteDataSource>());
    expect(
      sl<AttachmentPickerDataSource>(),
      isA<MockAttachmentPickerDataSource>(),
    );
    expect(sl<RepositoryCache>(), isA<RepositoryCache>());
  });

  bool hasRequestLogger(Dio dio) =>
      dio.interceptors.whereType<DioLogInterceptor>().isNotEmpty;

  test('request logger is on both Dio clients when showBanner', () {
    expect(sl<AppEnvironment>().showBanner, isTrue);
    expect(hasRequestLogger(sl<Dio>()), isTrue);
    expect(
      hasRequestLogger(sl<Dio>(instanceName: InstanceNames.unauthorized)),
      isTrue,
    );
  });

  test(
    'the request log settings action opens the dev menu when showBanner',
    () {
      expect(RequestLogger.instance.onSettings, DevMenuSheet.show);
    },
  );

  test('reconfigure re-registers env-dependent modules', () async {
    const qa = AppEnvironment(
      name: 'qa',
      baseApiUrl: 'https://api.qa.test/api/v1',
      baseUrl: 'https://api.qa.test',
      showBanner: false,
      useMock: false,
    );

    await AppConfigurator.reconfigure(qa);

    expect(sl<AppEnvironment>(), qa);
    expect(sl<PushTokenDataSource>(), isA<ApiPushTokenDataSource>());
    expect(sl<ConnectivityDataSource>(), isA<PlusConnectivityDataSource>());
    expect(sl<NoteDataSource>(), isA<ApiNoteDataSource>());
    expect(
      sl<AttachmentPickerDataSource>(),
      isA<DeviceAttachmentPickerDataSource>(),
    );
    expect(sl<NoteRepository>(), isA<NoteRepository>());
    expect(hasRequestLogger(sl<Dio>()), isFalse);
    expect(
      hasRequestLogger(sl<Dio>(instanceName: InstanceNames.unauthorized)),
      isFalse,
    );
    expect(RequestLogger.instance.onSettings, isNull);
  });

  test('reconfigure to the current environment keeps registrations', () async {
    final dio = sl<Dio>();

    await AppConfigurator.reconfigure(sl<AppEnvironment>());

    expect(sl<Dio>(), same(dio));
  });

  test('GetIt-registered blocs resolve', () {
    expect(sl<CalendarBloc>(), isA<CalendarBloc>());
    expect(sl<TasksListBloc>(), isA<TasksListBloc>());
    expect(sl<TasksSearchBloc>(), isA<TasksSearchBloc>());
    expect(sl<TaskCreationBloc>(), isA<TaskCreationBloc>());
    expect(sl<TaskDeleteBloc>(), isA<TaskDeleteBloc>());
    expect(sl<NotesFeedBloc>(), isA<NotesFeedBloc>());
    expect(sl<NoteDetailsBloc>(), isA<NoteDetailsBloc>());
    expect(sl<NoteEditorBloc>(), isA<NoteEditorBloc>());
    expect(sl<LinkPreviewBloc>(), isA<LinkPreviewBloc>());
    expect(sl<NoteAttachmentsBloc>(), isA<NoteAttachmentsBloc>());
    expect(sl<LoginBloc>(), isA<LoginBloc>());
    expect(sl<RegistrationBloc>(), isA<RegistrationBloc>());
    expect(sl<OtpBloc>(), isA<OtpBloc>());
    expect(sl<UserBloc>(), isA<UserBloc>());
    expect(
      sl<RemoteConfigsBloc<RemoteGeneralSettings>>(),
      isA<RemoteConfigsBloc<RemoteGeneralSettings>>(),
    );
    expect(
      sl<RemoteConfigsBloc<RemotePhoneCodes>>(),
      isA<RemoteConfigsBloc<RemotePhoneCodes>>(),
    );
  });
}

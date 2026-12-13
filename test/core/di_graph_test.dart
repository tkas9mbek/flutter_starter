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

    await getIt.reset();
    await AppConfigurator.configure();
  });

  tearDown(() async => getIt.reset());

  test('core and feature repositories resolve', () {
    expect(getIt<AuthRepository>(), isA<AuthRepository>());
    expect(getIt<SettingsRepository>(), isA<SettingsRepository>());
    expect(getIt<ProfileRepository>(), isA<ProfileRepository>());
    expect(getIt<TaskRepository>(), isA<TaskRepository>());
    expect(getIt<NoteRepository>(), isA<NoteRepository>());
    expect(getIt<RemoteConfigRepository>(), isA<RemoteConfigRepository>());
    expect(
      getIt<PushNotificationRepository>(),
      isA<PushNotificationRepository>(),
    );
    expect(getIt<PushTokenRepository>(), isA<PushTokenRepository>());
    expect(getIt<EnvironmentRepository>(), isA<EnvironmentRepository>());
    expect(getIt<ConnectivityRepository>(), isA<ConnectivityRepository>());
  });

  test('notification and remote-config services resolve to mock twins', () {
    expect(getIt<PushNavigationResolver>(), isA<PushNavigationResolver>());
    expect(getIt<MessagingDataSource>(), isA<MockMessagingDataSource>());
    expect(getIt<PushTokenDataSource>(), isA<MockPushTokenDataSource>());
    expect(getIt<RemoteConfigRegistry>(), isA<RemoteConfigRegistry>());
    expect(getIt<RemoteConfigDataSource>(), isA<MockRemoteConfigDataSource>());
    expect(getIt<ConnectivityDataSource>(), isA<MockConnectivityDataSource>());
  });

  test('note data source is the mock twin; the cache resolves', () {
    expect(getIt<NoteDataSource>(), isA<MockNoteDataSource>());
    expect(
      getIt<AttachmentPickerDataSource>(),
      isA<MockAttachmentPickerDataSource>(),
    );
    expect(getIt<RepositoryCache>(), isA<RepositoryCache>());
  });

  bool hasRequestLogger(Dio dio) =>
      dio.interceptors.whereType<DioLogInterceptor>().isNotEmpty;

  test('request logger is on both Dio clients when showBanner', () {
    expect(getIt<AppEnvironment>().showBanner, isTrue);
    expect(hasRequestLogger(getIt<Dio>()), isTrue);
    expect(
      hasRequestLogger(getIt<Dio>(instanceName: InstanceNames.unauthorized)),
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

    expect(getIt<AppEnvironment>(), qa);
    expect(getIt<PushTokenDataSource>(), isA<ApiPushTokenDataSource>());
    expect(getIt<ConnectivityDataSource>(), isA<PlusConnectivityDataSource>());
    expect(getIt<NoteDataSource>(), isA<ApiNoteDataSource>());
    expect(
      getIt<AttachmentPickerDataSource>(),
      isA<DeviceAttachmentPickerDataSource>(),
    );
    expect(getIt<NoteRepository>(), isA<NoteRepository>());
    expect(hasRequestLogger(getIt<Dio>()), isFalse);
    expect(
      hasRequestLogger(getIt<Dio>(instanceName: InstanceNames.unauthorized)),
      isFalse,
    );
    expect(RequestLogger.instance.onSettings, isNull);
  });

  test('reconfigure to the current environment keeps registrations', () async {
    final dio = getIt<Dio>();

    await AppConfigurator.reconfigure(getIt<AppEnvironment>());

    expect(getIt<Dio>(), same(dio));
  });

  test('GetIt-registered blocs resolve', () {
    expect(getIt<CalendarBloc>(), isA<CalendarBloc>());
    expect(getIt<TasksListBloc>(), isA<TasksListBloc>());
    expect(getIt<TasksSearchBloc>(), isA<TasksSearchBloc>());
    expect(getIt<TaskCreationBloc>(), isA<TaskCreationBloc>());
    expect(getIt<TaskDeleteBloc>(), isA<TaskDeleteBloc>());
    expect(getIt<NotesFeedBloc>(), isA<NotesFeedBloc>());
    expect(getIt<NoteDetailsBloc>(), isA<NoteDetailsBloc>());
    expect(getIt<NoteEditorBloc>(), isA<NoteEditorBloc>());
    expect(getIt<LinkPreviewBloc>(), isA<LinkPreviewBloc>());
    expect(getIt<NoteAttachmentsBloc>(), isA<NoteAttachmentsBloc>());
    expect(getIt<LoginBloc>(), isA<LoginBloc>());
    expect(getIt<RegistrationBloc>(), isA<RegistrationBloc>());
    expect(getIt<OtpBloc>(), isA<OtpBloc>());
    expect(getIt<UserBloc>(), isA<UserBloc>());
    expect(
      getIt<RemoteConfigsBloc<RemoteGeneralSettings>>(),
      isA<RemoteConfigsBloc<RemoteGeneralSettings>>(),
    );
    expect(
      getIt<RemoteConfigsBloc<RemotePhoneCodes>>(),
      isA<RemoteConfigsBloc<RemotePhoneCodes>>(),
    );
  });
}

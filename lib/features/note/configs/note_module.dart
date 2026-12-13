import 'package:image_picker/image_picker.dart';
import 'package:starter/core/di/app_module.dart';
import 'package:starter/core/di/mock_or_prod.dart';
import 'package:starter/core/global/global_variables.dart';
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
import 'package:starter_toolkit/data/client/api_client.dart';
import 'package:starter_toolkit/data/mock/mock_network_behavior.dart';
import 'package:starter_toolkit/data/repository_cache/repository_cache.dart';
import 'package:starter_toolkit/data/repository_executor/raw_repository_executor.dart';
import 'package:starter_toolkit/data/repository_executor/repository_executor_extensions.dart';

class NoteModule extends AppModule {
  @override
  bool get requiresReconfiguration => true;

  @override
  List<Unregister> get unregisterCallbacks => [
    unregisterIfRegistered<NotesFeedBloc>,
    unregisterIfRegistered<NoteDetailsBloc>,
    unregisterIfRegistered<NoteEditorBloc>,
    unregisterIfRegistered<LinkPreviewBloc>,
    unregisterIfRegistered<NoteAttachmentsBloc>,
    () => unregisterIfRegistered<NoteRepository>(
      disposingFunction: (repository) => repository.dispose(),
    ),
    unregisterIfRegistered<NoteDataSource>,
    unregisterIfRegistered<AttachmentPickerDataSource>,
  ];

  @override
  void register() {
    getIt
      ..registerLazySingleton<NoteDataSource>(
        mockOrProd(
          mock: () => MockNoteDataSource(getIt<MockNetworkBehavior>()),
          prod: () => ApiNoteDataSource(getIt<ApiClient>()),
        ),
      )
      ..registerLazySingleton<AttachmentPickerDataSource>(
        mockOrProd(
          mock: MockAttachmentPickerDataSource.new,
          prod: () => DeviceAttachmentPickerDataSource(ImagePicker()),
        ),
      )
      ..registerLazySingleton(() {
        final base = const RawRepositoryExecutor().withErrorHandling();

        return NoteRepository(
          readExecutor: base.withRetry(
            maxAttempts: 3,
            retryDelay: const Duration(seconds: 2),
          ),
          writeExecutor: base,
          cache: getIt<RepositoryCache>(),
          dataSource: getIt<NoteDataSource>(),
          attachmentPicker: getIt<AttachmentPickerDataSource>(),
        );
      })
      ..registerFactory(() => NotesFeedBloc(getIt<NoteRepository>()))
      ..registerFactory(() => NoteDetailsBloc(getIt<NoteRepository>()))
      ..registerFactory(() => NoteEditorBloc(getIt<NoteRepository>()))
      ..registerFactory(() => LinkPreviewBloc(getIt<NoteRepository>()))
      ..registerFactory(() => NoteAttachmentsBloc(getIt<NoteRepository>()));
  }
}

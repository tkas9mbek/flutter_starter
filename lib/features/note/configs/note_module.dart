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
    sl.unregisterIfRegistered<NotesFeedBloc>,
    sl.unregisterIfRegistered<NoteDetailsBloc>,
    sl.unregisterIfRegistered<NoteEditorBloc>,
    sl.unregisterIfRegistered<LinkPreviewBloc>,
    sl.unregisterIfRegistered<NoteAttachmentsBloc>,
    sl.unregisterIfRegistered<NoteRepository>,
    sl.unregisterIfRegistered<NoteDataSource>,
    sl.unregisterIfRegistered<AttachmentPickerDataSource>,
  ];

  @override
  void register() {
    sl
      ..registerSingleton<NoteDataSource>(
        mockOrProd(
          mock: () => MockNoteDataSource(sl<MockNetworkBehavior>()),
          prod: () => ApiNoteDataSource(sl<ApiClient>()),
        ),
        lazy: true,
      )
      ..registerSingleton<AttachmentPickerDataSource>(
        mockOrProd(
          mock: MockAttachmentPickerDataSource.new,
          prod: () => DeviceAttachmentPickerDataSource(ImagePicker()),
        ),
        lazy: true,
      )
      ..registerSingleton(
        () {
          final base = const RawRepositoryExecutor().withErrorHandling();

          return NoteRepository(
            readExecutor: base.withRetry(
              maxAttempts: 3,
              retryDelay: const Duration(seconds: 2),
            ),
            writeExecutor: base,
            cache: sl<RepositoryCache>(),
            dataSource: sl<NoteDataSource>(),
            attachmentPicker: sl<AttachmentPickerDataSource>(),
          );
        },
        lazy: true,
        dispose: (repository) => repository.dispose(),
      )
      ..registerFactory(() => NotesFeedBloc(sl<NoteRepository>()))
      ..registerFactory(() => NoteDetailsBloc(sl<NoteRepository>()))
      ..registerFactory(() => NoteEditorBloc(sl<NoteRepository>()))
      ..registerFactory(() => LinkPreviewBloc(sl<NoteRepository>()))
      ..registerFactory(() => NoteAttachmentsBloc(sl<NoteRepository>()));
  }
}

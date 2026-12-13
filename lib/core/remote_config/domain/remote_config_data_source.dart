import 'package:starter/core/remote_config/model/remote_config_entry.dart';

// Resolves a typed config by its model type: `get<RemoteGeneralSettings>()`.
abstract class RemoteConfigDataSource {
  Future<T> get<T extends RemoteConfigEntry>();

  // Fires on Firebase realtime updates; carries no payload, so listeners re-read via get.
  Stream<void> get updates;
}

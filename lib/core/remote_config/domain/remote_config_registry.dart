import 'dart:convert';

import 'package:starter/core/remote_config/model/remote_config_entry.dart';

// The Remote Config key and JSON parser of an entry type, plus the offline default for a missing or empty key.
class RemoteConfigDescriptor<T extends RemoteConfigEntry> {
  const RemoteConfigDescriptor({
    required this.key,
    required this.fromJson,
    required this.defaultValue,
  });

  final String key;
  final T Function(Map<String, dynamic> json) fromJson;
  final T defaultValue;

  Type get type => T;

  // Parses a raw parameter or asset; a JSON list (e.g. phone_code) is wrapped as `items` so fromJson takes a map.
  static Map<String, dynamic> decodeJson(String raw) {
    final decoded = jsonDecode(raw);

    return decoded is List
        ? <String, dynamic>{'items': decoded}
        : decoded as Map<String, dynamic>;
  }

  T decode(String raw) => fromJson(decodeJson(raw));
}

// Descriptors keyed by entry type, so a caller reads any registered config with `get<T>()` without knowing its key.
class RemoteConfigRegistry {
  RemoteConfigRegistry(List<RemoteConfigDescriptor> descriptors)
    : _descriptors = {
        for (final descriptor in descriptors) descriptor.type: descriptor,
      };

  final Map<Type, RemoteConfigDescriptor> _descriptors;

  RemoteConfigDescriptor<T> descriptorFor<T extends RemoteConfigEntry>() {
    final descriptor = _descriptors[T];

    if (descriptor is! RemoteConfigDescriptor<T>) {
      throw StateError('No RemoteConfigDescriptor registered for type $T');
    }

    return descriptor;
  }
}

// Stand-ins for the flutter_bloc widgets and a Freezed 2 state.
class BlocListener<S> {
  const BlocListener({required this.listener});

  final void Function(S state) listener;
}

class BlocBuilder<S> {
  const BlocBuilder({required this.builder});

  final Object Function(S state) builder;
}

class BlocConsumer<S> {
  const BlocConsumer({required this.listener, required this.builder});

  final void Function(S state) listener;
  final Object Function(S state) builder;
}

class LegacyState {
  const LegacyState();

  Object? maybeWhen({required Object Function() orElse}) => orElse();

  Object? mapOrNull() => null;
}

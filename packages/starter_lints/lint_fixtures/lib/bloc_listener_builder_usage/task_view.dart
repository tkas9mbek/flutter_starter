import 'package:starter_lints_fixtures/bloc_listener_builder_usage/bloc_listener.dart';

final listener = BlocListener<LegacyState>(
  listener: (state) {
    if (state.hashCode > 0) {
      // expect_lint: bloc_listener_builder_usage
      state.mapOrNull();
    }
  },
);

final builder = BlocBuilder<LegacyState>(
  // expect_lint: bloc_listener_builder_usage
  builder: (state) => state.maybeWhen(orElse: () => 0)!,
);

final consumer = BlocConsumer<LegacyState>(
  // Good: a pattern match.
  listener: (state) {
    if (state case LegacyState()) {
      return;
    }
  },
  // expect_lint: bloc_listener_builder_usage
  builder: (state) => state.maybeWhen(orElse: () => [1].map((item) => item))!,
);

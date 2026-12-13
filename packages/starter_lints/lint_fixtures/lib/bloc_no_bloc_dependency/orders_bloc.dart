import 'dart:async';

import 'package:bloc/bloc.dart';

import 'package:starter_lints_fixtures/bloc_no_bloc_dependency/auth_cubit.dart';

class OrdersBloc extends Bloc<Object, int> {
  OrdersBloc({
    // expect_lint: bloc_no_bloc_dependency
    required AuthCubit authCubit,
    // Good: a repository is a plain dependency.
    this.repository = const OrdersRepository(),
  }) : super(0) {
    _subscription = authCubit.stream.listen((_) {});
  }

  final OrdersRepository repository;
  late final StreamSubscription<bool> _subscription;

  @override
  Future<void> close() async {
    await _subscription.cancel();

    return super.close();
  }
}

class HistoryBloc extends AppBloc<Object, int> {
  // expect_lint: bloc_no_bloc_dependency
  HistoryBloc(AuthCubit? authCubit) : super(0);

  // expect_lint: bloc_no_bloc_dependency, avoid_mutable_bloc_fields
  AuthCubit? lastAuth;

  // Good: a plain class named like a BLoC is not one.
  final notABloc = const FakeBloc();
}

class FakeBloc {
  const FakeBloc();
}

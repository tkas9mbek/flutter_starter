import 'dart:async' as async;

import 'package:bloc/bloc.dart';

abstract class AppCubit<S> extends Cubit<S> {
  AppCubit(super.initialState);
}

class CartCubit extends AppCubit<int> {
  CartCubit() : super(0);

  // expect_lint: avoid_mutable_bloc_fields
  int _count = 0;

  // expect_lint: avoid_mutable_bloc_fields
  final _items = <String>[];

  // Good: lifecycle infrastructure, also behind an import prefix or in a map.
  async.StreamSubscription<int>? _subscription;
  final _controllers = <String, async.StreamController<int>>{};
  async.Timer? _timer;

  // Good: final and immutable.
  final String currency = 'EUR';

  void touch() {
    _count++;
    _items.add('$_count');
    _subscription = null;
    _timer = null;
    _controllers.clear();
  }
}

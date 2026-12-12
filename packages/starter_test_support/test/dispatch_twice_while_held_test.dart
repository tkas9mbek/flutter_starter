import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:starter_test_support/dispatch_twice_while_held.dart';

/// Records each handler start and holds it on [gate] until it completes.
class _HeldBloc extends Bloc<String, int> {
  _HeldBloc(this.gate) : super(0) {
    on<String>((event, emit) async {
      starts.add(event);
      await gate.future;
      emit(state + 1);
    });
  }

  final Completer<void> gate;
  final List<String> starts = [];
}

void main() => test(
  'adds the event twice before release, then lets both finish',
  () async {
    final gate = Completer<void>();
    final bloc = _HeldBloc(gate);
    addTearDown(bloc.close);
    int? startsAtRelease;

    await dispatchTwiceWhileHeld(bloc, 'submit', () {
      startsAtRelease = bloc.starts.length;
      gate.complete();
    });

    expect(startsAtRelease, 2);
    expect(bloc.state, 2);
  },
);

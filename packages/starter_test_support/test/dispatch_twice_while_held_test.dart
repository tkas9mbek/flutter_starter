import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:starter_test_support/dispatch_twice_while_held.dart';

// Reports each handler start to [onStart] and holds it on [gate] until it completes.
class _HeldBloc extends Bloc<String, int> {
  _HeldBloc(this.gate, this.onStart) : super(0) {
    on<String>((event, emit) async {
      onStart(event);
      await gate.future;

      emit(state + 1);
    });
  }

  final Completer<void> gate;
  final void Function(String event) onStart;
}

void main() => test(
  'adds the event twice before release, then lets both finish',
  () async {
    final gate = Completer<void>();
    final starts = <String>[];
    final bloc = _HeldBloc(gate, starts.add);
    addTearDown(bloc.close);
    int? startsAtRelease;

    await dispatchTwiceWhileHeld(bloc, 'submit', () {
      startsAtRelease = starts.length;
      gate.complete();
    });

    expect(startsAtRelease, 2);
    expect(bloc.state, 2);
  },
);

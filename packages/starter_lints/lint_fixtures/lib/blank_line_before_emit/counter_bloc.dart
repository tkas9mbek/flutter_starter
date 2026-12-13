import 'package:bloc/bloc.dart';

class CounterBloc extends Bloc<int, int> {
  CounterBloc() : super(0) {
    on<int>(_onAdded);
  }

  Future<void> _onAdded(int event, Emitter<int> emit) async {
    // Good: the first statement needs no blank line.
    emit(state);
    final next = state + event;
    // expect_lint: blank_line_before_emit
    emit(next);
    await Future<void>.delayed(Duration.zero);
    // Good: emit.forEach is not an emit call.
    await emit.forEach(const Stream<int>.empty(), onData: (value) => value);

    // Good: separated by a blank line.
    emit(next + 1);
  }
}

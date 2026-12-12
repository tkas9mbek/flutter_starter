import 'package:bloc/bloc.dart';

class OrderRepository {
  Future<int> load() async => 1;
}

class OrderBloc extends Bloc<Object, int> {
  OrderBloc(this._repository) : super(0) {
    // Good: a tear-off and closures that only call one own method.
    on<String>(_onStarted);
    on<int>((event, emit) => _onSelected(event, emit));
    on<double>((event, emit) async {
      await _onReset(event, emit);
    });

    // expect_lint: bloc_inline_event_handler
    on<bool>((event, emit) {
      final cleared = state - state;
      emit(cleared);
    });
    // expect_lint: bloc_inline_event_handler
    on<num>((event, emit) => emit(state + 1));
    // expect_lint: bloc_inline_event_handler
    on<List<int>>((event, emit) => _repository.load());
  }

  final OrderRepository _repository;

  void _onStarted(String event, Emitter<int> emit) => emit(0);

  void _onSelected(int event, Emitter<int> emit) => emit(event);

  Future<void> _onReset(double event, Emitter<int> emit) async => emit(0);
}

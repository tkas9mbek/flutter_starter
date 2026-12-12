// ignore_for_file: bloc_inline_event_handler — proves a reason after the rule name keeps the file-level ignore working

import 'package:bloc/bloc.dart';

class IgnoredOrderBloc extends Bloc<Object, int> {
  IgnoredOrderBloc() : super(0) {
    on<num>((event, emit) => emit(state + 1));
  }
}

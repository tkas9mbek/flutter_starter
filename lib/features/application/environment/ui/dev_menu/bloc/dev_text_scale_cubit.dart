import 'package:bloc/bloc.dart';

/// Text scale factor picked in the dev menu, applied on top of the system
/// size. Kept in memory only, so every launch starts at 1.0.
class DevTextScaleCubit extends Cubit<double> {
  DevTextScaleCubit() : super(1);

  void selected(double factor) => emit(factor);
}

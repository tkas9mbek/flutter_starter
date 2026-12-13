import 'package:bloc/bloc.dart';

// Applied on top of the system size; kept in memory only, so every launch starts at 1.0.
class DevTextScaleCubit extends Cubit<double> {
  DevTextScaleCubit() : super(1);

  void selectFactor(double factor) => emit(factor);
}

import 'package:bloc/bloc.dart';

class AuthCubit extends Cubit<bool> {
  AuthCubit() : super(false);
}

/// A project base class between `Bloc` and the feature BLoC.
abstract class AppBloc<E, S> extends Bloc<E, S> {
  AppBloc(super.initialState);
}

class OrdersRepository {
  const OrdersRepository();
}

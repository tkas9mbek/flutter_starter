import 'package:freezed_annotation/freezed_annotation.dart';

// Good: a @freezed hierarchy and a plain state class.
@freezed
sealed class PaymentState {
  const PaymentState();
}

@freezed
class LoadedPaymentState extends PaymentState {
  const LoadedPaymentState();
}

class PaymentFormState {
  const PaymentFormState(this.amount);

  final int amount;
}

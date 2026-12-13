// expect_lint: no_manual_bloc_hierarchy
sealed class TransferEvent {}

// expect_lint: no_manual_bloc_hierarchy
class StartedTransferEvent extends TransferEvent {}

// expect_lint: no_manual_bloc_hierarchy
abstract class TransferState {}

// expect_lint: no_manual_bloc_hierarchy
class LoadedTransferState implements TransferState {}

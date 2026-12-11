part of 'account_deletion_bloc.dart';

sealed class AccountDeletionState extends Equatable {
  const AccountDeletionState();

  @override
  List<Object?> get props => [];

  @override
  String toString() => '$runtimeType';
}

final class AccountDeletionIdle extends AccountDeletionState {
  const AccountDeletionIdle();
}

final class AccountDeletionInProgress extends AccountDeletionState {
  const AccountDeletionInProgress();
}

final class AccountDeletionRejected extends AccountDeletionState {
  const AccountDeletionRejected();
}

final class AccountDeletionFailed extends AccountDeletionState {
  const AccountDeletionFailed(this.cause);

  final Object cause;

  @override
  List<Object?> get props => [cause];
}

final class AccountDeleted extends AccountDeletionState {
  const AccountDeleted();
}

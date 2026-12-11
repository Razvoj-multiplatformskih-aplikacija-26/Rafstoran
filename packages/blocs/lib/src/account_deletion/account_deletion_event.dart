part of 'account_deletion_bloc.dart';

sealed class AccountDeletionEvent {
  const AccountDeletionEvent();
}

final class AccountDeletionSubmitted extends AccountDeletionEvent {
  const AccountDeletionSubmitted({required this.password});

  final String password;
}

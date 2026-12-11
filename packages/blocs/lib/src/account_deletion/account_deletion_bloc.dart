import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:use_cases/use_cases.dart';

part 'account_deletion_event.dart';
part 'account_deletion_state.dart';

final class AccountDeletionBloc extends Bloc<AccountDeletionEvent, AccountDeletionState> {
  AccountDeletionBloc({required this.deleteAccount}) : super(const AccountDeletionIdle()) {
    on<AccountDeletionSubmitted>((event, emit) async {
      if (state case AccountDeletionInProgress() || AccountDeleted()) return;
      emit(const AccountDeletionInProgress());
      try {
        emit(switch (await deleteAccount(password: event.password)) {
          AccountDeletion.deleted => const AccountDeleted(),
          AccountDeletion.wrongPassword => const AccountDeletionRejected(),
        });
      } on Exception catch (cause) {
        emit(AccountDeletionFailed(cause));
      }
    });
  }

  final DeleteAccount deleteAccount;
}

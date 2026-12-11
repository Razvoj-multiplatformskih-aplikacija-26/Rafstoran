import 'package:blocs/blocs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:ui/ui.dart';

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  final _password = TextEditingController();

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  void _delete() => context.read<AccountDeletionBloc>().add(AccountDeletionSubmitted(password: _password.text));

  void _deleted(BuildContext context) {
    context.read<SessionBloc>().add(const SessionAccountDeleted());
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(accountDeletedMessage)));
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final user = switch (context.read<SessionBloc>().state) {
      SignedIn(:final user) => user,
      _ => null,
    };
    return BlocConsumer<AccountDeletionBloc, AccountDeletionState>(
      listenWhen: (previous, current) => current is AccountDeleted,
      listener: (context, state) => _deleted(context),
      builder: (context, state) {
        final busy = state is AccountDeletionInProgress || state is AccountDeleted;
        return Scaffold(
          appBar: AppBar(title: const Text('Nalog')),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  if (user != null) Text('Prijavljeni ste kao ${user.name}.', style: theme.textTheme.bodyLarge),
                  const SizedBox(height: 32),
                  Semantics(header: true, child: Text('Brisanje naloga', style: theme.textTheme.titleLarge)),
                  const SizedBox(height: 8),
                  const Text(
                    'Brišemo vaše ime, korisničko ime i lozinku. Buduće rezervacije se otkazuju, a prošle ostaju '
                    'u knjizi restorana bez vašeg imena i napomena. Brisanje ne može da se poništi.',
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _password,
                    enabled: !busy,
                    obscureText: true,
                    autofillHints: const [AutofillHints.password],
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _delete(),
                    decoration: InputDecoration(
                      labelText: 'Lozinka',
                      helperText: 'Lozinkom potvrđujete da nalog brišete vi.',
                      errorText: state is AccountDeletionRejected ? 'Lozinka nije tačna.' : null,
                    ),
                  ),
                  if (state case AccountDeletionFailed(:final cause)) ...[
                    const SizedBox(height: 12),
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        'Brisanje nije uspelo. ${failureMessage(cause)}',
                        style: TextStyle(color: theme.colorScheme.error),
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: theme.colorScheme.error,
                      foregroundColor: theme.colorScheme.onError,
                    ),
                    onPressed: busy ? null : _delete,
                    child: busy
                        ? const SizedBox.square(
                            dimension: 20,
                            child: CircularProgressIndicator(strokeWidth: 2, semanticsLabel: 'Brisanje u toku'),
                          )
                        : const Text('Obriši nalog'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

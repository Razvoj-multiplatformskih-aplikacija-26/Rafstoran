import 'package:blocs/blocs.dart';
import 'package:domain/domain.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'dependencies.dart';
import 'models/slot_selection.dart';
import 'screens/account_screen.dart';
import 'screens/home_shell.dart';
import 'screens/my_reservations_screen.dart';
import 'screens/reservation_detail_screen.dart';
import 'screens/reservation_form_screen.dart';
import 'screens/sign_in_screen.dart';
import 'screens/slot_detail_screen.dart';
import 'screens/slots_screen.dart';

GoRouter createRouter() {
  final rootNavigatorKey = GlobalKey<NavigatorState>();
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/',
    routes: [
      GoRoute(path: '/login', builder: (context, state) => const SignInScreen()),
      GoRoute(
        path: '/account',
        redirect: (context, state) => context.read<SessionBloc>().state is SignedIn ? null : '/reservations',
        builder: (context, state) => BlocProvider(
          create: (context) => AccountDeletionBloc(deleteAccount: context.read<AppDependencies>().deleteAccount),
          child: const AccountScreen(),
        ),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => HomeShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/',
                builder: (context, state) => const SlotsScreen(),
                routes: [
                  GoRoute(
                    path: 'slots/:start',
                    parentNavigatorKey: rootNavigatorKey,
                    redirect: (context, state) => state.extra is SlotSelection ? null : '/',
                    builder: (context, state) => SlotDetailScreen(selection: state.extra! as SlotSelection),
                    routes: [
                      GoRoute(
                        path: 'reserve',
                        parentNavigatorKey: rootNavigatorKey,
                        redirect: (context, state) =>
                            state.extra is SlotSelection && context.read<SessionBloc>().state is SignedIn ? null : '/',
                        builder: (context, state) {
                          final selection = state.extra! as SlotSelection;
                          return BlocProvider(
                            create: (context) => ReservationFormBloc(
                              createReservation: context.read<AppDependencies>().createReservation,
                              user: (context.read<SessionBloc>().state as SignedIn).user,
                              slot: selection.availability.slot,
                              partySize: selection.partySize,
                            ),
                            child: ReservationFormScreen(selection: selection),
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/reservations',
                builder: (context, state) => const MyReservationsScreen(),
                routes: [
                  GoRoute(
                    path: ':id',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) => BlocProvider(
                      create: (context) => ReservationShortcutBloc(
                        pinReservationShortcut: context.read<AppDependencies>().pinReservationShortcut,
                      ),
                      child: ReservationDetailScreen(id: ReservationId(state.pathParameters['id']!)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

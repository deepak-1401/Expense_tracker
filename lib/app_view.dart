import 'package:budget_manager/blocs/authentication_bloc/authentication_bloc.dart';
import 'package:budget_manager/blocs/get_expenses_bloc/get_expenses_bloc.dart';
import 'package:budget_manager/blocs/theme_bloc/theme_bloc.dart';
import 'package:budget_manager/screens/add_expense/blocs/create_categoryblocs/create_category_bloc.dart';
import 'package:budget_manager/screens/auth/welcome_screen.dart';
import 'package:budget_manager/screens/home/views/home_screen.dart';
import 'package:budget_manager/theme/app_theme.dart';
import 'package:expense_repository/expense_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MyAppView extends StatefulWidget {
  const MyAppView({super.key});

  @override
  State<MyAppView> createState() => _MyAppViewState();
}

class _MyAppViewState extends State<MyAppView> {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeBloc, ThemeState>(
      builder: (context, themeState) {
        return BlocListener<AuthenticationBloc, AuthenticationState>(
          listenWhen: (previous, current) =>
              previous.status != current.status ||
              previous.user?.uid != current.user?.uid,
          listener: (context, authState) {
            if (authState.status == AuthenticationStatus.unauthenticated) {
              // Clear any pushed routes (e.g. Profile, Change Password, dialogs)
              // so the user returns immediately to the root WelcomeScreen.
              _navigatorKey.currentState?.popUntil((route) => route.isFirst);
            }
          },
          child: MaterialApp(
            navigatorKey: _navigatorKey,
            debugShowCheckedModeBanner: false,
            title: 'Personal Expense Tracker',
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeState is LightThemeState
                ? ThemeMode.light
                : ThemeMode.dark,
            home: BlocBuilder<AuthenticationBloc, AuthenticationState>(
              buildWhen: (previous, current) =>
                  previous.status != current.status ||
                  previous.user?.uid != current.user?.uid,
              builder: (context, authState) {
                if (authState.status == AuthenticationStatus.unknown) {
                  return const Scaffold(
                    body: Center(
                      child: CircularProgressIndicator(),
                    ),
                  );
                }

                if (authState.status == AuthenticationStatus.authenticated &&
                    authState.user != null) {
                  final uid = authState.user!.uid;
                  final expenseRepository = context.read<ExpenseRepository>();

                  // Keying by UID guarantees complete disposal and recreation of
                  // all user-scoped BLoCs, stream subscriptions, and screen state
                  // whenever the signed-in account changes or logs out.
                  return KeyedSubtree(
                    key: ValueKey<String>('auth_scope_$uid'),
                    child: MultiBlocProvider(
                      providers: [
                        BlocProvider(
                          create: (_) => GetExpensesBloc(expenseRepository)
                            ..add(GetExpenses()),
                        ),
                        BlocProvider(
                          create: (_) => CreateCategoryBloc(expenseRepository)
                            ..add(const LoadCategories()),
                        ),
                      ],
                      child: const HomeScreen(),
                    ),
                  );
                }

                return const WelcomeScreen(
                  key: ValueKey<String>('unauthenticated_scope'),
                );
              },
            ),
          ),
        );
      },
    );
  }
}

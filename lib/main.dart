import 'package:budget_manager/app.dart';
import 'package:budget_manager/blocs/currency_bloc/currency_bloc.dart';
import 'package:budget_manager/blocs/theme_bloc/theme_bloc.dart';
import 'package:expense_repository/expense_repository.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:user_repository/user_repository.dart';

import 'simple_bloc_observer.dart';
import 'firebase_options.dart';

Future<
  void
>
main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  final expenseRepository = FirebaseExpenseRepo();
  final userRepository = FirebaseUserRepo();

  Bloc.observer = SimpleBlocObserver();

  runApp(
    MultiRepositoryProvider(
      providers: [
        RepositoryProvider<
          UserRepository
        >(
          create:
              (
                _,
              ) => userRepository,
        ),
        RepositoryProvider<
          ExpenseRepository
        >(
          create:
              (
                _,
              ) => expenseRepository,
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create:
                (
                  _,
                ) => CurrencyBloc()
                  ..add(
                    LoadSavedCurrency(),
                  ),
          ),
          BlocProvider(
            create:
                (
                  _,
                ) => ThemeBloc()
                  ..add(
                    LoadSavedTheme(),
                  ),
          ),
        ],
        child: MyApp(
          userRepository,
        ),
      ),
    ),
  );
}

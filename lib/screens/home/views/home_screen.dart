import 'package:budget_manager/blocs/create_expense_bloc/create_expense_bloc.dart';
import 'package:budget_manager/blocs/get_expenses_bloc/get_expenses_bloc.dart';
import 'package:budget_manager/screens/add_expense/views/add_expense.dart';
import 'package:budget_manager/screens/home/views/main_screen.dart';
import 'package:budget_manager/screens/setting/settings.dart';
import 'package:budget_manager/screens/stats/stats.dart';
import 'package:budget_manager/theme/app_extra_colors.dart';
import 'package:budget_manager/theme/app_theme.dart';
import 'package:expense_repository/expense_repository.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class HomeScreen extends StatefulWidget {
  final int initialIndex;

  const HomeScreen({super.key, this.initialIndex = 0});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late int _index;

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex;
  }

  Widget _buildBody(List<Expense> expenses) {
    switch (_index) {
      case 0:
        return MainScreen(
          expenses,
          onQuickAdd: () => setState(() => _index = 1),
        );
      case 1:
        return BlocProvider(
          create: (ctx) => CreateExpenseBloc(ctx.read<ExpenseRepository>()),
          child: AddExpense(
            onExpenseSaved: () {
              if (mounted) {
                setState(() => _index = 0);
              }
            },
          ),
        );
      case 2:
        return const StatScreen();
      default:
        return const Setting();
    }
  }

  @override
  Widget build(BuildContext context) {
    final extraColors = Theme.of(context).extension<AppExtraColors>()!;
    final colorScheme = Theme.of(context).colorScheme;
    final isWide = MediaQuery.of(context).size.width >= 760;

    return BlocBuilder<GetExpensesBloc, GetExpensesState>(
      builder: (context, state) {
        if (state is GetExpensesFailure) {
          return Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.error_outline_rounded,
                      size: 64,
                      color: extraColors.error,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      state.message,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: extraColors.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      onPressed: () {
                        context.read<GetExpensesBloc>().add(GetExpenses());
                      },
                      icon: const Icon(Icons.refresh),
                      label: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        if (state is! GetExpensesSuccess) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        final body = _buildBody(state.expenses);

        if (isWide) {
          return Scaffold(
            body: Row(
              children: [
                NavigationRail(
                  backgroundColor: extraColors.container,
                  selectedIndex: _index,
                  onDestinationSelected: (value) =>
                      setState(() => _index = value),
                  labelType: NavigationRailLabelType.all,
                  selectedIconTheme: IconThemeData(color: extraColors.purpleText),
                  selectedLabelTextStyle: TextStyle(
                    color: extraColors.purpleText,
                    fontWeight: FontWeight.bold,
                  ),
                  unselectedIconTheme:
                      IconThemeData(color: extraColors.fadeIconColor),
                  unselectedLabelTextStyle:
                      TextStyle(color: extraColors.fadeText),
                  destinations: const [
                    NavigationRailDestination(
                      icon: Icon(CupertinoIcons.home),
                      label: Text('Home'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(CupertinoIcons.add_circled),
                      label: Text('Add'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(CupertinoIcons.graph_square),
                      label: Text('Analytics'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(CupertinoIcons.settings),
                      label: Text('Settings'),
                    ),
                  ],
                ),
                VerticalDivider(
                  width: 1,
                  color: extraColors.border,
                ),
                Expanded(child: body),
              ],
            ),
          );
        }

        return Scaffold(
          floatingActionButton: _index == 0
              ? DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: AppTheme.brandGradient(context),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: colorScheme.primary.withValues(alpha: 0.35),
                        blurRadius: 14,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: FloatingActionButton(
                    elevation: 0,
                    backgroundColor: Colors.transparent,
                    onPressed: () => setState(() => _index = 1),
                    child: Icon(Icons.add, color: AppTheme.onBrandGradient(context), size: 28),
                  ),
                )
              : null,
          bottomNavigationBar: Container(
            decoration: BoxDecoration(
              color: extraColors.container,
              border: Border(top: BorderSide(color: extraColors.border)),
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(24)),
              child: BottomNavigationBar(
                backgroundColor: extraColors.container,
                currentIndex: _index,
                onTap: (value) => setState(() => _index = value),
                type: BottomNavigationBarType.fixed,
                selectedItemColor: extraColors.purpleText,
                unselectedItemColor: extraColors.fadeIconColor,
                showSelectedLabels: true,
                showUnselectedLabels: true,
                items: const [
                  BottomNavigationBarItem(
                    icon: Icon(CupertinoIcons.home),
                    label: 'Home',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(CupertinoIcons.add_circled),
                    label: 'Add',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(CupertinoIcons.graph_square),
                    label: 'Analytics',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(CupertinoIcons.settings),
                    label: 'Settings',
                  ),
                ],
              ),
            ),
          ),
          body: body,
        );
      },
    );
  }
}

import 'package:budget_manager/blocs/currency_bloc/currency_bloc.dart';
import 'package:budget_manager/core/utils/helpers/add_expense_page/color_parser_helper.dart';
import 'package:budget_manager/core/utils/helpers/analytics_page/top_expense_chart/top_expense_chart_helper.dart';
import 'package:budget_manager/core/utils/helpers/shared/currency_formatter.dart';
import 'package:budget_manager/theme/app_extra_colors.dart';
import 'package:expense_repository/expense_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

class CategoryPieChart extends StatelessWidget {
  final List<Expense> transactions;
  final String title;

  const CategoryPieChart({
    super.key,
    required this.transactions,
    this.title = 'Category Breakdown',
  });

  @override
  Widget build(BuildContext context) {
    final extraColors = Theme.of(context).extension<AppExtraColors>()!;
    final currencyState = context.watch<CurrencyBloc>().state;
    final chartData = TopExpenseChartHelper.getCategoryBreakdown(transactions);
    final totalPaise = transactions.fold<int>(0, (s, t) => s + t.amountPaise);
    final total = totalPaise / 100.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: extraColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: extraColors.container,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: extraColors.border),
          ),
          child: chartData.isEmpty || total <= 0
              ? SizedBox(
                  height: 180,
                  child: Center(
                    child: Text(
                      'No category data available for the selected period.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: extraColors.fadeText,
                        fontSize: 13,
                      ),
                    ),
                  ),
                )
              : LayoutBuilder(
                  builder: (context, constraints) {
                    final isNarrow = constraints.maxWidth < 420;
                    final pieWidget = SizedBox(
                      height: 240,
                      child: SfCircularChart(
                        tooltipBehavior: TooltipBehavior(
                          enable: true,
                          builder: (data, _, _, _, _) {
                            final item = data as TopExpenseChartData;
                            final pct = (item.amount / total) * 100;
                            return Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: extraColors.alertDialogBG,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: extraColors.border),
                              ),
                              child: Text(
                                '${item.category}\n${CurrencyFormatter.format(amount: item.amount, symbol: currencyState.symbol, decimalDigits: 2)} (${pct.toStringAsFixed(1)}%)',
                                style: TextStyle(
                                  color: extraColors.textPrimary,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12,
                                ),
                              ),
                            );
                          },
                        ),
                        series: <CircularSeries<TopExpenseChartData, String>>[
                          PieSeries<TopExpenseChartData, String>(
                            dataSource: chartData,
                            xValueMapper: (d, _) => d.category,
                            yValueMapper: (d, _) => d.amount,
                            pointColorMapper: (d, _) =>
                                ColorParserHelper.colorFromString(d.color),
                            dataLabelMapper: (d, _) =>
                                '${((d.amount / total) * 100).toStringAsFixed(0)}%',
                            dataLabelSettings: const DataLabelSettings(
                              isVisible: true,
                              labelPosition: ChartDataLabelPosition.inside,
                              textStyle: TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            radius: '88%',
                          ),
                        ],
                      ),
                    );

                    final legendWidget = Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: chartData.map((item) {
                        final pct = (item.amount / total) * 100;
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 5),
                          child: Row(
                            children: [
                              Container(
                                width: 10,
                                height: 10,
                                decoration: BoxDecoration(
                                  color: ColorParserHelper.colorFromString(
                                    item.color,
                                  ),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  item.category,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: extraColors.textPrimary,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              Text(
                                '${pct.toStringAsFixed(0)}% • ${CurrencyFormatter.format(amount: item.amount, symbol: currencyState.symbol)}',
                                style: TextStyle(
                                  color: extraColors.fadeText,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    );

                    if (isNarrow) {
                      return Column(
                        children: [
                          pieWidget,
                          const SizedBox(height: 8),
                          legendWidget,
                        ],
                      );
                    }

                    return Row(
                      children: [
                        Expanded(flex: 5, child: pieWidget),
                        const SizedBox(width: 16),
                        Expanded(flex: 5, child: legendWidget),
                      ],
                    );
                  },
                ),
        ),
        Divider(
          color: extraColors.border,
          thickness: 1,
          height: 36,
        ),
      ],
    );
  }
}

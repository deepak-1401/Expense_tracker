import 'package:expense_repository/expense_repository.dart';

class PaymentTotalData {
  final String method;
  final double amount;

  PaymentTotalData({
    required this.method,
    required this.amount,
  });
}

class PaymentSplitHelper {
  static List<PaymentTotalData> generatePaymentTotals(
    List<Expense> transactions,
  ) {
    final Map<String, int> paymentTotalsPaise = {};

    for (final tx in transactions) {
      final method = tx.paymentMethod.trim();
      if (method.isEmpty) continue;
      paymentTotalsPaise[method] =
          (paymentTotalsPaise[method] ?? 0) + tx.amountPaise;
    }

    return paymentTotalsPaise.entries
        .map(
          (entry) => PaymentTotalData(
            method: entry.key,
            amount: entry.value / 100.0,
          ),
        )
        .where((data) => data.amount > 0)
        .toList()
      ..sort((a, b) => b.amount.compareTo(a.amount));
  }

  static double calculateTotalAmount(List<Expense> transactions) {
    final totalPaise = transactions.fold<int>(
      0,
      (sum, tx) => sum + tx.amountPaise,
    );
    return totalPaise / 100.0;
  }
}

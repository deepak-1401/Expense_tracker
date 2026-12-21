import 'package:budget_manager/theme/app_extra_colors.dart';
import 'package:budget_manager/theme/app_theme.dart';
import 'package:flutter/material.dart';

class Payment extends StatefulWidget {
  final String? initialMethod;

  const Payment({super.key, this.initialMethod});

  @override
  State<Payment> createState() => _PaymentState();
}

class _PaymentState extends State<Payment> {
  static const List<({String label, IconData icon})> _methods = [
    (label: 'Cash', icon: Icons.account_balance_wallet_outlined),
    (label: 'UPI', icon: Icons.qr_code_2_rounded),
    (label: 'Credit Card', icon: Icons.credit_card),
    (label: 'Debit Card', icon: Icons.payment),
    (label: 'Bank Transfer', icon: Icons.account_balance_outlined),
    (label: 'Other', icon: Icons.more_horiz),
  ];

  late String _selectedPayment;

  @override
  void initState() {
    super.initState();
    _selectedPayment = widget.initialMethod ?? '';
  }

  @override
  Widget build(BuildContext context) {
    final extraColors = Theme.of(context).extension<AppExtraColors>()!;
    final colorScheme = Theme.of(context).colorScheme;

    return AlertDialog(
      backgroundColor: extraColors.alertDialogBG,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(
        'Payment Method',
        style: TextStyle(
          color: colorScheme.primary,
          fontWeight: FontWeight.w700,
        ),
      ),
      content: SizedBox(
        width: 340,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ..._methods.map((method) {
                final isSelected = _selectedPayment == method.label;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Card(
                    elevation: 0,
                    color: isSelected
                        ? colorScheme.primary
                        : extraColors.filledColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(
                        color: isSelected
                            ? colorScheme.primary
                            : extraColors.border,
                      ),
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () {
                        setState(() {
                          _selectedPayment = method.label;
                        });
                      },
                      child: ListTile(
                        leading: Icon(
                          method.icon,
                          color: isSelected
                              ? AppTheme.onBrandGradient(context)
                              : extraColors.iconColor,
                        ),
                        title: Text(
                          method.label,
                          style: TextStyle(
                            color: isSelected
                                ? AppTheme.onBrandGradient(context)
                                : extraColors.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        trailing: isSelected
                            ? Icon(
                                Icons.check_circle,
                                color: AppTheme.onBrandGradient(context),
                              )
                            : null,
                      ),
                    ),
                  ),
                );
              }),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: AppTheme.brandGradient(context),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    onPressed: _selectedPayment.isEmpty
                        ? null
                        : () => Navigator.pop(context, _selectedPayment),
                    child: Text(
                      'Confirm',
                      style: TextStyle(
                        color: AppTheme.onBrandGradient(context),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:budget_manager/blocs/authentication_bloc/authentication_bloc.dart';
import 'package:budget_manager/theme/app_extra_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

void showLogoutDialog(BuildContext context) {
  // Capture the BLoC before opening the dialog so tapping Logout never looks
  // up a provider from a popped/deactivated BuildContext.
  final authBloc = context.read<AuthenticationBloc>();
  final extraColors = Theme.of(context).extension<AppExtraColors>()!;

  showDialog<void>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        backgroundColor: extraColors.alertDialogBG,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Text(
          'Logout?',
          style: TextStyle(
            color: extraColors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          'Are you sure you want to logout from your account?',
          style: TextStyle(
            color: extraColors.fadeText,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
            },
            child: Text(
              'Cancel',
              style: TextStyle(
                color: extraColors.purpleText,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              authBloc.add(const LogOutRequired());
            },
            child: Text(
              'Logout',
              style: TextStyle(
                color: extraColors.error,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      );
    },
  );
}

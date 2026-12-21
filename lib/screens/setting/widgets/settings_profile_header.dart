import 'package:budget_manager/blocs/authentication_bloc/authentication_bloc.dart';
import 'package:budget_manager/theme/app_extra_colors.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SettingsProfileHeader extends StatelessWidget {
  const SettingsProfileHeader({super.key});

  String _cleanText(dynamic value) {
    if (value == null) return '';
    return value.toString().trim();
  }

  @override
  Widget build(BuildContext context) {
    final extraColors = Theme.of(context).extension<AppExtraColors>()!;
    final user = context.select<AuthenticationBloc, dynamic>(
      (bloc) => bloc.state.user,
    );

    if (user == null) {
      return Text(
        'Guest User',
        style: TextStyle(color: extraColors.textPrimary),
      );
    }

    final uid = user.uid as String;

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      key: ValueKey('profile_header_stream_$uid'),
      stream: FirebaseFirestore.instance.collection('users').doc(uid).snapshots(),
      builder: (context, snapshot) {
        final data = snapshot.data?.data();

        final firestoreName = _cleanText(data?['name']);
        final firestoreEmail = _cleanText(data?['email']);
        final authName = _cleanText(user.displayName);
        final authEmail = _cleanText(user.email);

        final displayName = firestoreName.isNotEmpty
            ? firestoreName
            : authName.isNotEmpty
                ? authName
                : 'User';

        final displayEmail = firestoreEmail.isNotEmpty
            ? firestoreEmail
            : authEmail.isNotEmpty
                ? authEmail
                : 'No email';

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              displayName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: extraColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              displayEmail,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: extraColors.fadeText,
                fontSize: 13,
              ),
            ),
          ],
        );
      },
    );
  }
}

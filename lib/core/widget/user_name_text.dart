import 'package:budget_manager/blocs/authentication_bloc/authentication_bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class UserNameText extends StatelessWidget {
  const UserNameText({
    super.key,
    this.style,
    this.fallback = 'User',
  });

  final TextStyle? style;
  final String fallback;

  String _cleanText(dynamic value) {
    if (value == null) return '';
    return value.toString().trim();
  }

  @override
  Widget build(BuildContext context) {
    final user = context.select<AuthenticationBloc, dynamic>(
      (bloc) => bloc.state.user,
    );

    if (user == null) {
      return Text(fallback, style: style);
    }

    final uid = user.uid as String;

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      key: ValueKey('username_stream_$uid'),
      stream: FirebaseFirestore.instance.collection('users').doc(uid).snapshots(),
      builder: (context, snapshot) {
        final data = snapshot.data?.data();
        final firestoreName = _cleanText(data?['name']);
        final authName = _cleanText(user.displayName);

        final displayName = firestoreName.isNotEmpty
            ? firestoreName
            : authName.isNotEmpty
                ? authName
                : fallback;

        return Text(
          displayName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: style,
        );
      },
    );
  }
}

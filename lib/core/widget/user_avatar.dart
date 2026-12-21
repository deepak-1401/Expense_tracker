import 'package:budget_manager/blocs/authentication_bloc/authentication_bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class UserAvatar extends StatelessWidget {
  const UserAvatar({super.key, this.radius = 28});

  final double radius;

  @override
  Widget build(BuildContext context) {
    final user = context.select<AuthenticationBloc, dynamic>(
      (bloc) => bloc.state.user,
    );

    if (user == null) {
      return CircleAvatar(
        radius: radius,
        backgroundImage: const AssetImage('assets/avatar/avatar0.png'),
      );
    }

    final uid = user.uid as String;

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      key: ValueKey('avatar_stream_$uid'),
      stream: FirebaseFirestore.instance.collection('users').doc(uid).snapshots(),
      builder: (context, snapshot) {
        final data = snapshot.data?.data();
        final avatarPath =
            data?['selectedAvatar']?.toString().trim().isNotEmpty == true
                ? data!['selectedAvatar'].toString().trim()
                : 'assets/avatar/avatar0.png';

        return CircleAvatar(
          radius: radius,
          backgroundImage: AssetImage(avatarPath),
        );
      },
    );
  }
}

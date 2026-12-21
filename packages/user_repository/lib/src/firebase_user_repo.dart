import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:user_repository/src/models/models.dart';
import 'package:user_repository/src/user_repo.dart';

class FirebaseUserRepo implements UserRepository {
  final FirebaseAuth _firebaseAuth;
  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get userCollection =>
      _firestore.collection('users');

  FirebaseUserRepo({
    FirebaseAuth? firebaseAuth,
    FirebaseFirestore? firestore,
  })  : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  @override
  Stream<User?> get user {
    return _firebaseAuth.authStateChanges();
  }

  @override
  Future<void> logIn(String email, String password) async {
    try {
      await _firebaseAuth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } catch (e) {
      log('LOGIN ERROR: $e');
      rethrow;
    }
  }

  @override
  Future<MyUser> signUp(MyUser myUser, String password) async {
    try {
      final UserCredential userCredential =
          await _firebaseAuth.createUserWithEmailAndPassword(
        email: myUser.email.trim(),
        password: password,
      );

      final uid = userCredential.user!.uid;
      await userCredential.user?.updateDisplayName(myUser.name.trim());

      return myUser.copyWith(
        userId: uid,
        email: myUser.email.trim(),
        name: myUser.name.trim(),
      );
    } catch (e) {
      log('SIGNUP ERROR: $e');
      rethrow;
    }
  }

  @override
  Future<void> setUserData(MyUser myUser) async {
    try {
      final currentUser = _firebaseAuth.currentUser;
      final uid = currentUser?.uid ?? myUser.userId;
      if (uid.trim().isEmpty) {
        throw StateError('No authenticated user found while saving profile.');
      }

      await userCollection.doc(uid).set(
        {
          'userId': uid,
          'email': (currentUser?.email ?? myUser.email).trim(),
          'name': myUser.name.trim(),
          'age': '',
          'gender': '',
          'occupation': '',
          'selectedAvatar': 'assets/avatar/avatar0.png',
          'createdAt': FieldValue.serverTimestamp(),
          'lastLoginAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
    } catch (e) {
      log('SET USER DATA ERROR: $e');
      rethrow;
    }
  }

  @override
  Future<void> logOut() async {
    // Always sign out of FirebaseAuth first so web/email sessions never wait
    // on or get blocked by Google Sign-In.
    try {
      await _firebaseAuth.signOut();
    } catch (e) {
      log('FIREBASE SIGN OUT ERROR: $e');
      rethrow;
    } finally {
      // On Flutter Web, GoogleSignIn.instance.signOut() can hang indefinitely
      // without throwing if GIS wasn't initialized (e.g. email/password login).
      // Only invoke it on non-web platforms with a timeout safeguard.
      if (!kIsWeb) {
        try {
          await GoogleSignIn.instance
              .signOut()
              .timeout(const Duration(seconds: 3));
        } catch (e) {
          log('GOOGLE SIGN OUT SKIPPED: $e');
        }
      }
    }
  }

  @override
  Future<UserCredential> signInWithGoogle() async {
    await GoogleSignIn.instance.initialize();

    final GoogleSignInAccount googleUser =
        await GoogleSignIn.instance.authenticate();

    final GoogleSignInAuthentication googleAuth = googleUser.authentication;

    final credential = GoogleAuthProvider.credential(
      idToken: googleAuth.idToken,
    );

    final userCredential = await _firebaseAuth.signInWithCredential(credential);
    final user = userCredential.user;

    if (user != null) {
      final userDoc = userCollection.doc(user.uid);
      final docSnapshot = await userDoc.get();

      if (!docSnapshot.exists) {
        await userDoc.set({
          'userId': user.uid,
          'email': user.email ?? '',
          'name': user.displayName ?? '',
          'photoUrl': user.photoURL ?? '',
          'selectedAvatar': 'assets/avatar/avatar0.png',
          'age': '',
          'gender': '',
          'occupation': '',
          'createdAt': FieldValue.serverTimestamp(),
          'lastLoginAt': FieldValue.serverTimestamp(),
        });
      } else {
        await userDoc.set(
          {
            'userId': user.uid,
            'email': user.email ?? '',
            'photoUrl': user.photoURL ?? '',
            'lastLoginAt': FieldValue.serverTimestamp(),
          },
          SetOptions(merge: true),
        );
      }
    }

    return userCredential;
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user == null || user.email == null) {
        throw StateError('No authenticated user found.');
      }

      final credential = EmailAuthProvider.credential(
        email: user.email!,
        password: currentPassword,
      );

      await user.reauthenticateWithCredential(credential);
      await user.updatePassword(newPassword);
    } catch (e) {
      log('CHANGE PASSWORD ERROR: $e');
      rethrow;
    }
  }

  @override
  Future<Map<String, dynamic>?> getUserProfile() async {
    final user = _firebaseAuth.currentUser;
    if (user == null) {
      return null;
    }

    final doc = await userCollection.doc(user.uid).get();
    return doc.data();
  }

  @override
  Future<void> updateUserProfile({
    required String name,
    required String age,
    required String gender,
    required String occupation,
    required String selectedAvatar,
  }) async {
    final user = _firebaseAuth.currentUser;
    if (user == null) {
      throw StateError('No authenticated user found.');
    }

    await userCollection.doc(user.uid).set(
      {
        'userId': user.uid,
        'email': user.email ?? '',
        'name': name.trim(),
        'age': age.trim(),
        'gender': gender.trim(),
        'occupation': occupation.trim(),
        'selectedAvatar': selectedAvatar,
      },
      SetOptions(merge: true),
    );
  }

  @override
  Future<void> resetPassword(String email) async {
    await _firebaseAuth.sendPasswordResetEmail(email: email.trim());
  }
}

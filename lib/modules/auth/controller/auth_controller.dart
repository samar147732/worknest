import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../model/user_model.dart';

class AuthController {
  final FirebaseAuth auth = FirebaseAuth.instance;
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  // Email/Password Login
  Future<UserModel?> login(String email, String password) async {
    try {
      UserCredential cred = await auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      DocumentSnapshot doc =
          await firestore.collection('users').doc(cred.user!.uid).get();

      return UserModel.fromMap(
        doc.data() as Map<String, dynamic>,
        cred.user!.uid,
      );
    } catch (e) {
      debugPrint("Erreur login: $e");
      return null;
    }
  }

  // Email/Password Register
  Future<UserModel?> register(String email, String password, String role) async {
    try {
      UserCredential cred = await auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      await firestore.collection('users').doc(cred.user!.uid).set({
        'email': email,
        'role': role,
        'createdAt': DateTime.now(),
      });

      final doc = await firestore.collection('users').doc(cred.user!.uid).get();
      return UserModel.fromMap(doc.data() as Map<String, dynamic>, cred.user!.uid);
    } catch (e) {
      debugPrint("Erreur register: $e");
      return null;
    }
  }

  // Anonymous Sign-In
  Future<UserModel?> signInAnonymously() async {
    try {
      UserCredential userCredential = await auth.signInAnonymously();

      DocumentReference userDoc =
          firestore.collection('users').doc(userCredential.user!.uid);

      await userDoc.set({
        'role': 'Anonyme',
        'createdAt': DateTime.now(),
      });

      final doc = await userDoc.get();
      return UserModel.fromMap(
          doc.data() as Map<String, dynamic>, userCredential.user!.uid);
    } catch (e) {
      debugPrint("Erreur connexion anonyme: $e");
      return null;
    }
  }

  // Déconnexion
  Future<void> signOut() async {
    await auth.signOut();
  }
}

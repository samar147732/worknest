import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:worknest/modules/auth/view/login_view.dart';
import 'package:worknest/shell/admin_shell.dart';
import 'package:worknest/shell/employee_shell.dart';
import 'package:worknest/shell/manager_shell.dart';

import 'package:firebase_app_check/firebase_app_check.dart';


Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ⚡ Correct intl initialization
  await initializeDateFormatting('fr'); 

  await Firebase.initializeApp();

   await FirebaseAppCheck.instance.activate(
    androidProvider: AndroidProvider.debug, // 🔥 MODE DEBUG
  );


  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          // 🔄 Loading
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          // 🔴 Pas connecté → Login
          if (!snapshot.hasData) {
            return const LoginView();
          }

          final uid = snapshot.data!.uid;

          // 🟢 Connecté → récupérer le rôle
          return FutureBuilder<DocumentSnapshot>(
            future:
                FirebaseFirestore.instance.collection('users').doc(uid).get(),
            builder: (context, snap) {
              if (snap.connectionState == ConnectionState.waiting) {
                return const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                );
              }

              if (snap.hasError) {
                return Scaffold(
                  body: Center(
                      child: Text('Erreur Firestore: ${snap.error}')),
                );
              }

              if (!snap.hasData || !snap.data!.exists) {
                return const Scaffold(
                  body: Center(child: Text('Utilisateur introuvable')),
                );
              }

              final role = snap.data!.get('role');

              if (role == 'admin') {
                return AdminShell(uid: uid);
              } else if (role == 'manager') {
                return ManagerShell(uid: uid);
              } else {
                return EmployeeShell(uid: uid);
              }
            },
          );
        },
      ),
    );
  }
}

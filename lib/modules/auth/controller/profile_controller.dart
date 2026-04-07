import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../model/profile_model.dart';

class ProfileController {
  final ProfileModel model;

  ProfileController(this.model);

  Future<void> logout(BuildContext context) async {
    await FirebaseAuth.instance.signOut();
    Navigator.pushReplacementNamed(context, "/login");
  }
}

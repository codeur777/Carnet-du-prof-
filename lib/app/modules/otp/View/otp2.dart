import 'package:flutter/material.dart';
class Otp2 extends StatelessWidget {
  final String email;
  final String otp;

  const Otp2({super.key, required this.email, required this.otp});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Vérification OTP")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text("Un code a été envoyé à $email"),
            Text("Code OTP (test) : $otp"), // À supprimer ou masquer en prod
            // TODO : Ajoute ici un champ de saisie et bouton pour vérifier
          ],
        ),
      ),
    );
  }
}

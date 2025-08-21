import 'package:flutter/material.dart';
import 'package:carnet_du_prof/databases/db_helper.dart'; // Ajout de DBHelper
import '../../../../utils/colors.dart';
import '../../../components/button_components.dart';
import '../../../components/form_components.dart';
import '../../../components/space.dart';
import '../../../components/text_components.dart';
import '../../changerPassword/View/change_Password.dart';
import '../../login/View/login.dart';
// Page pour réinitialiser le mot de passe

class ForgotPassword extends StatefulWidget {
  const ForgotPassword({super.key});

  @override
  State<ForgotPassword> createState() => _ForgotPasswordState();
}

class _ForgotPasswordState extends State<ForgotPassword> {
  TextEditingController emailController = TextEditingController();
  final DBHelper _dbHelper = DBHelper.instance; // Instance de DBHelper

  // ✅ Fonction pour vérifier l'email dans la base de données locale et rediriger vers ResetPassword
  void sendOtpToUser() async {
    final email = emailController.text.trim();

    if (email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Veuillez entrer une adresse email")),
      );
      return;
    }

    // Étape 1 : Vérifier si l'email existe dans la base de données locale
    final users = await _dbHelper.getWhere('professeur', 'email = ?', [email]);

    if (users.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Cet email n'existe pas dans notre base de données")),
      );
      return;
    }

    // Étape 2 : Rediriger vers la page ResetPassword avec l'email
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SecurityQuestions(email: email),
       // builder: (context) => ResetPassword(email: email),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TextComponents(txt: "Mot de passe oublié", Family: "Bold", txtSize: 25.0, color: Colors.black87, fw: FontWeight.bold),
        backgroundColor: goldColor,
      ),
      body: SingleChildScrollView(
        child: Container(
          color: goldColor,
          height: MediaQuery.of(context).size.height,
          width: MediaQuery.of(context).size.width,
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Column(
            children: [
              /* h(24),
              TextComponents(
                txt: "Mot de passe oublié ?",
                txtSize: 25.0,
                fw: FontWeight.bold,
                textAlign: TextAlign.center,
                Family: "Bold",
              ), */
              h(20),
              TextComponents(
                txt:
                "Ne vous inquiétez pas, nous allons vous aider à réinitialiser votre mot de passe. Entrer votre email associé pour continuer.",
                txtSize: 17.0,
                textAlign: TextAlign.center,
                Family: "Regular",
              ),
              h(30),
              Image.asset("assets/images/forgot.png", scale: 1.5),
              h(30),
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  TextComponents(
                    txt: "Email",
                    txtSize: 17.0,
                    fw: FontWeight.bold,
                    Family: "Bold",
                  ),
                ],
              ),
              FormComponents(
                controller: emailController,
                textInputType: TextInputType.emailAddress,
              ),
              h(20.0),
              InkWell(
                onTap: sendOtpToUser,
                child: ButtonComponent(
                  txtButton: "Continuer",
                  loginColor: mainColor,
                ),
              ),
              h(15.0),
              InkWell(
                onTap: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => const Login()),
                  );
                },
                child: TextComponents(
                  txt: "Revenir à la connexion",
                  txtSize: 17.0,
                  fw: FontWeight.bold,
                  textAlign: TextAlign.center,
                  Family: "Bold",
                  color: Colors.green,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
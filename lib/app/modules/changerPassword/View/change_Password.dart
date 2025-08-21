import 'package:flutter/material.dart';
import 'package:carnet_du_prof/databases/db_helper.dart';
import '../../../../utils/colors.dart';
import '../../../components/button_components.dart';
import '../../../components/form_components.dart';
import '../../../components/space.dart';
import '../../../components/text_components.dart';
import '../../login/View/login.dart';
import '../../otp/View/otp.dart'; // Pour revenir au profil

class SecurityQuestions extends StatefulWidget {
  final String email;

  const SecurityQuestions({super.key, required this.email});

  @override
  State<SecurityQuestions> createState() => _SecurityQuestionsState();
}

class _SecurityQuestionsState extends State<SecurityQuestions> {
  // Les questions sont fixes, donc pas de contrôleurs pour elles
  final String question1 = "Donner le nom du premier copain de votre mère";
  final String question2 = "Donner le nom de votre première école fréquentée";
  final String question3 = "Donner votre nombre de 3 chiffres préféré";
  TextEditingController answer1Controller = TextEditingController();
  TextEditingController answer2Controller = TextEditingController();
  TextEditingController answer3Controller = TextEditingController();

  final DBHelper _dbHelper = DBHelper.instance;

  // Vérifier les réponses et rediriger si elles correspondent
  Future<void> verifySecurityQuestions() async {
    final answer1 = answer1Controller.text.trim();
    final answer2 = answer2Controller.text.trim();
    final answer3 = answer3Controller.text.trim();

    if (answer1.isEmpty || answer2.isEmpty || answer3.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Veuillez remplir tous les champs")),
      );
      return;
    }

    try {
      // Récupérer le professeur_id à partir de l'email
      final users = await _dbHelper.getWhere('professeur', 'email = ?', [widget.email]);
      if (users.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Email non trouvé")),
        );
        return;
      }
      final professeurId = users[0]['id'];

      // Récupérer les réponses stockées dans la table oublie
      final securityData = await _dbHelper.getWhere('oublie', 'professeur_id = ?', [professeurId]);
      if (securityData.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Aucune question de sécurité enregistrée pour cet utilisateur")),
        );
        return;
      }

      final storedAnswer1 = securityData[0]['reponse1'];
      final storedAnswer2 = securityData[0]['reponse2'];
      final storedAnswer3 = securityData[0]['reponse3'];

      // Vérifier si les réponses correspondent
      if (storedAnswer1 == answer1 && storedAnswer2 == answer2 && storedAnswer3 == answer3) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Réponses correctes")),
        );
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ResetPassword(email: widget.email),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Les réponses ne correspondent pas")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Erreur lors de la vérification")),
      );
    }
  }

  @override
  void dispose() {
    answer1Controller.dispose();
    answer2Controller.dispose();
    answer3Controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TextComponents(txt: "Gestion de sécurité", Family: "Bold", txtSize: 25.0, color: Colors.black87, fw: FontWeight.bold),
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
              h(20),
              TextComponents(
                txt: "Répondez aux questions de sécurité pour réinitialiser le mot de passe",
                txtSize: 20.0,
                fw: FontWeight.normal,
                textAlign: TextAlign.center,
                Family: "Regular",
              ),
              h(20),
                  TextComponents(
                    txt: question1,
                    txtSize: 17.0,
                    fw: FontWeight.bold,
                    Family: "Bold",
                    textAlign: TextAlign.center,
                  ),
              FormComponents(
                controller: answer1Controller,
                textInputType: TextInputType.text,
              ),
              h(20),
                  TextComponents(
                    txt: question2,
                    txtSize: 17.0,
                    fw: FontWeight.bold,
                    Family: "Bold",
                  ),
              h(10),
              FormComponents(
                controller: answer2Controller,
                textInputType: TextInputType.text,
              ),
              h(20),
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  TextComponents(
                    txt: question3,
                    txtSize: 17.0,
                    fw: FontWeight.bold,
                    Family: "Bold",
                  ),
                ],
              ),
              FormComponents(
                controller: answer3Controller,
                textInputType: TextInputType.text,
              ),
              h(20),
              InkWell(
                onTap: verifySecurityQuestions,
                child: ButtonComponent(
                  txtButton: "Vérifier",
                  loginColor: mainColor,
                ),
              ),
              h(15),
              InkWell(
                onTap: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => Login()),
                  );
                },
                child: TextComponents(
                  txt: "Retour à la connexion",
                  txtSize: 17.0,
                  fw: FontWeight.bold,
                  textAlign: TextAlign.center,
                  Family: "Bold",
                  color: Colors.green,
                ),
              ) ,
            ],
          )
        ),
      ),
    );
  }
}
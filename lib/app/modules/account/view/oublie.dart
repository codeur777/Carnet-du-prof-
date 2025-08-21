import 'package:flutter/material.dart';
import 'package:carnet_du_prof/databases/db_helper.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../utils/colors.dart';
import '../../../components/button_components.dart';
import '../../../components/form_components.dart';
import '../../../components/space.dart';
import '../../../components/text_components.dart';
import '../../account/view/account.dart';
import 'UpdateOublie.dart'; // Pour revenir au profil

class SecurityQuestions extends StatefulWidget {
  const SecurityQuestions({super.key});

  @override
  State<SecurityQuestions> createState() => _SecurityQuestionsState();
}

class _SecurityQuestionsState extends State<SecurityQuestions> {
  // Les questions sont fixes, donc pas de contrôleurs pour elles
  final String question1 = "Nom du premier copain de votre mère";
  final String question2 = "Nom de votre première école fréquentée";
  final String question3 = "Votre nombre de 3 chiffres préféré";
  TextEditingController answer1Controller = TextEditingController();
  TextEditingController answer2Controller = TextEditingController();
  TextEditingController answer3Controller = TextEditingController();

  final DBHelper _dbHelper = DBHelper.instance;

  // Sauvegarder les réponses de sécurité dans la base de données
  Future<void> saveSecurityQuestions() async {
    final answer1 = answer1Controller.text.trim();
    final answer2 = answer2Controller.text.trim();
    final answer3 = answer3Controller.text.trim();

    if (answer1.isEmpty || answer2.isEmpty || answer3.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Veuillez remplir tous les champs")),
      );
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    final professeurId = prefs.getInt('idUtilisateur');

    if (professeurId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Utilisateur non connecté")),
      );
      return;
    }

    final data = {
      'reponse1': answer1,
      'reponse2': answer2,
      'reponse3': answer3,
      'created_at': DateTime.now().toIso8601String(),
      'updated_at': DateTime.now().toIso8601String(),
      'professeur_id': professeurId,
    };

    await _dbHelper.insert('oublie', data);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Réponses de sécurité enregistrées avec succès")),
    );
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const Account()),
    );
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
    return WillPopScope(
      onWillPop: () async {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const Account()),
        );
        return false; // Empêche la navigation arrière
      },
      child: Scaffold(
        appBar: AppBar(
          title: TextComponents(txt: "Définir les questions de sécurité", Family: "Bold", txtSize: 25.0, color: Colors.black87, fw: FontWeight.bold),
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
                  txt: "Définissez vos réponses aux questions de sécurité pour récupérer votre mot de passe en cas d'oubli.",
                  txtSize: 17.0,
                  textAlign: TextAlign.center,
                  Family: "Regular",
                ),
                h(30),
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    TextComponents(
                      txt: question1,
                      txtSize: 17.0,
                      fw: FontWeight.bold,
                      Family: "Bold",
                    ),
                  ],
                ),
                FormComponents(
                  controller: answer1Controller,
                  textInputType: TextInputType.text,
                ),
                h(20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    TextComponents(
                      txt: question2,
                      txtSize: 17.0,
                      fw: FontWeight.bold,
                      Family: "Bold",
                    ),
                  ],
                ),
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
                  onTap: saveSecurityQuestions,
                  child: ButtonComponent(
                    txtButton: "Enregistrer",
                    loginColor: mainColor,
                  ),
                ),
                h(15),
                InkWell(
                  onTap: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (context) => const Account()),
                    );
                  },
                  child: TextComponents(
                    txt: "Revenir au profil",
                    txtSize: 17.0,
                    fw: FontWeight.bold,
                    textAlign: TextAlign.center,
                    Family: "Bold",
                    color: Colors.green,
                  ),
                ),
                InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => UpdateSecurityQuestions()),
                    );
                  },
                  child: TextComponents(txt: "Mettre à jour les questions de sécurité", txtSize: 20, color: Colors.blue),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
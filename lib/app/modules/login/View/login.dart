import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../databases/db_helper.dart';
import '../../../../utils/colors.dart';
import '../../../components/button_components.dart';
import '../../../components/form_components.dart';
import '../../../components/space.dart';
import '../../../components/text_components.dart';
import '../../forgotPassword/View/ForgotPassword.dart';
import '../../home/View/home.dart';
import '../../inscription/View/inscription.dart';
import '../../acceuil/View/welcome.dart';
import '../../sessionmanage/View/session_manager.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();

  void _seConnecter() async {
    final identifiant = emailController.text.trim();
    final motDePasse = passwordController.text;

    if (identifiant.isEmpty || motDePasse.isEmpty) {
      _afficherMessage("Tous les champs sont obligatoires", false);
      return;
    }

    final utilisateur = await DBHelper.instance.authentifierUtilisateur(identifiant, motDePasse);

    if (utilisateur != null) {
      _afficherMessage("Connexion réussie", true);

      // 🔐 Récupérer les infos à stocker
      final int id = utilisateur['id'];
      final String nom = utilisateur['nom'] ?? '';
      final String prenom = utilisateur['prenom'] ?? '';
      final String email = utilisateur['email'] ?? '';
      final String role = utilisateur['role'] ?? '';
      final String nomComplet = "$prenom $nom";

      // ✅ Stockage dans SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('idUtilisateur', id);
      await prefs.setString('nom', nom);
      await prefs.setString('prenom', prenom);
      await prefs.setString('emailUtilisateur', email);
      await prefs.setString('role', role);
      await prefs.setString('nomUtilisateur', nomComplet);

      // ✅ Charger dans SessionManager
      await SessionManager.loadSession();

      // ⏳ Navigation après un court délai
      Future.delayed(const Duration(seconds: 1), () {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const Welcome()),
        );
      });
    } else {
      _afficherMessage("Identifiant ou mot de passe incorrect", false);
    }
  }


  void _afficherMessage(String message, bool success) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 1),
        content: Text(message),
        backgroundColor: success ? Colors.green : Colors.red,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: Navigator.canPop(context)
            ? IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => Home())
          ),
        )
            : null,
        title: TextComponents(txt: "Se connecter maintenant", fw: FontWeight.bold, txtSize: 25),
        backgroundColor: goldColor,
      ),
      body: WillPopScope(
        onWillPop: () async {
          // Empêche la navigation arrière
          return false;
        },
        child: SingleChildScrollView(
          child: Container(
            color: goldColor,
            padding: EdgeInsets.symmetric(horizontal: 20.0),
            height: MediaQuery.of(context).size.height,
            width: MediaQuery.of(context).size.width,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                h(40),
                TextComponents(txt: "Email/Téléphone", txtSize: 17),
                h(10),
                FormComponents(controller: emailController),
                h(20),
                TextComponents(txt: "Mot de passe", txtSize: 17),
                h(10),
                FormComponents(
                  hide: true,
                  textInputType: TextInputType.visiblePassword,
                  controller: passwordController,
                ),
                h(20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // TextComponents(txt: "Se souvenir de moi", txtSize: 17, color: Colors.grey),
                    InkWell(
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (context) => ForgotPassword()));
                      },
                      child: TextComponents(txt: "Mot de passe oublié ?", txtSize: 17, color: Colors.grey, fw: FontWeight.bold),
                    ),
                  ],
                ),
                h(20),
                InkWell(
                  onTap: _seConnecter,
                  child: ButtonComponent(txtButton: "Se connecter", loginColor: mainColor),
                ),
                h(30.0),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Expanded(child: Divider(color: Colors.black.withOpacity(0.2))),
                    w(20.0),
                    TextComponents(txt: "Nos partenaires", txtSize: 17, color: Colors.black.withOpacity(0.5)),
                    w(20.0),
                    Expanded(child: Divider(color: Colors.black.withOpacity(0.2))),
                  ],
                ),
                h(10.0),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 60.0,
                        decoration: BoxDecoration(
                          border: Border.all(color: mainColor),
                          borderRadius: BorderRadius.circular(10.0),
                        ),
                        child: Center(child: Row(
                          children: [
                            w(30),
                            Image.asset("assets/images/yas.png", height: 50.0, width: 50.0),
                            TextComponents(txt: " Tmoney"),
                          ],
                        )),
                      ),
                    ),
                    w(20.0),
                    Expanded(
                      child: Container(
                        height: 60.0,
                        decoration: BoxDecoration(
                          border: Border.all(color: mainColor),
                          borderRadius: BorderRadius.circular(10.0),
                        ),
                        child: Center(child: Row(
                          children: [
                            w(6),
                            Image.asset("assets/images/nbs.png", height: 40.0, width: 40.0),
                            TextComponents(txt: " N. Brain Factory"),
                          ],
                        )),
                      ),
                    ),
                  ],
                ),
                h(40),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    TextComponents(txt: "Vous n'aviez pas de compte ?", txtSize: 17, fw: FontWeight.bold),
                    InkWell(
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (context) => Inscription()));
                      },
                      child: TextComponents(txt: "S'inscrire", color: mainColor, fw: FontWeight.bold),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

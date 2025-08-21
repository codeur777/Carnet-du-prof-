import 'package:carnet_du_prof/app/modules/login/View/login.dart';
import 'package:flutter/material.dart' ;
import 'package:carnet_du_prof/databases/db_helper.dart';
import '../../../../utils/colors.dart';
import '../../../components/button_components.dart';
import '../../../components/form_components.dart';
import '../../../components/space.dart';
import '../../../components/text_components.dart';

class ResetPassword extends StatefulWidget {
  final String email;

  const ResetPassword({super.key, required this.email});

  @override
  State<ResetPassword> createState() => _ResetPasswordState();
}

class _ResetPasswordState extends State<ResetPassword> {
  TextEditingController newPasswordController = TextEditingController();
  TextEditingController confirmPasswordController = TextEditingController();
  final DBHelper _dbHelper = DBHelper.instance; // Instance de DBHelper

  // Vérifier les champs et mettre à jour le mot de passe
  void _resetPassword() async {
    final newPassword = newPasswordController.text.trim();
    final confirmPassword = confirmPasswordController.text.trim();

    if (newPassword.isEmpty || confirmPassword.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Veuillez remplir tous les champs")),
      );
      return;
    }

    if (newPassword != confirmPassword) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Les mots de passe ne correspondent pas")),
      );
      return;
    }

    if (newPassword.length < 8) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Le mot de passe doit contenir au moins 8 caractères")),
      );
      return;
    }

    try {
      // Mettre à jour le mot de passe dans la table professeur
      final users = await _dbHelper.getWhere('professeur', 'email = ?', [widget.email]);
      if (users.isNotEmpty) {
        final professeurId = users[0]['id'];
        await _dbHelper.update(
          'professeur',
          {'password': newPassword},
          'id = ?',
          [professeurId],
        );
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Mot de passe mis à jour avec succès")),
        );
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_)=>  Login()));// Revenir à la page précédente 
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Email non trouvé")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Erreur lors de la mise à jour")),
      );
    }
  }

  @override
  void dispose() {
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TextComponents(txt: "Réinitialiser le mot de passe", Family: "Bold", txtSize: 25.0, color: Colors.black87, fw: FontWeight.bold),
        backgroundColor: goldColor,
      ),
      body: SingleChildScrollView(
        child: Container(
          color: goldColor,
          height: MediaQuery.of(context).size.height,
          width: MediaQuery.of(context).size.width,
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.lock_reset, size: 250, color: mainColor),
              TextComponents(
                txt: "Entrez un nouveau mot de passe pour ${widget.email}",
                txtSize: 17.0,
                textAlign: TextAlign.center,
                Family: "Regular",
              ),
              h(30),
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  TextComponents(
                    txt: "Nouveau mot de passe",
                    txtSize: 17.0,
                    fw: FontWeight.bold,
                    Family: "Bold",
                  ),
                ],
              ),
              FormComponents(
                controller: newPasswordController,
                textInputType: TextInputType.text,
                hide: true, // Masquer le mot de passe
              ),
              h(20),
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  TextComponents(
                    txt: "Confirmer le mot de passe",
                    txtSize: 17.0,
                    fw: FontWeight.bold,
                    Family: "Bold",
                  ),
                ],
              ),
              FormComponents(
                controller: confirmPasswordController,
                textInputType: TextInputType.text,
                hide: true, // Masquer le mot de passe
              ),
              h(20),
              InkWell(
                onTap: _resetPassword,
                child: ButtonComponent(
                  txtButton: "Continuer",
                  loginColor: mainColor,
                ),
              ),
              h(15),
              InkWell(
                onTap: () {
                  Navigator.pop(context); // Revenir en arrière
                },
                child: TextComponents(
                  txt: "Annuler",
                  txtSize: 17.0,
                  fw: FontWeight.bold,
                  textAlign: TextAlign.center,
                  Family: "Bold",
                  color: Colors.red,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
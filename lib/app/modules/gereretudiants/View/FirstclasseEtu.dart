import 'package:carnet_du_prof/app/modules/gereretudiants/View/Importetudiant.dart';
import 'package:carnet_du_prof/app/modules/gereretudiants/View/ListeEtudiants.dart';
import 'package:flutter/material.dart';

import '../../../../utils/colors.dart';
import '../../../components/button_components.dart';
import '../../../components/space.dart';
import '../../dashbord/View/dashbord.dart';
import 'addetudiant.dart';

class FirstclasseEtu extends StatefulWidget {
  const FirstclasseEtu({super.key});

  @override
  State<FirstclasseEtu> createState() => _FirstclasseState();
}

class _FirstclasseState extends State<FirstclasseEtu> {
  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async => false,
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: const Text("Gérer étudiants"),
          backgroundColor: mainColor,
        ),
        body: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              InkWell(
                onTap: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => AjouterEtudiant()),
                  );
                },
                child: ButtonComponent(txtButton: "➕ Ajouter un étudiant", loginColor: mainColor),
              ),
              h(20),
              InkWell(
                onTap: () {
                  Navigator.pushReplacement(
                    context,
                   MaterialPageRoute(builder: (_) => Importetudiant()),
                  );
                },
                child: ButtonComponent(txtButton: "Importer des listes d'étudiants", loginColor: mainColor),
              ),
              h(20),
              InkWell(
                onTap: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => ListeEtudiants()),
                  );
                },
                child: ButtonComponent(txtButton: "📅 Voir la liste des étudiants", loginColor: mainColor),
              ),
              h(20),
              InkWell(
                onTap: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => Dashbord()),
                  );
                },
                child: ButtonComponent(txtButton: " Retour ", loginColor: loginButtonColor),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


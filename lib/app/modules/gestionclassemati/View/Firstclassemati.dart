import 'package:carnet_du_prof/app/modules/dashbord/View/dashbord.dart';
import 'package:carnet_du_prof/app/modules/gestionclassemati/View/Addclasse.dart';
import 'package:carnet_du_prof/app/modules/gestionclassemati/View/Addecole.dart';
import 'package:carnet_du_prof/app/modules/gestionclassemati/View/Addmatiere.dart';
import 'package:carnet_du_prof/app/modules/gestionclassemati/View/Listclasse.dart';
import 'package:carnet_du_prof/app/modules/gestionclassemati/View/Listecole.dart';
import 'package:carnet_du_prof/app/modules/gestionclassemati/View/Listmatiere.dart';
import 'package:flutter/material.dart';
import '../../../../utils/colors.dart';
import '../../../components/button_components.dart';
import '../../../components/space.dart';

class Firstclassemati extends StatefulWidget {
  const Firstclassemati({super.key});

  @override
  State<Firstclassemati> createState() => _SecondeventState();
}

class _SecondeventState extends State<Firstclassemati> {
  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async => false,
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: const Text("Gestion des classes , écoles et matières"),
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
                    MaterialPageRoute(builder: (_) => AddMatiere()),
                  );
                },
                child: ButtonComponent(txtButton: "➕ Ajouter une matière", loginColor: mainColor),
              ),
              h(20),
              InkWell(
                onTap: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => ListMatiere()),
                  );
                },
                child: ButtonComponent(txtButton: "📋 Voir la liste des matières", loginColor: mainColor),
              ),
              h(20),
              InkWell(
                onTap: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => Addclasse()),
                  );
                },
                child: ButtonComponent(txtButton: "➕ Ajouter une classe", loginColor: mainColor),
              ),
              h(20),
              InkWell(
                onTap: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => Listclasse()),
                  );
                },
                child: ButtonComponent(txtButton: "📋 Voir la liste des classes", loginColor: mainColor),
              ),
              h(20),
              InkWell(
                onTap: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => Addecole()),
                  );
                },
                child: ButtonComponent(txtButton: "➕ Ajouter une école", loginColor: mainColor),
              ),
              h(20),
              InkWell(
                onTap: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => ListeEcole()),
                  );
                },
                child: ButtonComponent(txtButton: "📋 Voir la liste des écoles", loginColor: mainColor),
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

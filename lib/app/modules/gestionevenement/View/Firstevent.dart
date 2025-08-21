import 'package:carnet_du_prof/app/modules/dashbord/View/dashbord.dart';
import 'package:carnet_du_prof/app/modules/gestionevenement/View/Addevent.dart';
import 'package:carnet_du_prof/app/modules/gestionevenement/View/Listevent.dart';
import 'package:carnet_du_prof/app/modules/gestionevenement/View/Listpastevent.dart';
import 'package:flutter/material.dart';
import '../../../../utils/colors.dart';
import '../../../components/button_components.dart';
import '../../../components/space.dart';

class Secondevent extends StatefulWidget {
  const Secondevent({super.key});

  @override
  State<Secondevent> createState() => _SecondeventState();
}

class _SecondeventState extends State<Secondevent> {
  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async => false,
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: const Text("Gestion des Événements"),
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
                    MaterialPageRoute(builder: (_) => Firstevent()),
                  );
                },
                child: ButtonComponent(txtButton: "➕ Ajouter un événement", loginColor: mainColor),
              ),
              h(20),
              InkWell(
                onTap: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => Listevent()),
                  );
                },
                child: ButtonComponent(txtButton: "📋 Voir la liste des événements", loginColor: mainColor),
              ),
              h(20),
              InkWell(
                onTap: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => Listpastevent()),
                  );
                },
                child: ButtonComponent(txtButton: "📅 Voir les événements passés", loginColor: mainColor),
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

import 'package:carnet_du_prof/app/modules/dashbord/View/dashbord.dart';
import 'package:flutter/material.dart';
import '../../../../utils/colors.dart';
import '../../../components/button_components.dart';
import '../../../components/space.dart';
import 'Addemploitemps.dart';
import 'Listemploitemps.dart';
import 'Listpastemploitemps.dart';

class Firstemploitemps extends StatefulWidget {
  const Firstemploitemps({super.key});

  @override
  State<Firstemploitemps> createState() => _SecondeventState();
}

class _SecondeventState extends State<Firstemploitemps> {
  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async => false,
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: const Text("Gestion des emplois du temps"),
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
                    MaterialPageRoute(builder: (_) => Addemploitemps()),
                  );
                },
                child: ButtonComponent(txtButton: "➕ Ajouter un emploi du temps", loginColor: mainColor),
              ),
              h(20),
              InkWell(
                onTap: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => ListeEmploiDuTemps()),
                  );
                },
                child: ButtonComponent(txtButton: "📋 Voir la liste des emplois du temps", loginColor: mainColor),
              ),
              h(20),
              InkWell(
                onTap: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => ListeEmploisPasses()),
                  );
                },
                child: ButtonComponent(txtButton: "📅 Voir les emplois du temps passés", loginColor: mainColor),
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

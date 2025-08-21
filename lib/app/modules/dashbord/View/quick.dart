import 'package:carnet_du_prof/app/components/space.dart';
import 'package:carnet_du_prof/app/modules/account/view/statistiques.dart';
import 'package:carnet_du_prof/app/modules/dashbord/View/dashbord.dart';
import 'package:carnet_du_prof/app/modules/gereretudiants/View/FirstclasseEtu.dart';
import 'package:carnet_du_prof/app/modules/gestionemploitemps/View/Listemploitemps.dart';
import 'package:carnet_du_prof/utils/colors.dart';
import 'package:flutter/material.dart';
import 'package:carnet_du_prof/app/modules/gestionevenement/View/Firstevent.dart';
import 'package:carnet_du_prof/app/modules/gestionemploitemps/View/Firstemploitemps.dart';
import 'package:carnet_du_prof/app/modules/gestionclassemati/View/Firstclassemati.dart';

import '../../../components/button_components.dart';
import 'ListeAppel.dart';
import 'ListeAutopresence.dart';

class Quick extends StatefulWidget {
  const Quick({super.key});

  @override
  State<Quick> createState() => _QuickState();
}

class _QuickState extends State<Quick> {
  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        // Prevent back navigation
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          leading: Navigator.canPop(context)
              ? IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => Dashbord())
            ),
          )
              : null,
          title: const Text("Toutes les actions"),
          centerTitle: true,
          backgroundColor: mainColor,
        ),
        body: Container(

          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.white, mainColor.withOpacity(0.8)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: Column(
            children: [
              /* Container(
                padding: EdgeInsets.all(10.0),
                child: InkWell(
                  onTap: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => const Dashbord()),
                    );
                  },
                  child: ButtonComponent(txtButton: " Retour ", loginColor: loginButtonColor),
                ),
              ), */
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                childAspectRatio: 1.3,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                children: [
                  InkWell(
                    onTap: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => StatistiquesPage()),
                      );
                    },
                    child: _actionCard(Icons.monetization_on, Colors.green, "Voire ses statistiques"),
                  ),
                  InkWell(
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Veuillez cliquer sur l'icône verte pour faire l'appel"),
                          duration: Duration(seconds: 3), // Durée d'affichage du SnackBar
                        ),
                      );
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => ListeEmploiDuTemps()),
                      );
                    },
                    child: _actionCard(Icons.library_books, Colors.grey, "Faire l'appel"),
                  ),
                  InkWell(
                    onTap: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => Secondevent()),
                      );
                    },
                    child: _actionCard(Icons.event, Colors.red, "Gérer un évènement"),
                  ),
                  InkWell(
                    onTap: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => FirstclasseEtu()),
                      );
                    },
                    child: _actionCard(Icons.label_important, Colors.green, "Gérer élèves"),
                  ),
                  InkWell(
                    onTap: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => Firstclassemati()),
                      );
                    },
                    child: _actionCard(Icons.school, Colors.green, "Gérer une école , classe ou matière"),
                  ),
                  InkWell(
                    onTap: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => Firstemploitemps()),
                      );
                    },
                    child: _actionCard(Icons.ten_mp_outlined, Colors.indigo, "Gérer un emploi du temps"),
                  ),
                  InkWell(
                    onTap: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => AutoPresencesPage()),
                      );
                    },
                    child: _actionCard(Icons.class_, Colors.deepPurple, "Voire listes des autoprésences"),
                  ),
                  InkWell(
                    onTap: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => AppelsPage()),
                      );
                    },
                    child: _actionCard(Icons.lock, Colors.deepPurple, "Voire listes des appels éffectués"),
                  ),
              ]
              ),
            ),
               Container(
                padding: EdgeInsets.all(15.0),
                child: InkWell(
                  onTap: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => const Dashbord()),
                    );
                  },
                  child: ButtonComponent(txtButton: " Retour ", loginColor: loginButtonColor),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _actionCard(IconData icon, Color color, String label) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              backgroundColor: color.withOpacity(0.2),
              child: Icon(icon, color: color),
            ),
            h(12),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}

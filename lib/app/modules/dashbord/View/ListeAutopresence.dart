import 'package:carnet_du_prof/app/modules/dashbord/View/quick.dart';
import 'package:carnet_du_prof/databases/db_helper.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../utils/colors.dart';
import '../../../components/space.dart';

class AutoPresencesPage extends StatefulWidget {
  const AutoPresencesPage({super.key});

  @override
  State<AutoPresencesPage> createState() => _AutoPresencesPageState();
}

class _AutoPresencesPageState extends State<AutoPresencesPage> {
  List<Map<String, dynamic>> presences = [];

  @override
  void initState() {
    super.initState();
    _loadPresences();
  }

  Future<void> _loadPresences() async {
    final prefs = await SharedPreferences.getInstance();
    final professeurId = prefs.getInt('idUtilisateur');
    if (professeurId == null) {
      setState(() {
        presences = [];
      });
      return;
    }

    final dbHelper = DBHelper.instance;
    final presencesData = await dbHelper.getWhere(
      'presence_prof',
      'professeur_id = ?',
      [professeurId],
    );
    setState(() {
      presences = presencesData;
    });
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async => false,
      child: Scaffold(
        backgroundColor: goldColor,
        appBar: AppBar(
          backgroundColor: mainColor,
          leading: Navigator.canPop(context)
              ? IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => Quick())
            ),
          )
              : null,
          centerTitle: true,
          title: Text(
            "Mes Auto-Présences",
            style: TextStyle(
              fontSize: 20.0,
              color: Colors.black87,
              fontWeight: FontWeight.bold,
              fontFamily: "Bold",
            ),
            textAlign: TextAlign.center,
          ),
        ),
        body: Column(
          children: [
            h(10),
            Expanded(
              child: presences.isEmpty
                  ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(25.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircleAvatar(
                        radius: 80.0,
                        backgroundColor: homeBg,
                        child: Icon(
                          Icons.access_time,
                          color: mainColor,
                          size: 60.0,
                        ),
                      ),
                      h(20.0),
                      Text(
                        "Aucune présence enregistrée",
                        style: TextStyle(
                          fontSize: 20.0,
                          color: Colors.black87,
                          fontWeight: FontWeight.bold,
                          fontFamily: "Bold",
                        ),
                      ),
                      h(10.0),
                      Text(
                        "Aucune auto-présence n'a été trouvée.",
                        style: TextStyle(
                          fontSize: 16.0,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
              )
                  : ListView.builder(
                padding: const EdgeInsets.all(16.0),
                itemCount: presences.length,
                itemBuilder: (context, index) {
                  final presence = presences[index];
                  final date = presence['date'] ?? 'Date inconnue';
                  final heureArrivee = presence['heure_arrivee'] ?? 'Non spécifiée';
                  final heureDepart = presence['heure_depart'] ?? 'Non spécifiée';

                  return Card(
                    elevation: 2,
                    margin: const EdgeInsets.only(bottom: 10.0),
                    child: ListTile(
                      title: Text(
                        'Présence du $date',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Arrivée: $heureArrivee'),
                          Text('Départ: $heureDepart'),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../databases/db_helper.dart';
import '../../../../utils/colors.dart';
import '../../../components/space.dart';
import 'Firstevent.dart';

class Listpastevent extends StatefulWidget {
  const Listpastevent({super.key});

  @override
  State<Listpastevent> createState() => _ListpasteventState();
}

class _ListpasteventState extends State<Listpastevent> {
  List<Map<String, dynamic>> evenementsPasses = [];

  @override
  void initState() {
    super.initState();
    _chargerEvenementsPasses();
  }

  Future<void> _chargerEvenementsPasses() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    final int? professeurId = prefs.getInt('idUtilisateur');

    if (professeurId == null) {
      return;
    }

    final List<Map<String, dynamic>> tousLesEvenements =
    await DBHelper.instance.getEvenementsByProfesseur(professeurId); // 👈 changer ici

    final maintenant = DateTime.now();

    final List<Map<String, dynamic>> passes = tousLesEvenements.where((event) {
      final dateStr = event['date'];
      final heureFinStr = event['heure_fin'];

      try {
        final dateParts = dateStr.split('-').map(int.parse).toList();
        final heureParts = heureFinStr.split(':').map(int.parse).toList();

        final dateFin = DateTime(
          dateParts[0],
          dateParts[1],
          dateParts[2],
          heureParts[0],
          heureParts[1],
        );

        return dateFin.isBefore(maintenant);
      } catch (e) {
        return false;
      }
    }).toList();

    setState(() {
      evenementsPasses = passes;
    });
  }


  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async => false,
      child: Scaffold(
        appBar: AppBar(
          leading: Navigator.canPop(context)
              ? IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => Secondevent())
            ),
          )
              : null,
          title: const Text('Événements Passés'),
          backgroundColor: mainColor,
        ),
        body: Column(
          children: [
            h(10),
            Expanded(
              child: evenementsPasses.isEmpty
                  ? const Center(child: Text("Aucun événement passé"))
                  : ListView.builder(
                itemCount: evenementsPasses.length,
                itemBuilder: (context, index) {
                  final evt = evenementsPasses[index];
                  return Card(
                    margin:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(12),
                      trailing: const Icon(Icons.event, color: Colors.grey),
                      title: Text(
                        evt['titre'],
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          h(6),
                          Text("📅 ${evt['date']}"),
                          Text("🕒 ${evt['heure_debut']} - ${evt['heure_fin']}"),
                          Text("📘 ${evt['description']}"),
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

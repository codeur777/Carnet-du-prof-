import 'dart:io';
import 'package:carnet_du_prof/app/modules/dashbord/View/quick.dart';
import 'package:carnet_du_prof/databases/db_helper.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:marquee/marquee.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:file_picker/file_picker.dart';
import 'dart:convert'; // Pour utf8.encode
import 'dart:typed_data'; // Pour Uint8List
import '../../../../utils/colors.dart';
import '../../../components/space.dart';

class AppelsPage extends StatefulWidget {
  const AppelsPage({super.key});

  @override
  State<AppelsPage> createState() => _AppelsPageState();
}

class _AppelsPageState extends State<AppelsPage> {
  List<Map<String, dynamic>> appels = [];

  @override
  void initState() {
    super.initState();
    _loadAppels();
  }

  Future<void> _loadAppels() async {
    final prefs = await SharedPreferences.getInstance();
    final professeurId = prefs.getInt('idUtilisateur');
    if (professeurId == null) {
      setState(() {
        appels = [];
      });
      return;
    }

    final dbHelper = DBHelper.instance;
    print('Recherche des emplois pour professeur_id: $professeurId');
    final emplois = await dbHelper.getWhere(
      'emploi_du_temps',
      'professeur_id = ?',
      [professeurId],
    );
    print('Emplois trouvés: $emplois');

    final List<int> emploiIdsFromEmploi = emplois.map((e) => e['id'] as int).toList();
    print('emploiIdsFromEmploi: $emploiIdsFromEmploi');

    final presences = await dbHelper.getWhere(
      'presence_etudiant',
      'professeur_id = ?',
      [professeurId],
    );
    print('Présences trouvées pour professeur_id: $presences');

    final List<Map<String, dynamic>> updatedAppels = [];
    for (var presence in presences) {
      final emploiId = presence['emploi_id'];
      final emploi = await dbHelper.getWhere('emploi_du_temps', 'id = ?', [emploiId]);
      if (emploi.isNotEmpty) {
        final classe = await dbHelper.getWhere('classe', 'id = ?', [emploi[0]['classe_id']]);
        final ecole = await dbHelper.getWhere('ecole', 'id = ?', [emploi[0]['ecole_id']]);

        final updatedPresence = Map<String, dynamic>.from(presence);
        updatedPresence['nom_classe'] = classe.isNotEmpty ? classe[0]['nom'] ?? 'Inconnue' : 'Inconnue';
        updatedPresence['nom_ecole'] = ecole.isNotEmpty ? ecole[0]['nom'] ?? 'Inconnue' : 'Inconnue';
        updatedAppels.add(updatedPresence);
      }
    }

    setState(() {
      appels = updatedAppels;
    });
  }

  Future<void> _exportAppel(int emploiId) async {
    final dbHelper = DBHelper.instance;
    final etudiants = await dbHelper.getWhere(
      'presence_etudiant',
      'emploi_id = ?',
      [emploiId],
    );

    // Récupérer le nom de la classe à partir de la liste appels
    final appel = appels.firstWhere(
          (a) => a['emploi_id'] == emploiId,
      orElse: () => {'nom_classe': 'Classe inconnue'},
    );
    final nomClasse = appel['nom_classe'];

    final List<Map<String, dynamic>> etudiantsList = [];
    for (var etudiantPresence in etudiants) {
      final etudiantId = etudiantPresence['etudiant_id'];
      final etudiant = await dbHelper.getWhere('etudiant', 'id = ?', [etudiantId]);
      if (etudiant.isNotEmpty) {
        etudiantsList.add({
          'nom': etudiant[0]['nom'] ?? 'Inconnu',
          'prenom': etudiant[0]['prenom'] ?? 'Inconnu',
          'sexe': etudiant[0]['sexe'] ?? 'Inconnu',
          'statut': etudiantPresence['statut'] ?? 'Non spécifié',
          'commentaire': etudiantPresence['commentaire'] ?? 'Aucun commentaire',
        });
      }
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Exporter la liste'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextButton(
              onPressed: () async {
                await _exportToPdf(etudiantsList, emploiId, nomClasse);
                Navigator.pop(context);
              },
              child: Text('Exporter en PDF'),
            ),
            TextButton(
              onPressed: () async {
                await _exportToXml(etudiantsList, emploiId, nomClasse);
                Navigator.pop(context);
              },
              child: Text('Exporter en XML'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _exportToPdf(List<Map<String, dynamic>> etudiants, int emploiId, String nomClasse) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text('Liste des Appels',
                  style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 10),
              pw.Text('Classe: $nomClasse',
                  style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 20),
              pw.Table.fromTextArray(
                headers: ['Nom', 'Prénom', 'Sexe', 'Statut', 'Commentaire'],
                data: etudiants.map((e) => [
                  e['nom'],
                  e['prenom'],
                  e['sexe'],
                  e['statut'],
                  e['commentaire'],
                ]).toList(),
                headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                cellStyle: pw.TextStyle(fontSize: 12),
              ),
            ],
          );
        },
      ),
    );

    try {
      final bytes = await pdf.save();

      if (Platform.isAndroid || Platform.isIOS) {
        final filePath = await FilePicker.platform.saveFile(
          dialogTitle: 'Enregistrer le PDF',
          fileName: 'appel_$emploiId.pdf',
          type: FileType.custom,
          allowedExtensions: ['pdf'],
          bytes: bytes,
        );

        if (filePath != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('PDF sauvegardé avec succès')),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Sauvegarde annulée.')),
          );
        }
      } else {
        final filePath = await FilePicker.platform.saveFile(
          dialogTitle: 'Enregistrer le PDF',
          fileName: 'appel_$emploiId.pdf',
          type: FileType.custom,
          allowedExtensions: ['pdf'],
        );

        if (filePath != null) {
          final file = File(filePath);
          await file.writeAsBytes(bytes);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('PDF sauvegardé à : $filePath')),
          );
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur lors de la sauvegarde : $e')),
      );
    }
  }

  Future<void> _exportToXml(List<Map<String, dynamic>> etudiants, int emploiId, String nomClasse) async {
    final StringBuffer xml = StringBuffer('<?xml version="1.0" encoding="UTF-8"?>\n');
    xml.write('<liste_appel>\n');
    xml.write('  <classe>$nomClasse</classe>\n');
    xml.write('  <etudiants>\n');

    for (var etudiant in etudiants) {
      xml.write('    <etudiant>\n');
      xml.write('      <nom>${etudiant['nom']}</nom>\n');
      xml.write('      <prenom>${etudiant['prenom']}</prenom>\n');
      xml.write('      <sexe>${etudiant['sexe']}</sexe>\n');
      xml.write('      <statut>${etudiant['statut']}</statut>\n');
      xml.write('      <commentaire>${etudiant['commentaire']}</commentaire>\n');
      xml.write('    </etudiant>\n');
    }
    xml.write('  </etudiants>\n');
    xml.write('</liste_appel>');

    final xmlString = xml.toString();

    try {
      if (Platform.isAndroid || Platform.isIOS) {
        final bytes = Uint8List.fromList(utf8.encode(xmlString));

        final filePath = await FilePicker.platform.saveFile(
          dialogTitle: 'Enregistrer le XML',
          fileName: 'appel_$emploiId.xml',
          type: FileType.custom,
          allowedExtensions: ['xml'],
          bytes: bytes,
        );

        if (filePath != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('XML sauvegardé avec succès')),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Sauvegarde annulée.')),
          );
        }
      } else {
        final filePath = await FilePicker.platform.saveFile(
          dialogTitle: 'Enregistrer le XML',
          fileName: 'appel_$emploiId.xml',
          type: FileType.custom,
          allowedExtensions: ['xml'],
        );

        if (filePath != null) {
          final file = File(filePath);
          await file.writeAsString(xmlString);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('XML sauvegardé à : $filePath')),
          );
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur lors de la sauvegarde XML : $e')),
      );
    }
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
            onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => Quick())),
          )
              : null,
          centerTitle: true,
          title: Text(
            "Mes Appels",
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
            Container(
              height: 30, // Hauteur fixe nécessaire pour Marquee
              child: Marquee(
                text: "Veuillez cliquer sur un appel pour l'exporter",
                style: TextStyle(
                  fontSize: 20.0,
                  color: Colors.blueGrey,
                  fontWeight: FontWeight.bold,
                  fontFamily: "Bold",
                ),
                scrollAxis: Axis.horizontal,
                crossAxisAlignment: CrossAxisAlignment.center,
                blankSpace: 20.0,
                velocity: 50.0, // Vitesse du défilement
                pauseAfterRound: Duration(seconds: 1),
                startPadding: 10.0,
                accelerationDuration: Duration(seconds: 1),
                accelerationCurve: Curves.linear,
                decelerationDuration: Duration(milliseconds: 500),
                decelerationCurve: Curves.easeOut,
              ),
            ),
            Expanded(
              child: appels.isEmpty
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
                          Icons.group,
                          color: mainColor,
                          size: 60.0,
                        ),
                      ),
                      h(20.0),
                      Text(
                        "Aucun appel enregistré",
                        style: TextStyle(
                          fontSize: 20.0,
                          color: Colors.black87,
                          fontWeight: FontWeight.bold,
                          fontFamily: "Bold",
                        ),
                      ),
                      h(10.0),
                      Text(
                        "Aucun appel n'a été trouvé pour vous.",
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
                itemCount: appels.length,
                itemBuilder: (context, index) {
                  final appel = appels[index];
                  final date = appel['date_presence'] ?? 'Date inconnue';
                  final classe = appel['nom_classe'] ?? 'Inconnue';
                  final ecole = appel['nom_ecole'] ?? 'Inconnue';

                  return Card(
                    elevation: 2,
                    margin: const EdgeInsets.only(bottom: 10.0),
                    child: InkWell(
                      onTap: () => _exportAppel(appel['emploi_id']),
                      child: ListTile(
                        title: Text(
                          'Appel du $date',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Classe: $classe'),
                            Text('École: $ecole'),
                          ],
                        ),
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
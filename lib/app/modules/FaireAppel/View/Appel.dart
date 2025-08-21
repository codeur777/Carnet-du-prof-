import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../databases/db_helper.dart';

class FaireAppelPage extends StatefulWidget {
  final int emploiId;

  const FaireAppelPage({super.key, required this.emploiId});

  @override
  State<FaireAppelPage> createState() => _FaireAppelPageState();
}

class _FaireAppelPageState extends State<FaireAppelPage> {
  final DBHelper _dbHelper = DBHelper.instance;
  List<Map<String, dynamic>> _etudiants = [];
  Map<int, String> _statuts = {}; // Map pour stocker le statut de chaque étudiant
  Map<int, String> _commentaires = {}; // Map pour stocker les commentaires

  @override
  void initState() {
    super.initState();
    _loadEtudiants();
  }

  Future<void> _loadEtudiants() async {
    // Requête pour obtenir les étudiants de la classe associée à emploi_id
    // Supposons que emploi_du_temps contient classe_id
    final emploi = await _dbHelper.getWhere(
      'emploi_du_temps',
      'id = ?',
      [widget.emploiId],
    );
    if (emploi.isNotEmpty) {
      final classeId = emploi[0]['classe_id']; // Ajustez selon votre schéma
      final etudiants = await _dbHelper.getWhere(
        'etudiant',
        'classe_id = ?',
        [classeId],
      );
      setState(() {
        _etudiants = etudiants;
        // Initialiser les statuts et commentaires par défaut
        for (var etudiant in etudiants) {
          _statuts[etudiant['id']] = 'Présent'; // Défaut : Présent
          _commentaires[etudiant['id']] = '';
        }
      });
    }
  }

  Future<void> _sauvegarderAppel() async {
    final prefs = await SharedPreferences.getInstance();
    final idProf = prefs.getInt('idUtilisateur');

    for (var etudiant in _etudiants) {
      await _dbHelper.insert('presence_etudiant', {
        'date_presence': DateTime.now().toIso8601String().split('T')[0], // Date actuelle
        'statut': _statuts[etudiant['id']] ?? 'Présent',
        'commentaire': _commentaires[etudiant['id']] ?? '',
        'professeur_id': idProf,
        'etudiant_id': etudiant['id'],
        'emploi_id': widget.emploiId,
      });
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Appel enregistré avec succès")),
    );
    Navigator.pop(context); // Retour après sauvegarde
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Faire l\'appel'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Expanded(
              child: ListView.builder(
                itemCount: _etudiants.length,
                itemBuilder: (context, index) {
                  final etudiant = _etudiants[index];
                  return Card(
                    child: ListTile(
                      title: Text('${etudiant['nom']} ${etudiant['prenom']}'), // Ajustez les champs selon votre table etudiant
                      subtitle: Row(
                        children: [
                          Expanded(
                            child: DropdownButton<String>(
                              value: _statuts[etudiant['id']],
                              items: ['Présent', 'Absent', 'Retard']
                                  .map<DropdownMenuItem<String>>((String value) {
                                return DropdownMenuItem<String>(
                                  value: value,
                                  child: Text(value),
                                );
                              }).toList(),
                              onChanged: (String? newValue) {
                                setState(() {
                                  _statuts[etudiant['id']] = newValue!;
                                });
                              },
                            ),
                          ),
                          SizedBox(width: 16),
                          Expanded(
                            child: TextField(
                              decoration: InputDecoration(labelText: 'Commentaire'),
                              onChanged: (value) {
                                setState(() {
                                  _commentaires[etudiant['id']] = value;
                                });
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: ElevatedButton(
                onPressed: _sauvegarderAppel,
                child: const Text('Enregistrer l\'appel'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
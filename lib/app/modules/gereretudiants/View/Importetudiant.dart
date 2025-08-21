import 'dart:io';
import 'package:carnet_du_prof/app/modules/gereretudiants/View/FirstclasseEtu.dart';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:csv/csv.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../databases/db_helper.dart';
import '../../../../utils/colors.dart';
import '../../../components/button_components.dart';
import '../../../components/space.dart';

class Importetudiant extends StatefulWidget {
  const Importetudiant({super.key});

  @override
  State<Importetudiant> createState() => _ImportetudiantState();
}

class _ImportetudiantState extends State<Importetudiant> {
  bool _isLoading = false;
  List<Map<String, dynamic>> _ecoles = [];
  List<Map<String, dynamic>> _classes = [];
  int? _selectedEcoleId;
  int? _selectedClasseId;

  @override
  void initState() {
    super.initState();
    _chargerEcoles();
  }

  Future<void> _chargerEcoles() async {
    final prefs = await SharedPreferences.getInstance();
    final idUtilisateur = prefs.getInt('idUtilisateur') ?? 0;
    final ecoles = await DBHelper.instance.getWhere('ecole', 'professeur_id = ?', [idUtilisateur]);
    setState(() {
      _ecoles = ecoles;
    });
  }

  Future<void> _chargerClassesPourEcole(int ecoleId) async {
    final prefs = await SharedPreferences.getInstance();
    final idUtilisateur = prefs.getInt('idUtilisateur') ?? 0;
    final classes = await DBHelper.instance.rawQuery('''
      SELECT * FROM classe
      WHERE ecole_id = ? AND professeur_id = ?
    ''', [ecoleId, idUtilisateur]);
    setState(() {
      _classes = classes;
      _selectedClasseId = null;
    });
  }

  Future<int?> _getEcoleIdFromClasseId(int? classeId) async {
    if (classeId == null) return null;
    final classe = await DBHelper.instance.getWhere('classe', 'id = ?', [classeId]);
    return classe.isNotEmpty ? classe[0]['ecole_id'] as int? : null;
  }

  Future<bool> _isMatriculeUnique(String matricule, int? ecoleId) async {
    if (ecoleId == null) return false;
    final prefs = await SharedPreferences.getInstance();
    final idUtilisateur = prefs.getInt('idUtilisateur') ?? 0;
    final etudiants = await DBHelper.instance.rawQuery('''
    SELECT e.* 
    FROM etudiant e
    JOIN classe c ON e.classe_id = c.id
    WHERE e.matricule = ? AND c.ecole_id = ?
  ''', [matricule, ecoleId]);
    return etudiants.isEmpty;
  }

  Future<void> importerEtudiantsDepuisCSV() async {
    if (_selectedClasseId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Veuillez sélectionner une classe.")),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      final ecoleId = await _getEcoleIdFromClasseId(_selectedClasseId);
      if (ecoleId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Erreur : École non trouvée pour cette classe.')),
        );
        return;
      }

      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['csv'],
      );

      if (result != null && result.files.isNotEmpty) {
        final file = File(result.files.single.path!);
        final content = await file.readAsString();
        List<List<dynamic>> lignes = const CsvToListConverter().convert(content, eol: '\n');

        for (int i = 1; i < lignes.length; i++) {
          final ligne = lignes[i];
          final nom = ligne[0]?.toString().trim();
          final prenom = ligne[1]?.toString().trim();
          final sexe = ligne[2]?.toString().trim();
          final matricule = ligne[3]?.toString().trim();

          if (nom != null && prenom != null && sexe != null && matricule != null) {
            if (!(await _isMatriculeUnique(matricule, ecoleId))) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Matricule $matricule existe déjà dans cette école. Ligne $i ignorée.')),
              );
              continue; // Passe à la ligne suivante si le matricule existe
            }

            await DBHelper.instance.insert('etudiant', {
              'nom': nom,
              'prenom': prenom,
              'sexe': sexe,
              'matricule': matricule,
              'updated_at': DateTime.now().toIso8601String(),
              'classe_id': _selectedClasseId,
            });
          }
        }

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Importation réussie.")),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Aucun fichier sélectionné.")),
        );
      }
    } catch (e) {
      debugPrint("Erreur CSV : $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Erreur d'importation.")),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        return false; // Empêche la navigation arrière
      },
      child: Scaffold(
        appBar: AppBar(
          leading: Navigator.canPop(context)
              ? IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => FirstclasseEtu())
            ),
          )
              : null,
          backgroundColor: mainColor,
          title: const Text("Importer étudiants"),
        ),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              DropdownButtonFormField<int>(
                decoration: const InputDecoration(labelText: "École"),
                items: _ecoles.map((ecole) {
                  return DropdownMenuItem<int>(
                    value: ecole['id'],
                    child: Text(ecole['nom']),
                  );
                }).toList(),
                onChanged: (val) {
                  setState(() => _selectedEcoleId = val);
                  if (val != null) _chargerClassesPourEcole(val);
                },
                value: _selectedEcoleId,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<int>(
                decoration: const InputDecoration(labelText: "Classe"),
                items: _classes.map((classe) {
                  return DropdownMenuItem<int>(
                    value: classe['id'],
                    child: Text(classe['nom']),
                  );
                }).toList(),
                onChanged: (val) => setState(() => _selectedClasseId = val),
                value: _selectedClasseId,
              ),
              const SizedBox(height: 32),
              _isLoading
                  ? const CircularProgressIndicator()
                  : ElevatedButton.icon(
                icon: const Icon(Icons.upload_file),
                label: const Text("Importer depuis CSV"),
                onPressed: importerEtudiantsDepuisCSV,
              ),
              h(20),
              InkWell(
                onTap: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => FirstclasseEtu()),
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
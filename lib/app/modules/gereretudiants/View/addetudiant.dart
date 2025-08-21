import 'package:carnet_du_prof/app/modules/gereretudiants/View/FirstclasseEtu.dart';
import 'package:carnet_du_prof/utils/colors.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../databases/db_helper.dart';
import '../../../components/button_components.dart';
import '../../../components/space.dart';

class AjouterEtudiant extends StatefulWidget {
  const AjouterEtudiant({super.key});

  @override
  State<AjouterEtudiant> createState() => _AjouterEtudiantState();
}

class _AjouterEtudiantState extends State<AjouterEtudiant> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nomController = TextEditingController();
  final TextEditingController _prenomController = TextEditingController();
  final TextEditingController _sexeController = TextEditingController();
  final TextEditingController _matriculeController = TextEditingController();
  bool _isLoading = false;
  int? _selectedEcoleId;
  int? _selectedClasseId;
  List<Map<String, dynamic>> _ecoles = [];
  List<Map<String, dynamic>> _classes = [];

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

  Future<void> _chargerClasses(int ecoleId) async {
    final classes = await DBHelper.instance.getWhere('classe', 'ecole_id = ?', [ecoleId]);
    setState(() {
      _classes = classes;
      _selectedClasseId = null; // réinitialiser la classe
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

  Future<void> _ajouterEtudiant() async {
    if (!_formKey.currentState!.validate() || _selectedClasseId == null) return;

    setState(() => _isLoading = true);
    try {
      final ecoleId = await _getEcoleIdFromClasseId(_selectedClasseId);
      if (ecoleId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Erreur : École non trouvée pour cette classe.')),
        );
        return;
      }

      final matricule = _matriculeController.text.trim();
      if (!(await _isMatriculeUnique(matricule, ecoleId))) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Erreur : Ce matricule existe déjà dans cette école.')),
        );
        return;
      }

      final etudiant = {
        'nom': _nomController.text.trim(),
        'prenom': _prenomController.text.trim(),
        'sexe': _sexeController.text.trim().toUpperCase(),
        'matricule': matricule,
        'updated_at': DateTime.now().toIso8601String(),
        'classe_id': _selectedClasseId,
      };

      await DBHelper.instance.insert('etudiant', etudiant);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Étudiant ajouté avec succès !')),
      );

      _formKey.currentState!.reset();
      _selectedClasseId = null;
    } catch (e) {
      debugPrint("Erreur d'ajout: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Erreur : Une erreur est survenue.')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        return false; // Prevent back navigation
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
          title: const Text('Ajouter un étudiant'),
          backgroundColor: mainColor,
        ),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: ListView(
              children: [
                DropdownButtonFormField<int>(
                  value: _selectedEcoleId,
                  items: _ecoles.map((ecole) {
                    return DropdownMenuItem<int>(
                      value: ecole['id'],
                      child: Text(ecole['nom']),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedEcoleId = value;
                      _selectedClasseId = null;
                    });
                    if (value != null) {
                      _chargerClasses(value);
                    }
                  },
                  decoration: const InputDecoration(labelText: "Sélectionner une école"),
                  validator: (value) => value == null ? "Sélectionnez une école" : null,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<int>(
                  value: _selectedClasseId,
                  items: _classes.map((classe) {
                    return DropdownMenuItem<int>(
                      value: classe['id'],
                      child: Text(classe['nom']),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedClasseId = value;
                    });
                  },
                  decoration: const InputDecoration(labelText: "Sélectionner une classe"),
                  validator: (value) => value == null ? "Sélectionnez une classe" : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _nomController,
                  decoration: const InputDecoration(labelText: "Nom"),
                  validator: (value) => value == null || value.isEmpty ? "Entrez un nom" : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _prenomController,
                  decoration: const InputDecoration(labelText: "Prénom"),
                  validator: (value) => value == null || value.isEmpty ? "Entrez un prénom" : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _sexeController,
                  decoration: const InputDecoration(labelText: "Sexe (M/F)"),
                  validator: (value) {
                    if (value == null || value.isEmpty) return "Entrez le sexe";
                    if (value.toUpperCase() != 'M' && value.toUpperCase() != 'F') {
                      return "Entrez M ou F";
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _matriculeController,
                  decoration: const InputDecoration(labelText: "Matricule"),
                  validator: (value) => value == null || value.isEmpty ? "Entrez un matricule" : null,
                ),
                const SizedBox(height: 24),
                _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : ElevatedButton.icon(
                  onPressed: _ajouterEtudiant,
                  icon: const Icon(Icons.add),
                  label: const Text("Ajouter l'étudiant"),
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
      ),
    );
  }
}
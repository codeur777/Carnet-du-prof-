import 'package:carnet_du_prof/app/modules/gestionclassemati/View/Firstclassemati.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../databases/db_helper.dart';
import '../../../../utils/colors.dart';
import '../../../components/space.dart';

class ListeEcole extends StatefulWidget {
  const ListeEcole({super.key});

  @override
  State<ListeEcole> createState() => _ListeEcoleState();
}

class _ListeEcoleState extends State<ListeEcole> {
  List<Map<String, dynamic>> _ecoles = [];
  int? _professeurId;


  @override
  void initState() {
    super.initState();
    _chargerUtilisateurEtEcoles();
  }

  Future<void> _chargerUtilisateurEtEcoles() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getInt('idUtilisateur');

    if (id == null) {
      Navigator.pushReplacementNamed(context, '/login'); // Retour au login si pas de session
      return;
    }

    _professeurId = id;
    _chargerEcoles(); // Charger les écoles après avoir l'id
  }

  Future<void> _chargerEcoles() async {
    if (_professeurId == null) return;

    final ecoles = await DBHelper.instance.getDataWithCondition(
      table: 'ecole',
      where: 'professeur_id = ?',
      whereArgs: [_professeurId],
    );

    setState(() {
      _ecoles = ecoles;
    });
  }

  Future<void> _supprimerEcole(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Confirmation"),
        content: const Text("Voulez-vous vraiment supprimer cette école ?"),
        actions: [
          TextButton(
            child: const Text("Annuler"),
            onPressed: () => Navigator.of(ctx).pop(false),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text("Supprimer"),
            onPressed: () => Navigator.of(ctx).pop(true),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await DBHelper.instance.deleteRecordById('ecole', id);
      _chargerEcoles();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("École supprimée.")),
      );
    }
  }

  Future<void> _modifierEcolePopup(Map<String, dynamic> ecole) async {
    final nomController = TextEditingController(text: ecole['nom']);
    final adresseController = TextEditingController(text: ecole['adresse'] ?? '');
    final salaireController = TextEditingController(
        text: ecole['salaire_horaire']?.toString() ?? '');

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Modifier l'école"),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                controller: nomController,
                decoration: const InputDecoration(labelText: "Nom"),
              ),
              TextField(
                controller: adresseController,
                decoration: const InputDecoration(labelText: "Adresse"),
              ),
              TextField(
                controller: salaireController,
                decoration: const InputDecoration(labelText: "Salaire horaire"),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            child: const Text("Annuler"),
            onPressed: () => Navigator.of(ctx).pop(),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
            child: const Text("Enregistrer"),
            onPressed: () async {
              await DBHelper.instance.updateRecordInTable('ecole', {
                'id': ecole['id'],
                'nom': nomController.text.trim(),
                'adresse': adresseController.text.trim(),
                'salaire_horaire': double.tryParse(salaireController.text) ?? 0.0,
                'updated_at': DateTime.now().toIso8601String(),
              });
              Navigator.of(ctx).pop();
              _chargerEcoles();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("École mise à jour.")),
              );
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async => false, // Désactive le bouton retour
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: mainColor,
          leading: Navigator.canPop(context)
              ? IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => Firstclassemati())
            ),
          )
              : null,
          title: const Text("Liste des Écoles"),
        ),
        body: Column(
          children: [
            h(10),
            Expanded(
              child: _ecoles.isEmpty
                  ? const Center(child: Text("Aucune école trouvée."))
                  : ListView.builder(
                padding: const EdgeInsets.all(10),
                itemCount: _ecoles.length,
                itemBuilder: (context, index) {
                  final ecole = _ecoles[index];
                  return Card(
                    elevation: 4,
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    child: ListTile(
                      title: Text(ecole['nom'],
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("📍 ${ecole['adresse'] ?? 'Adresse inconnue'}"),
                          Text("💰 ${ecole['salaire_horaire'] != null ? "${ecole['salaire_horaire']} FCFA/h" : 'Salaire non défini'}"),
                        ],
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.orange),
                            onPressed: () => _modifierEcolePopup(ecole),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => _supprimerEcole(ecole['id']),
                          ),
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

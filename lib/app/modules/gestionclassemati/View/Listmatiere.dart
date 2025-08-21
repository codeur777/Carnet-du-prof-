import 'package:carnet_du_prof/app/modules/gestionclassemati/View/Firstclassemati.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../databases/db_helper.dart';
import '../../../../utils/colors.dart';
import '../../../components/space.dart';

class ListMatiere extends StatefulWidget {
  const ListMatiere({super.key});

  @override
  State<ListMatiere> createState() => _ListMatiereState();
}

class _ListMatiereState extends State<ListMatiere> {
  List<Map<String, dynamic>> matieres = [];
  int? idUtilisateur;

  @override
  void initState() {
    super.initState();
    _chargerMatieresPourUtilisateur();
  }

  Future<void> _chargerMatieresPourUtilisateur() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getInt('idUtilisateur');
    if (id != null) {
      setState(() {
        idUtilisateur = id;
      });
      final data = await DBHelper.instance.rawQuery(
        'SELECT * FROM matiere WHERE professeur_id = ?',
        [idUtilisateur],
      );
      setState(() {
        matieres = data;
      });
    }
  }

  Future<void> _modifierMatiere(int id, String ancienNom, String ancienCode) async {
    final TextEditingController nomController = TextEditingController(text: ancienNom);
    final TextEditingController codeController = TextEditingController(text: ancienCode);

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Modifier la matière"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: codeController,
              decoration: const InputDecoration(labelText: "Code"),
            ),
            TextField(
              controller: nomController,
              decoration: const InputDecoration(labelText: "Nom"),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Annuler")),
          ElevatedButton(
            onPressed: () async {
              await DBHelper.instance.update(
                'matiere',
                {
                  'code': codeController.text.trim(),
                  'nom': nomController.text.trim(),
                  'updated_at': DateTime.now().toIso8601String(),
                },
                'id = ?',
                [id],
              );
              Navigator.pop(ctx);
              _chargerMatieresPourUtilisateur();
            },
            child: const Text("Modifier"),
          )
        ],
      ),
    );
  }

  Future<void> _supprimerMatiere(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Confirmation"),
        content: const Text("Voulez-vous vraiment supprimer cette matière ?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text("Non")),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text("Oui, supprimer"),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await DBHelper.instance.delete('matiere', 'id = ?', [id]);
      _chargerMatieresPourUtilisateur();
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async => false,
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
          title: const Text("Liste des matières"),
        ),
        body: Column(
          children: [
            h(10),
            Expanded(
              child: matieres.isEmpty
                  ? const Center(child: Text("Aucune matière enregistrée"))
                  : ListView.builder(
                itemCount: matieres.length,
                itemBuilder: (context, index) {
                  final m = matieres[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    child: ListTile(
                      title: Text(m['nom'], style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text("Code : ${m['code']}"),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.orange),
                            onPressed: () => _modifierMatiere(m['id'], m['nom'], m['code']),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => _supprimerMatiere(m['id']),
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

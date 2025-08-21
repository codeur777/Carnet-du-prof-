import 'package:carnet_du_prof/app/modules/gestionclassemati/View/Firstclassemati.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../databases/db_helper.dart';
import '../../../../utils/colors.dart';
import '../../../components/space.dart';

class Listclasse extends StatefulWidget {
  const Listclasse({super.key});

  @override
  State<Listclasse> createState() => _ListclasseState();
}

class _ListclasseState extends State<Listclasse> {
  List<Map<String, dynamic>> _classes = [];
  int? _professeurId;

  @override
  void initState() {
    super.initState();
    _chargerProfesseurEtClasses();
  }

  Future<void> _chargerProfesseurEtClasses() async {
    final prefs = await SharedPreferences.getInstance();
    _professeurId = prefs.getInt('idUtilisateur');

    if (_professeurId == null) {
      Navigator.pushReplacementNamed(context, '/login'); // Ou ta route exacte
      return;
    }

    final data = await DBHelper.instance.getRowsByColumnValue('classe', 'professeur_id', _professeurId!);
    setState(() {
      _classes = data;
    });
  }

  Future<void> _supprimerClasse(int id) async {
    await DBHelper.instance.deleteByIdCustom('classe', id);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Classe supprimée')),
    );
    _chargerProfesseurEtClasses();
  }

  Future<void> _afficherPopupModification(Map<String, dynamic> classe) async {
    final nomController = TextEditingController(text: classe['nom']);
    final descriptionController = TextEditingController(text: classe['description']);

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Modifier la classe"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nomController,
              decoration: const InputDecoration(labelText: 'Nom'),
            ),
            TextField(
              controller: descriptionController,
              decoration: const InputDecoration(labelText: 'Description'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Annuler"),
          ),
          ElevatedButton(
            onPressed: () async {
              final now = DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now());

              final updatedData = {
                'id': classe['id'],
                'nom': nomController.text.trim(),
                'description': descriptionController.text.trim(),
                'updated_at': now,
              };

              await DBHelper.instance.updateByIdCustom('classe', updatedData);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Classe modifiée')),
              );
              _chargerProfesseurEtClasses();
            },
            child: const Text("Enregistrer"),
          ),
        ],
      ),
    );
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
          title: const Text("Liste des Classes"),
        ),
        body: Column(
          children: [
            h(10),
            Expanded(
              child: _classes.isEmpty
                  ? const Center(child: Text("Aucune classe enregistrée"))
                  : ListView.builder(
                itemCount: _classes.length,
                itemBuilder: (context, index) {
                  final classe = _classes[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    child: ListTile(
                      title: Text(classe['nom']),
                      subtitle: Text(classe['description'] ?? ''),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.blue),
                            onPressed: () => _afficherPopupModification(classe),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => _supprimerClasse(classe['id']),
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

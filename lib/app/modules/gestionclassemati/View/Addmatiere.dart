import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../databases/db_helper.dart';
import '../../../../utils/colors.dart';
import '../../../components/button_components.dart';
import '../../../components/space.dart';
import 'Firstclassemati.dart';

class AddMatiere extends StatefulWidget {
  const AddMatiere({super.key});

  @override
  State<AddMatiere> createState() => _AddMatiereState();
}

class _AddMatiereState extends State<AddMatiere> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _codeController = TextEditingController();
  final TextEditingController _nomController = TextEditingController();

  bool isLoading = false;

  Future<void> _ajouterMatiere() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        isLoading = true;
      });

      try {
        // Récupérer l'ID du professeur connecté depuis SharedPreferences
        final prefs = await SharedPreferences.getInstance();
        final professeurId = prefs.getInt('idUtilisateur');

        if (professeurId == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Erreur : Professeur non connecté")),
          );
          setState(() {
            isLoading = false;
          });
          return;
        }

        // Créer la map à insérer
        final matiere = {
          'code': _codeController.text.trim(),
          'nom': _nomController.text.trim(),
          'updated_at': DateTime.now().toIso8601String(),
          'professeur_id': professeurId, // On ajoute l'ID ici
        };

        // Insertion dans la base
        await DBHelper.instance.insert('matiere', matiere);

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Matière ajoutée avec succès')),
        );

        _codeController.clear();
        _nomController.clear();
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur lors de l\'ajout : $e')),
        );
      } finally {
        setState(() {
          isLoading = false;
        });
      }
    }
  }


  @override
  Widget build(BuildContext context) {
    return WillPopScope(
        onWillPop: () async  => false,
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
            title: const Text("Ajouter une matière")
        ),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                h(40),
                TextFormField(
                  controller: _codeController,
                  decoration: const InputDecoration(
                    labelText: 'Code de la matière',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) =>
                  value == null || value.isEmpty ? 'Entrez un code' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _nomController,
                  decoration: const InputDecoration(
                    labelText: 'Nom de la matière',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) =>
                  value == null || value.isEmpty ? 'Entrez un nom' : null,
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: isLoading ? null : _ajouterMatiere,
                  child: isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text("Ajouter"),
                ),
                h(10),
                Container(
                  padding: const EdgeInsets.all(10.0),
                  child: InkWell(
                    onTap: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => Firstclassemati()),
                      );
                    },
                    child: ButtonComponent(txtButton: " Retour ", loginColor: loginButtonColor),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

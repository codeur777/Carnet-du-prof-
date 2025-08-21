import 'package:carnet_du_prof/app/modules/gestionclassemati/View/Firstclassemati.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../databases/db_helper.dart';
import '../../../../utils/colors.dart';
import '../../../components/button_components.dart';
import '../../../components/space.dart';

class Addclasse extends StatefulWidget {
  const Addclasse({super.key});

  @override
  State<Addclasse> createState() => _AddclasseState();
}

class _AddclasseState extends State<Addclasse> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nomController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  bool _isSaving = false;
  List<Map<String, dynamic>> _ecoles = [];
  int? _ecoleSelectionnee;

  @override
  void initState() {
    super.initState();
    _chargerEcolesPourProfesseur();
  }

  Future<void> _chargerEcolesPourProfesseur() async {
    final prefs = await SharedPreferences.getInstance();
    final professeurId = prefs.getInt('idUtilisateur');

    if (professeurId == null) return;

    final ecoles = await DBHelper.instance.getDataWithCondition(
      table: 'ecole',
      where: 'professeur_id = ?',
      whereArgs: [professeurId],
    );

    setState(() {
      _ecoles = ecoles;
    });
  }

  Future<void> _sauvegarderClasse() async {
    if (!_formKey.currentState!.validate() || _ecoleSelectionnee == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Veuillez remplir tous les champs")),
      );
      return;
    }

    setState(() => _isSaving = true);

    final prefs = await SharedPreferences.getInstance();
    final professeurId = prefs.getInt('idUtilisateur');

    if (professeurId == null) {
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Erreur : Professeur non connecté")),
      );
      return;
    }

    final maintenant = DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now());

    final nouvelleClasse = {
      'nom': _nomController.text.trim(),
      'description': _descriptionController.text.trim(),
      'created_at': maintenant,
      'updated_at': maintenant,
      'professeur_id': professeurId,
      'ecole_id': _ecoleSelectionnee, // 👈 Lien avec l’école sélectionnée
    };

    await DBHelper.instance.insert('classe', nouvelleClasse);

    setState(() => _isSaving = false);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Classe ajoutée avec succès")),
    );

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => Addclasse()),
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
          title: const Text("Ajouter une Classe"),
        ),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                children: [
                  h(40),
                  TextFormField(
                    controller: _nomController,
                    decoration: const InputDecoration(labelText: "Nom de la classe"),
                    validator: (value) =>
                    value == null || value.isEmpty ? "Veuillez entrer un nom" : null,
                  ),
                  TextFormField(
                    controller: _descriptionController,
                    decoration: const InputDecoration(labelText: "Description"),
                    validator: (value) => value == null || value.isEmpty
                        ? "Veuillez entrer une description"
                        : null,
                  ),
                  h(10),
                  DropdownButtonFormField<int>(
                    value: _ecoleSelectionnee,
                    hint: const Text("Sélectionnez une école"),
                    items: _ecoles.map((ecole) {
                      return DropdownMenuItem<int>(
                        value: ecole['id'],
                        child: Text(ecole['nom']),
                      );
                    }).toList(),
                    onChanged: (val) => setState(() => _ecoleSelectionnee = val),
                    validator: (value) =>
                    value == null ? "Veuillez sélectionner une école" : null,
                  ),
                  h(20),
                  _isSaving
                      ? const CircularProgressIndicator()
                      : ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: mainColor,
                      padding: const EdgeInsets.symmetric(horizontal: 120, vertical: 10),
                    ),
                    onPressed: _sauvegarderClasse,
                    child: Text("Enregistrer" , style: TextStyle(fontSize: 18 , color: loginButtonColor, fontWeight: FontWeight.bold),),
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
                      child: ButtonComponent(
                        txtButton: " Retour ",
                        loginColor: loginButtonColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

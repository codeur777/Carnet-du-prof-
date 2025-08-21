import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../databases/db_helper.dart';
import '../../../../utils/colors.dart';
import '../../../components/button_components.dart';
import '../../../components/space.dart';
import 'Firstclassemati.dart';

class Addecole extends StatefulWidget {
  const Addecole({super.key});

  @override
  State<Addecole> createState() => _AddecoleState();
}

class _AddecoleState extends State<Addecole> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nomController = TextEditingController();
  final TextEditingController _adresseController = TextEditingController();
  final TextEditingController _salaireController = TextEditingController();

  bool _isLoading = false;

  Future<void> _enregistrerEcole() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final prefs = await SharedPreferences.getInstance();
    final idUtilisateur = prefs.getInt('idUtilisateur'); // ← C'est ici que tu récupères l'id

    if (idUtilisateur == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Erreur : Utilisateur non identifié")),
      );
      setState(() => _isLoading = false);
      return;
    }

    final now = DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now());

    final nouvelleEcole = {
      'nom': _nomController.text.trim(),
      'adresse': _adresseController.text.trim(),
      'salaire_horaire': double.tryParse(_salaireController.text.trim()) ?? 0.0,
      'created_at': now,
      'updated_at': now,
      'professeur_id': idUtilisateur, // ← Ajout du champ lié à l'utilisateur
    };

    await DBHelper.instance.insert('ecole', nouvelleEcole);

    setState(() => _isLoading = false);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("École enregistrée avec succès")),
    );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => Addecole()),
      );
  }

  @override
  void dispose() {
    _nomController.dispose();
    _adresseController.dispose();
    _salaireController.dispose();
    super.dispose();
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
            title: const Text("Ajouter une École")
        ),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: ListView(
              children: [
                h(40),
                TextFormField(
                  controller: _nomController,
                  decoration: const InputDecoration(labelText: "Nom de l'école"),
                  validator: (value) =>
                  value == null || value.isEmpty ? "Entrez le nom de l'école" : null,
                ),
                h(12),
                TextFormField(
                  controller: _adresseController,
                  decoration: const InputDecoration(labelText: "Adresse"),
                ),
                h(12),
                TextFormField(
                  controller: _salaireController,
                  decoration: const InputDecoration(labelText: "Salaire horaire (en FCFA)"),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    final salaire = double.tryParse(value ?? '');
                    if (salaire == null || salaire < 0) {
                      return "Entrez un salaire horaire valide";
                    }
                    return null;
                  },
                ),
                h(24),
                _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: mainColor,
                    padding: const EdgeInsets.symmetric(vertical: 13.0),
                  ),
                  onPressed: _enregistrerEcole,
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

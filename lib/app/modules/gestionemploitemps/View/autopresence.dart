import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../databases/db_helper.dart';
import '../../../../utils/colors.dart';
import '../../../components/button_components.dart';
import '../../../components/space.dart';
import '../../FaireAppel/View/Appel.dart';

class AjouterPresenceProfPage extends StatefulWidget {
  final int emploiId; // <-- Nouvel argument requis

  const AjouterPresenceProfPage({super.key, required this.emploiId});

  @override
  State<AjouterPresenceProfPage> createState() => _AjouterPresenceProfPageState();
}

class _AjouterPresenceProfPageState extends State<AjouterPresenceProfPage> {
  final _formKey = GlobalKey<FormState>();
  DateTime? selectedDate;
  TimeOfDay? heureArrivee;
  TimeOfDay? heureDepart;
  bool _hasStudents = true; // Indicateur pour vérifier la présence d'étudiants

  Future<void> _checkStudents() async {
    final dbHelper = DBHelper.instance;
    final emploi = await dbHelper.getWhere(
      'emploi_du_temps',
      'id = ?',
      [widget.emploiId],
    );
    if (emploi.isNotEmpty) {
      final classeId = emploi[0]['classe_id'];
      final etudiants = await dbHelper.getWhere(
        'etudiant',
        'classe_id = ?',
        [classeId],
      );
      setState(() {
        _hasStudents = etudiants.isNotEmpty;
      });
    } else {
      setState(() {
        _hasStudents = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _checkStudents(); // Vérifie les étudiants au démarrage
  }

  Future<void> _ajouterPresence() async {
    if (!_formKey.currentState!.validate() || selectedDate == null || heureArrivee == null || heureDepart == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Veuillez remplir tous les champs")),
      );
      return;
    }

    // Vérifier que l'heure d'arrivée est antérieure à l'heure de départ
    final arriveeMinutes = heureArrivee!.hour * 60 + heureArrivee!.minute;
    final departMinutes = heureDepart!.hour * 60 + heureDepart!.minute;
    if (arriveeMinutes >= departMinutes) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("L'heure d'arrivée doit être antérieure à l'heure de départ")),
      );
      return;
    }

    if (!_hasStudents) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Aucun étudiant pour cette classe, impossible de faire l'appel")),
      );
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    final idProf = prefs.getInt('idUtilisateur');

    final dateStr = "${selectedDate!.year}-${selectedDate!.month.toString().padLeft(2, '0')}-${selectedDate!.day.toString().padLeft(2, '0')}";
    final arriveeStr = heureArrivee!.format(context);
    final departStr = heureDepart!.format(context);

    await DBHelper.instance.insert('presence_prof', {
      'date': dateStr,
      'heure_arrivee': arriveeStr,
      'heure_depart': departStr,
      'professeur_id': idProf,
      'emploi_id': widget.emploiId,
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Présence enregistrée avec succès")),
    );

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => FaireAppelPage(emploiId: widget.emploiId)),
    );
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  Future<void> _selectTime(BuildContext context, bool isArrivee) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() {
        if (isArrivee) {
          heureArrivee = picked;
        } else {
          heureDepart = picked;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: mainColor,
        title: const Text("Ajouter une présence"),
      ),
      body: Padding(
        padding: const EdgeInsets.only(left: 30, right: 30, top: 150),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              if (!_hasStudents)
                Padding(
                  padding: const EdgeInsets.only(bottom: 20),
                  child: Text(
                    "Aucun étudiant pour cette classe, impossible de faire l'appel",
                    style: TextStyle(color: Colors.red, fontSize: 16),
                    textAlign: TextAlign.center,
                  ),
                ),
              ElevatedButton(
                onPressed: _hasStudents ? () => _selectDate(context) : null,
                child: Text(selectedDate == null
                    ? "Choisir une date"
                    : "Date : ${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}"),
              ),
              h(10),
              ElevatedButton(
                onPressed: _hasStudents ? () => _selectTime(context, true) : null,
                child: Text(heureArrivee == null
                    ? "Heure d'arrivée"
                    : "Arrivée : ${heureArrivee!.format(context)}"),
              ),
              h(10),
              ElevatedButton(
                onPressed: _hasStudents ? () => _selectTime(context, false) : null,
                child: Text(heureDepart == null
                    ? "Heure de départ"
                    : "Départ : ${heureDepart!.format(context)}"),
              ),
              h(20),
              ButtonComponent(
                txtButton: "Enregistrer",
                onTap: _hasStudents ? _ajouterPresence : null,
                loginColor: mainColor,
              ),
              h(15),
              ButtonComponent(
                txtButton: "Retour",
                onTap: () => Navigator.pop(context),
                loginColor: loginButtonColor,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
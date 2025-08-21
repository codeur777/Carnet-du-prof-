import 'package:carnet_du_prof/utils/colors.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../components/button_components.dart';
import '../../../components/form_components.dart';
import '../../../components/space.dart';
import '../../../components/text_components.dart';
import '../../../../databases/db_helper.dart';

class EditProfil extends StatefulWidget {
  const EditProfil({super.key});

  @override
  State<EditProfil> createState() => _EditProfilState();
}

class _EditProfilState extends State<EditProfil> {
  TextEditingController nomController = TextEditingController();
  TextEditingController prenomsController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  TextEditingController telephoneController = TextEditingController();
  TextEditingController adresseController = TextEditingController();
  TextEditingController roleController = TextEditingController();
  String? sexe;
  final DBHelper _dbHelper = DBHelper.instance;

  @override
  void initState() {
    super.initState();
    _chargerInformationsUtilisateur();
  }

  Future<void> _chargerInformationsUtilisateur() async {
    final prefs = await SharedPreferences.getInstance();
    String fullName = prefs.getString('nomUtilisateur') ?? '';
    List<String> nameParts = fullName.split(' ').where((part) => part.isNotEmpty).toList();
    final professeurId = prefs.getInt('idUtilisateur');

    setState(() {
      nomController.text = nameParts.isNotEmpty ? nameParts[0] : '';
      prenomsController.text = nameParts.length > 1 ? nameParts.sublist(1).join(' ') : '';
      emailController.text = prefs.getString('emailUtilisateur') ?? '';
      passwordController.text = prefs.getString('passwordUtilisateur') ?? '';
      telephoneController.text = prefs.getString('telephoneUtilisateur') ?? '';
      adresseController.text = prefs.getString('adresseUtilisateur') ?? '';
      roleController.text = prefs.getString('roleUtilisateur') ?? '';
      sexe = prefs.getString('sexeUtilisateur');

      print('SharedPreferences - nom: $nomController.text, prenoms: $prenomsController.text, email: $emailController.text, '
          'password: $passwordController.text, telephone: $telephoneController.text, '
          'adresse: $adresseController.text, role: $roleController.text, sexe: $sexe');
    });

    if (professeurId != null) {
      final userData = await _dbHelper.getWhere('professeur', 'id = ?', [professeurId]);
      if (userData.isNotEmpty) {
        setState(() {
          nomController.text = userData[0]['nom']?.toString() ?? nomController.text;
          prenomsController.text = userData[0]['prenom']?.toString() ?? prenomsController.text;
          emailController.text = userData[0]['email']?.toString() ?? emailController.text;
          passwordController.text = userData[0]['password']?.toString() ?? passwordController.text;
          telephoneController.text = userData[0]['telephone']?.toString() ?? telephoneController.text;
          adresseController.text = userData[0]['adresse']?.toString() ?? adresseController.text;
          roleController.text = userData[0]['role']?.toString() ?? roleController.text;
          sexe = userData[0]['sexe']?.toString();
          print('Base de données - nom: ${userData[0]['nom']}, prenoms: ${userData[0]['prenom']}, email: ${userData[0]['email']}, '
              'password: ${userData[0]['password']}, telephone: ${userData[0]['telephone']}, '
              'adresse: ${userData[0]['adresse']}, role: ${userData[0]['role']}, sexe: ${userData[0]['sexe']}');
        });
      }
    }
  }

  Future<void> _sauvegarderInformations() async {
    if (nomController.text.isEmpty || emailController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Le nom et l\'email sont obligatoires !')),
      );
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    String nomComplet = '$nomController.text ${prenomsController.text}'.trim(); // Concaténer les textes
    await prefs.setString('nomUtilisateur', nomComplet); // Sauvegarder uniquement la chaîne
    await prefs.setString('prenomsUtilisateur', prenomsController.text.trim());
    await prefs.setString('emailUtilisateur', emailController.text.trim());
    await prefs.setString('passwordUtilisateur', passwordController.text.trim());
    await prefs.setString('telephoneUtilisateur', telephoneController.text.trim());
    await prefs.setString('adresseUtilisateur', adresseController.text.trim());
    await prefs.setString('roleUtilisateur', roleController.text.trim());
    await prefs.setString('sexeUtilisateur', sexe ?? '');

    final professeurId = prefs.getInt('idUtilisateur');
    if (professeurId != null) {
      try {
        await _dbHelper.update(
          'professeur',
          {
            'nom': nomController.text.trim(),
            'prenom': prenomsController.text.trim(), // Correction : 'prenom' -> 'prenoms' si nécessaire dans la DB
            'email': emailController.text.trim(),
            'password': passwordController.text.trim(),
            'telephone': telephoneController.text.trim(),
            'adresse': adresseController.text.trim(),
            'role': roleController.text.trim(),
            'sexe': sexe ?? '',
          },
          'id = ?',
          [professeurId],
        );
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profil mis à jour avec succès !')),
        );
        // Recharger les données après sauvegarde
        await _chargerInformationsUtilisateur();
        // Retourner au Dashbord avec un indicateur de mise à jour
        Navigator.pop(context, true);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Erreur lors de la mise à jour du profil !')),
        );
        print('Erreur de sauvegarde : $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async => true,
      child: Scaffold(
        backgroundColor: goldColor,
        appBar: AppBar(
          backgroundColor: mainColor,
          automaticallyImplyLeading: true,
          centerTitle: true,
          title: Text(
            "Editer Profil",
            style: TextStyle(
              fontSize: 20.0,
              color: Colors.black87,
              fontWeight: FontWeight.bold,
              fontFamily: "Bold",
            ),
            textAlign: TextAlign.center,
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Column(
                    children: [
                      CircleAvatar(
                        radius: 80.0,
                        backgroundColor: mainColor,
                        child: Icon(
                          Icons.person,
                          size: 140.0,
                          color: loginButtonColor,
                        ),
                      ),
                      TextComponents(
                        txt: "${nomController.text} ${prenomsController.text}".trim(),
                        txtSize: 20.0,
                        color: Colors.black87,
                        fw: FontWeight.bold,
                        Family: "Bold",
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ],
              ),
              h(20),
              TextComponents(
                txt: "Nom",
                txtSize: 18.0,
                color: Colors.black87,
                fw: FontWeight.bold,
                Family: "Bold",
                textAlign: TextAlign.left,
              ),
              TextField(
                controller: nomController,
                decoration: InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'Entrer votre nom',
                ),
              ),
              h(20),
              TextComponents(
                txt: "Prenoms",
                txtSize: 18.0,
                color: Colors.black87,
                fw: FontWeight.bold,
                Family: "Bold",
                textAlign: TextAlign.left,
              ),
              TextField(
                controller: prenomsController,
                decoration: InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'Entrer vos prénoms',
                ),
              ),
              h(20),
              TextComponents(
                txt: "Email",
                txtSize: 18.0,
                color: Colors.black87,
                fw: FontWeight.bold,
                Family: "Bold",
                textAlign: TextAlign.left,
              ),
              TextField(
                controller: emailController,
                decoration: InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'Entrer votre email',
                ),
              ),
              h(20),
              TextComponents(
                txt: "Mot de passe",
                txtSize: 18.0,
                color: Colors.black87,
                fw: FontWeight.bold,
                Family: "Bold",
                textAlign: TextAlign.left,
              ),
              FormComponents(
                controller: passwordController,
                textInputType: TextInputType.visiblePassword,
                hide: true,
              ),
              h(20),
              TextComponents(
                txt: "Téléphone",
                txtSize: 18.0,
                color: Colors.black87,
                fw: FontWeight.bold,
                Family: "Bold",
                textAlign: TextAlign.left,
              ),
              TextField(
                controller: telephoneController,
                decoration: InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'Entrer votre numéro de téléphone',
                ),
              ),
              h(20),
              TextComponents(
                txt: "Adresse",
                txtSize: 18.0,
                color: Colors.black87,
                fw: FontWeight.bold,
                Family: "Bold",
                textAlign: TextAlign.left,
              ),
              TextField(
                controller: adresseController,
                decoration: InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'Entrer votre adresse',
                ),
              ),
              h(20),
              TextComponents(
                txt: "Rôle",
                txtSize: 18.0,
                color: Colors.black87,
                fw: FontWeight.bold,
                Family: "Bold",
                textAlign: TextAlign.left,
              ),
              TextField(
                controller: roleController,
                decoration: InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'Entrer votre rôle',
                ),
              ),
              h(20),
              TextComponents(
                txt: "Sexe",
                txtSize: 18.0,
                color: Colors.black87,
                fw: FontWeight.bold,
                Family: "Bold",
                textAlign: TextAlign.left,
              ),
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'Sélectionnez votre sexe',
                ),
                value: sexe,
                items: const [
                  DropdownMenuItem(
                    value: 'Masculin',
                    child: Text('Masculin'),
                  ),
                  DropdownMenuItem(
                    value: 'Féminin',
                    child: Text('Féminin'),
                  ),
                ],
                onChanged: (value) {
                  setState(() {
                    sexe = value;
                  });
                },
              ),
              h(45),
              ButtonComponent(
                txtButton: 'Sauvegarder',
                onTap: _sauvegarderInformations,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
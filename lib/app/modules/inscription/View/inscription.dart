import 'package:flutter/material.dart';
import '../../inscription/controller/database_service.dart';
import '../../../../utils/colors.dart';
import '../../../components/button_components.dart';
import '../../../components/form_components.dart';
import '../../../components/space.dart';
import '../../../components/text_components.dart';
import '../../login/View/login.dart';

class Inscription extends StatefulWidget {
  const Inscription({super.key});

  @override
  State<Inscription> createState() => _InscriptionState();
}

class _InscriptionState extends State<Inscription> {
  TextEditingController emailController = TextEditingController();
  TextEditingController phoneController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  TextEditingController nameController = TextEditingController();
  TextEditingController surnameController = TextEditingController();
  TextEditingController addressController = TextEditingController();
  TextEditingController roleController = TextEditingController();
  String? selectedSexe;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title:   TextComponents(txt: "S'inscrire maintenant", fw: FontWeight.bold , txtSize: 25,),
        backgroundColor: goldColor,
      ),
      body: SingleChildScrollView(
        child: Container(
          color: goldColor,
          padding: EdgeInsets.only(left: 20.0, right: 20.0),

          width: MediaQuery.of(context).size.width,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              h(40),
              TextComponents(txt: "Nom", txtSize: 17),
              h(10),
              FormComponents(controller: nameController),

              h(20),
              TextComponents(txt: "Prenoms", txtSize: 17),
              h(10),
              FormComponents(controller: surnameController),

              TextComponents(txt: "Email" , txtSize: 17,),
              h(10),
              FormComponents(controller: emailController,),
              h(20),
              TextComponents(txt: "Numéro de téléphone" , txtSize: 17,),
              h(10),
              FormComponents(
                controller: phoneController,
                textInputType: TextInputType.phone,
              ),
              h(20),
              TextComponents(txt: "Mot de passe " , txtSize: 17,),
              h(10),
              FormComponents(
                controller: passwordController,
                hide: true,
                textInputType: TextInputType.visiblePassword,
              ),

              h(20),
              TextComponents(txt: "Adresse", txtSize: 17),
              h(10),
              FormComponents(controller: addressController),

              h(20),
              TextComponents(txt: "Role", txtSize: 17),
              h(10),
              FormComponents(controller: roleController),

              h(20),
              TextComponents(txt: "Sexe", txtSize: 17),
              h(10),
              DropdownButtonFormField<String>(
                decoration: InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'Sélectionnez votre sexe',
                  filled: true,
                  fillColor: Colors.white,
                ),
                value: selectedSexe,
                items: const [
                  DropdownMenuItem(value: 'Masculin', child: Text('Masculin')),
                  DropdownMenuItem(value: 'Féminin', child: Text('Féminin')),
                ],
                onChanged: (value) {
                  setState(() {
                    selectedSexe = value;
                  });
                },
              ),
              h(30),
              ButtonComponent(
                txtButton: "S'inscrire",
                loginColor: mainColor,
                onTap: () async {
                  final email = emailController.text.trim();
                  final phone = phoneController.text.trim();
                  final password = passwordController.text.trim();
                  final name = nameController.text.trim();
                  final surname = surnameController.text.trim();
                  final address = addressController.text.trim();
                  final role = roleController.text.trim();
                  final sexe = selectedSexe ?? '';
                  // ou valeur sélectionnée dans Dropdown

                  // 🔴 Vérification de champs vides
                  if (email.isEmpty || phone.isEmpty || password.isEmpty || name.isEmpty || surname.isEmpty || role.isEmpty || sexe.isEmpty ||  address.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Veuillez remplir tous les champs obligatoires")),
                    );
                    return;
                  }

                  // 🔴 Vérification de l'email invalide
                  final emailRegex = RegExp(r"^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$");
                  if (!emailRegex.hasMatch(email)) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Email invalide")),
                    );
                    return;
                  }

                  // 🔴 Vérification du mot de passe (au moins 8 caractères)
                  if (password.length < 8) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Le mot de passe doit contenir au moins 8 caractères")),
                    );
                    return;
                  }

                  try {
                    final db = DatabaseService();

                    // 🔎 Vérification si l'email existe déjà
                    final emailExists = await db.emailExiste(email);
                    if (emailExists) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text("Cet email est déjà utilisé")),
                      );
                      return;
                    }

                    // 🔎 Vérification si le téléphone existe déjà
                    final telExiste = await db.telephoneExiste(phone);
                    if (telExiste) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text("Ce numéro est déjà utilisé")),
                      );
                      return;
                    }

                    // ✅ Insertion si tout est bon
                    final id = await db.insertProfesseur(
                      nom: name,
                      prenom: surname,
                      adresse: address,
                      role: role,
                      sexe: sexe,
                      email: email,
                      telephone: phone,
                      password: password,
                    );

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Inscription réussie ! ID: $id")),
                    );

                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => Login()),
                    );
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Erreur : ${e.toString()}")),
                    );
                  }
                },
              )
              ,
              h(15.0),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(child: Divider(color: Colors.black.withOpacity(0.2))),
                  w(20.0),
                  TextComponents(txt: "Nos partenaires", txtSize: 17, color: Colors.black.withOpacity(0.5)),
                  w(20.0),
                  Expanded(child: Divider(color: Colors.black.withOpacity(0.2))),
                ],
              ),
              h(10.0),
              Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 60.0,
                      decoration: BoxDecoration(
                        border: Border.all(color: mainColor),
                        borderRadius: BorderRadius.circular(10.0),
                      ),
                      child: Center(child: Row(
                        children: [
                          w(30),
                          Image.asset("assets/images/yas.png", height: 50.0, width: 50.0),
                          TextComponents(txt: " Tmoney"),
                        ],
                      )),
                    ),
                  ),
                  w(20.0),
                  Expanded(
                    child: Container(
                      height: 60.0,
                      decoration: BoxDecoration(
                        border: Border.all(color: mainColor),
                        borderRadius: BorderRadius.circular(10.0),
                      ),
                      child: Center(child: Row(
                        children: [
                          w(6),
                          Image.asset("assets/images/nbs.png", height: 40.0, width: 40.0),
                          TextComponents(txt: " N. Brain Factory"),
                        ],
                      )),
                    ),
                  ),
                ],
              ),
              h(10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  TextComponents(txt: "Vous aviez déjà un compte?", txtSize: 17, fw: FontWeight.bold,),
                  InkWell(
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (context) => Login()));
                      },
                      child: TextComponents(txt: "Se connecter" , color: mainColor, fw: FontWeight.bold,)
                  ),
                ],
              ),
              h(30.0)
            ],
          ),
        ),
      ),
    );
  }
}

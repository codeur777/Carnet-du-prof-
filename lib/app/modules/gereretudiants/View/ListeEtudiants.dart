import 'package:carnet_du_prof/app/modules/gereretudiants/View/FirstclasseEtu.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../databases/db_helper.dart';
import '../../../../utils/colors.dart' ;
import '../../../components/space.dart';

class ListeEtudiants extends StatefulWidget {
  const ListeEtudiants({super.key});

  @override
  State<ListeEtudiants> createState() => _ListeEtudiantsState();
}

class _ListeEtudiantsState extends State<ListeEtudiants> {
  List<Map<String, dynamic>> _etudiants = [];
  List<Map<String, dynamic>> _filteredEtudiants = [];
  final TextEditingController _searchController = TextEditingController();
  String _searchText = '';

  @override
  void initState() {
    super.initState();
    _chargerEtudiants();
    _searchController.addListener(_onSearchChanged);
  }

  Future<void> _chargerEtudiants() async {
    final prefs = await SharedPreferences.getInstance();
    final idUtilisateur = prefs.getInt('idUtilisateur') ?? 0;
    final data = await DBHelper.instance.getEtudiantsDuProf(idUtilisateur);
    setState(() {
      _etudiants = data;
      _filteredEtudiants = data; // Initialiser avec tous les étudiants
    });
  }

  void _afficherPopupEdition(Map<String, dynamic> etudiant) {
    final nomController = TextEditingController(text: etudiant['nom']);
    final prenomController = TextEditingController(text: etudiant['prenom']);
    final matriculeController = TextEditingController(text: etudiant['matricule']);
    String sexe = etudiant['sexe'];

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Modifier l\'étudiant'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nomController,
                  decoration: InputDecoration(labelText: 'Nom'),
                ),
                TextField(
                  controller: prenomController,
                  decoration: InputDecoration(labelText: 'Prénom'),
                ),
                TextField(
                  controller: matriculeController,
                  decoration: InputDecoration(labelText: 'Matricule'),
                ),
                DropdownButtonFormField<String>(
                  value: sexe,
                  items: ['M', 'F'].map((value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value == 'M' ? 'Masculin' : 'Féminin'),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) sexe = val;
                  },
                  decoration: InputDecoration(labelText: 'Sexe'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: () async {
                final updated = {
                  'nom': nomController.text.trim(),
                  'prenom': prenomController.text.trim(),
                  'matricule': matriculeController.text.trim(),
                  'sexe': sexe,
                  'updated_at': DateTime.now().toIso8601String(),
                };
                await DBHelper.instance.updateEtu('etudiant', updated, etudiant['id']);
                Navigator.pop(context);
                _chargerEtudiants(); // rafraîchir la liste
              },
              child: Text('Enregistrer'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _confirmerSuppression(int id) async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Confirmation'),
        content: Text('Voulez-vous vraiment supprimer cet étudiant ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context), // Fermer la boîte
            child: Text('Annuler'),
          ),
          TextButton(
            onPressed: () async {
              await DBHelper.instance.deleteEtu('etudiant', id);
              Navigator.pop(context);
              _chargerEtudiants(); // rafraîchir
            },
            child: Text('Supprimer', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _onSearchChanged() {
    setState(() {
      _searchText = _searchController.text.toLowerCase();
      _filteredEtudiants = _filtrerEtudiants(_searchText);
    });
  }

  List<Map<String, dynamic>> _filtrerEtudiants(String searchText) {
    return _etudiants.where((etudiant) {
      final nom = etudiant['nom'].toString().toLowerCase();
      final prenom = etudiant['prenom'].toString().toLowerCase();
      final matricule = etudiant['matricule'].toString().toLowerCase();
      return nom.contains(searchText) ||
          prenom.contains(searchText) ||
          matricule.contains(searchText);
    }).toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        return false; // Empêche la navigation arrière
      },
      child: Scaffold(
        appBar: AppBar(
          leading: Navigator.canPop(context)
              ? IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => FirstclasseEtu())),
          )
              : null,
          backgroundColor: mainColor,
          title: Text('Liste des étudiants'),
        ),
        body: Column(
          children: [
            h(10),
            Padding(
              padding: const EdgeInsets.all(10.0),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Rechercher par nom, prénom ou matricule',
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ),
            Expanded(
              child: _etudiants.isEmpty
                  ? Center(child: Text('Aucun étudiant trouvé.'))
                  : ListView.builder(
                itemCount: _filteredEtudiants.length,
                itemBuilder: (context, index) {
                  final e = _filteredEtudiants[index];
                  return Card(
                    margin: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    elevation: 4,
                    child: ListTile(
                      contentPadding: EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                      title: Text("${e['prenom']} ${e['nom']}",
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(height: 4),
                          Text("Matricule : ${e['matricule']}"),
                          Text("Sexe : ${e['sexe'] == 'M' ? 'Masculin' : 'Féminin'}"),
                          Text("Classe : ${e['classe_nom'] ?? '---'}"),
                          Text("École : ${e['ecole_nom'] ?? '---'}"),
                        ],
                      ),
                      trailing: PopupMenuButton<String>(
                        onSelected: (value) {
                          if (value == 'modifier') {
                            _afficherPopupEdition(e);
                          } else if (value == 'supprimer') {
                            _confirmerSuppression(e['id']);
                          }
                        },
                        itemBuilder: (context) => [
                          PopupMenuItem(value: 'modifier', child: Text('Modifier')),
                          PopupMenuItem(
                              value: 'supprimer',
                              child: Text('Supprimer', style: TextStyle(color: Colors.red))),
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
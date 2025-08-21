import 'package:carnet_du_prof/app/modules/gestionemploitemps/View/Firstemploitemps.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../databases/db_helper.dart';
import '../../../../utils/colors.dart';
import '../../../components/space.dart';
import 'autopresence.dart';

class ListeEmploiDuTemps extends StatefulWidget {
  const ListeEmploiDuTemps({super.key});

  @override
  State<ListeEmploiDuTemps> createState() => _ListeEmploiDuTempsState();
}

class _ListeEmploiDuTempsState extends State<ListeEmploiDuTemps>
    with SingleTickerProviderStateMixin {
  List<Map<String, dynamic>> emplois = [];
  late TabController _tabController;

  // Liste des jours de la semaine
  final List<String> joursEnFrancais = [
    'Lundi', 'Mardi', 'Mercredi', 'Jeudi', 'Vendredi', 'Samedi', 'Dimanche'
  ];

  // Dates de la semaine courante
  List<DateTime> datesSemaineCourante = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 7, vsync: this);
    _calculerDatesSemaineCourante();
    _chargerEmploisDuTemps();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _calculerDatesSemaineCourante() {
    final DateTime maintenant = DateTime.now();
    final int jourActuel = maintenant.weekday; // 1 = Lundi, 7 = Dimanche
    final DateTime debutSemaine = maintenant.subtract(Duration(days: jourActuel - 1));

    datesSemaineCourante = List.generate(7, (index) =>
        DateTime(debutSemaine.year, debutSemaine.month, debutSemaine.day + index)
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}';
  }

  List<Map<String, dynamic>> _getEmploisPourJour(String jour) {
    return emplois.where((emploi) {
      if (emploi['jour'] == null) return false;

      // Filtrer par jour de la semaine ET par semaine courante
      if (emploi['jour'].toString().toLowerCase() != jour.toLowerCase()) {
        return false;
      }

      // Vérifier si l'emploi est dans la semaine courante
      if (emploi['date'] != null) {
        final emploiDate = DateTime.parse(emploi['date']);
        return datesSemaineCourante.any((dateSemaine) =>
        emploiDate.year == dateSemaine.year &&
            emploiDate.month == dateSemaine.month &&
            emploiDate.day == dateSemaine.day
        );
      }

      return false;
    }).toList();
  }

  Future<void> _confirmerSuppression(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Confirmation'),
          content: const Text('Voulez-vous vraiment supprimer cet emploi du temps ?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('Supprimer'),
            ),
          ],
        );
      },
    );

    if (confirm == true) {
      await _supprimerEmploi(id);
    }
  }

  Future<void> _modifierEmploiPopup(Map<String, dynamic> emploi) async {
    TimeOfDay? heureDebut = _parseHeure(emploi['heure_debut']);
    TimeOfDay? heureFin = _parseHeure(emploi['heure_fin']);
    final salleController = TextEditingController(text: emploi['salle']);
    String recurrence = emploi['recurrence'];

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(builder: (context, setState) {
          return AlertDialog(
            title: const Text('Modifier Emploi du Temps'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: salleController,
                  decoration: const InputDecoration(labelText: 'Salle'),
                ),
                h(10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Début: ${_formatHeure(heureDebut)}"),
                    TextButton(
                      onPressed: () async {
                        final picked = await showTimePicker(
                          context: context,
                          initialTime: heureDebut ?? TimeOfDay.now(),
                        );
                        if (picked != null) {
                          setState(() => heureDebut = picked);
                        }
                      },
                      child: const Text("Modifier"),
                    ),
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Fin: ${_formatHeure(heureFin)}"),
                    TextButton(
                      onPressed: () async {
                        final picked = await showTimePicker(
                          context: context,
                          initialTime: heureFin ?? TimeOfDay.now(),
                        );
                        if (picked != null) {
                          setState(() => heureFin = picked);
                        }
                      },
                      child: const Text("Modifier"),
                    ),
                  ],
                ),
                h(10),
                DropdownButtonFormField<String>(
                  value: recurrence,
                  decoration: const InputDecoration(labelText: 'Récurrence'),
                  items: ['Journalière', 'Hebdomadaire', 'Mensuelle']
                      .map((val) => DropdownMenuItem(value: val, child: Text(val)))
                      .toList(),
                  onChanged: (value) => setState(() => recurrence = value!),
                ),
              ],
            ),
            actions: [
              TextButton(
                child: const Text("Annuler"),
                onPressed: () => Navigator.pop(context),
              ),
              ElevatedButton(
                child: const Text("Enregistrer"),
                onPressed: () async {
                  if (heureDebut == null || heureFin == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Sélectionnez les heures.")),
                    );
                    return;
                  }

                  final debutMinutes = heureDebut!.hour * 60 + heureDebut!.minute;
                  final finMinutes = heureFin!.hour * 60 + heureFin!.minute;

                  if (debutMinutes >= finMinutes) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("L'heure de fin doit être supérieure à celle de début.")),
                    );
                    return;
                  }

                  final data = {
                    'salle': salleController.text.trim(),
                    'heure_debut': _formatHeure(heureDebut),
                    'heure_fin': _formatHeure(heureFin),
                    'recurrence': recurrence,
                    'updated_at': DateTime.now().toIso8601String(),
                  };

                  await DBHelper.instance.update(
                    'emploi_du_temps',
                    data,
                    'id = ?',
                    [emploi['id']],
                  );

                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Modification enregistrée')),
                  );
                  _chargerEmploisDuTemps();
                },
              ),
            ],
          );
        });
      },
    );
  }

  TimeOfDay _parseHeure(String heure) {
    final parts = heure.split(':');
    return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
  }

  String _formatHeure(TimeOfDay? time) {
    if (time == null) return '--:--';
    final heure = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$heure:$minute';
  }

  Future<void> _chargerEmploisDuTemps() async {
    final prefs = await SharedPreferences.getInstance();
    final professeurId = prefs.getInt('idUtilisateur');

    // Requête avec JOIN pour récupérer les noms des tables liées
    final resultats = await DBHelper.instance.rawQuery('''
      SELECT 
        e.*,
        ec.nom as nom_ecole,
        c.nom as nom_classe,
        m.nom as nom_matiere
      FROM emploi_du_temps e
      LEFT JOIN ecole ec ON e.ecole_id = ec.id
      LEFT JOIN classe c ON e.classe_id = c.id
      LEFT JOIN matiere m ON e.matiere_id = m.id
      WHERE e.professeur_id = ?
      ORDER BY e.jour, e.heure_debut
    ''', [professeurId]);

    setState(() {
      emplois = resultats;
    });
  }

  Future<void> _supprimerEmploi(int id) async {
    await DBHelper.instance.delete('emploi_du_temps', 'id = ?', [id]);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Emploi du temps supprimé')),
    );
    _chargerEmploisDuTemps();
  }

  Future<bool> _verifierAppelOuAutopresence(int emploiId) async {
    final appels = await DBHelper.instance.getWhere('presence_etudiant', 'emploi_id = ?', [emploiId]);
    final autopresences = await DBHelper.instance.getWhere('presence_prof', 'emploi_id = ?', [emploiId]);
    return appels.isNotEmpty || autopresences.isNotEmpty;
  }

  void _faireAppel(int emploiId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AjouterPresenceProfPage(emploiId: emploiId),
      ),
    ).then((_) => _chargerEmploisDuTemps());
  }

  void _voirDetailsEmploi(Map<String, dynamic> emploi) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Détails de l\'Emploi du Temps'),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: mainColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: mainColor.withOpacity(0.3)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '🏫 École: ${emploi['nom_ecole'] ?? 'Non définie'}',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      h(6),
                      Text(
                        '👥 Classe: ${emploi['nom_classe'] ?? 'Non définie'}',
                        style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 15),
                      ),
                      h(6),
                      Text(
                        '📚 Matière: ${emploi['nom_matiere'] ?? 'Non définie'}',
                        style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 15),
                      ),
                    ],
                  ),
                ),
                h(16),
                Text('📅 Jour: ${emploi['jour'] ?? 'Non défini'}'),
                h(8),
                Text('📆 Date: ${emploi['date'] ?? 'Non définie'}'),
                h(8),
                Text('⏰ Heure de début: ${emploi['heure_debut'] ?? 'Non définie'}'),
                h(8),
                Text('⏱️ Heure de fin: ${emploi['heure_fin'] ?? 'Non définie'}'),
                h(8),
                Text('📍 Salle: ${emploi['salle'] ?? 'Non définie'}'),
                h(8),
                Text('🔄 Récurrence: ${emploi['recurrence'] ?? 'Non définie'}'),
                h(8),
                Text('📝 Créé le: ${emploi['created_at'] ?? 'Non définie'}'),
                h(8),
                Text('✏️ Mis à jour le: ${emploi['updated_at'] ?? 'Non définie'}'),
              ],
            ),
          ),
          actions: [
            TextButton(
              child: const Text('Fermer'),
              onPressed: () => Navigator.pop(context),
            ),
          ],
        );
      },
    );
  }

  Widget _buildEmploiCard(Map<String, dynamic> emploi) {
    return FutureBuilder<bool>(
      future: _verifierAppelOuAutopresence(emploi['id']),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Card(
            child: ListTile(
              leading: CircularProgressIndicator(),
              title: Text('Chargement...'),
            ),
          );
        }

        final hasPresence = snapshot.data!;
        final emploiDate = DateTime.parse(emploi['date'] ?? DateTime.now().toIso8601String().split('T').first);
        final today = DateTime.now();
        final isDatePast = emploiDate.isBefore(DateTime(today.year, today.month, today.day));

        Color buttonColor = Colors.green;
        bool isDisabled = false;

        if (hasPresence) {
          buttonColor = Colors.grey;
          isDisabled = true;
        } else if (isDatePast) {
          buttonColor = Colors.red;
          isDisabled = true;
        } else {
          buttonColor = Colors.green;
        }

        return Card(
          elevation: 3,
          margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: InkWell(
            onTap: () => _voirDetailsEmploi(emploi),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // En-tête avec horaires
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${emploi['heure_debut']} - ${emploi['heure_fin']}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: Colors.black87,
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.orange, size: 20),
                            onPressed: () => _modifierEmploiPopup(emploi),
                            tooltip: 'Modifier',
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                            onPressed: () => _confirmerSuppression(emploi['id']),
                            tooltip: 'Supprimer',
                          ),
                          IconButton(
                            icon: Icon(
                              Icons.check_circle,
                              color: buttonColor,
                              size: 24,
                            ),
                            tooltip: 'Faire l\'appel',
                            onPressed: isDisabled ? null : () => _faireAppel(emploi['id']),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const Divider(height: 16, thickness: 1),
                  // Informations principales
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: mainColor.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: mainColor.withOpacity(0.2)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '🏫 ${emploi['nom_ecole'] ?? 'École non définie'}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            color: Colors.black87,
                          ),
                        ),
                        h(4),
                        Text(
                          '👥 ${emploi['nom_classe'] ?? 'Classe non définie'}',
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.black87,
                          ),
                        ),
                        h(4),
                        Text(
                          '📚 ${emploi['nom_matiere'] ?? 'Matière non définie'}',
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.black87,
                          ),
                        ),
                      ],
                    ),
                  ),
                  h(8),
                  // Informations secondaires
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '📍 Salle: ${emploi['salle']}',
                          style: const TextStyle(fontSize: 13, color: Colors.black54),
                        ),
                      ),
                      Text(
                        '🔄 ${emploi['recurrence']}',
                        style: const TextStyle(fontSize: 13, color: Colors.black54),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildJourTab(int index) {
    final jour = joursEnFrancais[index];
    final dateJour = datesSemaineCourante[index];
    final emploisJour = _getEmploisPourJour(jour);

    return Container(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        children: [
          // En-tête du jour
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: mainColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: mainColor.withOpacity(0.3)),
            ),
            child: Column(
              children: [
                Text(
                  jour,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: mainColor,
                  ),
                ),
                Text(
                  _formatDate(dateJour),
                  style: TextStyle(
                    fontSize: 14,
                    color: mainColor.withOpacity(0.7),
                  ),
                ),
              ],
            ),
          ),
          h(16),
          // Liste des emplois
          Expanded(
            child: emploisJour.isEmpty
                ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.calendar_today_outlined,
                    size: 64,
                    color: Colors.grey[400],
                  ),
                  h(16),
                  Text(
                    'Aucun cours planifié',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  h(8),
                  Text(
                    'pour ce jour',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),
            )
                : ListView.builder(
              itemCount: emploisJour.length,
              itemBuilder: (context, index) {
                // Trier par heure de début
                emploisJour.sort((a, b) =>
                    a['heure_debut'].toString().compareTo(b['heure_debut'].toString())
                );
                return _buildEmploiCard(emploisJour[index]);
              },
            ),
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
          title: const Text('Emploi du Temps - Semaine'),
          backgroundColor: mainColor,
          leading: Navigator.canPop(context)
              ? IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => Firstemploitemps()),
            ),
          )
              : null,
          bottom: TabBar(
            controller: _tabController,
            isScrollable: true,
            indicatorColor: Colors.white,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            labelStyle: const TextStyle(fontWeight: FontWeight.bold),
            tabs: List.generate(7, (index) {
              return Tab(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      joursEnFrancais[index].substring(0, 3),
                      style: const TextStyle(fontSize: 12),
                    ),
                    Text(
                      _formatDate(datesSemaineCourante[index]),
                      style: const TextStyle(fontSize: 10),
                    ),
                  ],
                ),
              );
            }),
          ),
        ),
        body: TabBarView(
          controller: _tabController,
          children: List.generate(7, (index) => _buildJourTab(index)),
        ),
      ),
    );
  }
}
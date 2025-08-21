import 'package:carnet_du_prof/app/modules/gestionemploitemps/View/Firstemploitemps.dart';
import 'package:carnet_du_prof/utils/colors.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../databases/db_helper.dart';
import '../../../components/space.dart';

class ListeEmploisPasses extends StatefulWidget {
  const ListeEmploisPasses({super.key});

  @override
  State<ListeEmploisPasses> createState() => _ListeEmploisPassesState();
}

class _ListeEmploisPassesState extends State<ListeEmploisPasses> {
  List<Map<String, dynamic>> emploisPasses = [];
  Map<String, List<Map<String, dynamic>>> emploisParSemaine = {};

  @override
  void initState() {
    super.initState();
    _chargerEmploisPasses();
  }

  Future<void> _chargerEmploisPasses() async {
    final prefs = await SharedPreferences.getInstance();
    final professeurId = prefs.getInt('idUtilisateur');

    if (professeurId == null) return;

    final resultats = await DBHelper.instance.getWhere(
      'emploi_du_temps',
      'professeur_id = ?',
      [professeurId],
    );

    final now = DateTime.now();
    final filtres = resultats.where((emploi) {
      if (emploi['date'] == null || emploi['heure_fin'] == null) return false;
      try {
        final dateStr = emploi['date'];
        final heureFinStr = emploi['heure_fin'];
        final dateFin = DateTime.parse('$dateStr $heureFinStr');
        return dateFin.isBefore(now);
      } catch (e) {
        return false;
      }
    }).toList();

    // Organiser par semaine
    Map<String, List<Map<String, dynamic>>> parSemaine = {};

    for (var emploi in filtres) {
      try {
        final date = DateTime.parse(emploi['date']);
        final debutSemaine = _getDebutSemaine(date);
        final finSemaine = debutSemaine.add(const Duration(days: 6));
        final cleSemaine = '${_formatDateCourt(debutSemaine)} - ${_formatDateCourt(finSemaine)}';

        if (!parSemaine.containsKey(cleSemaine)) {
          parSemaine[cleSemaine] = [];
        }
        parSemaine[cleSemaine]!.add(emploi);
      } catch (e) {
        // Ignore les erreurs de parsing
      }
    }

    // Trier chaque semaine par date puis par heure
    for (var semaine in parSemaine.keys) {
      parSemaine[semaine]!.sort((a, b) {
        final dateA = DateTime.parse(a['date']);
        final dateB = DateTime.parse(b['date']);

        if (dateA.isAtSameMomentAs(dateB)) {
          return a['heure_debut'].toString().compareTo(b['heure_debut'].toString());
        }
        return dateA.compareTo(dateB);
      });
    }

    setState(() {
      emploisPasses = filtres;
      emploisParSemaine = Map.fromEntries(
          parSemaine.entries.toList()
            ..sort((a, b) {
              // Trier les semaines de la plus récente à la plus ancienne
              final dateA = DateTime.parse(parSemaine[a.key]!.first['date']);
              final dateB = DateTime.parse(parSemaine[b.key]!.first['date']);
              return dateB.compareTo(dateA);
            })
      );
    });
  }

  DateTime _getDebutSemaine(DateTime date) {
    final jourDeLaSemaine = date.weekday;
    return date.subtract(Duration(days: jourDeLaSemaine - 1));
  }

  String _formatDateCourt(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}';
  }

  String _formatDateComplete(DateTime date) {
    final jours = ['', 'Lundi', 'Mardi', 'Mercredi', 'Jeudi', 'Vendredi', 'Samedi', 'Dimanche'];
    final mois = ['', 'Jan', 'Fév', 'Mar', 'Avr', 'Mai', 'Jun', 'Jul', 'Aoû', 'Sep', 'Oct', 'Nov', 'Déc'];

    return '${jours[date.weekday]} ${date.day} ${mois[date.month]} ${date.year}';
  }

  String _getStatutPresence(Map<String, dynamic> emploi) {
    // Cette fonction pourrait être étendue pour vérifier la présence réelle
    // Pour l'instant, on simule un statut basé sur l'ID
    final random = emploi['id'] % 3;
    switch (random) {
      case 0: return 'Présent';
      case 1: return 'Absent';
      default: return 'Non renseigné';
    }
  }

  Color _getCouleurStatut(String statut) {
    switch (statut) {
      case 'Présent': return Colors.green;
      case 'Absent': return Colors.red;
      default: return Colors.orange;
    }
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
                Text('Jour: ${emploi['jour'] ?? 'Non défini'}'),
                h(8),
                Text('Date: ${emploi['date'] ?? 'Non définie'}'),
                h(8),
                Text('Heure de début: ${emploi['heure_debut'] ?? 'Non définie'}'),
                h(8),
                Text('Heure de fin: ${emploi['heure_fin'] ?? 'Non définie'}'),
                h(8),
                Text('Salle: ${emploi['salle'] ?? 'Non définie'}'),
                h(8),
                Text('Récurrence: ${emploi['recurrence'] ?? 'Non définie'}'),
                h(8),
                Text('Créé le: ${emploi['created_at'] ?? 'Non définie'}'),
                h(8),
                Text('Mis à jour le: ${emploi['updated_at'] ?? 'Non définie'}'),
                h(8),
                Text('Statut: ${_getStatutPresence(emploi)}'),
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

  Widget _buildEmploiCard(Map<String, dynamic> emploi, bool isLastInDay) {
    final date = DateTime.parse(emploi['date']);
    final statut = _getStatutPresence(emploi);
    final couleurStatut = _getCouleurStatut(statut);

    return InkWell(
        onTap: () => _voirDetailsEmploi(emploi),
    child: Container(
    margin: EdgeInsets.only(
    left: 12,
    right: 12,
    top: 4,
    bottom: isLastInDay ? 12 : 4,
    ),
    child: Card(
    elevation: 2,
    shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(12),
    side: BorderSide(
    color: couleurStatut.withOpacity(0.3),
    width: 1,
    ),
    ),
    child: Container(
    decoration: BoxDecoration(
    borderRadius: BorderRadius.circular(12),
    gradient: LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [
    couleurStatut.withOpacity(0.1),
    Colors.white,
    ],
    stops: const [0.0, 0.1],
    ),
    ),
    child: ListTile(
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    leading: Container(
    width: 60,
    height: 60,
    decoration: BoxDecoration(
    color: couleurStatut.withOpacity(0.1),
    borderRadius: BorderRadius.circular(8),
    border: Border.all(color: couleurStatut.withOpacity(0.3)),
    ),
    child: Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
    Text(
    emploi['heure_debut'].toString().substring(0, 5),
    style: TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.bold,
    color: couleurStatut,
    ),
    ),
    const Text(
    'à',
    style: TextStyle(fontSize: 8, color: Colors.grey),
    ),
    Text(
    emploi['heure_fin'].toString().substring(0, 5),
    style: TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.bold,
    color: couleurStatut,
    ),
    ),
    ],
    ),
    ),
    title: Row(
    children: [
    Expanded(
    child: Text(
    'Salle ${emploi['salle']}',
    style: const TextStyle(
    fontWeight: FontWeight.bold,
    fontSize: 16,
    ),
    ),
    ),
    Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    decoration: BoxDecoration(
    color: couleurStatut,
    borderRadius: BorderRadius.circular(12),
    ),
    child: Text(
    statut,
    style: const TextStyle(
    color: Colors.white,
    fontSize: 10,
    fontWeight: FontWeight.bold,
    ),
    ),
    ),
    ],
    ),
    subtitle: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      h(4),
    Row(
    children: [
    Icon(Icons.calendar_today, size: 14, color: Colors.grey[600]),
      h(4),
    Text(
    _formatDateComplete(date),
    style: TextStyle(
    color: Colors.grey[600],
    fontSize: 13,
    ),
    ),
    ],
    ),
        h(2),
    Row(
    children: [
    Icon(Icons.repeat, size: 14, color: Colors.grey[600]),
      h(4),
    Text(
    emploi['recurrence'] ?? 'Non défini',
    style: TextStyle(
    color: Colors.grey[600],
    fontSize: 13,
    ),
    ),
    ],
    ),
    ],
    ),
    trailing: Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
    Icon(
    Icons.history,
    color: Colors.grey[400],
    size: 20,
    ),
    Text(
    'Terminé',
    style: TextStyle(
    color: Colors.grey[500],
    fontSize: 10,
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

  Widget _buildSectionSemaine(String semaine, List<Map<String, dynamic>> emplois) {
    // Grouper les emplois par jour
    Map<String, List<Map<String, dynamic>>> emploisParJour = {};

    for (var emploi in emplois) {
      final date = DateTime.parse(emploi['date']);
      final cleJour = _formatDateComplete(date);

      if (!emploisParJour.containsKey(cleJour)) {
        emploisParJour[cleJour] = [];
      }
      emploisParJour[cleJour]!.add(emploi);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          margin: const EdgeInsets.fromLTRB(12, 16, 12, 8),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [mainColor, mainColor.withOpacity(0.8)],
            ),
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: mainColor.withOpacity(0.3),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              const Icon(Icons.date_range, color: Colors.white, size: 24),
              h(12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Semaine du',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                    Text(
                      semaine,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${emplois.length} cours',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),

        // Emplois de la semaine
        ...emploisParJour.entries.map((entry) {
          final jour = entry.key;
          final emploisJour = entry.value;

          return Column(
            children: emploisJour.asMap().entries.map((emploiEntry) {
              final index = emploiEntry.key;
              final emploi = emploiEntry.value;
              final isLastInDay = index == emploisJour.length - 1;

              return _buildEmploiCard(emploi, isLastInDay);
            }).toList(),
          );
        }).toList(),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async => false,
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Historique des cours"),
          leading: Navigator.canPop(context)
              ? IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => Firstemploitemps()),
            ),
          )
              : null,
          backgroundColor: mainColor,
          elevation: 0,
        ),
        backgroundColor: Colors.grey[50],
        body: emploisPasses.isEmpty
            ? Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.history_edu,
                size: 80,
                color: Colors.grey[400],
              ),
          h(16),
              Text(
                'Aucun cours passé',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[600],
                ),
              ),
              h(8),
              Text(
                'Vos cours terminés apparaîtront ici',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[500],
                ),
              ),
            ],
          ),
        )
            : SingleChildScrollView(
          child: Column(
            children: [
              h(8),

              // Statistiques en en-tête
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStatistique(
                      Icons.school,
                      '${emploisPasses.length}',
                      'Cours donnés',
                      Colors.blue,
                    ),
                    _buildStatistique(
                      Icons.calendar_view_week,
                      '${emploisParSemaine.length}',
                      'Semaines',
                      Colors.green,
                    ),
                    _buildStatistique(
                      Icons.schedule,
                      '${_calculerHeuresTotal()}h',
                      'Heures totales',
                      Colors.orange,
                    ),
                  ],
                ),
              ),

              // Liste des emplois par semaine
              ...emploisParSemaine.entries.map((entry) =>
                  _buildSectionSemaine(entry.key, entry.value)),

              h(20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatistique(IconData icon, String valeur, String label, Color couleur) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: couleur.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: couleur, size: 24),
        ),
        h(8),
        Text(
          valeur,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: couleur,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  int _calculerHeuresTotal() {
    int totalMinutes = 0;

    for (var emploi in emploisPasses) {
      try {
        final debut = emploi['heure_debut'].toString().split(':');
        final fin = emploi['heure_fin'].toString().split(':');

        final minutesDebut = int.parse(debut[0]) * 60 + int.parse(debut[1]);
        final minutesFin = int.parse(fin[0]) * 60 + int.parse(fin[1]);

        totalMinutes += minutesFin - minutesDebut;
      } catch (e) {
        // Ignore les erreurs de parsing
      }
    }

    return (totalMinutes / 60).round();
  }
}
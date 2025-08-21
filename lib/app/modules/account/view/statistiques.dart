import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../databases/db_helper.dart';
import '../../../../utils/colors.dart';
import '../../../components/button_components.dart';
import '../../../components/space.dart';
import '../../dashbord/View/dashbord.dart';
import 'account.dart';

class StatistiquesPage extends StatefulWidget {
  const StatistiquesPage({super.key});

  @override
  State<StatistiquesPage> createState() => _StatistiquesPageState();
}

class _StatistiquesPageState extends State<StatistiquesPage> {
  final DBHelper _dbHelper = DBHelper.instance;
  double? salaireHoraire;
  int heuresMois = 0;
  int heuresTotales = 0;
  int etudiantsAbsents = 0;
  double salaireMensuel = 0.0;
  double salaireTotal = 0.0;

  @override
  void initState() {
    super.initState();
    _chargerStatistiques();
  }

  Future<void> _chargerStatistiques() async {
    final prefs = await SharedPreferences.getInstance();
    final professeurId = prefs.getInt('idUtilisateur');
    if (professeurId == null) return;

    final ecoles = await _dbHelper.getWhere('ecole', 'professeur_id = ?', [professeurId]);
    if (ecoles.isNotEmpty) {
      salaireHoraire = ecoles[0]['salaire_horaire']?.toDouble() ?? 0.0;
    }

    final now = DateTime.now();
    final debutMois = DateTime(now.year, now.month, 1);
    final presencesMois = await _dbHelper.getWhere(
      'presence_prof',
      'professeur_id = ? AND date >= ?',
      [professeurId, debutMois.toIso8601String().split('T')[0]],
    );
    heuresMois = _calculerHeuresTotales(presencesMois);

    final toutesPresences = await _dbHelper.getWhere('presence_prof', 'professeur_id = ?', [professeurId]);
    heuresTotales = _calculerHeuresTotales(toutesPresences);

    final presencesEtudiants = await _dbHelper.getWhere(
      'presence_etudiant',
      'emploi_id IN (SELECT id FROM emploi_du_temps WHERE professeur_id = ?) AND date_presence >= ? AND statut = ?',
      [professeurId, debutMois.toIso8601String().split('T')[0], 'Absent'],
    );
    etudiantsAbsents = presencesEtudiants.length;

    salaireMensuel = salaireHoraire! * heuresMois;
    salaireTotal = salaireHoraire! * heuresTotales;

    setState(() {});
  }

  int _calculerHeuresTotales(List<Map<String, dynamic>> presences) {
    int totalHeures = 0;
    for (var presence in presences) {
      final arrivee = TimeOfDay.fromDateTime(DateTime.parse('1970-01-01 ${presence['heure_arrivee']}'));
      final depart = TimeOfDay.fromDateTime(DateTime.parse('1970-01-01 ${presence['heure_depart']}'));
      int heures = depart.hour - arrivee.hour;
      int minutes = depart.minute - arrivee.minute;
      if (minutes < 0) {
        heures -= 1;
        minutes += 60;
      }
      totalHeures += heures;
      if (minutes >= 30) totalHeures += 1;
    }
    return totalHeures;
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.2),
          child: Icon(icon, color: color),
        ),
        title: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(value, style: const TextStyle(fontSize: 16)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Statistiques'),
        leading: Navigator.canPop(context)
            ? IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => Account())
          ),
        )
            : null,
        centerTitle: true,
        backgroundColor: mainColor,
      ),
      body: WillPopScope(
        onWillPop: () async {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => Dashbord()),
          );
          return false; // Empêche la navigation arrière
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              _buildStatCard('Étudiants absents ce mois', '$etudiantsAbsents', Icons.person_off, Colors.red),
              _buildStatCard('Heures travaillées ce mois', '$heuresMois h', Icons.access_time, Colors.blue),
              _buildStatCard('Salaire mensuel', '${salaireMensuel.toStringAsFixed(2)} FCFA', Icons.payments, Colors.green),
              const Divider(height: 30),
              _buildStatCard('Heures totales', '$heuresTotales h', Icons.timelapse, Colors.orange),
              _buildStatCard('Salaire total', '${salaireTotal.toStringAsFixed(2)} FCFA', Icons.account_balance_wallet, Colors.teal),
              h(10),
              Container(
                padding: const EdgeInsets.all(10.0),
                child: InkWell(
                  onTap: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => Dashbord()),
                    );
                  },
                  child: ButtonComponent(txtButton: " Retour ", loginColor: loginButtonColor),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
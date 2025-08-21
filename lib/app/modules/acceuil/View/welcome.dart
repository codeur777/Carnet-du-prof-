import 'package:carnet_du_prof/app/components/button_components.dart';
import 'package:carnet_du_prof/app/components/text_components.dart';
import 'package:carnet_du_prof/app/modules/dashbord/View/dashbord.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../databases/db_helper.dart';
import '../../../../utils/colors.dart';
import '../../../components/space.dart';

class Welcome extends StatefulWidget {
  const Welcome({super.key});

  @override

  State<Welcome> createState() => _WelcomeState();
}

class _WelcomeState extends State<Welcome> {
  List<Map<String, dynamic>> notifications = [];

  @override
  void initState() {
    super.initState();
    _AloadNotifications();
    // Vous pouvez ajouter des initialisations ici si nécessaire
  }
  Future<void> _AloadNotifications() async {

    final prefs = await SharedPreferences.getInstance();
    final professeurId = prefs.getInt('idUtilisateur');
    if (professeurId == null) {
      setState(() {
        notifications = [];
      });
      print('Aucun professeurId trouvé dans SharedPreferences');
      return;
    }

    final dbHelper = DBHelper.instance;
    final now = DateTime.now();

    try {
      final notificationsData = await dbHelper.getWhere(
        'notifications',
        'professeur_id = ?',
        [professeurId],
      );
      print('Notifications chargées (brutes): $notificationsData');

      final recentThreshold = now.subtract(const Duration(days: 7));
      for (var notification in notificationsData) {
        final dateEnvoi = DateTime.parse(notification['date_envoi'] ?? now.toIso8601String());
        if (dateEnvoi.isBefore(now) && notification['est_envoyee'] == 0) {
          await dbHelper.updateNotifications(
            {'est_envoyee': 1},
            'id = ?',
            [notification['id']],
          );
          notification['est_envoyee'] = 1;
        }
      }

      final recentNotifications = notificationsData.where((notification) {
        final dateEnvoi = DateTime.parse(notification['date_envoi'] ?? now.toIso8601String());
        return dateEnvoi.isAfter(recentThreshold) || dateEnvoi.isAtSameMomentAs(now) || dateEnvoi.isBefore(now);
      }).toList();

      final filteredNotifications = recentNotifications.where((n) => n['est_envoyee'] == 1).toList();
      filteredNotifications.sort((a, b) {
        final dateA = DateTime.parse(a['date_envoi'] ?? now.toIso8601String());
        final dateB = DateTime.parse(b['date_envoi'] ?? now.toIso8601String());
        return dateB.compareTo(dateA); // Décroissant
      });

      print('Notifications récentes triées et filtrées: $filteredNotifications');
      setState(() {
        notifications = filteredNotifications;
      });
    } catch (e) {
      print('Erreur lors du chargement des notifications: $e');
      setState(() {
        notifications = [];
      });
    }
  }
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async => false,
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            // Dégradé de fond
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFFF7E7CE),
                Color(0xFFB8860B)
              ],
            ),
          ),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.school,
                    color: Colors.white,
                    size: 100,
                  ),
                  h(24),
                  TextComponents(txt: 'Carnet du Prof', txtSize: 32, fw: FontWeight.bold, color: Colors.white),
                  h(16),
                  TextComponents(txt: 'Gérez votre emploi du temps, vos étudiants et vos présences', txtSize: 18, color: Colors.white, textAlign: TextAlign.center),
                  h(40),
                  ButtonComponent(txtButton: 'Commencer', loginColor: loginButtonColor,
                      onTap: () {
                    // Action à effectuer lors du clic sur le bouton
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (_) => Dashbord()),
                        );// Remplacez par la route de votre page de connexion
                  }),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

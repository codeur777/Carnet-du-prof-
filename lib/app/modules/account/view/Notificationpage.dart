import 'dart:async';

import 'package:carnet_du_prof/app/modules/dashbord/View/dashbord.dart';
import 'package:flutter/material.dart';
import 'package:carnet_du_prof/databases/db_helper.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../utils/colors.dart';
import '../../../components/button_components.dart';
import '../../../components/space.dart';

class Notificationpage extends StatefulWidget {
  const Notificationpage({super.key});

  @override
  State<Notificationpage> createState() => _NotificationpageState();
}

class _NotificationpageState extends State<Notificationpage> {
  List<Map<String, dynamic>> notifications = [];
  late Timer _timer; // Timer pour recharger périodiquement

  @override
  void initState() {
    super.initState();
    _loadNotifications();
    // Démarrer le Timer pour vérifier les mises à jour toutes les 5 secondes
    _timer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (mounted) _loadNotifications(); // Recharger uniquement si le widget est monté
    });
  }

  @override
  void dispose() {
   _timer.cancel(); // Arrêter le Timer lorsque la page est disposée
    super.dispose();
  }

  Future<void> _loadNotifications() async {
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
      if (mounted) {
        setState(() {
          notifications = filteredNotifications;
        });
      }
    } catch (e) {
      print('Erreur lors du chargement des notifications: $e');
      if (mounted) {
        setState(() {
          notifications = [];
        });
      }
    }
  }

  void _markAsRead(int notificationId) async {
    await DBHelper.instance.updateNotifications(
      {'est_lu': 1},
      'id = ?',
      [notificationId],
    );
    _loadNotifications(); // Recharger pour refléter le changement
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async => false,
      child: Scaffold(
        backgroundColor: goldColor,
        appBar: AppBar(
          backgroundColor: mainColor,
          leading: Navigator.canPop(context)
              ? IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => Dashbord())
            ),
          )
              : null,
          centerTitle: true,
          title: Text(
            "Notifications",
            style: TextStyle(
              fontSize: 20.0,
              color: Colors.black87,
              fontWeight: FontWeight.bold,
              fontFamily: "Bold",
            ),
            textAlign: TextAlign.center,
          ),
        ),
        body: Column(
          children: [
            h(10),
            Expanded(
              child: notifications.isEmpty
                  ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(25.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircleAvatar(
                        radius: 120.0,
                        backgroundColor: homeBg,
                        child: Center(
                          child: Icon(
                            Icons.notifications_off_outlined,
                            color: mainColor,
                            size: 100.0,
                          ),
                        ),
                      ),
                      h(30.0),
                      Text(
                        "Aucune notifications",
                        style: TextStyle(
                          fontSize: 24.0,
                          color: Colors.black87,
                          fontWeight: FontWeight.bold,
                          fontFamily: "Bold",
                        ),
                      ),
                      h(5.0),
                      Text(
                        "Vous pourriez voir vos notifications ici",
                        style: TextStyle(
                          fontSize: 16.0,
                          color: Colors.grey,
                        ),
                      ),
                      h(30.0),
                      InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => Dashbord()),
                          );
                        },
                        child: ButtonComponent(txtButton: "Retour à l'accueil"),
                      ),
                    ],
                  ),
                ),
              )
                  : ListView.builder(
                padding: const EdgeInsets.all(16.0),
                itemCount: notifications.length,
                itemBuilder: (context, index) {
                  final notification = notifications[index];
                  final isRead = notification['est_lu'] == 1;
                  final isEvent = notification['evenement_id'] != null &&
                      notification['evenement_id'] is int &&
                      notification['evenement_id'] > 0;
                  final isEmploi = notification['emploi_id'] != null &&
                      notification['emploi_id'] is int &&
                      notification['emploi_id'] > 0;

                  return GestureDetector(
                    onTap: () {
                      _markAsRead(notification['id']);
                    },
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 10.0),
                      padding: const EdgeInsets.all(10.0),
                      decoration: BoxDecoration(
                        color: isRead ? Colors.green[100] : Colors.red[100],
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                      child: ListTile(
                        title: Text(
                          notification['titre'] ?? 'Sans titre',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: isRead ? Colors.green[800] : Colors.red[800],
                          ),
                        ),
                        subtitle: Text(
                          '${notification['message'] ?? 'Sans message'}'
                              '${isEvent ? ' (Événement)' : isEmploi ? ' (Emploi du temps)' : ' (Inconnu)'}',
                          style: TextStyle(
                            color: isRead ? Colors.green[600] : Colors.red[600],
                          ),
                        ),
                        trailing: Text(
                          notification['date_envoi'] != null
                              ? notification['date_envoi'].toString().split('T').first
                              : 'Date inconnue',
                          style: TextStyle(
                            color: isRead ? Colors.green[600] : Colors.red[600],
                          ),
                        ),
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
import 'package:carnet_du_prof/app/modules/gestionevenement/View/Firstevent.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import '../../../../databases/db_helper.dart';
import '../../../../utils/colors.dart';
import '../../../components/button_components.dart';
import '../../../components/space.dart';
import '../../account/controller/notification_service.dart';

class Firstevent extends StatefulWidget {
  const Firstevent({super.key});

  @override
  State<Firstevent> createState() => _FirsteventState();
}

class _FirsteventState extends State<Firstevent> {
  final TextEditingController titreController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController dateController = TextEditingController();
  final TextEditingController heureDebutController = TextEditingController();
  final TextEditingController heureFinController = TextEditingController();

  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

  @override
  void initState() {
    super.initState();
    _initializeNotifications();
    _AloadNotifications();
  }
  List<Map<String, dynamic>> notifications = [];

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
  Future<void> _initializeNotifications() async {
    tzdata.initializeTimeZones();
    const AndroidInitializationSettings androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    final InitializationSettings initSettings = InitializationSettings(android: androidInit);
    await flutterLocalNotificationsPlugin.initialize(initSettings);

    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'event_channel',
      'Événements',
      importance: Importance.max,
    );
    await flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);
  }

  Future<void> _choisirDate() async {
    final DateTime? dateSelectionnee = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
      helpText: 'Choisissez la date de l\'événement',
    );

    if (dateSelectionnee != null) {
      final dateFormatee = "${dateSelectionnee.year.toString().padLeft(4, '0')}-"
          "${dateSelectionnee.month.toString().padLeft(2, '0')}-"
          "${dateSelectionnee.day.toString().padLeft(2, '0')}";
      setState(() {
        dateController.text = dateFormatee;
      });
    }
  }

  Future<void> _choisirHeureDebut() async {
    final TimeOfDay? heureSelectionnee = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (heureSelectionnee != null) {
      final heureFormatee = heureSelectionnee.hour.toString().padLeft(2, '0') +
          ':' +
          heureSelectionnee.minute.toString().padLeft(2, '0');
      setState(() {
        heureDebutController.text = heureFormatee;
      });
    }
  }

  Future<void> _choisirHeureFin() async {
    final heureDebut = heureDebutController.text.isNotEmpty
        ? TimeOfDay(
      hour: int.parse(heureDebutController.text.split(':')[0]),
      minute: int.parse(heureDebutController.text.split(':')[1]),
    )
        : null;

    final TimeOfDay? heureSelectionnee = await showTimePicker(
      context: context,
      initialTime: heureDebut ?? TimeOfDay.now(),
    );

    if (heureSelectionnee != null) {
      if (heureDebut != null) {
        final debutMinutes = heureDebut.hour * 60 + heureDebut.minute;
        final finMinutes = heureSelectionnee.hour * 60 + heureSelectionnee.minute;
        if (finMinutes <= debutMinutes) {
          _afficherMessage("L'heure de fin doit être après l'heure de début", false);
          return;
        }
      }
      final heureFormatee = heureSelectionnee.hour.toString().padLeft(2, '0') +
          ':' +
          heureSelectionnee.minute.toString().padLeft(2, '0');
      setState(() {
        heureFinController.text = heureFormatee;
      });
    }
  }

  Future<void> _ajouterEvenement() async {
    final prefs = await SharedPreferences.getInstance();
    final profId = prefs.getInt('idUtilisateur') ?? 0;

    final titre = titreController.text.trim();
    final description = descriptionController.text.trim();
    final date = dateController.text.trim();
    final debut = heureDebutController.text.trim();
    final fin = heureFinController.text.trim();

    if ([titre, description, date, debut, fin].any((e) => e.isEmpty)) {
      _afficherMessage("Tous les champs sont obligatoires", false);
      return;
    }

    final dbHelper = DBHelper.instance;
    final existingEvents = await dbHelper.rawQuery(
      'SELECT * FROM evenement WHERE professeur_id = ? AND date = ? AND ('
          '(heure_debut <= ? AND heure_fin > ?) OR '
          '(heure_debut < ? AND heure_fin >= ?) OR '
          '(heure_debut >= ? AND heure_fin <= ?))',
      [
        profId,
        date,
        debut,
        debut,
        fin,
        fin,
        debut,
        fin,
      ],
    );

    if (existingEvents.isNotEmpty) {
      _afficherMessage("Un événement existe déjà à cette date et créneau horaire", false);
      return;
    }

    final evenement = {
      'titre': titre,
      'description': description,
      'date': date,
      'heure_debut': debut,
      'heure_fin': fin,
      'professeur_id': profId,
    };

    final eventId = await DBHelper.instance.ajouterEvenement(evenement);
    print('Événement ajouté, ID: $eventId');

    await _planifierNotifications(eventId, date, debut, profId);

    _afficherMessage("Événement ajouté avec succès", true);
    _viderChamps();
  }

  Future<void> _planifierNotifications(int eventId, String dateStr, String debutStr, int profId) async {
    final now = DateTime.now();
    final dateParts = dateStr.split('-');
    final debutParts = debutStr.split(':');
    final scheduledDateTime = DateTime(
      int.parse(dateParts[0]),
      int.parse(dateParts[1]),
      int.parse(dateParts[2]),
      int.parse(debutParts[0]),
      int.parse(debutParts[1]),
    );

    final titre = titreController.text.trim();
    print('Titre utilisé pour la notification: "$titre"');
    print('Heure de début utilisée: $debutStr');

    final oneHourBefore = scheduledDateTime.subtract(const Duration(hours: 1));
    if (oneHourBefore.isAfter(now)) {
      try {
        await NotificationService.planifierNotification(
          id: eventId * 10,
          titre: 'Rappel Événement',
          message: 'L\'événement "$titre" débute dans 1 heure à $debutStr',
          dateHeure: oneHourBefore,
          emploiId: eventId,
        );
        final notificationId = await DBHelper.instance.insert('notifications', {
          'titre': 'Rappel Événement',
          'message': 'L\'événement "$titre" débute dans 1 heure à $debutStr',
          'date_envoi': oneHourBefore.toIso8601String(),
          'est_programmee': 1,
          'est_envoyee': 0,
          'est_lu': 0, // Nouveau champ
          'professeur_id': profId,
          'evenement_id': eventId,
        });
        print('Notification 1h avant planifiée, ID: $notificationId, événement_id: $eventId');
      } catch (e) {
        print('Erreur lors de la planification de la notification 1h: $e');
      }
    }

    final fiveMinutesBefore = scheduledDateTime.subtract(const Duration(minutes: 5));
    if (fiveMinutesBefore.isAfter(now)) {
      try {
        await NotificationService.planifierNotification(
          id: eventId * 10 + 1,
          titre: 'Rappel Événement',
          message: 'L\'événement "$titre" débute dans 5 minutes à $debutStr',
          dateHeure: fiveMinutesBefore,
          emploiId: eventId,
        );
        final notificationId = await DBHelper.instance.insert('notifications', {
          'titre': 'Rappel Événement',
          'message': 'L\'événement "$titre" débute dans 5 minutes à $debutStr',
          'date_envoi': fiveMinutesBefore.toIso8601String(),
          'est_programmee': 1,
          'est_envoyee': 0,
          'est_lu': 0, // Nouveau champ
          'professeur_id': profId,
          'evenement_id': eventId,
        });
        print('Notification 5min avant planifiée, ID: $notificationId, événement_id: $eventId');
      } catch (e) {
        print('Erreur lors de la planification de la notification 5min: $e');
      }
    }

    // Notification à l'heure exacte (corrigée)
    if (scheduledDateTime.isAfter(now) || scheduledDateTime.isAtSameMomentAs(now)) {
      try {
        await NotificationService.planifierNotification(
          id: eventId * 10 + 2,
          titre: 'Début Événement',
          message: 'L\'événement "$titre" commence maintenant à $debutStr',
          dateHeure: scheduledDateTime,
          emploiId: eventId,
        );
        final notificationId = await DBHelper.instance.insert('notifications', {
          'titre': 'Début Événement',
          'message': 'L\'événement "$titre" commence maintenant à $debutStr',
          'date_envoi': scheduledDateTime.toIso8601String(),
          'est_programmee': 1,
          'est_envoyee': 0,
          'est_lu': 0, // Nouveau champ
          'professeur_id': profId,
          'evenement_id': eventId,
        });
        print('Notification à l\'heure exacte planifiée, ID: $notificationId, événement_id: $eventId');
      } catch (e) {
        print('Erreur lors de la planification de la notification à l\'heure exacte: $e');
      }
    }
  }

  void _viderChamps() {
    titreController.clear();
    descriptionController.clear();
    dateController.clear();
    heureDebutController.clear();
    heureFinController.clear();
  }

  void _afficherMessage(String msg, bool success) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: success ? Colors.green : Colors.red,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async => false,
      child: Scaffold(
        appBar: AppBar(
          leading: Navigator.canPop(context)
              ? IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => Secondevent())
            ),
          )
              : null,
          title: Text("Nouvel Événement"),
          backgroundColor: mainColor,
        ),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: SingleChildScrollView(
            child: Column(
              children: [
                h(40),
                TextField(
                  controller: titreController,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(),
                    hintText: 'Titre',
                  ),
                ),
                h(10),
                TextField(
                  controller: descriptionController,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(),
                    hintText: 'Description',
                  ),
                ),
                h(10),
                TextField(
                  controller: dateController,
                  readOnly: true,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(),
                    hintText: 'Date (ex: 2025-07-18)',
                    suffixIcon: IconButton(
                      icon: Icon(Icons.calendar_today),
                      onPressed: _choisirDate,
                    ),
                  ),
                  onTap: _choisirDate,
                ),
                h(10),
                TextField(
                  controller: heureDebutController,
                  readOnly: true,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(),
                    hintText: 'Heure Début (ex: 08:00)',
                    suffixIcon: IconButton(
                      icon: Icon(Icons.access_time),
                      onPressed: _choisirHeureDebut,
                    ),
                  ),
                  onTap: _choisirHeureDebut,
                ),
                h(10),
                TextField(
                  controller: heureFinController,
                  readOnly: true,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(),
                    hintText: 'Heure Fin (ex: 10:00)',
                    suffixIcon: IconButton(
                      icon: Icon(Icons.access_time),
                      onPressed: _choisirHeureFin,
                    ),
                  ),
                  onTap: _choisirHeureFin,
                ),
                h(20),
                InkWell(
                  onTap: _ajouterEvenement,
                  child: ButtonComponent(txtButton: "Enregistrer", loginColor: mainColor),
                ),
                h(20),
                InkWell(
                  onTap: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => Secondevent()),
                    );
                  },
                  child: ButtonComponent(txtButton: " Retour ", loginColor: loginButtonColor),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
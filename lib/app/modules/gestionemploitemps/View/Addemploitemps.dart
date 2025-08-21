import 'package:carnet_du_prof/app/modules/gestionemploitemps/View/Firstemploitemps.dart';
import 'package:carnet_du_prof/utils/colors.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import '../../../../databases/db_helper.dart';
import '../../../components/space.dart';
import '../../account/controller/notification_service.dart';

class Addemploitemps extends StatefulWidget {
  const Addemploitemps({super.key});

  @override
  State<Addemploitemps> createState() => _AddemploitempsState();
}

class _AddemploitempsState extends State<Addemploitemps> {
  final _formKey = GlobalKey<FormState>();
  List<Map<String, dynamic>> ecoles = [];
  List<Map<String, dynamic>> classes = [];
  List<Map<String, dynamic>> matieres = [];
  int? ecoleId;
  int? classeId;
  int? matiereId;
  String? jourSelectionne;
  String? recurrence;
  DateTime? date;
  final salleController = TextEditingController();
  TimeOfDay? heureDebut;
  TimeOfDay? heureFin;
  final List<String> jours = [
    'Lundi',
    'Mardi',
    'Mercredi',
    'Jeudi',
    'Vendredi',
    'Samedi',
    'Dimanche',
  ];
  final List<String> recurrenceList = ['Journalière', 'Hebdomadaire', 'Mensuelle'];

  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

  @override
  void initState() {
    super.initState();
    _chargerDonnees();
    _initializeNotifications();
    _AloadNotifications();
  }

  List<Map<String, dynamic>> notifications = [];

  Future<bool> _verifierAppelOuAutopresence(int emploiId) async {
    final appels = await DBHelper.instance.getWhere('presence_etudiant', 'emploi_id = ?', [emploiId]);
    final autopresences = await DBHelper.instance.getWhere('presence_prof', 'emploi_id = ?', [emploiId]);
    return appels.isNotEmpty || autopresences.isNotEmpty;
  }

  Future<void> _initializeNotifications() async {
    tzdata.initializeTimeZones();
    const AndroidInitializationSettings androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    final InitializationSettings initSettings = InitializationSettings(android: androidInit);
    await flutterLocalNotificationsPlugin.initialize(initSettings);

    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'emploi_channel',
      'Emploi du Temps',
      importance: Importance.max,
    );
    await flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);
  }

  Future<void> _chargerDonnees() async {
    final prefs = await SharedPreferences.getInstance();
    final idProf = prefs.getInt('idUtilisateur');
    if (idProf != null) {
      ecoles = await DBHelper.instance.getWhere('ecole', 'professeur_id = ?', [idProf]);
      matieres = await DBHelper.instance.getWhere('matiere', 'professeur_id = ?', [idProf]);
      setState(() {});
    }
  }

  Future<void> _chargerClasses(int idEcole) async {
    classes = await DBHelper.instance.getWhere('classe', 'ecole_id = ?', [idEcole]);
    setState(() {});
  }

  Future<void> _pickDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        date = picked;
      });
    }
  }

  Future<void> _pickTime(bool isDebut) async {
    TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() {
        if (isDebut) {
          heureDebut = picked;
        } else {
          heureFin = picked;
        }
      });
    }
  }

  Future<void> _enregistrerEmploi() async {
    if (_formKey.currentState!.validate() &&
        jourSelectionne != null &&
        recurrence != null &&
        ecoleId != null &&
        classeId != null &&
        matiereId != null &&
        date != null &&
        heureDebut != null &&
        heureFin != null) {
      final debutMinutes = heureDebut!.hour * 60 + heureDebut!.minute;
      final finMinutes = heureFin!.hour * 60 + heureFin!.minute;
      if (finMinutes <= debutMinutes) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Heure de fin doit être supérieure à l’heure de début')),
        );
        return;
      }

      final prefs = await SharedPreferences.getInstance();
      final professeurId = prefs.getInt('idUtilisateur');
      if (professeurId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Erreur : Utilisateur non connecté')),
        );
        return;
      }

      final existingEmplois = await DBHelper.instance.rawQuery(
        'SELECT * FROM emploi_du_temps WHERE professeur_id = ? AND classe_id = ? AND jour = ? AND ('
            '(heure_debut <= ? AND heure_fin > ?) OR '
            '(heure_debut < ? AND heure_fin >= ?) OR '
            '(heure_debut >= ? AND heure_fin <= ?))',
        [
          professeurId,
          classeId,
          jourSelectionne,
          TimeOfDay(hour: heureDebut!.hour, minute: heureDebut!.minute).format(context),
          TimeOfDay(hour: heureDebut!.hour, minute: heureDebut!.minute).format(context),
          TimeOfDay(hour: heureFin!.hour, minute: heureFin!.minute).format(context),
          TimeOfDay(hour: heureFin!.hour, minute: heureFin!.minute).format(context),
          TimeOfDay(hour: heureDebut!.hour, minute: heureDebut!.minute).format(context),
          TimeOfDay(hour: heureFin!.hour, minute: heureFin!.minute).format(context),
        ],
      );

      if (existingEmplois.isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Un emploi du temps existe déjà dans cet intervalle')),
        );
        return;
      }

      final data = {
        'jour': jourSelectionne!,
        'date': date!.toIso8601String().split('T').first,
        'salle': salleController.text.trim(),
        'heure_debut': heureDebut!.format(context),
        'heure_fin': heureFin!.format(context),
        'recurrence': recurrence!,
        'updated_at': DateTime.now().toIso8601String(),
        'ecole_id': ecoleId,
        'classe_id': classeId,
        'professeur_id': professeurId,
        'matiere_id': matiereId,
      };

      final emploiId = await DBHelper.instance.insert('emploi_du_temps', data);

      // Vérification après enregistrement
      final hasPresence = await _verifierAppelOuAutopresence(emploiId);
      if (hasPresence) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Attention : Une présence existe déjà pour cet emploi.')),
        );
      }

      final notificationData = {
        'titre': 'Rappel Emploi du Temps',
        'message': 'L\'emploi du temps pour ${jourSelectionne!} à ${heureDebut!.format(context)} commence bientôt.',
        'date_envoi': DateTime.now().toIso8601String(),
        'est_programmee': 1,
        'est_envoyee': 0,
        'est_lu': 0,
        'professeur_id': professeurId,
        'emploi_id': emploiId,
      };
      await DBHelper.instance.insert('notifications', notificationData);

      await _planifierNotifications(emploiId, date!, heureDebut!, professeurId);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Emploi du temps ajouté avec succès')),
      );
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const Addemploitemps()));
    }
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

  Future<void> _planifierNotifications(int emploiId, DateTime date, TimeOfDay heureDebut, int professeurId) async {
    final now = DateTime.now();
    final scheduledDateTime = DateTime(
      date.year,
      date.month,
      date.day,
      heureDebut.hour,
      heureDebut.minute,
    );

    if (scheduledDateTime.isAfter(now) || scheduledDateTime.isAtSameMomentAs(now)) {
      await NotificationService.planifierNotification(
        id: emploiId * 10 + 2,
        titre: 'Début Emploi du Temps',
        message: 'Votre emploi du temps commence maintenant à ${heureDebut.format(context)}',
        dateHeure: scheduledDateTime,
        emploiId: emploiId,
      );
      final notificationId = await DBHelper.instance.insert('notifications', {
        'titre': 'Début Emploi du Temps',
        'message': 'Votre emploi du temps commence maintenant à ${heureDebut.format(context)}',
        'date_envoi': scheduledDateTime.toIso8601String(),
        'est_programmee': 1,
        'est_envoyee': 0,
        'est_lu': 0,
        'professeur_id': professeurId,
        'emploi_id': emploiId,
      });
      print('Notification à l\'heure exacte planifiée, ID: $notificationId, emploi_id: $emploiId');
    }

    final oneHourBefore = scheduledDateTime.subtract(const Duration(hours: 1));
    if (oneHourBefore.isAfter(now)) {
      await NotificationService.planifierNotification(
        id: emploiId * 10,
        titre: 'Rappel Emploi du Temps',
        message: 'Votre emploi du temps débute dans 1 heure à ${heureDebut.format(context)}',
        dateHeure: oneHourBefore,
        emploiId: emploiId,
      );
      print('Notification 1 heure avant planifiée avec succès pour l\'emploi $emploiId');
    }

    final fiveMinutesBefore = scheduledDateTime.subtract(const Duration(minutes: 5));
    if (fiveMinutesBefore.isAfter(now)) {
      await NotificationService.planifierNotification(
        id: emploiId * 10 + 1,
        titre: 'Rappel Emploi du Temps',
        message: 'Votre emploi du temps débute dans 5 minutes à ${heureDebut.format(context)}',
        dateHeure: fiveMinutesBefore,
        emploiId: emploiId,
      );
      print('Notification 5 minutes avant planifiée avec succès pour l\'emploi $emploiId');
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async => false,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: mainColor,
          leading: Navigator.canPop(context)
              ? IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => Firstemploitemps())),
          )
              : null,
          title: const Text('Ajouter un emploi du temps'),
        ),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: ListView(
              children: [
                DropdownButtonFormField<int>(
                  value: ecoleId,
                  decoration: const InputDecoration(labelText: 'École'),
                  items: ecoles.map((e) {
                    return DropdownMenuItem<int>(
                      value: e['id'],
                      child: Text(e['nom']),
                    );
                  }).toList(),
                  onChanged: (val) {
                    setState(() {
                      ecoleId = val;
                      classeId = null;
                      _chargerClasses(val!);
                    });
                  },
                  validator: (val) => val == null ? 'Choisir une école' : null,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<int>(
                  value: classeId,
                  decoration: const InputDecoration(labelText: 'Classe'),
                  items: classes.map((c) {
                    return DropdownMenuItem<int>(
                      value: c['id'],
                      child: Text(c['nom']),
                    );
                  }).toList(),
                  onChanged: (val) => setState(() => classeId = val),
                  validator: (val) => val == null ? 'Choisir une classe' : null,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<int>(
                  value: matiereId,
                  decoration: const InputDecoration(labelText: 'Matière'),
                  items: matieres.map((m) {
                    return DropdownMenuItem<int>(
                      value: m['id'],
                      child: Text(m['nom']),
                    );
                  }).toList(),
                  onChanged: (val) => setState(() => matiereId = val),
                  validator: (val) => val == null ? 'Choisir une matière' : null,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: jourSelectionne,
                  decoration: const InputDecoration(labelText: 'Jour'),
                  items: jours.map((j) {
                    return DropdownMenuItem(value: j, child: Text(j));
                  }).toList(),
                  onChanged: (val) => setState(() => jourSelectionne = val),
                  validator: (val) => val == null ? 'Choisir un jour' : null,
                ),
                const SizedBox(height: 12),
                ListTile(
                  title: Text(date == null
                      ? 'Choisir une date'
                      : 'Date: ${date!.toLocal().toString().split(' ')[0]}'),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: _pickDate,
                ),
                const SizedBox(height: 12),
                ListTile(
                  title: Text(heureDebut == null
                      ? 'Choisir heure début'
                      : 'Heure début: ${heureDebut!.format(context)}'),
                  trailing: const Icon(Icons.access_time),
                  onTap: () => _pickTime(true),
                ),
                const SizedBox(height: 12),
                ListTile(
                  title: Text(heureFin == null
                      ? 'Choisir heure fin'
                      : 'Heure fin: ${heureFin!.format(context)}'),
                  trailing: const Icon(Icons.access_time),
                  onTap: () => _pickTime(false),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: salleController,
                  decoration: const InputDecoration(labelText: 'Salle'),
                  validator: (val) => val!.isEmpty ? 'Salle requise' : null,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: recurrence,
                  decoration: const InputDecoration(labelText: 'Récurrence'),
                  items: recurrenceList.map((r) {
                    return DropdownMenuItem(value: r, child: Text(r));
                  }).toList(),
                  onChanged: (val) => setState(() => recurrence = val),
                  validator: (val) => val == null ? 'Choisir la récurrence' : null,
                ),
                h(20),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: mainColor,
                    padding: const EdgeInsets.symmetric(vertical: 13.0),
                  ),
                  onPressed: _enregistrerEmploi,
                  child:  Text('Enregistrer',  style: TextStyle(
                    color: Colors.black, // couleur noire
                  ),),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
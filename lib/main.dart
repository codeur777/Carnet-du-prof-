import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'package:carnet_du_prof/utils/colors.dart';
import 'package:carnet_du_prof/app/modules/Splash/View/splash.dart';
import 'app/modules/account/controller/notification_service.dart';
import 'app/modules/sessionmanage/View/session_manager.dart';
import 'databases/db_helper.dart';
import 'package:permission_handler/permission_handler.dart';

// Déclaration globale
final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
FlutterLocalNotificationsPlugin();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    // Initialiser la timezone
    tzdata.initializeTimeZones();

    // ❗Décommenter la ligne ci-dessous pour réinitialiser la base pendant le dev :
     // await deleteDatabase(join(await getDatabasesPath(), 'carnet_prof.db'));

    // Initialisation des notifications
    const AndroidInitializationSettings androidInit =
    AndroidInitializationSettings('@mipmap/ic_launcher');
    const InitializationSettings initSettings =
    InitializationSettings(android: androidInit);
    await flutterLocalNotificationsPlugin.initialize(initSettings);

    // Définir le canal de notification
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'emploi_channel',
      'Emploi du Temps',
      importance: Importance.max, // Utilisation de importance au lieu de priority
    );
    await flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);

    // Demander la permission pour les alarmes exactes
    await _requestAlarmPermission();


    // Initialiser le service personnalisé de notification
    await NotificationService.init();

    // Initialisation de la base de données
    await DBHelper.instance.database;

    // Charger la session utilisateur
    await SessionManager.loadSession();

    runApp(const MyApp());
  } catch (e) {
    print('Erreur lors de l\'initialisation de l\'application : $e');
    runApp(const MaterialApp(
      home: Scaffold(
        body: Center(child: Text('Erreur d\'initialisation. Veuillez réessayer.')),
      ),
    ));
  }
}

Future<void> _requestAlarmPermission() async {
  var status = await Permission.scheduleExactAlarm.status;
  print('Statut de la permission SCHEDULE_EXACT_ALARM: $status');
  if (status.isDenied) {
    await Permission.scheduleExactAlarm.request();
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Carnet du Prof',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: mainColor),
        useMaterial3: true,
      ),
      debugShowCheckedModeBanner: false,
      home: Splash(),
    );
  }
}
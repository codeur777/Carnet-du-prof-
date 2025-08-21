import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tzData;
import '../../../../databases/db_helper.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    tzData.initializeTimeZones();
    const AndroidInitializationSettings initializationSettingsAndroid = AndroidInitializationSettings('@mipmap/ic_launcher');
    final InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
    );
    await _flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: _onDidReceiveNotificationResponse,
    );
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'general_channel',
      'Notifications Générales',
      importance: Importance.max,
    );
    await _flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);
    print('Canal general_channel créé avec succès');
  }

  static Future<void> _onDidReceiveNotificationResponse(NotificationResponse response) async {
    if (response.payload != null) {
      final payloadParts = response.payload!.split('|');
      if (payloadParts.length == 2) {
        final idType = int.parse(payloadParts[0]); // Peut être emploiId ou -evenementId
        final date = payloadParts[1];
        if (idType > 0) {
          await DBHelper.instance.update(
            'notifications',
            {'est_envoyee': 1, 'date_envoi': date},
            'emploi_id = ? AND est_envoyee = 0',
            [idType],
          );
          print('Notification marquée comme envoyée pour emploi $idType');
        } else {
          await DBHelper.instance.update(
            'notifications',
            {'est_envoyee': 1, 'date_envoi': date},
            'evenement_id = ? AND est_envoyee = 0',
            [-idType],
          );
          print('Notification marquée comme envoyée pour événement ${-idType}');
        }
      }
    }
  }

  static Future<void> planifierNotification({
    required int id,
    required String titre,
    required String message,
    required DateTime dateHeure,
    required int? emploiId,
    int? evenementId,
  }) async {
    try {
      final notificationId = (evenementId != null) ? -evenementId : emploiId;
      if (notificationId == null) throw Exception('emploiId ou evenementId requis');

      // Mettre à jour est_envoyee = 1 au moment du déclenchement
      await _flutterLocalNotificationsPlugin.zonedSchedule(
        id,
        titre,
        message,
        tz.TZDateTime.from(dateHeure, tz.local),
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'general_channel',
            'Notifications Générales',
            importance: Importance.max,
            playSound: true,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        payload: '$notificationId|${DateTime.now().toIso8601String()}',
      );
      print('Notification planifiée avec succès pour id $id à $dateHeure');
    } catch (e) {
      print('Erreur lors de la planification de la notification: $e');
    }
  }

  // Méthode pour vérifier et mettre à jour les notifications expirées
  static Future<void> checkAndUpdateNotifications() async {
    final now = DateTime.now();
    final dbHelper = DBHelper.instance;
    final notifications = await dbHelper.getWhere('notifications', 'est_envoyee = 0 AND date_envoi <= ?', [now.toIso8601String()]);
    for (var notification in notifications) {
      final idType = notification['emploi_id'] ?? -notification['evenement_id'];
      if (idType != null) {
        await dbHelper.update(
          'notifications',
          {'est_envoyee': 1, 'date_envoi': now.toIso8601String()},
          'id = ?',
          [notification['id']],
        );
        print('Notification ${notification['id']} marquée comme envoyée (vérification périodique)');
      }
    }
  }
}
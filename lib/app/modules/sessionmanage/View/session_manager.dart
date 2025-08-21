import 'package:shared_preferences/shared_preferences.dart';

class SessionManager {
  static int? professeurId;
  static String? nom;
  static String? prenom;
  static String? role;

  static Future<void> loadSession() async {
    final prefs = await SharedPreferences.getInstance();
    professeurId = prefs.getInt('professeur_id');
    nom = prefs.getString('nom');
    prenom = prefs.getString('prenom');
    role = prefs.getString('role');
  }

  static Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    professeurId = null;
    nom = null;
    prenom = null;
    role = null;
  }
}

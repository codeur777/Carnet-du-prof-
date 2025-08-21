import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._();
  static Database? _database;

  DatabaseService._();

  factory DatabaseService() => _instance;

  // ✅ Getter pour accéder à la base de données
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('carnet_prof.db');
    return _database!;
  }

  // ✅ Initialisation de la base
  Future<Database> _initDB(String dbName) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, dbName);
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  // ✅ Création des tables si nécessaire
  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE professeur (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nom TEXT,
        prenom TEXT,
        adresse TEXT,
        role TEXT,
        sexe TEXT,
        email TEXT UNIQUE,
        telephone TEXT UNIQUE,
        password TEXT,
        created_at TEXT,
        updated_at TEXT
      )
    ''');
  }

  // ✅ Insertion d’un professeur (tous les champs)
  Future<int> insertProfesseur({
    required String nom,
    required String prenom,
    required String adresse,
    required String role,
    required String sexe,
    required String email,
    required String telephone,
    required String password,
  }) async {
    final db = await database;
    return await db.insert('professeur', {
      'nom': nom,
      'prenom': prenom,
      'adresse': adresse,
      'role': role,
      'sexe': sexe,
      'email': email,
      'telephone': telephone,
      'password': password,
      'created_at': DateTime.now().toIso8601String(),
      'updated_at': DateTime.now().toIso8601String(),
    });
  }

  // ✅ Vérifie si l’email existe déjà
  Future<bool> emailExiste(String email) async {
    final db = await database;
    final res = await db.query(
      'professeur',
      where: 'email = ?',
      whereArgs: [email],
    );
    return res.isNotEmpty;
  }

  // ✅ Vérifie si le téléphone existe déjà
  Future<bool> telephoneExiste(String tel) async {
    final db = await database;
    final res = await db.query(
      'professeur',
      where: 'telephone = ?',
      whereArgs: [tel],
    );
    return res.isNotEmpty;
  }
}

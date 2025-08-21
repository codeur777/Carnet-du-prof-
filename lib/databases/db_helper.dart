import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DBHelper {
  static final DBHelper instance = DBHelper._init();

  static Database? _database;

  DBHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('carnet_prof.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
          CREATE TABLE professeur (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nom TEXT,
            prenom TEXT,
            email TEXT UNIQUE,
            password TEXT NOT NULL,
            matricule TEXT UNIQUE,
            role TEXT ,
            telephone TEXT unique,
            adresse TEXT,
            sexe TEXT,
            taux_horaire REAL,
            created_at TEXT DEFAULT (datetime('now')),
            updated_at TEXT
          );
        ''');

    await db.execute('''
      CREATE TABLE ecole (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nom TEXT,
        salaire_horaire REAL,
        adresse TEXT,
        created_at TEXT DEFAULT (datetime('now')),
        updated_at TEXT,
        professeur_id INTEGER,
        FOREIGN KEY (professeur_id) REFERENCES professeur(id)
      );
    ''');


    await db.execute('''
      CREATE TABLE classe (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nom TEXT,
        description TEXT,
        created_at TEXT DEFAULT (datetime('now')),
        updated_at TEXT,
        professeur_id INTEGER,
        ecole_id INTEGER,
        FOREIGN KEY (professeur_id) REFERENCES professeur(id),
        FOREIGN KEY (ecole_id) REFERENCES ecole(id)
      );
    ''');

    await db.execute('''
      CREATE TABLE oublie(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nom TEXT,
        reponse1 TEXT,
        reponse2 TEXT,
        reponse3 TEXT,
        created_at TEXT DEFAULT (datetime('now')),
        updated_at TEXT,
        professeur_id INTEGER,
        FOREIGN KEY (professeur_id) REFERENCES professeur(id) 
      );
    ''');

    await db.execute('''
      CREATE TABLE etudiant (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nom TEXT,
        prenom TEXT,
        sexe TEXT,
        matricule TEXT,
        created_at TEXT DEFAULT (datetime('now')),
        updated_at TEXT,
        classe_id INTEGER,
        FOREIGN KEY (classe_id) REFERENCES classe(id)
      );
    ''');

    await db.execute('''
      CREATE TABLE matiere (
        code TEXT,
        nom TEXT,
        created_at TEXT DEFAULT (datetime('now')),
        updated_at TEXT,
        professeur_id INTEGER,
        FOREIGN KEY (professeur_id) REFERENCES professeur(id)
      );
    ''');

    await db.execute('''
      CREATE TABLE evenement (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        titre TEXT,
        description TEXT,
        date TEXT,
        heure_debut TEXT,
        heure_fin TEXT,
        professeur_id INTEGER,
        FOREIGN KEY (professeur_id) REFERENCES professeur(id)
      );
    ''');

    await db.execute('''
      CREATE TABLE presence_etudiant (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date_presence TEXT,
        statut TEXT,
        commentaire TEXT,
        professeur_id INTEGER,
        etudiant_id INTEGER,
        emploi_id INTEGER,
        FOREIGN KEY (professeur_id) REFERENCES professeur(id),
        FOREIGN KEY (etudiant_id) REFERENCES etudiant(id),
        FOREIGN KEY (emploi_id) REFERENCES emploi_du_temps(id)
      );
    ''');

    await db.execute('''
      CREATE TABLE presence_prof (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date TEXT,
        heure_arrivee TEXT,
        heure_depart TEXT,
        professeur_id INTEGER,
        emploi_id INTEGER,
        FOREIGN KEY (professeur_id) REFERENCES professeur(id),
        FOREIGN KEY (emploi_id) REFERENCES emploi_du_temps(id)
      );
    ''');

    await db.execute('''
      CREATE TABLE notifications (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        titre TEXT,
        message TEXT,
        date_envoi TEXT,
        est_programmee boolean DEFAULT 0,
        est_envoyee boolean DEFAULT 0, 
        est_lu INTEGER DEFAULT 0,
        professeur_id INTEGER,
        evenement_id INTEGER,
        emploi_id INTEGER,
        FOREIGN KEY (professeur_id) REFERENCES professeur(id),
        FOREIGN KEY (evenement_id) REFERENCES evenement(id),
        FOREIGN KEY (emploi_id) REFERENCES emploi_du_temps(id)
      );
    ''');

    await db.execute('''
      CREATE TABLE emploi_du_temps (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        jour TEXT,
        date TEXT, 
        salle TEXT,
        heure_debut TEXT,
        heure_fin TEXT,
        statut boolean DEFAULT 1,
        recurrence TEXT,
        created_at TEXT DEFAULT (datetime('now')),
        updated_at TEXT,
        matiere_id INTEGER,
        ecole_id INTEGER,
        classe_id INTEGER,
        professeur_id INTEGER, 
        FOREIGN KEY (matiere_id) REFERENCES matiere(id), 
        FOREIGN KEY (classe_id) REFERENCES classe(id),
        FOREIGN KEY (professeur_id) REFERENCES professeur(id), 
        FOREIGN KEY (ecole_id) REFERENCES ecole(id) 
      );
    ''');
  }

  // Pour UPDATE
  Future<int> updateEtu(String table, Map<String, dynamic> data, int id) async {
    final db = await instance.database;
    return await db.update(
      table,
      data,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

// Pour DELETE
  Future<int> deleteEtu(String table, int id) async {
    final db = await instance.database;
    return await db.delete(
      table,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<Map<String, dynamic>>> getAll(String table) async {
    final db = await database;
    return await db.query(table);
  }

  Future<List<Map<String, dynamic>>> getWhere(String table, String whereClause, List<dynamic> whereArgs) async {
    final db = await instance.database;
    return await db.query(
      table,
      where: whereClause,
      whereArgs: whereArgs,
    );
  }

  Future<List<Map<String, dynamic>>> rawQuery(String query, [List<dynamic>? arguments]) async {
    final db = await database;
    return await db.rawQuery(query, arguments);
  }


  Future<int> update(String table, Map<String, dynamic> data, String whereClause, List whereArgs) async {
    final db = await database;
    return await db.update(table, data, where: whereClause, whereArgs: whereArgs);
  }

  Future<int> delete(String table, String whereClause, List whereArgs) async {
    final db = await database;
    return await db.delete(table, where: whereClause, whereArgs: whereArgs);
  }

  Future<List<Map<String, dynamic>>> getEtudiantsDuProf(int professeurId) async {
    final db = await DBHelper.instance.database;

    return await db.rawQuery('''
    SELECT 
      etudiant.*, 
      classe.nom AS classe_nom, 
      ecole.nom AS ecole_nom
    FROM etudiant
    INNER JOIN classe ON etudiant.classe_id = classe.id
    INNER JOIN ecole ON classe.ecole_id = ecole.id
    WHERE ecole.professeur_id = ?
  ''', [professeurId]);
  }

/*Future<List<Map<String, dynamic>>> getEtudiantsDuProf(int professeurId) async {
    final db = await database;
    return await db.rawQuery('''
    SELECT e.id, e.nom, e.prenom, e.matricule, e.sexe, e.updated_at,
           cl.nom AS classe_nom,
           ec.nom AS ecole_nom
    FROM etudiant e
    JOIN classe cl ON e.classe_id = cl.id
    JOIN ecole ec ON cl.ecole_id = ec.id
    WHERE e.professeur_id = ?
    ORDER BY e.nom ASC
  ''', [professeurId]);
  } */

  Future<int> insert(String table, Map<String, dynamic> data) async {
    final db = await database;
    return await db.insert(table, data);
  }

// Récupérer toutes les données d'une table
  Future<List<Map<String, dynamic>>> getAllDataFromTable(String table) async {
    final db = await database;
    return await db.query(table);
  }

// Supprimer une entrée par ID dans une table
  Future<int> deleteRecordById(String table, int id) async {
    final db = await database;
    return await db.delete(table, where: 'id = ?', whereArgs: [id]);
  }

// Mettre à jour une entrée par ID dans une table
  Future<int> updateRecordInTable(String table, Map<String, dynamic> data) async {
    final db = await database;
    return await db.update(
      table,
      data,
      where: 'id = ?',
      whereArgs: [data['id']],
    );
  }

  Future<int> insertEmploiDuTemps(Map<String, dynamic> emploi) async {
    final db = await database;
    return await db.insert('emploi_du_temps', emploi);
  }

  Future<List<Map<String, dynamic>>> getAllEvenements() async {
    final db = await database;
    return await db.query('evenement', orderBy: 'date DESC');
  }

  Future<int> deleteEvenement(int id) async {
    final db = await database;
    return await db.delete('evenement', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> ajouterEvenement(Map<String, dynamic> evenement) async {
    final db = await database;
    final id = await db.insert('evenement', evenement);
    return id;
  }

  Future<void> modifierEvenement(Map<String, dynamic> evenement) async {
    final db = await database;
    await db.update(
      'evenement',
      {
        'titre': evenement['titre'],
        'description': evenement['description'],
        'date': evenement['date'],
        'heure_debut': evenement['heure_debut'],
        'heure_fin': evenement['heure_fin'],
      },
      where: 'id = ?',
      whereArgs: [evenement['id']],
    );
  }

  Future<List<Map<String, dynamic>>> getTousLesEvenements() async {
    final db = await instance.database;

    // Récupérer l'ID du professeur connecté
    final prefs = await SharedPreferences.getInstance();
    final professeurId = prefs.getInt('idUtilisateur');

    // Filtrer uniquement les événements de ce professeur
    final result = await db.query(
      'evenement',
      where: 'professeur_id = ?',
      whereArgs: [professeurId],
      orderBy: 'date DESC, heure_debut DESC',
    );

    return result;
  }

  Future<List<Map<String, dynamic>>> getEvenementsByProfesseur(int professeurId) async {
    final db = await database;
    return await db.query(
      'evenement',
      where: 'professeur_id = ?',
      whereArgs: [professeurId],
      orderBy: 'date DESC, heure_debut DESC',
    );
  }

  Future<List<Map<String, dynamic>>> getRowsByColumnValue(String table, String column, int value) async {
    final db = await instance.database;
    return await db.query(table, where: '$column = ?', whereArgs: [value]);
  }

  Future<List<Map<String, dynamic>>> getAllRows(String table) async {
    final db = await database;
    return await db.query(table);
  }

  Future<int> deleteByIdCustom(String table, int id) async {
    final db = await database;
    return await db.delete(table, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> updateByIdCustom(String table, Map<String, dynamic> data) async {
    final db = await database;
    return await db.update(
      table,
      data,
      where: 'id = ?',
      whereArgs: [data['id']],
    );
  }
  Future<int> updateNotifications(Map<String, dynamic> values, String whereClause, List<dynamic> whereArgs) async {
    final db = await database;
    return await db.update(
      'notifications',
      values,
      where: whereClause,
      whereArgs: whereArgs,
    );
  }
  Future<List<Map<String, dynamic>>> getDataWithCondition({
    required String table,
    required String where,
    required List<dynamic> whereArgs,
  }) async {
    final db = await database;
    return await db.query(table, where: where, whereArgs: whereArgs);
  }

  Future close() async {
    final db = await instance.database;
    db.close();
  }
  Future<Map<String, dynamic>?> authentifierUtilisateur(String identifiant, String password) async {
    final db = await instance.database;

    final result = await db.query(
      'professeur',
      where: '(email = ? OR telephone = ?) AND password = ?',
      whereArgs: [identifiant, identifiant, password],
    );

    if (result.isNotEmpty) {
      return result.first;
    } else {
      return null;
    }
  }

}

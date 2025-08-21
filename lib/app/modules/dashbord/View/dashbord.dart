import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:carnet_du_prof/app/components/text_components.dart';
import 'package:carnet_du_prof/app/modules/account/view/Notificationpage.dart';
import 'package:carnet_du_prof/app/modules/account/view/account.dart';
import 'package:carnet_du_prof/app/modules/account/view/statistiques.dart';
import 'package:carnet_du_prof/app/modules/dashbord/View/quick.dart';
import 'package:carnet_du_prof/app/modules/gestionclassemati/View/Firstclassemati.dart';
import 'package:carnet_du_prof/app/modules/gestionemploitemps/View/Listemploitemps.dart';
import 'package:carnet_du_prof/app/modules/gestionevenement/View/Firstevent.dart';
import 'package:carnet_du_prof/utils/colors.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:async';
import '../../../../databases/db_helper.dart';
import '../../../components/space.dart';
import '../../account/controller/notification_service.dart';
import '../../account/view/oublie.dart';
import '../../gestionemploitemps/View/Firstemploitemps.dart';

class Dashbord extends StatefulWidget {
  const Dashbord({super.key});

  @override
  State<Dashbord> createState() => _DashbordState();
}

class _DashbordState extends State<Dashbord> {
  String _nomUtilisateur = "";
  bool _isNomLoaded = false;
  final DBHelper _dbHelper = DBHelper.instance;
  double? salaireHoraire;
  int heuresMois = 0;
  int heuresTotales = 0;
  int etudiantsAbsents = 0;
  double salaireMensuel = 0.0;
  double salaireTotal = 0.0;
  int _unreadNotifications = 0;
  int _currentContainer = 0;
  late Timer _notificationTimer;

  @override
  void initState() {
    super.initState();
    // print('Dashbord: initState appelé');
    _chargerNomUtilisateur();
    _chargerStatistiques();
    _loadUnreadNotifications();
    _startContainerRotation();
    _notificationTimer = Timer.periodic(const Duration(seconds: 2), (timer) async {
      if (mounted) {
        await NotificationService.checkAndUpdateNotifications();
        _loadUnreadNotifications();
      }
    });
  }

  void _startContainerRotation() {
    const duration = Duration(seconds: 4);
//    print('Dashbord: Démarrage de la rotation des conteneurs');
    Future.doWhile(() async {
      await Future.delayed(duration);
      if (mounted) {
        setState(() {
          _currentContainer = (_currentContainer + 1) % 3;
        });
      }
      return true;
    });
  }

  Future<void> _loadUnreadNotifications() async {
    final prefs = await SharedPreferences.getInstance();
    final professeurId = prefs.getInt('idUtilisateur');
    if (professeurId == null) return;

    try {
      final result = await DBHelper.instance.rawQuery(
        'SELECT COUNT(*) as count FROM notifications WHERE professeur_id = ? AND est_envoyee = 1 AND est_lu = 0',
        [professeurId],
      );
      final count = result.first['count'] as int? ?? 0;
      if (mounted) {
        setState(() {
          _unreadNotifications = count;
        });
      }
    } catch (e) {
//      print('Dashbord: Erreur lors du chargement des notifications: $e');
    }
  }

  Future<void> _chargerStatistiques() async {
    final prefs = await SharedPreferences.getInstance();
    final professeurId = prefs.getInt('idUtilisateur');
    if (professeurId == null) return;

//    print('Dashbord: Chargement des statistiques pour professeurId: $professeurId');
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

  // Fonction utilitaire pour nettoyer le nom d'utilisateur
  String _nettoyerNomUtilisateur(String nom) {
    if (nom.isEmpty) return "Utilisateur";

    // Supprimer les caractères spéciaux et non-alphabétiques
    String nomNettoye = nom.replaceAll(RegExp(r'[^\w\sÀ-ÿ]'), '').trim();

    // Si le nom nettoyé est vide après filtrage, utiliser un nom par défaut
    if (nomNettoye.isEmpty) {
      return "Utilisateur";
    }

    // Limiter la longueur pour éviter l'overflow
    if (nomNettoye.length > 20) {
      nomNettoye = nomNettoye.substring(0, 20) + "...";
    }

  //  print('Dashbord: Nom nettoyé: "$nomNettoye" (original: "$nom")');
    return nomNettoye;
  }

  Future<void> _chargerNomUtilisateur() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final professeurId = prefs.getInt('idUtilisateur');
      String nomComplet = "Utilisateur";

      print('Dashbord: Chargement du nom pour professeurId: $professeurId');

      // Priorité à la base de données
      if (professeurId != null) {
        try {
          final userData = await _dbHelper.getWhere('professeur', 'id = ?', [professeurId]);
          if (userData.isNotEmpty) {
            String nom = userData[0]['nom']?.toString().trim() ?? '';
            String prenoms = userData[0]['prenom']?.toString().trim() ?? '';

       //     print('Dashbord: Données DB - nom: "$nom", prenoms: "$prenoms"');

            if (nom.isNotEmpty || prenoms.isNotEmpty) {
              nomComplet = '$nom $prenoms'.trim();
              // Mettre à jour SharedPreferences avec les données propres de la DB
              await prefs.setString('nomUtilisateur', nomComplet);
            }
          }
        } catch (e) {
       //   print('Dashbord: Erreur lors du chargement depuis la DB: $e');
        }
      }

      // Fallback sur SharedPreferences si pas de données DB
      if (nomComplet == "Utilisateur") {
        String nomPrefs = prefs.getString('nomUtilisateur') ?? '';
     //   print('Dashbord: Fallback SharedPreferences: "$nomPrefs"');
        if (nomPrefs.isNotEmpty) {
          nomComplet = nomPrefs;
        }
      }

      // Nettoyer le nom avant de l'utiliser
      String nomFinal = _nettoyerNomUtilisateur(nomComplet);

      setState(() {
        _nomUtilisateur = nomFinal;
        _isNomLoaded = true;
      });

 //     print('Dashbord: Nom final défini: "$nomFinal"');
    } catch (e) {
 //     print('Dashbord: Erreur lors du chargement du nom: $e');
      setState(() {
        _nomUtilisateur = "Utilisateur";
        _isNomLoaded = true;
      });
    }
  }

  @override
  void dispose() {
    _notificationTimer.cancel();
    //print('Dashbord: dispose appelé, Timer arrêté');
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // print('Dashbord: build appelé, _nomUtilisateur: "$_nomUtilisateur", _isNomLoaded: $_isNomLoaded');
    return WillPopScope(
      onWillPop: () async => false,
      child: Scaffold(
        backgroundColor: Colors.grey[100],
        appBar: AppBar(
          backgroundColor: goldColor,
          elevation: 0,
          automaticallyImplyLeading: false,
          leading: Container(
            margin: const EdgeInsets.all(8.0),
            decoration: BoxDecoration(
              color: loginButtonColor,
              borderRadius: BorderRadius.circular(30),
            ),
            child: IconButton(
              icon: const Icon(Icons.person, color: Colors.white),
              onPressed: () async {
               // print('Dashbord: Bouton Account cliqué');
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => Account()),
                );

            //    print('Dashbord: Résultat retour Account: $result');

                if (result != null) {
                  if (result is String) {
                    // Nom mis à jour reçu directement
                    String nomNettoye = _nettoyerNomUtilisateur(result);
                    setState(() {
                      _nomUtilisateur = nomNettoye;
                      _isNomLoaded = true;
                    });
                  } else if (result == true) {
                    // Signal de mise à jour, recharger depuis la DB
                    await _chargerNomUtilisateur();
                  }
                }
              },
            ),
          ),
          actions: [
            Container(
              width: 50,
              height: 50,
              margin: const EdgeInsets.all(8.0),
              decoration: BoxDecoration(
                color: loginButtonColor,
                shape: BoxShape.circle,
              ),
              child: Stack(
                children: [
                  Center(
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      icon: const Icon(Icons.notifications_none, color: Colors.white, size: 25),
                      onPressed: () async {
                      //  print('Dashbord: Bouton Notifications cliqué');
                        final prefs = await SharedPreferences.getInstance();
                        final professeurId = prefs.getInt('idUtilisateur');
                        if (professeurId != null) {
                          _loadUnreadNotifications();
                        }
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (_) => Notificationpage()),
                        );
                      },
                    ),
                  ),
                  if (_unreadNotifications > 0)
                    Positioned(
                      right: 0,
                      top: 0,
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 16,
                          minHeight: 16,
                        ),
                        child: Text(
                          _unreadNotifications.toString(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
        body: Container(
          color: goldColor,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: ListView(
              children: [
                if (_isNomLoaded)
                  Container(
                    width: MediaQuery.of(context).size.width - 32,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        TextComponents(txt: "Bonjour 👋 , Mr ", txtSize: 18, color: Colors.black, fw: FontWeight.w500),
                        Expanded(
                          child: AnimatedTextKit(
                            key: ValueKey(_nomUtilisateur), // Forcer la recréation avec une nouvelle clé
                            animatedTexts: [
                              TypewriterAnimatedText(
                                _nomUtilisateur,
                                textStyle: const TextStyle(
                                  fontSize: 18,
                                  color: Colors.black,
                                  fontWeight: FontWeight.w500,
                                ),
                                speed: const Duration(milliseconds: 200),
                              ),
                            ],
                            totalRepeatCount: 1,
                            pause: const Duration(milliseconds: 1000),
                            displayFullTextOnTap: true,
                            stopPauseOnTap: true,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  TextComponents(txt: "Bonjour 👋 , Mr ...", txtSize: 18, color: Colors.black, fw: FontWeight.w500),
                h(20),
                Container(
                  height: 280,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 2000),
                    transitionBuilder: (Widget child, Animation<double> animation) {
                      return FadeTransition(opacity: animation, child: child);
                    },
                    child: _buildCurrentContainer(),
                  ),
                ),
                h(20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextComponents(txt: "Actions rapides ⚡", txtSize: 18, color: Colors.black, fw: FontWeight.bold),
                    InkWell(
                      onTap: () {
                       // print('Dashbord: Bouton Voir tout cliqué');
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (_) => Quick()),
                        );
                      },
                      child: TextComponents(txt: "Voir tout", txtSize: 14, color: Colors.blue, fw: FontWeight.w500),
                    ),
                  ],
                ),
                h(16),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  childAspectRatio: 1.3,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  children: [
                    InkWell(
                      onTap: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (_) => Firstemploitemps() ),
                        );
                      },
                      child: _actionCard(Icons.star, Colors.green, "Gérer un emploi du temps"),
                    ),
                    InkWell(
                      onTap: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (_) => Secondevent()),
                        );
                      },
                      child: _actionCard(Icons.flag, Colors.indigo, "Gérer un évènement"),
                    ),
                    InkWell(
                      onTap: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (_) => Firstclassemati()),
                        );
                      },
                      child: _actionCard(Icons.lock, Colors.deepPurple, "Gérer une classe , matière ou école"),
                    ),
                    InkWell(
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("Veuillez cliquer sur l'icône verte pour faire l'appel"),
                            duration: Duration(seconds: 3),
                          ),
                        );
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (_) => ListeEmploiDuTemps()),
                        );
                      },
                      child: _actionCard(Icons.warning, Colors.orange, "Faire l'appel"),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCurrentContainer() {
    if (_currentContainer == 0) {
      return _buildSalaryContainer(key: ValueKey(0));
    } else if (_currentContainer == 1) {
      return _buildSecurityContainer(key: ValueKey(1));
    } else {
      return _buildPartnersContainer(key: ValueKey(2));
    }
  }

  Widget _buildSalaryContainer({required Key key}) {
    return Container(
      key: key,
      padding: const EdgeInsets.only(right: 16, top: 16, bottom: 16, left: 16),
      decoration: BoxDecoration(
        color: loginButtonColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextComponents(
                      txt: 'Salaire mensuel accumulé',
                      txtSize: 16,
                      color: Colors.white70,
                      fw: FontWeight.w500,
                    ),
                    h(4),
                    TextComponents(
                      txt: "$salaireMensuel FCFA",
                      txtSize: 26,
                      color: Colors.white,
                      fw: FontWeight.bold,
                    ),
                    const Divider(height: 24, color: Colors.white24),
                    TextComponents(
                      txt: 'Heures totales cumulées',
                      txtSize: 16,
                      color: Colors.white70,
                      fw: FontWeight.w500,
                    ),
                    h(4),
                    TextComponents(
                      txt: "$heuresMois heures",
                      txtSize: 22,
                      color: Colors.white,
                      fw: FontWeight.bold,
                    ),
                    const Divider(height: 24, color: Colors.white24),
                    Row(
                      children: [
                        const Icon(Icons.warning_amber_rounded, color: Colors.amber, size: 20),
                        const SizedBox(width: 6),
                        TextComponents(
                          txt: "Absences enregistrées : $etudiantsAbsents",
                          txtSize: 16,
                          color: Colors.white,
                          fw: FontWeight.w600,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          Positioned(
            right: 0,
            top: 0,
            child: ElevatedButton(
              onPressed: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => StatistiquesPage()),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: mainColor,
                padding: const EdgeInsets.symmetric(horizontal: 12),
              ),
              child: TextComponents(txt: 'Vue rapides', txtSize: 14, color: loginButtonColor, fw: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSecurityContainer({required Key key}) {
    return Container(
      key: key,
      padding: const EdgeInsets.only(right: 16, top: 16, bottom: 16, left: 16),
      decoration: BoxDecoration(
        color: loginButtonColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: Icon(Icons.security, color: Colors.red, size: 80)),
            TextComponents(
              txt: 'Veuillez définir une politique de sécurité pour éviter de perdre votre compte en cas de perte de mot de passe',
              txtSize: 16,
              color: Colors.white70,
              fw: FontWeight.w500,
            ),
            h(10),
            InkWell(
              onTap: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => SecurityQuestions()),
                );
              },
              child: TextComponents(
                txt: 'Cliquer pour configurer maintenant',
                txtSize: 18,
                color: Colors.red,
                fw: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPartnersContainer({required Key key}) {
    return Container(
      key: key,
      padding: const EdgeInsets.only(right: 16, top: 16, bottom: 16, left: 16),
      decoration: BoxDecoration(
        color: loginButtonColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextComponents(
              txt: 'Nos partenaires',
              txtSize: 16,
              color: Colors.white70,
              fw: FontWeight.w500,
            ),
            h(10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Row(
                  children: [
                    Column(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.yellow,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Image.asset("assets/images/yas.png", height: 50.0, width: 50.0),
                        ),
                        TextComponents(txt: "Yas Togo", txtSize: 12, color: Colors.white, fw: FontWeight.w500),
                        h(40),
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Image.asset("assets/images/nbs.png", height: 50.0, width: 50.0),
                        ),
                        TextComponents(txt: "N. Brain Factory", txtSize: 12, color: Colors.white, fw: FontWeight.w500),
                      ],
                    ),
                    w(100),
                    Column(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.transparent,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Image.asset("assets/images/cisco.png", height: 50.0, width: 50.0),
                        ),
                        TextComponents(txt: "CISCO", txtSize: 12, color: Colors.white, fw: FontWeight.w500),
                        h(40),
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.yellow,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Image.asset("assets/images/naza.png", height: 50.0, width: 50.0),
                        ),
                        TextComponents(txt: "Naza group", txtSize: 12, color: Colors.white, fw: FontWeight.w500),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static Widget _actionCard(IconData icon, Color color, String label) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [BoxShadow(color: Colors.grey, blurRadius: 5, spreadRadius: 0.5)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(backgroundColor: color.withOpacity(0.1), child: Icon(icon, color: color)),
          h(1),
          TextComponents(txt: label, txtSize: 16.0, color: Colors.black87, fw: FontWeight.bold, Family: "Bold", textAlign: TextAlign.start),
        ],
      ),
    );
  }
}
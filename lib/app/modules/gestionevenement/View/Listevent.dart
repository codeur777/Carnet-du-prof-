import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../utils/colors.dart';
import '../../../../databases/db_helper.dart';
import '../../../components/space.dart';
import 'Addevent.dart';
import 'Firstevent.dart';

class Listevent extends StatefulWidget {
  const Listevent({super.key});

  @override
  State<Listevent> createState() => _ListeventState();
}

class _ListeventState extends State<Listevent> {
  List<Map<String, dynamic>> evenements = [];
  List<Map<String, dynamic>> evenementsProchains = [];
  List<Map<String, dynamic>> evenementsPasses = [];
  List<Map<String, dynamic>> evenementsFiltres = [];
  String filtreActuel = 'tous'; // tous, prochains, passes

  // Contrôleurs pour la recherche
  final TextEditingController _rechercheController = TextEditingController();
  bool _isRecherche = false;
  String _termeRecherche = '';

  @override
  void initState() {
    super.initState();
    _chargerEvenements();
    _rechercheController.addListener(_onRechercheChanged);
  }

  @override
  void dispose() {
    _rechercheController.removeListener(_onRechercheChanged);
    _rechercheController.dispose();
    super.dispose();
  }

  void _onRechercheChanged() {
    setState(() {
      _termeRecherche = _rechercheController.text.toLowerCase();
      _isRecherche = _termeRecherche.isNotEmpty;
      _filtrerEvenements();
    });
  }

  void _filtrerEvenements() {
    if (_termeRecherche.isEmpty) {
      evenementsFiltres = [];
      return;
    }

    List<Map<String, dynamic>> evenementsSource;
    switch (filtreActuel) {
      case 'prochains':
        evenementsSource = evenementsProchains;
        break;
      case 'passes':
        evenementsSource = evenementsPasses;
        break;
      default:
        evenementsSource = evenements;
    }

    evenementsFiltres = evenementsSource.where((evt) {
      final titre = (evt['titre'] ?? '').toString().toLowerCase();
      final description = (evt['description'] ?? '').toString().toLowerCase();

      return titre.contains(_termeRecherche) ||
          description.contains(_termeRecherche);
    }).toList();
  }

  void _viderRecherche() {
    _rechercheController.clear();
    setState(() {
      _isRecherche = false;
      _termeRecherche = '';
      evenementsFiltres = [];
    });
  }

  Future<void> _choisirDate(BuildContext ctx, TextEditingController controller) async {
    final DateTime? dateSelectionnee = await showDatePicker(
      context: ctx,
      initialDate: DateTime.tryParse(controller.text) ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
      helpText: 'Choisissez la date de l\'événement',
    );

    if (dateSelectionnee != null) {
      final dateFormatee = "${dateSelectionnee.year.toString().padLeft(4, '0')}-"
          "${dateSelectionnee.month.toString().padLeft(2, '0')}-"
          "${dateSelectionnee.day.toString().padLeft(2, '0')}";
      controller.text = dateFormatee;
    }
  }

  void _afficherDialogModification(BuildContext context, Map<String, dynamic> evt) {
    final titreController = TextEditingController(text: evt['titre']);
    final descController = TextEditingController(text: evt['description']);
    final dateController = TextEditingController(text: evt['date']);
    final debutController = TextEditingController(text: evt['heure_debut']);
    final finController = TextEditingController(text: evt['heure_fin']);

    Future<void> choisirHeure(TextEditingController controller) async {
      final TimeOfDay? heureSelectionnee = await showTimePicker(
        context: context,
        initialTime: controller.text.isNotEmpty
            ? TimeOfDay(
          hour: int.parse(controller.text.split(':')[0]),
          minute: int.parse(controller.text.split(':')[1]),
        )
            : TimeOfDay.now(),
      );

      if (heureSelectionnee != null) {
        controller.text = "${heureSelectionnee.hour.toString().padLeft(2, '0')}:${heureSelectionnee.minute.toString().padLeft(2, '0')}";
      }
    }

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.edit, color: mainColor),
            h(8),
            const Text("Modifier l'événement"),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titreController,
                decoration: InputDecoration(
                  labelText: 'Titre',
                  prefixIcon: const Icon(Icons.title),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              h(16),
              TextField(
                controller: descController,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: 'Description',
                  prefixIcon: const Icon(Icons.description),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              h(16),
              TextField(
                controller: dateController,
                readOnly: true,
                decoration: InputDecoration(
                  labelText: 'Date',
                  prefixIcon: const Icon(Icons.calendar_today),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.edit_calendar),
                    onPressed: () => _choisirDate(context, dateController),
                  ),
                ),
                onTap: () => _choisirDate(context, dateController),
              ),
              h(16),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: debutController,
                      readOnly: true,
                      decoration: InputDecoration(
                        labelText: 'Début',
                        prefixIcon: const Icon(Icons.access_time),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onTap: () => choisirHeure(debutController),
                    ),
                  ),
                  h(8),
                  Expanded(
                    child: TextField(
                      controller: finController,
                      readOnly: true,
                      decoration: InputDecoration(
                        labelText: 'Fin',
                        prefixIcon: const Icon(Icons.access_time_filled),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onTap: () => choisirHeure(finController),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            child: const Text("Annuler"),
            onPressed: () => Navigator.of(ctx).pop(),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text("Enregistrer"),
            onPressed: () async {
              final debut = debutController.text;
              final fin = finController.text;

              if (titreController.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Le titre est obligatoire.")),
                );
                return;
              }

              final heureDebut = TimeOfDay(
                hour: int.parse(debut.split(":")[0]),
                minute: int.parse(debut.split(":")[1]),
              );
              final heureFin = TimeOfDay(
                hour: int.parse(fin.split(":")[0]),
                minute: int.parse(fin.split(":")[1]),
              );

              final debutMinutes = heureDebut.hour * 60 + heureDebut.minute;
              final finMinutes = heureFin.hour * 60 + heureFin.minute;

              if (debutMinutes >= finMinutes) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("L'heure de début doit être inférieure à l'heure de fin."),
                    backgroundColor: Colors.red,
                  ),
                );
                return;
              }

              final updatedEvent = {
                'id': evt['id'],
                'titre': titreController.text.trim(),
                'description': descController.text.trim(),
                'date': dateController.text,
                'heure_debut': debut,
                'heure_fin': fin,
              };

              await DBHelper.instance.modifierEvenement(updatedEvent);
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("Événement modifié avec succès !"),
                  backgroundColor: Colors.green,
                ),
              );
              _chargerEvenements(); // Recharger la liste après modification
            },
          ),
        ],
      ),
    );
  }

  Future<void> _chargerEvenements() async {
    final prefs = await SharedPreferences.getInstance();
    final professeurId = prefs.getInt('idUtilisateur');
    print('Chargement des événements pour professeurId: $professeurId');

    if (professeurId != null) {
      try {
        final data = await DBHelper.instance.getEvenementsByProfesseur(professeurId);
        print('Données brutes récupérées: $data');

        // Créer une copie modifiable des données pour éviter l'erreur read-only
        final modifiableData = List<Map<String, dynamic>>.from(data);

        // Trier la copie
        modifiableData.sort((a, b) {
          final dateA = DateTime.parse('${a['date']} ${a['heure_debut']}');
          final dateB = DateTime.parse('${b['date']} ${b['heure_debut']}');
          return dateA.compareTo(dateB);
        });

        final maintenant = DateTime.now();
        print('Date actuelle pour filtrage: $maintenant');

        setState(() {
          evenements = modifiableData;
          evenementsProchains = modifiableData.where((evt) {
            try {
              final dateEvenement = DateTime.parse('${evt['date']} ${evt['heure_fin']}');
              return dateEvenement.isAfter(maintenant);
            } catch (e) {
              print('Erreur de parsing pour evt $evt: $e');
              return false;
            }
          }).toList();

          evenementsPasses = modifiableData.where((evt) {
            try {
              final dateEvenement = DateTime.parse('${evt['date']} ${evt['heure_fin']}');
              return dateEvenement.isBefore(maintenant);
            } catch (e) {
              print('Erreur de parsing pour evt $evt: $e');
              return false;
            }
          }).toList();

          // Refiltrer après le rechargement si une recherche est active
          if (_isRecherche) {
            _filtrerEvenements();
          }
        });
        print('Événements totaux: ${evenements.length}, Prochains: ${evenementsProchains.length}, Passés: ${evenementsPasses.length}');
      } catch (e) {
        print('Erreur lors du chargement des événements: $e');
        setState(() {
          evenements = [];
          evenementsProchains = [];
          evenementsPasses = [];
          evenementsFiltres = [];
        });
      }
    } else {
      print('Aucun professeurId trouvé');
      setState(() {
        evenements = [];
        evenementsProchains = [];
        evenementsPasses = [];
        evenementsFiltres = [];
      });
    }
  }

  Future<void> _supprimerEvenement(int id) async {
    await DBHelper.instance.deleteEvenement(id);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Événement supprimé avec succès !"),
        backgroundColor: Colors.red,
      ),
    );
    _chargerEvenements(); // Recharger la liste après suppression
  }

  void _confirmerSuppression(Map<String, dynamic> evt) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.warning, color: Colors.red[600]),
            h(8),
            const Text("Confirmer la suppression"),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Voulez-vous vraiment supprimer cet événement ?"),
            h(8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.red[200]!),
              ),
              child: Text(
                '"${evt['titre']}"',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            child: const Text("Annuler"),
            onPressed: () => Navigator.of(ctx).pop(false),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text("Supprimer"),
            onPressed: () => Navigator.of(ctx).pop(true),
          ),
        ],
      ),
    );

    if (confirm == true) {
      _supprimerEvenement(evt['id']);
    }
  }

  List<Map<String, dynamic>> _getEvenementsAffiches() {
    if (_isRecherche) {
      return evenementsFiltres;
    }

    switch (filtreActuel) {
      case 'prochains':
        return evenementsProchains;
      case 'passes':
        return evenementsPasses;
      default:
        return evenements;
    }
  }

  String _formatDateComplete(String date) {
    try {
      final dateTime = DateTime.parse(date);
      final jours = ['', 'Lundi', 'Mardi', 'Mercredi', 'Jeudi', 'Vendredi', 'Samedi', 'Dimanche'];
      final mois = ['', 'Janvier', 'Février', 'Mars', 'Avril', 'Mai', 'Juin',
        'Juillet', 'Août', 'Septembre', 'Octobre', 'Novembre', 'Décembre'];

      return '${jours[dateTime.weekday]} ${dateTime.day} ${mois[dateTime.month]} ${dateTime.year}';
    } catch (e) {
      print('Erreur de formatage de date $date: $e');
      return date;
    }
  }

  String _getJoursRestants(String date, String heure) {
    try {
      final dateEvenement = DateTime.parse('$date $heure');
      final maintenant = DateTime.now();
      final difference = dateEvenement.difference(maintenant);

      if (difference.isNegative) {
        return 'Terminé';
      } else if (difference.inDays == 0) {
        if (difference.inHours == 0) {
          return 'Dans ${difference.inMinutes} min';
        }
        return 'Dans ${difference.inHours}h';
      } else if (difference.inDays == 1) {
        return 'Demain';
      } else if (difference.inDays <= 7) {
        return 'Dans ${difference.inDays} jours';
      } else {
        return 'Dans ${(difference.inDays / 7).floor()} semaines';
      }
    } catch (e) {
      print('Erreur de calcul des jours restants pour $date $heure: $e');
      return '';
    }
  }

  Color _getCouleurEvenement(String date, String heure) {
    try {
      final dateEvenement = DateTime.parse('$date $heure');
      final maintenant = DateTime.now();
      final difference = dateEvenement.difference(maintenant);

      if (difference.isNegative) {
        return Colors.grey;
      } else if (difference.inDays <= 1) {
        return Colors.red;
      } else if (difference.inDays <= 7) {
        return Colors.orange;
      } else {
        return Colors.green;
      }
    } catch (e) {
      print('Erreur de calcul de couleur pour $date $heure: $e');
      return Colors.blue;
    }
  }

  Widget _buildEvenementCard(Map<String, dynamic> evt) {
    final couleur = _getCouleurEvenement(evt['date'], evt['heure_debut']);
    final joursRestants = _getJoursRestants(evt['date'], evt['heure_debut']);
    final dateComplete = _formatDateComplete(evt['date']);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Card(
        elevation: 3,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: couleur.withOpacity(0.3), width: 1),
        ),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [
                couleur.withOpacity(0.1),
                Colors.white,
              ],
              stops: const [0.0, 0.15],
            ),
          ),
          child: InkWell(
            onTap: () => _afficherDialogDetails(context, evt),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 4,
                        height: 40,
                        decoration: BoxDecoration(
                          color: couleur,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      h(12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Surligner les termes de recherche dans le titre
                            _buildTextAvecSurlignage(
                              evt['titre'] ?? 'Sans titre',
                              _termeRecherche,
                              const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                            if (joursRestants.isNotEmpty) ...[
                              h(4),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: couleur,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  joursRestants,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: Icon(Icons.edit, color: Colors.orange[600], size: 20),
                            onPressed: () => _afficherDialogModification(context, evt),
                            tooltip: 'Modifier',
                          ),
                          IconButton(
                            icon: Icon(Icons.delete, color: Colors.red[600], size: 20),
                            onPressed: () => _confirmerSuppression(evt),
                            tooltip: 'Supprimer',
                          ),
                        ],
                      ),
                    ],
                  ),
                  h(12),
                  Row(
                    children: [
                      Icon(Icons.calendar_today, color: couleur, size: 16),
                      h(8),
                      Expanded(
                        child: Text(
                          dateComplete,
                          style: TextStyle(
                            color: Colors.grey[700],
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                  h(8),
                  Row(
                    children: [
                      Icon(Icons.schedule, color: couleur, size: 16),
                      h(8),
                      Text(
                        '${evt['heure_debut'] ?? 'N/A'} - ${evt['heure_fin'] ?? 'N/A'}',
                        style: TextStyle(
                          color: Colors.grey[700],
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  if (evt['description'] != null && evt['description'].toString().trim().isNotEmpty) ...[
                    h(12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.grey[50],
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.grey[200]!),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.description, color: Colors.grey[600], size: 16),
                          h(8),
                          Expanded(
                            child: _buildTextAvecSurlignage(
                              evt['description'],
                              _termeRecherche,
                              TextStyle(
                                color: Colors.grey[700],
                                fontSize: 13,
                                height: 1.3,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextAvecSurlignage(String texte, String termeRecherche, TextStyle style) {
    if (termeRecherche.isEmpty || !texte.toLowerCase().contains(termeRecherche)) {
      return Text(texte, style: style);
    }

    final List<TextSpan> spans = [];
    final texteMinuscule = texte.toLowerCase();
    int start = 0;
    int indexTrouve = texteMinuscule.indexOf(termeRecherche);

    while (indexTrouve != -1) {
      // Texte avant le terme trouvé
      if (indexTrouve > start) {
        spans.add(TextSpan(
          text: texte.substring(start, indexTrouve),
          style: style,
        ));
      }

      // Terme trouvé avec surlignage
      spans.add(TextSpan(
        text: texte.substring(indexTrouve, indexTrouve + termeRecherche.length),
        style: style.copyWith(
          backgroundColor: Colors.yellow.withOpacity(0.3),
          fontWeight: FontWeight.bold,
        ),
      ));

      start = indexTrouve + termeRecherche.length;
      indexTrouve = texteMinuscule.indexOf(termeRecherche, start);
    }

    // Texte restant après le dernier terme trouvé
    if (start < texte.length) {
      spans.add(TextSpan(
        text: texte.substring(start),
        style: style,
      ));
    }

    return RichText(text: TextSpan(children: spans));
  }

  void _afficherDialogDetails(BuildContext context, Map<String, dynamic> evt) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.info_outline, color: mainColor),
            h(8),
            Text("Détails: ${evt['titre'] ?? 'Sans titre'}"),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Date: ${_formatDateComplete(evt['date'] ?? '')}'),
              h(8),
              Text('Heure: ${evt['heure_debut'] ?? 'N/A'} - ${evt['heure_fin'] ?? 'N/A'}'),
              h(8),
              Text('Description: ${evt['description'] ?? 'Aucune description'}'),
              h(8),
              Text('Statut: ${_getJoursRestants(evt['date'] ?? '', evt['heure_debut'] ?? '00:00')}'),
            ],
          ),
        ),
        actions: [
          TextButton(
            child: const Text("Fermer"),
            onPressed: () => Navigator.of(ctx).pop(),
          ),
        ],
      ),
    );
  }

  Widget _buildBarreRecherche() {
    return Container(
      margin: const EdgeInsets.all(12),
      child: TextField(
        controller: _rechercheController,
        decoration: InputDecoration(
          hintText: 'Rechercher un événement...',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _isRecherche
              ? IconButton(
            icon: const Icon(Icons.clear),
            onPressed: _viderRecherche,
          )
              : null,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(25),
            borderSide: BorderSide.none,
          ),
          fillColor: Colors.white,
          filled: true,
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(25),
            borderSide: BorderSide(color: Colors.grey[300]!),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(25),
            borderSide: BorderSide(color: mainColor, width: 2),
          ),
        ),
      ),
    );
  }

  Widget _buildFiltreChip(String label, String valeur, IconData icon, int count) {
    final isSelected = filtreActuel == valeur;

    return FilterChip(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: isSelected ? Colors.white : mainColor),
          h(4),
          Text('$label ($count)'),
        ],
      ),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          filtreActuel = selected ? valeur : 'tous';
          if (_isRecherche) {
            _filtrerEvenements();
          }
        });
      },
      selectedColor: mainColor,
      checkmarkColor: Colors.white,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : mainColor,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildStatistique(IconData icon, String valeur, String label, Color couleur) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: couleur.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: couleur, size: 24),
        ),
        h(8),
        Text(
          valeur,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: couleur,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Widget _buildResultatsRecherche() {
    if (!_isRecherche) return Container();

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.blue[200]!),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, color: Colors.blue[700], size: 16),
          h(8),
          Expanded(
            child: Text(
              '${evenementsFiltres.length} résultat(s) pour "${_termeRecherche}"',
              style: TextStyle(
                color: Colors.blue[700],
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final evenementsAffiches = _getEvenementsAffiches();
    print('Événements affichés (filtre $filtreActuel, recherche $_isRecherche): ${evenementsAffiches.length}');

    return WillPopScope(
      onWillPop: () async => false,
      child: Scaffold(
        appBar: AppBar(
          leading: Navigator.canPop(context)
              ? IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => Secondevent()),
            ),
          )
              : null,
          title: const Text("Mes Événements"),
          backgroundColor: mainColor,
          elevation: 0,
          actions: [
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => Firstevent()),
                ).then((_) => _chargerEvenements());
              },
              tooltip: 'Ajouter un événement',
            ),
          ],
        ),
        backgroundColor: Colors.grey[50],
        body: Column(
          children: [
            // Barre de recherche
            _buildBarreRecherche(),

            // Résultats de recherche
            _buildResultatsRecherche(),

            // En-tête avec statistiques (masqué pendant la recherche)
            if (!_isRecherche) ...[
              Container(
                margin: const EdgeInsets.all(12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStatistique(
                      Icons.event,
                      evenements.length.toString(),
                      'Total',
                      Colors.blue,
                    ),
                    _buildStatistique(
                      Icons.upcoming,
                      evenementsProchains.length.toString(),
                      'À venir',
                      Colors.green,
                    ),
                    _buildStatistique(
                      Icons.history,
                      evenementsPasses.length.toString(),
                      'Passés',
                      Colors.grey,
                    ),
                  ],
                ),
              ),

              // Filtres (masqués pendant la recherche)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _buildFiltreChip('Tous', 'tous', Icons.list, evenements.length),
                            h(8),
                            _buildFiltreChip('À venir', 'prochains', Icons.upcoming, evenementsProchains.length),
                            h(8),
                            _buildFiltreChip('Passés', 'passes', Icons.history, evenementsPasses.length),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // Espace pour la recherche
            if (_isRecherche) h(8),

            // Liste des événements
            Expanded(
              child: evenementsAffiches.isEmpty
                  ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      _isRecherche
                          ? Icons.search_off
                          : filtreActuel == 'prochains'
                          ? Icons.upcoming
                          : filtreActuel == 'passes'
                          ? Icons.history
                          : Icons.event_busy,
                      size: 80,
                      color: Colors.grey[400],
                    ),
                    h(16),
                    Text(
                      _isRecherche
                          ? 'Aucun résultat trouvé'
                          : filtreActuel == 'prochains'
                          ? 'Aucun événement à venir'
                          : filtreActuel == 'passes'
                          ? 'Aucun événement passé'
                          : 'Aucun événement trouvé',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[600],
                      ),
                    ),
                    h(8),
                    Text(
                      _isRecherche
                          ? 'Essayez avec d\'autres mots-clés'
                          : 'Vos événements apparaîtront ici',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[500],
                      ),
                    ),
                    if (_isRecherche) ...[
                      h(16),
                      ElevatedButton.icon(
                        onPressed: _viderRecherche,
                        icon: const Icon(Icons.clear),
                        label: const Text('Effacer la recherche'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: mainColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              )
                  : ListView.builder(
                padding: const EdgeInsets.only(bottom: 20),
                itemCount: evenementsAffiches.length,
                itemBuilder: (context, index) {
                  return _buildEvenementCard(evenementsAffiches[index]);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
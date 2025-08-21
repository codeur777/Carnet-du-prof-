import 'package:carnet_du_prof/utils/colors.dart';
import 'package:flutter/material.dart';

class Politiques extends StatefulWidget {
  const Politiques({super.key});

  @override
  State<Politiques> createState() => _PolitiquesState();
}

class _PolitiquesState extends State<Politiques> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Politiques de confidentialité"),
        backgroundColor: mainColor,
      ),
        backgroundColor: goldColor,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: RichText(
          text: TextSpan(
            style: const TextStyle(fontSize: 16.0, color: Colors.black87),
            children: [
              const TextSpan(text: "📜 Politique de Confidentialité\n\n"),
              const TextSpan(
                text: "Dernière mise à jour : 21 juillet 2025\n\n",
              ),
              const TextSpan(
                text: "1. Informations collectées\n",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const TextSpan(
                text: "1.1 Données personnelles\nL'application Carnet du Prof collecte uniquement les informations que vous fournissez volontairement lors de l'inscription et de l'utilisation de l'application, notamment :\n\n"
                    "- Nom et prénom\n- Adresse\n- Sexe\n- Rôle (enseignant uniquement)\n- Informations pédagogiques : événements, classes, matières, absences, heures de cours, etc.\n\n",
              ),
              const TextSpan(
                text: "1.2 Données non personnelles\nNous pouvons également collecter des données non personnelles de manière anonyme, telles que :\n\n"
                    "- Statistiques d'utilisation locales (nombre de cours créés, nombre d’élèves enregistrés, etc.)\n"
                    "- Préférences d’affichage ou de langue\n\n",
              ),
              const TextSpan(
                text: "2. Utilisation des informations\n",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const TextSpan(
                text: "Les informations recueillies sont utilisées uniquement dans le cadre de l’application locale pour :\n\n"
                    "- Gérer votre emploi du temps\n- Créer et suivre des événements pédagogiques\n- Calculer des statistiques\n- Générer des notifications locales\n- Améliorer l’expérience utilisateur\n\n",
              ),
              const TextSpan(
                text: "3. Stockage et sécurité des données\n",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const TextSpan(
                text: "3.1 Stockage local\nToutes les données sont stockées localement sur l'appareil via SQLite.\n\n"
                    "3.2 Sécurité\nNous mettons en œuvre des mesures raisonnables pour protéger vos données :\n\n"
                    "- Accès restreint via identifiants\n- Utilisation de préférences sécurisées (SharedPreferences)\n- Aucune transmission vers l’extérieur\n\n",
              ),
              const TextSpan(
                text: "4. Partage des données\n",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const TextSpan(
                text: "Aucune donnée n’est partagée avec des tiers. Toutes les informations restent sur votre appareil.\n\n",
              ),
              const TextSpan(
                text: "5. Droits de l’utilisateur\n",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const TextSpan(
                text: "Vous pouvez :\n\n"
                    "- Consulter vos données\n- Modifier ou supprimer vos informations\n- Exporter vos données\n- Réinitialiser votre profil\n\n",
              ),
              const TextSpan(
                text: "6. Notifications\n",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const TextSpan(
                text: "Des notifications locales peuvent être programmées sur votre appareil selon les événements. Aucun serveur distant n’est utilisé.\n\n",
              ),
              const TextSpan(
                text: "7. Publicité et services tiers\n",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const TextSpan(
                text: "L’application ne contient aucune publicité et n’utilise aucun service tiers collecteur de données.\n\n",
              ),
              const TextSpan(
                text: "8. Modifications de la politique de confidentialité\n",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const TextSpan(
                text: "Cette politique peut être modifiée à tout moment. Toute mise à jour sera affichée dans l'application.\n\n",
              ),

              const TextSpan(
                text: "9. Données statistiques\n",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const TextSpan(
                text: "  Assurer vous de donnéer des informations vrai vue que les calculs seront fait en fonctions de ce que vous fournissez comme informations \n\n",
              ),
              const TextSpan(
                text: "10. Contact\n",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const TextSpan(text: "Pour toute question, contactez : "),
              TextSpan(
                text: " contact@newbrainfactory.com\n\n",
                style: const TextStyle(color: Colors.green),
              ),
              const TextSpan(
                text: "Merci d’utiliser Carnet du Prof et de nous faire confiance pour organiser votre quotidien pédagogique en toute confidentialité.\n",
              ),
            ],
          ),
        ),
      ),
    );
  }
}

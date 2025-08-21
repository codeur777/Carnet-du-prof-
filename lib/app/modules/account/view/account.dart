import 'package:carnet_du_prof/app/modules/account/view/oublie.dart';
import 'package:carnet_du_prof/app/modules/account/view/politiques.dart';
import 'package:carnet_du_prof/app/modules/account/view/statistiques.dart';
import 'package:carnet_du_prof/app/modules/dashbord/View/dashbord.dart';
import 'package:carnet_du_prof/app/modules/login/View/login.dart';
import 'package:carnet_du_prof/utils/colors.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../components/text_components.dart';
import 'Notificationpage.dart';
import 'edit_profil.dart';

class Account extends StatefulWidget {
  const Account({super.key});

  @override
  State<Account> createState() => _AccountState();
}

class _AccountState extends State<Account> {
  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async => false,
      child: Scaffold(
        backgroundColor: loginButtonColor,
        appBar: AppBar(
          leading: Navigator.canPop(context)
              ? IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => Dashbord())),
          )
              : null,
          backgroundColor: goldColor,
          centerTitle: true,
          elevation: 0,
          title: Text(
            "Mon Compte",
            style: TextStyle(
              fontSize: 22.0,
              color: Colors.black87,
              fontWeight: FontWeight.bold,
              fontFamily: "Bold",
            ),
          ),
        ),
        body: ListView(
          padding: EdgeInsets.all(16),
          children: [
            _buildCardItem(
              icon: Icons.dashboard_customize,
              title: "Tableau de bord",
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => Dashbord())),
            ),
            _buildCardItem(
              icon: Icons.account_circle_outlined,
              title: "Éditer Profil",
              onTap: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => EditProfil()),
                );
                if (result != null && result is String) {
                  print('Account: Nouveau nom reçu de EditProfil: $result');
                  // Mettre à jour SharedPreferences ou propager au Dashbord si nécessaire
                  final prefs = await SharedPreferences.getInstance();
                  await prefs.setString('nomUtilisateur', result);
                  Navigator.pop(context, result); // Retourner au Dashbord
                }
              },
            ),
            _buildCardItem(
              icon: Icons.notifications_active,
              title: "Notifications",
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => Notificationpage())),
            ),
            _buildCardItem(
              icon: Icons.analytics_outlined,
              title: "Statistiques",
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => StatistiquesPage())),
            ),
            _buildCardItem(
              icon: Icons.language,
              title: "Langue",
              trailingText: "Français (TOGO)",
            ),
            _buildCardItem(
              icon: Icons.monetization_on_outlined,
              title: "Devise",
              trailingText: "F CFA",
            ),
            _buildCardItem(
              icon: Icons.password_outlined,
              title: "Définir mot de passe oublié",
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => SecurityQuestions())),
            ),
            _buildCardItem(
              icon: Icons.policy_outlined,
              title: "Politiques de confidentialité",
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => Politiques())),
            ),
            _buildCardItem(
              icon: Icons.logout,
              title: "Se déconnecter",
              onTap: () async {
                final shouldLogout = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Confirmation'),
                    content: const Text('Voulez-vous vraiment vous déconnecter ?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Annuler'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('Déconnexion', style: TextStyle(color: Colors.red)),
                      ),
                    ],
                  ),
                );
                if (shouldLogout == true) {
                  final prefs = await SharedPreferences.getInstance();
                  await prefs.clear(); // Efface toutes les données
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => Login()),
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCardItem({
    required IconData icon,
    required String title,
    String? trailingText,
    VoidCallback? onTap,
  }) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      margin: EdgeInsets.symmetric(vertical: 8),
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon, color: loginButtonColor, size: 28),
        title: TextComponents(
          txt: title,
          txtSize: 16.0,
          color: Colors.black87,
          fw: FontWeight.bold,
          Family: "Bold",
          textAlign: TextAlign.left,
        ),
        trailing: trailingText != null
            ? TextComponents(
          txt: trailingText,
          txtSize: 14.0,
          color: Colors.grey.shade700,
          fw: FontWeight.w500,
          Family: "Bold",
          textAlign: TextAlign.right,
        )
            : null,
      ),
    );
  }
}
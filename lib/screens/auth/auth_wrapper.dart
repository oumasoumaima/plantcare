import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import 'login_page.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthService>(
      builder: (context, authService, _) {
        // ✅ CORRECTION : TOUJOURS afficher la page Login en premier
        // L'utilisateur doit se connecter manuellement à chaque ouverture de l'app
        return const LoginPage();
      },
    );
  }
}

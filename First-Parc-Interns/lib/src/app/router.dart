import 'package:flutter/widgets.dart';

import 'package:First_Parc_Web/src/features/dashboard/presentation/shell/dashboard.dart';
import 'package:First_Parc_Web/src/features/auth/presentation/login/login_page.dart';
import 'package:First_Parc_Web/src/features/auth/presentation/signup/signup_page.dart';
import 'package:First_Parc_Web/src/features/chauffeur/presentation/screens/chauffeur_dashboard.dart';
import 'package:First_Parc_Web/src/features/chauffeur/presentation/screens/chauffeur_missions.dart';
import 'package:First_Parc_Web/src/features/chauffeur/presentation/screens/chauffeur_consommation.dart';
import 'package:First_Parc_Web/src/features/chauffeur/presentation/screens/chauffeur_alertes.dart';

/// Central definition of navigation targets.
class AppRouter {
  AppRouter._();

  static const String login = '/login';
  static const String signup = '/signup';
  static const String dashboard = '/dashboard';
  
  // Routes Chauffeur
  static const String chauffeurDashboard = '/chauffeur-dashboard';
  static const String chauffeurMissions = '/chauffeur-missions';
  static const String chauffeurConsommation = '/chauffeur-consommation';
  static const String chauffeurAlertes = '/chauffeur-alertes';

  static const String initialRoute = login;

  static Map<String, WidgetBuilder> get routes => {
        login: (context) => const LoginScreen(),
        signup: (context) => const SignupScreen(),
        dashboard: (context) => const DashboardScreen(),
        
        // Routes Chauffeur
        chauffeurDashboard: (context) => const ChauffeurDashboard(),
        chauffeurMissions: (context) => const ChauffeurMissionsPage(),
        chauffeurConsommation: (context) => const ChauffeurConsommationPage(),
        chauffeurAlertes: (context) => const ChauffeurAlertesPage(),
      };
}
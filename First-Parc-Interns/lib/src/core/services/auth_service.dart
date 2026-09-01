import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/constants.dart';
import '../../features/auth/presentation/login/login_page.dart';
class AuthService {
  static const String loginUrl = '${UrlApi}auth/login';
  static const String chauffeurLoginUrl = '${UrlApi}chauffeurs/login';
  static const String forgotPasswordUrl = '${UrlApi}auth/forgot-password';
static const String chauffeurForgotPasswordUrl = '${UrlApi}chauffeurs/forgot-password';
  // Login pour gestionnaire/admin
  static Future<Map<String, dynamic>?> loginGestionnaire(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse(loginUrl),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'email': email,
          'password': password,
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', data['token']);
        await prefs.setString('role', data['role']);
        await prefs.setString('userId', data['userId'].toString());
        await prefs.setString('userName', data['name']);
        return data;
      }
      return null;
    } catch (e) {
      print('Erreur login gestionnaire: $e');
      return null;
    }
  }

  // Login pour chauffeur
  static Future<Map<String, dynamic>?> loginChauffeur(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse(chauffeurLoginUrl),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'email': email,
          'motDePasse': password,
        }),
      );

      print('📡 Login chauffeur - Status: ${response.statusCode}');
      print('📡 Response: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('chauffeur_token', data['token']);
        await prefs.setString('chauffeur_matricule', data['matricule']);
        await prefs.setString('chauffeur_nom', data['nom']);
        await prefs.setString('chauffeur_prenom', data['prenom']);
        await prefs.setString('chauffeur_email', data['email']);
        await prefs.setString('role', 'chauffeur');
        return data;
      }
      return null;
    } catch (e) {
      print('Erreur login chauffeur: $e');
      return null;
    }
  }
  static Future<bool> forgotPassword(String email, UserType userType) async {
  try {
    final url = userType == UserType.chauffeur 
        ? chauffeurForgotPasswordUrl 
        : forgotPasswordUrl;
    
    final response = await http.post(
      Uri.parse(url),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'email': email,
      }),
    );

    print('📡 Forgot password - Status: ${response.statusCode}');
    print('📡 Response: ${response.body}');

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return true;
    }
    return false;
  } catch (e) {
    print('Erreur forgot password: $e');
    return false;
  }
}
  // Déconnexion
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  // Vérifier si l'utilisateur est connecté
  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final chauffeurToken = prefs.getString('chauffeur_token');
    return token != null || chauffeurToken != null;
  }

  // Obtenir le rôle de l'utilisateur connecté
  static Future<String?> getUserRole() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('role');
  }
}
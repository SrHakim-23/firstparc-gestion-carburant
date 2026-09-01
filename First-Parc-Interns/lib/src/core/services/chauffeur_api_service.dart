import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/constants.dart';

class ChauffeurDto {
  final String matricule;
  final String prenom;
  final String nom;
  final String email;
  final String? motDePasse;  // Uniquement pour la création
  final String? nCIN;
  final String? niveauScolaire;
  final DateTime? dateNaissance;
  final DateTime? dateEmbauche;
  final int? anciennete;
  final String? telephone;
  final String? telUrgence;
  final String? adresse;
  final String? ville;
  final String? codePostal;
  final String? numeroPermis;
  final String? categoriePermis;
  final DateTime? dateExpirationPermis;
  final String statut;

  ChauffeurDto({
    required this.matricule,
    required this.prenom,
    required this.nom,
    required this.email,
    this.motDePasse,
    this.nCIN,
    this.niveauScolaire,
    this.dateNaissance,
    this.dateEmbauche,
    this.anciennete,
    this.telephone,
    this.telUrgence,
    this.adresse,
    this.ville,
    this.codePostal,
    this.numeroPermis,
    this.categoriePermis,
    this.dateExpirationPermis,
    this.statut = 'Actif',
  });

  factory ChauffeurDto.fromJson(Map<String, dynamic> json) {
    return ChauffeurDto(
      matricule: json['matricule'] ?? '',
      prenom: json['prenom'] ?? '',
      nom: json['nom'] ?? '',
      email: json['email'] ?? '',
      motDePasse: null, // Ne jamais retourner le mot de passe
      nCIN: json['nCIN'],
      niveauScolaire: json['niveauScolaire'],
      dateNaissance: json['dateNaissance'] != null
          ? DateTime.tryParse(json['dateNaissance'])
          : null,
      dateEmbauche: json['dateEmbauche'] != null
          ? DateTime.tryParse(json['dateEmbauche'])
          : null,
      anciennete: json['anciennete'],
      telephone: json['telephone'],
      telUrgence: json['telUrgence'],
      adresse: json['adresse'],
      ville: json['ville'],
      codePostal: json['codePostal'],
      numeroPermis: json['numeroPermis'],
      categoriePermis: json['categoriePermis'],
      dateExpirationPermis: json['dateExpirationPermis'] != null
          ? DateTime.tryParse(json['dateExpirationPermis'])
          : null,
      statut: json['statut'] ?? 'Actif',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'matricule': matricule,
      'prenom': prenom,
      'nom': nom,
      'email': email,
      'motDePasse': motDePasse,
      'nCIN': nCIN,
      'niveauScolaire': niveauScolaire,
      'dateNaissance': dateNaissance?.toIso8601String(),
      'dateEmbauche': dateEmbauche?.toIso8601String(),
      'anciennete': anciennete,
      'telephone': telephone,
      'telUrgence': telUrgence,
      'adresse': adresse,
      'ville': ville,
      'codePostal': codePostal,
      'numeroPermis': numeroPermis,
      'categoriePermis': categoriePermis,
      'dateExpirationPermis': dateExpirationPermis?.toIso8601String(),
      'statut': statut,
    };
  }
}

class ChauffeurApiService {
  static const String baseUrl = '${UrlApi}chauffeurs';

  static Map<String, String> _headers() {
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (Constants.getToken() != null) 'Authorization': 'Bearer ${Constants.getToken()}',
    };
  }

  static Future<List<ChauffeurDto>> getAllChauffeurs() async {
    try {
      final response = await http.get(
        Uri.parse(baseUrl),
        headers: _headers(),
      );

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = json.decode(response.body);
        return jsonList.map((json) => ChauffeurDto.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load chauffeurs: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching chauffeurs: $e');
    }
  }

  static Future<ChauffeurDto?> getChauffeurByMatricule(String matricule) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/$matricule'),
        headers: _headers(),
      );

      if (response.statusCode == 200) {
        return ChauffeurDto.fromJson(json.decode(response.body));
      } else if (response.statusCode == 404) {
        return null;
      } else {
        throw Exception('Failed to load chauffeur: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching chauffeur: $e');
    }
  }

  static Future<ChauffeurDto> createChauffeur(ChauffeurDto chauffeur) async {
    try {
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: _headers(),
        body: json.encode(chauffeur.toJson()),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        return ChauffeurDto.fromJson(json.decode(response.body));
      } else {
        final errorBody = json.decode(response.body);
        final errorMessage = errorBody['error'] ?? 'Failed to create chauffeur';
        throw Exception('$errorMessage (${response.statusCode})');
      }
    } catch (e) {
      throw Exception('Error creating chauffeur: $e');
    }
  }

  static Future<ChauffeurDto> updateChauffeur(String matricule, ChauffeurDto chauffeur) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/$matricule'),
        headers: _headers(),
        body: json.encode(chauffeur.toJson()),
      );

      if (response.statusCode == 200) {
        return ChauffeurDto.fromJson(json.decode(response.body));
      } else {
        final errorBody = json.decode(response.body);
        final errorMessage = errorBody['error'] ?? 'Failed to update chauffeur';
        throw Exception('$errorMessage (${response.statusCode})');
      }
    } catch (e) {
      throw Exception('Error updating chauffeur: $e');
    }
  }

  static Future<void> deleteChauffeur(String matricule) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/$matricule'),
        headers: _headers(),
      );

      if (response.statusCode == 204 || response.statusCode == 200) {
        return;
      } else {
        final errorBody = json.decode(response.body);
        final errorMessage = errorBody['error'] ?? 'Failed to delete chauffeur';
        throw Exception('$errorMessage (${response.statusCode})');
      }
    } catch (e) {
      throw Exception('Error deleting chauffeur: $e');
    }
  }
}
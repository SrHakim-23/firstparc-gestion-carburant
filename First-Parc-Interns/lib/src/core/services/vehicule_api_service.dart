import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/constants.dart';

class VehiculeDto {
  // Identification
  final String immatriculation;
  final String? numeroCarteGrise;
  
  // Caractéristiques
  final String? marqueVehicule;
  final String? typeVehicule;
  final String? typeCarburant;
  
  // Dates
  final DateTime dateAchat;
  
  // Kilométrage
  final int indexInitial;
  final int kilometrageActuel;
  
  // Consommation
  final double? consommationMoyenne;  
  
  // Autres
  final String? assurance;
  final String? statut;
  final String? observations;

  VehiculeDto({
    required this.immatriculation,
    this.numeroCarteGrise,
    this.marqueVehicule,
    this.typeVehicule,
    this.typeCarburant,
    required this.dateAchat,
    required this.indexInitial,
    required this.kilometrageActuel,
    this.consommationMoyenne,  
    this.assurance,
    this.statut,
    this.observations,
  });

  String get immatriculationVeh => immatriculation;

  factory VehiculeDto.fromJson(Map<String, dynamic> json) {
    return VehiculeDto(
      immatriculation: json['immatriculation'] ?? json['Immatriculation'] ?? '',
      numeroCarteGrise: json['numeroCarteGrise']?.toString(),
      marqueVehicule: json['marqueVehicule']?.toString(),
      typeVehicule: json['typeVehicule']?.toString(),
      typeCarburant: json['typeCarburant']?.toString(),
      dateAchat: json['dateAchat'] != null
          ? DateTime.tryParse(json['dateAchat']) ?? DateTime.now()
          : DateTime.now(),
      indexInitial: (json['indexInitial'] ?? 0).toInt(),
      kilometrageActuel: (json['kilometrageActuel'] ?? 0).toInt(),
      consommationMoyenne: json['consommationMoyenne'] != null 
          ? (json['consommationMoyenne'] as num).toDouble() 
          : null,  // NOUVEAU
      assurance: json['assurance']?.toString(),
      statut: json['statut']?.toString(),
      observations: json['observations']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'immatriculation': immatriculation,
      'numeroCarteGrise': numeroCarteGrise,
      'marqueVehicule': marqueVehicule,
      'typeVehicule': typeVehicule,
      'typeCarburant': typeCarburant,
      'dateAchat': dateAchat.toIso8601String(),
      'indexInitial': indexInitial,
      'kilometrageActuel': kilometrageActuel,
      'consommationMoyenne': consommationMoyenne,  // NOUVEAU
      'assurance': assurance,
      'statut': statut,
      'observations': observations,
    };
  }
}

class VehiculeApiService {
  static String get baseUrl => '${UrlApi}Vehicules';

  static Map<String, String> _headers() {
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (Constants.getToken() != null) 'Authorization': 'Bearer ${Constants.getToken()}',
    };
  }

  static Future<List<VehiculeDto>> getVehicules() async {
    try {
      final url = Uri.parse(baseUrl);
      print('📡 Appel API GET véhicules: $url');
      
      final response = await http.get(
        url,
        headers: _headers(),
      );

      print('✅ Réponse status: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        final List<dynamic> jsonList = json.decode(response.body);
        return jsonList.map((json) => VehiculeDto.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load véhicules: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Erreur: $e');
      throw Exception('Error fetching véhicules: $e');
    }
  }

  static Future<List<VehiculeDto>> getVehiculesActifs() async {
    try {
      final url = Uri.parse(baseUrl);
      print('📡 Appel API GET véhicules actifs: $url');
      
      final response = await http.get(
        url,
        headers: _headers(),
      );

      print('✅ Réponse status: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        final List<dynamic> jsonList = json.decode(response.body);
        final allVehicules = jsonList.map((json) => VehiculeDto.fromJson(json)).toList();
        return allVehicules.where((v) => v.statut == 'En service').toList();
      } else {
        throw Exception('Failed to load véhicules actifs: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Erreur: $e');
      throw Exception('Error fetching véhicules actifs: $e');
    }
  }

  static Future<VehiculeDto?> getVehiculeByImmatriculation(String immatriculation) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/$immatriculation'),
        headers: _headers(),
      );

      if (response.statusCode == 200) {
        return VehiculeDto.fromJson(json.decode(response.body));
      } else if (response.statusCode == 404) {
        return null;
      } else {
        throw Exception('Failed to load véhicule: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching véhicule: $e');
    }
  }

  static Future<VehiculeDto> createVehicule(VehiculeDto vehicule) async {
    try {
      final jsonData = vehicule.toJson();
      print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      print('📤 URL: $baseUrl');
      print('📤 Méthode: POST');
      print('📤 Headers: ${_headers()}');
      print('📤 Données envoyées: ${json.encode(jsonData)}');
      
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: _headers(),
        body: json.encode(jsonData),
      );
      
      print('📥 Status code: ${response.statusCode}');
      print('📥 Response body: ${response.body}');
      print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      
      if (response.statusCode == 201 || response.statusCode == 200) {
        if (response.body.isEmpty) {
          throw Exception('Réponse vide du serveur');
        }
        final decoded = json.decode(response.body);
        return VehiculeDto.fromJson(decoded);
      } else {
        String errorMessage;
        try {
          final errorBody = json.decode(response.body);
          errorMessage = errorBody['error'] ?? errorBody['message'] ?? 'Erreur inconnue';
        } catch (e) {
          errorMessage = response.body.isNotEmpty ? response.body : 'Erreur sans message';
        }
        throw Exception('$errorMessage (${response.statusCode})');
      }
    } catch (e) {
      print('❌ Exception createVehicule: $e');
      throw Exception('Error creating véhicule: $e');
    }
  }

  static Future<VehiculeDto> updateVehicule(String immatriculation, VehiculeDto vehicule) async {
    try {
      print('📤 PUT $baseUrl/$immatriculation');
      print('📤 Données: ${json.encode(vehicule.toJson())}');
      
      final response = await http.put(
        Uri.parse('$baseUrl/$immatriculation'),
        headers: _headers(),
        body: json.encode(vehicule.toJson()),
      );
      
      print('📥 Status code: ${response.statusCode}');
      print('📥 Response body: ${response.body}');

      if (response.statusCode == 200) {
        return VehiculeDto.fromJson(json.decode(response.body));
      } else {
        final errorBody = json.decode(response.body);
        final errorMessage = errorBody['error'] ?? 'Failed to update véhicule';
        throw Exception('$errorMessage (${response.statusCode})');
      }
    } catch (e) {
      print('❌ Exception updateVehicule: $e');
      throw Exception('Error updating véhicule: $e');
    }
  }

  static Future<void> deleteVehicule(String immatriculation) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/$immatriculation'),
        headers: _headers(),
      );

      if (response.statusCode == 204 || response.statusCode == 200) {
        return;
      } else {
        final errorBody = json.decode(response.body);
        final errorMessage = errorBody['error'] ?? 'Failed to delete véhicule';
        throw Exception('$errorMessage (${response.statusCode})');
      }
    } catch (e) {
      throw Exception('Error deleting véhicule: $e');
    }
  }
}
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/constants.dart';

class AffectationCompleteDto {
  final int id;
  final String chauffeurMatricule;
  final String? chauffeurNom;
  final String? chauffeurPrenom;
  final String vehiculeImmatriculation;
  final String? vehiculeLibelle;
  final String? carteNumero;
  final String? carteIntitule;
  final DateTime dateDebut;
  final DateTime? dateFin;
  final int kilometrageDepart;
  final String? observations;
  final String? statut; 

  AffectationCompleteDto({
    required this.id,
    required this.chauffeurMatricule,
    this.chauffeurNom,
    this.chauffeurPrenom,
    required this.vehiculeImmatriculation,
    this.vehiculeLibelle,
    this.carteNumero,
    this.carteIntitule,
    required this.dateDebut,
    this.dateFin,
    required this.kilometrageDepart,
    this.observations,
    this.statut, 
  });

  factory AffectationCompleteDto.fromJson(Map<String, dynamic> json) {
    return AffectationCompleteDto(
      id: json['id'],
      chauffeurMatricule: json['chauffeurMatricule'] ?? '',
      chauffeurNom: json['chauffeurNom'],
      chauffeurPrenom: json['chauffeurPrenom'],
      vehiculeImmatriculation: json['vehiculeImmatriculation'] ?? '',
      vehiculeLibelle: json['vehiculeLibelle'],
      carteNumero: json['carteNumero'],
      carteIntitule: json['carteIntitule'],
      dateDebut: DateTime.parse(json['dateDebut']),
      dateFin: json['dateFin'] != null ? DateTime.parse(json['dateFin']) : null,
      kilometrageDepart: json['kilometrageDepart'],
      observations: json['observations'],
      statut: json['statut'],     
    );
  }
}

class CreateAffectationCompleteDto {
  final String chauffeurMatricule;
  final String vehiculeImmatriculation;
  final String? carteNumero;
  final DateTime dateDebut;
  final DateTime? dateFin;
  final int kilometrageDepart;
  final String? observations;

  CreateAffectationCompleteDto({
    required this.chauffeurMatricule,
    required this.vehiculeImmatriculation,
    this.carteNumero,
    required this.dateDebut,
    this.dateFin,
    required this.kilometrageDepart,
    this.observations,
  });

  Map<String, dynamic> toJson() {
    return {
      'chauffeurMatricule': chauffeurMatricule,
      'vehiculeImmatriculation': vehiculeImmatriculation,
      'carteNumero': carteNumero,
      'dateDebut': dateDebut.toUtc().toIso8601String(),
      'dateFin': dateFin?.toUtc().toIso8601String(),
      'kilometrageDepart': kilometrageDepart,
      'observations': observations,
    };
  }
}

class UpdateAffectationCompleteDto {
  final DateTime? dateFin;
  final String? observations;

  UpdateAffectationCompleteDto({
    this.dateFin,
    this.observations,
  });

  Map<String, dynamic> toJson() {
    return {
      'dateFin': dateFin?.toIso8601String(),
      'observations': observations,
    };
  }
}

class TerminerAffectationCompleteDto {
  final DateTime dateFin;

  TerminerAffectationCompleteDto({
    required this.dateFin,
  });

  Map<String, dynamic> toJson() {
    return {
      'dateFin': dateFin.toIso8601String(),
    };
  }
}

class AffectationCompleteApiService {
  static const String baseUrl = '${UrlApi}Affectation';

  static Map<String, String> _headers() {
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (Constants.getToken() != null) 'Authorization': 'Bearer ${Constants.getToken()}',
    };
  }

  static Future<List<AffectationCompleteDto>> getAllAffectations() async {
    try {
      final response = await http.get(
        Uri.parse(baseUrl),
        headers: _headers(),
      );

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = json.decode(response.body);
        return jsonList.map((json) => AffectationCompleteDto.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load affectations: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching affectations: $e');
    }
  }

  static Future<AffectationCompleteDto> getAffectation(int id) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/$id'),
        headers: _headers(),
      );

      if (response.statusCode == 200) {
        return AffectationCompleteDto.fromJson(json.decode(response.body));
      } else {
        throw Exception('Failed to load affectation: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching affectation: $e');
    }
  }

static Future<AffectationCompleteDto> createAffectation(CreateAffectationCompleteDto dto) async {
  try {
    final url = Uri.parse(baseUrl);
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    print('🔗 URL complète: $url');
    print('📤 Méthode: POST');
    print('📤 Headers: ${_headers()}');
    print('📤 Body: ${json.encode(dto.toJson())}');
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    
    final response = await http.post(
      url,
      headers: _headers(),
      body: json.encode(dto.toJson()),
    );
    
    print('📥 Status code: ${response.statusCode}');
    print('📥 Response body: ${response.body}');
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');

    if (response.statusCode == 201 || response.statusCode == 200) {
      return AffectationCompleteDto.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to create affectation: ${response.statusCode} - ${response.body}');
    }
  } catch (e) {
    print('❌ Exception: $e');
    throw Exception('Error creating affectation: $e');
  }
}

  static Future<AffectationCompleteDto> updateAffectation(int id, UpdateAffectationCompleteDto dto) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/$id'),
        headers: _headers(),
        body: json.encode(dto.toJson()),
      );

      if (response.statusCode == 200) {
        return AffectationCompleteDto.fromJson(json.decode(response.body));
      } else {
        throw Exception('Failed to update affectation: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error updating affectation: $e');
    }
  }

  static Future<AffectationCompleteDto> terminerAffectation(int id, TerminerAffectationCompleteDto dto) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/$id/terminer'),
        headers: _headers(),
        body: json.encode(dto.toJson()),
      );

      if (response.statusCode == 200) {
        return AffectationCompleteDto.fromJson(json.decode(response.body));
      } else {
        throw Exception('Failed to terminate affectation: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error terminating affectation: $e');
    }
  }

  static Future<void> deleteAffectation(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/$id'),
        headers: _headers(),
      );

      if (response.statusCode != 204 && response.statusCode != 200) {
        throw Exception('Failed to delete affectation: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error deleting affectation: $e');
    }
  }
}
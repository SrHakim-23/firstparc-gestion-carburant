import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/constants.dart';

class ConsommationDto {
  final int id;
  final String chauffeurMatricule;
  final String? chauffeurNom;
  final String? chauffeurPrenom;
  final String vehiculeImmatriculation;
  final String? vehiculeLibelle;
  final DateTime dateOperation;
  final int kilometrage;
  final double quantite;
  final double? prixUnitaire;
  final double? montantTotal;
  final String? typeCarburant;
  final String? pompe;
  final String? observations;
  final String? statut;
  final bool isValidated;
  final DateTime? dateValidation;
  final String? validePar;

  ConsommationDto({
    required this.id,
    required this.chauffeurMatricule,
    this.chauffeurNom,
    this.chauffeurPrenom,
    required this.vehiculeImmatriculation,
    this.vehiculeLibelle,
    required this.dateOperation,
    required this.kilometrage,
    required this.quantite,
    this.prixUnitaire,
    this.montantTotal,
    this.typeCarburant,
    this.pompe,
    this.observations,
    this.statut,
    required this.isValidated,
    this.dateValidation,
    this.validePar,
  });

  factory ConsommationDto.fromJson(Map<String, dynamic> json) {
    return ConsommationDto(
      id: json['id'],
      chauffeurMatricule: json['chauffeurMatricule'] ?? '',
      chauffeurNom: json['chauffeurNom'],
      chauffeurPrenom: json['chauffeurPrenom'],
      vehiculeImmatriculation: json['vehiculeImmatriculation'] ?? '',
      vehiculeLibelle: json['vehiculeLibelle'],
      dateOperation: DateTime.parse(json['dateOperation']),
      kilometrage: json['kilometrage'],
      quantite: (json['quantite'] ?? 0).toDouble(),
      prixUnitaire: json['prixUnitaire']?.toDouble(),
      montantTotal: json['montantTotal']?.toDouble(),
      typeCarburant: json['typeCarburant'],
      pompe: json['pompe'],
      observations: json['observations'],
      statut: json['statut'],
      isValidated: json['isValidated'] ?? false,
      dateValidation: json['dateValidation'] != null ? DateTime.parse(json['dateValidation']) : null,
      validePar: json['validePar'],
    );
  }
}

class CreateConsommationDto {
  final String chauffeurMatricule;
  final String vehiculeImmatriculation;
  final DateTime dateOperation;
  final int kilometrage;
  final double quantite;
  final double? prixUnitaire;
  final String? typeCarburant;
  final String? pompe;
  final String? observations;

  CreateConsommationDto({
    required this.chauffeurMatricule,
    required this.vehiculeImmatriculation,
    required this.dateOperation,
    required this.kilometrage,
    required this.quantite,
    this.prixUnitaire,
    this.typeCarburant,
    this.pompe,
    this.observations,
  });

  Map<String, dynamic> toJson() {
    return {
      'chauffeurMatricule': chauffeurMatricule,
      'vehiculeImmatriculation': vehiculeImmatriculation,
      'dateOperation': dateOperation.toIso8601String(),
      'kilometrage': kilometrage,
      'quantite': quantite,
      'prixUnitaire': prixUnitaire,
      'typeCarburant': typeCarburant,
      'pompe': pompe,
      'observations': observations,
    };
  }
}

class UpdateConsommationDto {
  final DateTime dateOperation;
  final int kilometrage;
  final double quantite;
  final double? prixUnitaire;
  final String? typeCarburant;
  final String? pompe;
  final String? observations;

  UpdateConsommationDto({
    required this.dateOperation,
    required this.kilometrage,
    required this.quantite,
    this.prixUnitaire,
    this.typeCarburant,
    this.pompe,
    this.observations,
  });

  Map<String, dynamic> toJson() {
    return {
      'dateOperation': dateOperation.toIso8601String(),
      'kilometrage': kilometrage,
      'quantite': quantite,
      'prixUnitaire': prixUnitaire,
      'typeCarburant': typeCarburant,
      'pompe': pompe,
      'observations': observations,
    };
  }
}

class ValiderConsommationDto {
  final bool isValidated;
  final String? observations;

  ValiderConsommationDto({
    required this.isValidated,
    this.observations,
  });

  Map<String, dynamic> toJson() {
    return {
      'isValidated': isValidated,
      'observations': observations,
    };
  }
}

class ConsommationApiService {
  static const String baseUrl = '${UrlApi}Consommation';

  static Map<String, String> _headers() {
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (Constants.getToken() != null) 'Authorization': 'Bearer ${Constants.getToken()}',
    };
  }

  static Future<List<ConsommationDto>> getAllConsommations() async {
    final response = await http.get(
      Uri.parse(baseUrl),
      headers: _headers(),
    );

    if (response.statusCode == 200) {
      final List<dynamic> jsonList = json.decode(response.body);
      return jsonList.map((json) => ConsommationDto.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load consommations: ${response.statusCode}');
    }
  }

  static Future<List<ConsommationDto>> getConsommationsEnAttente() async {
    final response = await http.get(
      Uri.parse('$baseUrl/en-attente'),
      headers: _headers(),
    );

    if (response.statusCode == 200) {
      final List<dynamic> jsonList = json.decode(response.body);
      return jsonList.map((json) => ConsommationDto.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load consommations en attente: ${response.statusCode}');
    }
  }

  static Future<ConsommationDto> createConsommation(CreateConsommationDto dto) async {
    final response = await http.post(
      Uri.parse(baseUrl),
      headers: _headers(),
      body: json.encode(dto.toJson()),
    );

    if (response.statusCode == 201 || response.statusCode == 200) {
      return ConsommationDto.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to create consommation: ${response.statusCode}');
    }
  }

  static Future<ConsommationDto> updateConsommation(int id, UpdateConsommationDto dto) async {
    final response = await http.put(
      Uri.parse('$baseUrl/$id'),
      headers: _headers(),
      body: json.encode(dto.toJson()),
    );

    if (response.statusCode == 200) {
      return ConsommationDto.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to update consommation: ${response.statusCode}');
    }
  }

  static Future<ConsommationDto> validerConsommation(int id, ValiderConsommationDto dto) async {
    final response = await http.patch(
      Uri.parse('$baseUrl/$id/valider'),
      headers: _headers(),
      body: json.encode(dto.toJson()),
    );

    if (response.statusCode == 200) {
      return ConsommationDto.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to validate consommation: ${response.statusCode}');
    }
  }

  static Future<void> deleteConsommation(int id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/$id'),
      headers: _headers(),
    );

    if (response.statusCode != 204 && response.statusCode != 200) {
      throw Exception('Failed to delete consommation: ${response.statusCode}');
    }
  }
}
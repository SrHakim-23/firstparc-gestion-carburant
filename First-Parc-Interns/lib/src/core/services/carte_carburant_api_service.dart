import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/constants.dart';

class CarteCarburantDto {
  final String numeroCarte;
  final String intitule;
  final String typeCarte;
  final double soldeCarte;
  final String operateur;
  final String departement;
  final String direction;
  final String codeCarte;
  final DateTime? dateExpiration;

  CarteCarburantDto({
    required this.numeroCarte,
    required this.intitule,
    required this.typeCarte,
    required this.soldeCarte,
    required this.operateur,
    required this.departement,
    required this.direction,
    required this.codeCarte,
    required this.dateExpiration,
  });

  factory CarteCarburantDto.fromJson(Map<String, dynamic> json) {
    return CarteCarburantDto(
      numeroCarte: json['numeroCarte'] ?? '',
      intitule: json['intitule'] ?? '',
      typeCarte: json['typeCarte'] ?? '',
      soldeCarte: (json['soldeCarte'] ?? 0).toDouble(),
      operateur: json['operateur'] ?? '',
      departement: json['departement'] ?? '',
      direction: json['direction'] ?? '',
      codeCarte: json['codeCarte'] ?? '',
      dateExpiration: json['dateExpiration'] != null
          ? DateTime.tryParse(json['dateExpiration'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'numeroCarte': numeroCarte,
      'intitule': intitule,
      'typeCarte': typeCarte,
      'soldeCarte': soldeCarte,
      'operateur': operateur,
      'departement': departement,
      'direction': direction,
      'codeCarte': codeCarte,
      'dateExpiration': dateExpiration?.toIso8601String(),
    };
  }
}

class CarteCarburantApiService {
static const String baseUrl = '${UrlApi}carburants/CarteCarburant';

  static Map<String, String> _headers() {
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (Constants.getToken() != null) 'Authorization': 'Bearer ${Constants.getToken()}',
    };
  }

  static Future<List<CarteCarburantDto>> getAllCartes() async {
    try {
      final response = await http.get(
        Uri.parse(baseUrl),
        headers: _headers(),
      );

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = json.decode(response.body);
        return jsonList.map((json) => CarteCarburantDto.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load cartes: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching cartes: $e');
    }
  }

  static Future<CarteCarburantDto?> getCarteByNumero(String numeroCarte) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/$numeroCarte'),
        headers: _headers(),
      );

      if (response.statusCode == 200) {
        return CarteCarburantDto.fromJson(json.decode(response.body));
      } else if (response.statusCode == 404) {
        return null;
      } else {
        throw Exception('Failed to load carte: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching carte: $e');
    }
  }

  static Future<CarteCarburantDto> createCarte(CarteCarburantDto carte) async {
    try {
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: _headers(),
        body: json.encode(carte.toJson()),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        return CarteCarburantDto.fromJson(json.decode(response.body));
      } else {
        final errorBody = json.decode(response.body);
        final errorMessage = errorBody['error'] ?? 'Failed to create carte';
        throw Exception('$errorMessage (${response.statusCode})');
      }
    } catch (e) {
      throw Exception('Error creating carte: $e');
    }
  }

  static Future<CarteCarburantDto> updateCarte(String numeroCarte, CarteCarburantDto carte) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/$numeroCarte'),
        headers: _headers(),
        body: json.encode(carte.toJson()),
      );

      if (response.statusCode == 200) {
        return CarteCarburantDto.fromJson(json.decode(response.body));
      } else {
        final errorBody = json.decode(response.body);
        final errorMessage = errorBody['error'] ?? 'Failed to update carte';
        throw Exception('$errorMessage (${response.statusCode})');
      }
    } catch (e) {
      throw Exception('Error updating carte: $e');
    }
  }

  static Future<void> deleteCarte(String numeroCarte) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/$numeroCarte'),
        headers: _headers(),
      );

      if (response.statusCode == 204 || response.statusCode == 200) {
        return;
      } else {
        final errorBody = json.decode(response.body);
        final errorMessage = errorBody['error'] ?? 'Failed to delete carte';
        throw Exception('$errorMessage (${response.statusCode})');
      }
    } catch (e) {
      throw Exception('Error deleting carte: $e');
    }
  }
}
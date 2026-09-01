import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/constants.dart';

class CompteBancaireDto {
  final String codeCompteBancaire;
  final String intitule;

  CompteBancaireDto({
    required this.codeCompteBancaire,
    required this.intitule,
  });

  factory CompteBancaireDto.fromJson(Map<String, dynamic> json) {
    return CompteBancaireDto(
      codeCompteBancaire: json['codeCompteBancaire'] ?? '',
      intitule: json['intitule'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'codeCompteBancaire': codeCompteBancaire,
      'intitule': intitule,
    };
  }
}

class CompteBancaireApiService {
  static const String baseUrl = '${UrlApi}achats/comptes-bancaires';

  static Map<String, String> _headers() {
    return {
      'Content-Type': 'application/json',
      if (Constants.getToken() != null)
        'Authorization': 'Bearer ${Constants.getToken()}',
    };
  }

  static Future<List<CompteBancaireDto>> getComptesBancaires() async {
    try {
      final response = await http.get(
        Uri.parse(baseUrl),
        headers: _headers(),
      );

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = json.decode(response.body);
        return jsonList
            .map((json) => CompteBancaireDto.fromJson(json))
            .toList();
      } else {
        throw Exception(
            'Failed to load comptes bancaires: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching comptes bancaires: $e');
    }
  }

  static Future<CompteBancaireDto?> getCompteBancaireByCompte(String compteBancaire) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/$compteBancaire'),
        headers: _headers(),
      );

      if (response.statusCode == 200) {
        return CompteBancaireDto.fromJson(json.decode(response.body));
      } else if (response.statusCode == 404) {
        return null;
      } else {
        throw Exception(
            'Failed to load compte bancaire: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching compte bancaire: $e');
    }
  }

  static Future<CompteBancaireDto> createCompteBancaire(
      CompteBancaireDto dto) async {
    try {
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: _headers(),
        body: json.encode(dto.toJson()),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        return CompteBancaireDto.fromJson(json.decode(response.body));
      } else {
        final errorBody = json.decode(response.body);
        final errorMessage =
            errorBody['error'] ?? 'Failed to create compte bancaire';
        throw Exception('$errorMessage (${response.statusCode})');
      }
    } catch (e) {
      throw Exception('Error creating compte bancaire: $e');
    }
  }

  static Future<CompteBancaireDto> updateCompteBancaire(
      String compteBancaire, CompteBancaireDto dto) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/$compteBancaire'),
        headers: _headers(),
        body: json.encode(dto.toJson()),
      );

      if (response.statusCode == 200) {
        return CompteBancaireDto.fromJson(json.decode(response.body));
      } else {
        final errorBody = json.decode(response.body);
        final errorMessage =
            errorBody['error'] ?? 'Failed to update compte bancaire';
        throw Exception('$errorMessage (${response.statusCode})');
      }
    } catch (e) {
      throw Exception('Error updating compte bancaire: $e');
    }
  }

  static Future<void> deleteCompteBancaire(String compteBancaire) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/$compteBancaire'),
        headers: _headers(),
      );

      if (response.statusCode == 204 || response.statusCode == 200) {
        return;
      } else {
        final errorBody = json.decode(response.body);
        final errorMessage =
            errorBody['error'] ?? 'Failed to delete compte bancaire';
        throw Exception('$errorMessage (${response.statusCode})');
      }
    } catch (e) {
      throw Exception('Error deleting compte bancaire: $e');
    }
  }
}


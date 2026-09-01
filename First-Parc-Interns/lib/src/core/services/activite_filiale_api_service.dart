import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/constants.dart';

class ActiviteFilialeDto {
  final String code;
  final String designation;
  final String codeFilial;

  ActiviteFilialeDto({
    required this.code,
    required this.designation,
    required this.codeFilial,
  });

  factory ActiviteFilialeDto.fromJson(Map<String, dynamic> json) {
    return ActiviteFilialeDto(
      code: json['code'] ?? '',
      designation: json['designation'] ?? '',
      codeFilial: json['codeFilial'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'code': code,
      'designation': designation,
      'codeFilial': codeFilial,
    };
  }
}

class ActiviteFilialeApiService {
  static const String baseUrl = '${UrlApi}achats/activites-filiale';

  static Map<String, String> _headers() {
    return {
      'Content-Type': 'application/json',
      if (Constants.getToken() != null) 'Authorization': 'Bearer ${Constants.getToken()}',
    };
  }

  static Future<List<ActiviteFilialeDto>> getActivitesFiliale() async {
    try {
      final response = await http.get(
        Uri.parse(baseUrl),
        headers: _headers(),
      );

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = json.decode(response.body);
        return jsonList.map((json) => ActiviteFilialeDto.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load activites filiale: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching activites filiale: $e');
    }
  }

  static Future<ActiviteFilialeDto?> getActiviteFilialeByCode(String code) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/$code'),
        headers: _headers(),
      );

      if (response.statusCode == 200) {
        return ActiviteFilialeDto.fromJson(json.decode(response.body));
      } else if (response.statusCode == 404) {
        return null;
      } else {
        throw Exception('Failed to load activite filiale: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching activite filiale: $e');
    }
  }

  static Future<ActiviteFilialeDto> createActiviteFiliale(ActiviteFilialeDto dto) async {
    try {
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: _headers(),
        body: json.encode(dto.toJson()),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        return ActiviteFilialeDto.fromJson(json.decode(response.body));
      } else {
        final errorBody = json.decode(response.body);
        final errorMessage = errorBody['error'] ?? 'Failed to create activite filiale';
        throw Exception('$errorMessage (${response.statusCode})');
      }
    } catch (e) {
      throw Exception('Error creating activite filiale: $e');
    }
  }

  static Future<ActiviteFilialeDto> updateActiviteFiliale(String code, ActiviteFilialeDto dto) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/$code'),
        headers: _headers(),
        body: json.encode(dto.toJson()),
      );

      if (response.statusCode == 200) {
        return ActiviteFilialeDto.fromJson(json.decode(response.body));
      } else {
        final errorBody = json.decode(response.body);
        final errorMessage = errorBody['error'] ?? 'Failed to update activite filiale';
        throw Exception('$errorMessage (${response.statusCode})');
      }
    } catch (e) {
      throw Exception('Error updating activite filiale: $e');
    }
  }

  static Future<void> deleteActiviteFiliale(String code) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/$code'),
        headers: _headers(),
      );

      if (response.statusCode == 204 || response.statusCode == 200) {
        return;
      } else {
        final errorBody = json.decode(response.body);
        final errorMessage = errorBody['error'] ?? 'Failed to delete activite filiale';
        throw Exception('$errorMessage (${response.statusCode})');
      }
    } catch (e) {
      throw Exception('Error deleting activite filiale: $e');
    }
  }
}


import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/constants.dart';

class FilialeDto {
  final String code;
  final String designation;

  FilialeDto({
    required this.code,
    required this.designation,
  });

  factory FilialeDto.fromJson(Map<String, dynamic> json) {
    return FilialeDto(
      code: json['code'] ?? '',
      designation: json['designation'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'code': code,
      'designation': designation,
    };
  }
}

class FilialeApiService {
  static const String baseUrl = '${UrlApi}achats/filiales';

  static Map<String, String> _headers() {
    return {
      'Content-Type': 'application/json',
      if (Constants.getToken() != null) 'Authorization': 'Bearer ${Constants.getToken()}',
    };
  }

  static Future<List<FilialeDto>> getFiliales() async {
    try {
      final response = await http.get(
        Uri.parse(baseUrl),
        headers: _headers(),
      );

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = json.decode(response.body);
        return jsonList.map((json) => FilialeDto.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load filiales: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching filiales: $e');
    }
  }

  static Future<FilialeDto?> getFilialeByCode(String code) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/$code'),
        headers: _headers(),
      );

      if (response.statusCode == 200) {
        return FilialeDto.fromJson(json.decode(response.body));
      } else if (response.statusCode == 404) {
        return null;
      } else {
        throw Exception('Failed to load filiale: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching filiale: $e');
    }
  }

  static Future<FilialeDto> createFiliale(FilialeDto dto) async {
    try {
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: _headers(),
        body: json.encode(dto.toJson()),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        return FilialeDto.fromJson(json.decode(response.body));
      } else {
        final errorBody = json.decode(response.body);
        final errorMessage = errorBody['error'] ?? 'Failed to create filiale';
        throw Exception('$errorMessage (${response.statusCode})');
      }
    } catch (e) {
      throw Exception('Error creating filiale: $e');
    }
  }

  static Future<FilialeDto> updateFiliale(String code, FilialeDto dto) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/$code'),
        headers: _headers(),
        body: json.encode(dto.toJson()),
      );

      if (response.statusCode == 200) {
        return FilialeDto.fromJson(json.decode(response.body));
      } else {
        final errorBody = json.decode(response.body);
        final errorMessage = errorBody['error'] ?? 'Failed to update filiale';
        throw Exception('$errorMessage (${response.statusCode})');
      }
    } catch (e) {
      throw Exception('Error updating filiale: $e');
    }
  }

  static Future<void> deleteFiliale(String code) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/$code'),
        headers: _headers(),
      );

      if (response.statusCode == 204 || response.statusCode == 200) {
        return;
      } else {
        final errorBody = json.decode(response.body);
        final errorMessage = errorBody['error'] ?? 'Failed to delete filiale';
        throw Exception('$errorMessage (${response.statusCode})');
      }
    } catch (e) {
      throw Exception('Error deleting filiale: $e');
    }
  }
}



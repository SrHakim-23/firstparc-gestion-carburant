import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/constants.dart';

class CategorieReparationDto {
  final String code;
  final String designation;

  CategorieReparationDto({
    required this.code,
    required this.designation,
  });

  factory CategorieReparationDto.fromJson(Map<String, dynamic> json) {
    return CategorieReparationDto(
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

class CategorieReparationApiService {
  static const String baseUrl = '${UrlApi}achats/categories-reparation';

  static Map<String, String> _headers() {
    return {
      'Content-Type': 'application/json',
      if (Constants.getToken() != null) 'Authorization': 'Bearer ${Constants.getToken()}',
    };
  }

  static Future<List<CategorieReparationDto>> getCategoriesReparation() async {
    try {
      final response = await http.get(
        Uri.parse(baseUrl),
        headers: _headers(),
      );

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = json.decode(response.body);
        return jsonList.map((json) => CategorieReparationDto.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load categories reparation: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching categories reparation: $e');
    }
  }

  static Future<CategorieReparationDto?> getCategorieReparationByCode(String code) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/$code'),
        headers: _headers(),
      );

      if (response.statusCode == 200) {
        return CategorieReparationDto.fromJson(json.decode(response.body));
      } else if (response.statusCode == 404) {
        return null;
      } else {
        throw Exception('Failed to load category reparation: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching category reparation: $e');
    }
  }

  static Future<CategorieReparationDto> createCategorieReparation(CategorieReparationDto dto) async {
    try {
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: _headers(),
        body: json.encode(dto.toJson()),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        return CategorieReparationDto.fromJson(json.decode(response.body));
      } else {
        final errorBody = json.decode(response.body);
        final errorMessage = errorBody['error'] ?? 'Failed to create category reparation';
        throw Exception('$errorMessage (${response.statusCode})');
      }
    } catch (e) {
      throw Exception('Error creating category reparation: $e');
    }
  }

  static Future<CategorieReparationDto> updateCategorieReparation(String code, CategorieReparationDto dto) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/$code'),
        headers: _headers(),
        body: json.encode(dto.toJson()),
      );

      if (response.statusCode == 200) {
        return CategorieReparationDto.fromJson(json.decode(response.body));
      } else {
        final errorBody = json.decode(response.body);
        final errorMessage = errorBody['error'] ?? 'Failed to update category reparation';
        throw Exception('$errorMessage (${response.statusCode})');
      }
    } catch (e) {
      throw Exception('Error updating category reparation: $e');
    }
  }

  static Future<void> deleteCategorieReparation(String code) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/$code'),
        headers: _headers(),
      );

      if (response.statusCode == 204 || response.statusCode == 200) {
        return;
      } else {
        final errorBody = json.decode(response.body);
        final errorMessage = errorBody['error'] ?? 'Failed to delete category reparation';
        throw Exception('$errorMessage (${response.statusCode})');
      }
    } catch (e) {
      throw Exception('Error deleting category reparation: $e');
    }
  }
}

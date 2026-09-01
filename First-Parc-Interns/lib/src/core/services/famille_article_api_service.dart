import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/constants.dart';

class FamilleArticleDto {
  final String code;
  final String designation;

  FamilleArticleDto({
    required this.code,
    required this.designation,
  });

  factory FamilleArticleDto.fromJson(Map<String, dynamic> json) {
    return FamilleArticleDto(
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

class FamilleArticleApiService {
  static const String baseUrl = '${UrlApi}achats/familles-articles';

  static Map<String, String> _headers() {
    return {
      'Content-Type': 'application/json',
      if (Constants.getToken() != null) 'Authorization': 'Bearer ${Constants.getToken()}',
    };
  }

  static Future<List<FamilleArticleDto>> getFamillesArticles() async {
    try {
      final response = await http.get(
        Uri.parse(baseUrl),
        headers: _headers(),
      );

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = json.decode(response.body);
        return jsonList.map((json) => FamilleArticleDto.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load familles articles: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching familles articles: $e');
    }
  }

  static Future<FamilleArticleDto?> getFamilleArticleByCode(String code) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/$code'),
        headers: _headers(),
      );

      if (response.statusCode == 200) {
        return FamilleArticleDto.fromJson(json.decode(response.body));
      } else if (response.statusCode == 404) {
        return null;
      } else {
        throw Exception('Failed to load famille article: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching famille article: $e');
    }
  }

  static Future<FamilleArticleDto> createFamilleArticle(FamilleArticleDto dto) async {
    try {
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: _headers(),
        body: json.encode(dto.toJson()),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        return FamilleArticleDto.fromJson(json.decode(response.body));
      } else {
        final errorBody = json.decode(response.body);
        final errorMessage = errorBody['error'] ?? 'Failed to create famille article';
        throw Exception('$errorMessage (${response.statusCode})');
      }
    } catch (e) {
      throw Exception('Error creating famille article: $e');
    }
  }

  static Future<FamilleArticleDto> updateFamilleArticle(String code, FamilleArticleDto dto) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/$code'),
        headers: _headers(),
        body: json.encode(dto.toJson()),
      );

      if (response.statusCode == 200) {
        return FamilleArticleDto.fromJson(json.decode(response.body));
      } else {
        final errorBody = json.decode(response.body);
        final errorMessage = errorBody['error'] ?? 'Failed to update famille article';
        throw Exception('$errorMessage (${response.statusCode})');
      }
    } catch (e) {
      throw Exception('Error updating famille article: $e');
    }
  }

  static Future<void> deleteFamilleArticle(String code) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/$code'),
        headers: _headers(),
      );

      if (response.statusCode == 204 || response.statusCode == 200) {
        return;
      } else {
        final errorBody = json.decode(response.body);
        final errorMessage = errorBody['error'] ?? 'Failed to delete famille article';
        throw Exception('$errorMessage (${response.statusCode})');
      }
    } catch (e) {
      throw Exception('Error deleting famille article: $e');
    }
  }
}

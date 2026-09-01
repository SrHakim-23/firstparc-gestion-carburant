import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/constants.dart';

class CategorieArticleDto {
  final String code;
  final String designation;

  CategorieArticleDto({
    required this.code,
    required this.designation,
  });

  factory CategorieArticleDto.fromJson(Map<String, dynamic> json) {
    return CategorieArticleDto(
      code: json['code'] ?? '',
      designation: json['designation'] ?? '',
    );
  }
}

class CategorieArticleApiService {
  static const String baseUrl = '${UrlApi}achats/categories-articles';

  static Map<String, String> _headers() {
    return {
      'Content-Type': 'application/json',
      if (Constants.getToken() != null) 'Authorization': 'Bearer ${Constants.getToken()}',
    };
  }

  static Future<List<CategorieArticleDto>> getCategoriesArticles() async {
    try {
      final response = await http.get(
        Uri.parse(baseUrl),
        headers: _headers(),
      );

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = json.decode(response.body);
        return jsonList.map((json) => CategorieArticleDto.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load categories articles: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching categories articles: $e');
    }
  }
}

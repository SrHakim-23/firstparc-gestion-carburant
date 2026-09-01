import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/constants.dart';

class ArticleTypeDto {
  final int code;
  final String designation;
  final bool suivieEnStock;
  final bool? transport;
  final bool? service;
  final bool? marchandise;

  ArticleTypeDto({
    required this.code,
    required this.designation,
    required this.suivieEnStock,
    this.transport,
    this.service,
    this.marchandise,
  });

  factory ArticleTypeDto.fromJson(Map<String, dynamic> json) {
    return ArticleTypeDto(
      code: json['code'] ?? 0,
      designation: json['designation'] ?? '',
      suivieEnStock: json['suivieEnStock'] ?? false,
      transport: json['transport'] as bool?,
      service: json['service'] as bool?,
      marchandise: json['marchandise'] as bool?,
    );
  }
}

class ArticleTypeApiService {
  static const String baseUrl = '${UrlApi}achats/article-types';

  static Map<String, String> _headers() {
    return {
      'Content-Type': 'application/json',
      if (Constants.getToken() != null) 'Authorization': 'Bearer ${Constants.getToken()}',
    };
  }

  static Future<List<ArticleTypeDto>> getArticleTypes() async {
    try {
      final response = await http.get(
        Uri.parse(baseUrl),
        headers: _headers(),
      );

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = json.decode(response.body);
        return jsonList.map((json) => ArticleTypeDto.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load article types: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching article types: $e');
    }
  }
}

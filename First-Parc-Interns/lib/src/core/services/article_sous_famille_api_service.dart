import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/constants.dart';

class ArticleSousFamilleDto {
  final String code;
  final String designation;
  final String codeFamille;

  ArticleSousFamilleDto({
    required this.code,
    required this.designation,
    required this.codeFamille,
  });

  factory ArticleSousFamilleDto.fromJson(Map<String, dynamic> json) {
    return ArticleSousFamilleDto(
      code: json['code'] ?? '',
      designation: json['designation'] ?? '',
      codeFamille: json['codeFamille'] ?? '',
    );
  }
}

class ArticleSousFamilleApiService {
  static const String baseUrl = '${UrlApi}achats/article-sous-familles';

  static Map<String, String> _headers() {
    return {
      'Content-Type': 'application/json',
      if (Constants.getToken() != null) 'Authorization': 'Bearer ${Constants.getToken()}',
    };
  }

  static Future<List<ArticleSousFamilleDto>> getArticleSousFamilles({String? codeFamille}) async {
    try {
      final uri = codeFamille != null && codeFamille.isNotEmpty
          ? Uri.parse('$baseUrl?codeFamille=$codeFamille')
          : Uri.parse(baseUrl);

      final response = await http.get(
        uri,
        headers: _headers(),
      );

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = json.decode(response.body);
        return jsonList.map((json) => ArticleSousFamilleDto.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load article sous familles: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching article sous familles: $e');
    }
  }
}

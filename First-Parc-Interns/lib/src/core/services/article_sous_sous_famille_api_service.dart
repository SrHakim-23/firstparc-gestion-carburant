import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/constants.dart';

class ArticleSousSousFamilleDto {
  final String code;
  final String designation;
  final String codeFamille;
  final String codeSousFamille;

  ArticleSousSousFamilleDto({
    required this.code,
    required this.designation,
    required this.codeFamille,
    required this.codeSousFamille,
  });

  factory ArticleSousSousFamilleDto.fromJson(Map<String, dynamic> json) {
    return ArticleSousSousFamilleDto(
      code: json['code'] ?? '',
      designation: json['designation'] ?? '',
      codeFamille: json['codeFamille'] ?? '',
      codeSousFamille: json['codeSousFamille'] ?? '',
    );
  }
}

class ArticleSousSousFamilleApiService {
  static const String baseUrl = '${UrlApi}achats/article-sous-sous-familles';

  static Map<String, String> _headers() {
    return {
      'Content-Type': 'application/json',
      if (Constants.getToken() != null) 'Authorization': 'Bearer ${Constants.getToken()}',
    };
  }

  static Future<List<ArticleSousSousFamilleDto>> getArticleSousSousFamilles({
    String? codeFamille,
    String? codeSousFamille,
  }) async {
    try {
      final queryParams = <String, String>{};
      if (codeFamille != null && codeFamille.isNotEmpty) {
        queryParams['codeFamille'] = codeFamille;
      }
      if (codeSousFamille != null && codeSousFamille.isNotEmpty) {
        queryParams['codeSousFamille'] = codeSousFamille;
      }

      final uri = queryParams.isEmpty
          ? Uri.parse(baseUrl)
          : Uri.parse(baseUrl).replace(queryParameters: queryParams);

      final response = await http.get(
        uri,
        headers: _headers(),
      );

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = json.decode(response.body);
        return jsonList.map((json) => ArticleSousSousFamilleDto.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load article sous sous familles: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching article sous sous familles: $e');
    }
  }
}

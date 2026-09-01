import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/constants.dart';

class CompteGDto {
  final String code;
  final String designation;

  CompteGDto({
    required this.code,
    required this.designation,
  });

  factory CompteGDto.fromJson(Map<String, dynamic> json) {
    return CompteGDto(
      code: json['code'] ?? '',
      designation: json['designation'] ?? '',
    );
  }
}

class CompteGApiService {
  static const String baseUrl = '${UrlApi}achats/comptes-g';

  static Map<String, String> _headers() {
    return {
      'Content-Type': 'application/json',
      if (Constants.getToken() != null) 'Authorization': 'Bearer ${Constants.getToken()}',
    };
  }

  static Future<List<CompteGDto>> getComptesG() async {
    try {
      final response = await http.get(
        Uri.parse(baseUrl),
        headers: _headers(),
      );

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = json.decode(response.body);
        return jsonList.map((json) => CompteGDto.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load comptes G: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching comptes G: $e');
    }
  }
}

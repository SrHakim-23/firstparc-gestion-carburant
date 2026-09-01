import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/constants.dart';

class CatComptaDto {
  final String code;
  final String designation;

  CatComptaDto({
    required this.code,
    required this.designation,
  });

  factory CatComptaDto.fromJson(Map<String, dynamic> json) {
    return CatComptaDto(
      code: json['code'] ?? '',
      designation: json['designation'] ?? '',
    );
  }
}

class CatComptaApiService {
  static const String baseUrl = '${UrlApi}achats/cat-compta';

  static Map<String, String> _headers() {
    return {
      'Content-Type': 'application/json',
      if (Constants.getToken() != null) 'Authorization': 'Bearer ${Constants.getToken()}',
    };
  }

  static Future<List<CatComptaDto>> getCatComptas() async {
    try {
      final response = await http.get(
        Uri.parse(baseUrl),
        headers: _headers(),
      );

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = json.decode(response.body);
        return jsonList.map((json) => CatComptaDto.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load cat compta: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching cat compta: $e');
    }
  }
}

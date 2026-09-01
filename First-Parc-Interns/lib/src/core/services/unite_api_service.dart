import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/constants.dart';

class UniteDto {
  final String code;
  final String designation;

  UniteDto({
    required this.code,
    required this.designation,
  });

  factory UniteDto.fromJson(Map<String, dynamic> json) {
    return UniteDto(
      code: json['code'] ?? '',
      designation: json['designation'] ?? '',
    );
  }
}

class UniteApiService {
  static const String baseUrl = '${UrlApi}achats/unites';

  static Map<String, String> _headers() {
    return {
      'Content-Type': 'application/json',
      if (Constants.getToken() != null) 'Authorization': 'Bearer ${Constants.getToken()}',
    };
  }

  static Future<List<UniteDto>> getUnites() async {
    try {
      final response = await http.get(
        Uri.parse(baseUrl),
        headers: _headers(),
      );

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = json.decode(response.body);
        return jsonList.map((json) => UniteDto.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load unites: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching unites: $e');
    }
  }
}

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/constants.dart';

class PaysDto {
  final String code;
  final String designation;

  PaysDto({
    required this.code,
    required this.designation,
  });

  factory PaysDto.fromJson(Map<String, dynamic> json) {
    return PaysDto(
      code: json['code'] ?? '',
      designation: json['designation'] ?? '',
    );
  }
}

class PaysApiService {
  static const String baseUrl = '${UrlApi}achats/pays';

  static Map<String, String> _headers() {
    return {
      'Content-Type': 'application/json',
      if (Constants.getToken() != null) 'Authorization': 'Bearer ${Constants.getToken()}',
    };
  }

  static Future<List<PaysDto>> getPays() async {
    try {
      final response = await http.get(
        Uri.parse(baseUrl),
        headers: _headers(),
      );

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = json.decode(response.body);
        return jsonList.map((json) => PaysDto.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load pays: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching pays: $e');
    }
  }
}

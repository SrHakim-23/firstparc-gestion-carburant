import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/constants.dart';

class SectionDto {
  final String code;
  final String designation;

  SectionDto({
    required this.code,
    required this.designation,
  });

  factory SectionDto.fromJson(Map<String, dynamic> json) {
    return SectionDto(
      code: json['code'] ?? '',
      designation: json['designation'] ?? '',
    );
  }
}

class SectionApiService {
  static const String baseUrl = '${UrlApi}achats/sections';

  static Map<String, String> _headers() {
    return {
      'Content-Type': 'application/json',
      if (Constants.getToken() != null) 'Authorization': 'Bearer ${Constants.getToken()}',
    };
  }

  static Future<List<SectionDto>> getSections() async {
    try {
      final response = await http.get(
        Uri.parse(baseUrl),
        headers: _headers(),
      );

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = json.decode(response.body);
        return jsonList.map((json) => SectionDto.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load sections: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching sections: $e');
    }
  }
}


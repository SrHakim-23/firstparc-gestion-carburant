import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/constants.dart';

class RegionDto {
  final String code;
  final String designation;

  RegionDto({
    required this.code,
    required this.designation,
  });

  factory RegionDto.fromJson(Map<String, dynamic> json) {
    return RegionDto(
      code: json['code'] ?? '',
      designation: json['designation'] ?? '',
    );
  }
}

class RegionApiService {
  static const String baseUrl = '${UrlApi}achats/regions';

  static Map<String, String> _headers() {
    return {
      'Content-Type': 'application/json',
      if (Constants.getToken() != null) 'Authorization': 'Bearer ${Constants.getToken()}',
    };
  }

  static Future<List<RegionDto>> getRegions() async {
    try {
      final response = await http.get(
        Uri.parse(baseUrl),
        headers: _headers(),
      );

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = json.decode(response.body);
        return jsonList.map((json) => RegionDto.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load regions: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching regions: $e');
    }
  }
}

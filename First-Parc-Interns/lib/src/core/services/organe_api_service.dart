import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/constants.dart';

class OrganeDto {
  final String code;
  final String designation;

  OrganeDto({
    required this.code,
    required this.designation,
  });

  factory OrganeDto.fromJson(Map<String, dynamic> json) {
    return OrganeDto(
      code: json['code'] ?? '',
      designation: json['designation'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'code': code,
      'designation': designation,
    };
  }
}

class OrganeApiService {
  static const String baseUrl = '${UrlApi}achats/organes';

  static Map<String, String> _headers() {
    return {
      'Content-Type': 'application/json',
      if (Constants.getToken() != null) 'Authorization': 'Bearer ${Constants.getToken()}',
    };
  }

  static Future<List<OrganeDto>> getOrganes() async {
    try {
      final response = await http.get(
        Uri.parse(baseUrl),
        headers: _headers(),
      );

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = json.decode(response.body);
        return jsonList.map((json) => OrganeDto.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load organes: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching organes: $e');
    }
  }

  static Future<OrganeDto?> getOrganeByCode(String code) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/$code'),
        headers: _headers(),
      );

      if (response.statusCode == 200) {
        return OrganeDto.fromJson(json.decode(response.body));
      } else if (response.statusCode == 404) {
        return null;
      } else {
        throw Exception('Failed to load organe: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching organe: $e');
    }
  }

  static Future<OrganeDto> createOrgane(OrganeDto dto) async {
    try {
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: _headers(),
        body: json.encode(dto.toJson()),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        return OrganeDto.fromJson(json.decode(response.body));
      } else {
        final errorBody = json.decode(response.body);
        final errorMessage = errorBody['error'] ?? 'Failed to create organe';
        throw Exception('$errorMessage (${response.statusCode})');
      }
    } catch (e) {
      throw Exception('Error creating organe: $e');
    }
  }

  static Future<OrganeDto> updateOrgane(String code, OrganeDto dto) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/$code'),
        headers: _headers(),
        body: json.encode(dto.toJson()),
      );

      if (response.statusCode == 200) {
        return OrganeDto.fromJson(json.decode(response.body));
      } else {
        final errorBody = json.decode(response.body);
        final errorMessage = errorBody['error'] ?? 'Failed to update organe';
        throw Exception('$errorMessage (${response.statusCode})');
      }
    } catch (e) {
      throw Exception('Error updating organe: $e');
    }
  }

  static Future<void> deleteOrgane(String code) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/$code'),
        headers: _headers(),
      );

      if (response.statusCode == 204 || response.statusCode == 200) {
        return;
      } else {
        final errorBody = json.decode(response.body);
        final errorMessage = errorBody['error'] ?? 'Failed to delete organe';
        throw Exception('$errorMessage (${response.statusCode})');
      }
    } catch (e) {
      throw Exception('Error deleting organe: $e');
    }
  }
}

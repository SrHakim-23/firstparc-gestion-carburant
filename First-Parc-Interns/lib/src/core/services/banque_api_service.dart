import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/constants.dart';

class BanqueDto {
  final String code;
  final String designation;

  BanqueDto({
    required this.code,
    required this.designation,
  });

  factory BanqueDto.fromJson(Map<String, dynamic> json) {
    return BanqueDto(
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

class BanqueApiService {
  static const String baseUrl = '${UrlApi}achats/banques';

  static Map<String, String> _headers() {
    return {
      'Content-Type': 'application/json',
      if (Constants.getToken() != null)
        'Authorization': 'Bearer ${Constants.getToken()}',
    };
  }

  static Future<List<BanqueDto>> getBanques() async {
    try {
      final response = await http.get(
        Uri.parse(baseUrl),
        headers: _headers(),
      );

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = json.decode(response.body);
        return jsonList
            .map((json) => BanqueDto.fromJson(json))
            .toList();
      } else {
        throw Exception(
            'Failed to load banques: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching banques: $e');
    }
  }

  static Future<BanqueDto?> getBanqueByCode(String code) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/$code'),
        headers: _headers(),
      );

      if (response.statusCode == 200) {
        return BanqueDto.fromJson(json.decode(response.body));
      } else if (response.statusCode == 404) {
        return null;
      } else {
        throw Exception(
            'Failed to load banque: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching banque: $e');
    }
  }

  static Future<BanqueDto> createBanque(
      BanqueDto dto) async {
    try {
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: _headers(),
        body: json.encode(dto.toJson()),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        return BanqueDto.fromJson(json.decode(response.body));
      } else {
        final errorBody = json.decode(response.body);
        final errorMessage =
            errorBody['error'] ?? 'Failed to create banque';
        throw Exception('$errorMessage (${response.statusCode})');
      }
    } catch (e) {
      throw Exception('Error creating banque: $e');
    }
  }

  static Future<BanqueDto> updateBanque(
      String code, BanqueDto dto) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/$code'),
        headers: _headers(),
        body: json.encode(dto.toJson()),
      );

      if (response.statusCode == 200) {
        return BanqueDto.fromJson(json.decode(response.body));
      } else {
        final errorBody = json.decode(response.body);
        final errorMessage =
            errorBody['error'] ?? 'Failed to update banque';
        throw Exception('$errorMessage (${response.statusCode})');
      }
    } catch (e) {
      throw Exception('Error updating banque: $e');
    }
  }

  static Future<void> deleteBanque(String code) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/$code'),
        headers: _headers(),
      );

      if (response.statusCode == 204 || response.statusCode == 200) {
        return;
      } else {
        final errorBody = json.decode(response.body);
        final errorMessage =
            errorBody['error'] ?? 'Failed to delete banque';
        throw Exception('$errorMessage (${response.statusCode})');
      }
    } catch (e) {
      throw Exception('Error deleting banque: $e');
    }
  }
}


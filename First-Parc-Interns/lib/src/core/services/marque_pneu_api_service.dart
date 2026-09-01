import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/constants.dart';

class MarquePneuDto {
  final String code;
  final String designation;

  MarquePneuDto({
    required this.code,
    required this.designation,
  });

  factory MarquePneuDto.fromJson(Map<String, dynamic> json) {
    return MarquePneuDto(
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

class MarquePneuApiService {
  static const String baseUrl = '${UrlApi}achats/marques-pneu';

  static Map<String, String> _headers() {
    return {
      'Content-Type': 'application/json',
      if (Constants.getToken() != null)
        'Authorization': 'Bearer ${Constants.getToken()}',
    };
  }

  static Future<List<MarquePneuDto>> getMarquesPneu() async {
    try {
      final response = await http.get(
        Uri.parse(baseUrl),
        headers: _headers(),
      );

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = json.decode(response.body);
        return jsonList
            .map((json) => MarquePneuDto.fromJson(json))
            .toList();
      } else {
        throw Exception(
            'Failed to load marques pneu: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching marques pneu: $e');
    }
  }

  static Future<MarquePneuDto?> getMarquePneuByCode(String code) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/$code'),
        headers: _headers(),
      );

      if (response.statusCode == 200) {
        return MarquePneuDto.fromJson(json.decode(response.body));
      } else if (response.statusCode == 404) {
        return null;
      } else {
        throw Exception(
            'Failed to load marque pneu: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching marque pneu: $e');
    }
  }

  static Future<MarquePneuDto> createMarquePneu(
      MarquePneuDto dto) async {
    try {
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: _headers(),
        body: json.encode(dto.toJson()),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        return MarquePneuDto.fromJson(json.decode(response.body));
      } else {
        final errorBody = json.decode(response.body);
        final errorMessage =
            errorBody['error'] ?? 'Failed to create marque pneu';
        throw Exception('$errorMessage (${response.statusCode})');
      }
    } catch (e) {
      throw Exception('Error creating marque pneu: $e');
    }
  }

  static Future<MarquePneuDto> updateMarquePneu(
      String code, MarquePneuDto dto) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/$code'),
        headers: _headers(),
        body: json.encode(dto.toJson()),
      );

      if (response.statusCode == 200) {
        return MarquePneuDto.fromJson(json.decode(response.body));
      } else {
        final errorBody = json.decode(response.body);
        final errorMessage =
            errorBody['error'] ?? 'Failed to update marque pneu';
        throw Exception('$errorMessage (${response.statusCode})');
      }
    } catch (e) {
      throw Exception('Error updating marque pneu: $e');
    }
  }

  static Future<void> deleteMarquePneu(String code) async {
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
            errorBody['error'] ?? 'Failed to delete marque pneu';
        throw Exception('$errorMessage (${response.statusCode})');
      }
    } catch (e) {
      throw Exception('Error deleting marque pneu: $e');
    }
  }
}



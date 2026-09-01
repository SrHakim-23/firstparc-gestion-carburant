import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/constants.dart';

class ParamPneuDto {
  final String refArtPneu;
  final double? epaissMax;
  final double? epaissMin;

  ParamPneuDto({
    required this.refArtPneu,
    this.epaissMax,
    this.epaissMin,
  });

  factory ParamPneuDto.fromJson(Map<String, dynamic> json) {
    // Handle both camelCase and PascalCase property names
    final refArtPneu = json['refArtPneu'] ?? json['RefArtPneu'] ?? '';
    
    // Use the same pattern as ArticleDto for decimal values
    final epaissMaxValue = json['epaissMax'] ?? json['EpaissMax'];
    final epaissMinValue = json['epaissMin'] ?? json['EpaissMin'];
    
    double? parseToDouble(dynamic value) {
      if (value == null) return null;
      if (value is double) return value;
      if (value is int) return value.toDouble();
      if (value is num) return value.toDouble();
      if (value is String) return double.tryParse(value);
      return null;
    }
    
    return ParamPneuDto(
      refArtPneu: refArtPneu,
      epaissMax: parseToDouble(epaissMaxValue),
      epaissMin: parseToDouble(epaissMinValue),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'refArtPneu': refArtPneu,
      'epaissMax': epaissMax,
      'epaissMin': epaissMin,
    };
  }
}

class ParamPneuApiService {
  static const String baseUrl = '${UrlApi}achats/param-pneu';

  static Map<String, String> _headers() {
    return {
      'Content-Type': 'application/json',
      if (Constants.getToken() != null) 'Authorization': 'Bearer ${Constants.getToken()}',
    };
  }

  static Future<List<ParamPneuDto>> getParamsPneu() async {
    try {
      final response = await http.get(
        Uri.parse(baseUrl),
        headers: _headers(),
      );

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = json.decode(response.body);
        return jsonList.map((json) => ParamPneuDto.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load param pneu: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching param pneu: $e');
    }
  }

  static Future<ParamPneuDto?> getParamPneuByRef(String refArtPneu) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/$refArtPneu'),
        headers: _headers(),
      );

      if (response.statusCode == 200) {
        return ParamPneuDto.fromJson(json.decode(response.body));
      } else if (response.statusCode == 404) {
        return null;
      } else {
        throw Exception('Failed to load param pneu: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching param pneu: $e');
    }
  }

  static Future<ParamPneuDto> createParamPneu(ParamPneuDto dto) async {
    try {
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: _headers(),
        body: json.encode(dto.toJson()),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        return ParamPneuDto.fromJson(json.decode(response.body));
      } else {
        final errorBody = json.decode(response.body);
        final errorMessage = errorBody['error'] ?? 'Failed to create param pneu';
        throw Exception('$errorMessage (${response.statusCode})');
      }
    } catch (e) {
      throw Exception('Error creating param pneu: $e');
    }
  }

  static Future<ParamPneuDto> updateParamPneu(String refArtPneu, ParamPneuDto dto) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/$refArtPneu'),
        headers: _headers(),
        body: json.encode(dto.toJson()),
      );

      if (response.statusCode == 200) {
        return ParamPneuDto.fromJson(json.decode(response.body));
      } else {
        final errorBody = json.decode(response.body);
        final errorMessage = errorBody['error'] ?? 'Failed to update param pneu';
        throw Exception('$errorMessage (${response.statusCode})');
      }
    } catch (e) {
      throw Exception('Error updating param pneu: $e');
    }
  }

  static Future<void> deleteParamPneu(String refArtPneu) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/$refArtPneu'),
        headers: _headers(),
      );

      if (response.statusCode == 204 || response.statusCode == 200) {
        return;
      } else {
        final errorBody = json.decode(response.body);
        final errorMessage = errorBody['error'] ?? 'Failed to delete param pneu';
        throw Exception('$errorMessage (${response.statusCode})');
      }
    } catch (e) {
      throw Exception('Error deleting param pneu: $e');
    }
  }
}


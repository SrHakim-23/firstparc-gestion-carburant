import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/constants.dart';

class TypeCarburantDto {
  final String type;
  final double? prixLitre;  

  TypeCarburantDto({
    required this.type,
    this.prixLitre,  
  });

  factory TypeCarburantDto.fromJson(Map<String, dynamic> json) {
    return TypeCarburantDto(
      type: json['type']?.toString() ?? json['designation']?.toString() ?? '',
      prixLitre: json['prixLitre'] != null 
          ? (json['prixLitre'] as num).toDouble() 
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type,
      'prixLitre': prixLitre,  
    };
  }
}

class TypeCarburantApiService {
  static String get baseUrl => '${UrlApi}TypesCarburants';

  static Map<String, String> _headers() {
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (Constants.getToken() != null) 'Authorization': 'Bearer ${Constants.getToken()}',
    };
  }

  static Future<List<TypeCarburantDto>> getTypesCarburant() async {
    try {
      final url = Uri.parse(baseUrl);
      print('📡 Appel API GET types carburant: $url');
      
      final response = await http.get(
        url,
        headers: _headers(),
      );

      print('✅ Réponse status: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        final List<dynamic> jsonList = json.decode(response.body);
        return jsonList.map((json) => TypeCarburantDto.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load types carburant: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Erreur: $e');
      throw Exception('Error fetching types carburant: $e');
    }
  }

  static Future<TypeCarburantDto?> getTypeCarburantById(String id) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/$id'),
        headers: _headers(),
      );

      if (response.statusCode == 200) {
        return TypeCarburantDto.fromJson(json.decode(response.body));
      } else if (response.statusCode == 404) {
        return null;
      } else {
        throw Exception('Failed to load type carburant: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching type carburant: $e');
    }
  }

  static Future<TypeCarburantDto> createTypeCarburant(TypeCarburantDto dto) async {
    try {
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: _headers(),
        body: json.encode(dto.toJson()),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        return TypeCarburantDto.fromJson(json.decode(response.body));
      } else {
        final errorBody = json.decode(response.body);
        final errorMessage = errorBody['error'] ?? 'Failed to create type carburant';
        throw Exception('$errorMessage (${response.statusCode})');
      }
    } catch (e) {
      throw Exception('Error creating type carburant: $e');
    }
  }

  static Future<TypeCarburantDto> updateTypeCarburant(String id, TypeCarburantDto dto) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/$id'),
        headers: _headers(),
        body: json.encode(dto.toJson()),
      );

      if (response.statusCode == 200) {
        return TypeCarburantDto.fromJson(json.decode(response.body));
      } else {
        final errorBody = json.decode(response.body);
        final errorMessage = errorBody['error'] ?? 'Failed to update type carburant';
        throw Exception('$errorMessage (${response.statusCode})');
      }
    } catch (e) {
      throw Exception('Error updating type carburant: $e');
    }
  }

  static Future<void> deleteTypeCarburant(String id) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/$id'),
        headers: _headers(),
      );

      if (response.statusCode == 204 || response.statusCode == 200) {
        return;
      } else {
        final errorBody = json.decode(response.body);
        final errorMessage = errorBody['error'] ?? 'Failed to delete type carburant';
        throw Exception('$errorMessage (${response.statusCode})');
      }
    } catch (e) {
      throw Exception('Error deleting type carburant: $e');
    }
  }
}
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/constants.dart';

class TypeVehiculeDto {
  final String designation;

  TypeVehiculeDto({
    required this.designation,
  });

  factory TypeVehiculeDto.fromJson(Map<String, dynamic> json) {
    return TypeVehiculeDto(
      designation: json['designation']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'designation': designation,
    };
  }
}

class TypeVehiculeApiService {
  static String get baseUrl => '${UrlApi}TypesVehicules';

  static Map<String, String> _headers() {
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (Constants.getToken() != null) 'Authorization': 'Bearer ${Constants.getToken()}',
    };
  }

  static Future<List<TypeVehiculeDto>> getTypesVehicule() async {
    try {
      final url = Uri.parse(baseUrl);
      print('📡 Appel API GET types véhicule: $url');
      
      final response = await http.get(
        url,
        headers: _headers(),
      );

      print('✅ Réponse status: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        final List<dynamic> jsonList = json.decode(response.body);
        return jsonList.map((json) => TypeVehiculeDto.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load types véhicule: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Erreur: $e');
      throw Exception('Error fetching types véhicule: $e');
    }
  }

  static Future<TypeVehiculeDto?> getTypeVehiculeByDesignation(String designation) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/$designation'),
        headers: _headers(),
      );

      if (response.statusCode == 200) {
        return TypeVehiculeDto.fromJson(json.decode(response.body));
      } else if (response.statusCode == 404) {
        return null;
      } else {
        throw Exception('Failed to load type véhicule: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching type véhicule: $e');
    }
  }

  static Future<TypeVehiculeDto> createTypeVehicule(TypeVehiculeDto dto) async {
    try {
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: _headers(),
        body: json.encode(dto.toJson()),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        return TypeVehiculeDto.fromJson(json.decode(response.body));
      } else {
        final errorBody = json.decode(response.body);
        final errorMessage = errorBody['error'] ?? 'Failed to create type véhicule';
        throw Exception('$errorMessage (${response.statusCode})');
      }
    } catch (e) {
      throw Exception('Error creating type véhicule: $e');
    }
  }

  static Future<TypeVehiculeDto> updateTypeVehicule(String designation, TypeVehiculeDto dto) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/$designation'),
        headers: _headers(),
        body: json.encode(dto.toJson()),
      );

      if (response.statusCode == 200) {
        return TypeVehiculeDto.fromJson(json.decode(response.body));
      } else {
        final errorBody = json.decode(response.body);
        final errorMessage = errorBody['error'] ?? 'Failed to update type véhicule';
        throw Exception('$errorMessage (${response.statusCode})');
      }
    } catch (e) {
      throw Exception('Error updating type véhicule: $e');
    }
  }

  static Future<void> deleteTypeVehicule(String designation) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/$designation'),
        headers: _headers(),
      );

      if (response.statusCode == 204 || response.statusCode == 200) {
        return;
      } else {
        final errorBody = json.decode(response.body);
        final errorMessage = errorBody['error'] ?? 'Failed to delete type véhicule';
        throw Exception('$errorMessage (${response.statusCode})');
      }
    } catch (e) {
      throw Exception('Error deleting type véhicule: $e');
    }
  }
}
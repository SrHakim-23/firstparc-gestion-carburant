import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/constants.dart';

class LocationDto {
  final String code;
  final String designation;
  final String codeFilial;

  LocationDto({
    required this.code,
    required this.designation,
    required this.codeFilial,
  });

  factory LocationDto.fromJson(Map<String, dynamic> json) {
    return LocationDto(
      code: json['code'] ?? '',
      designation: json['designation'] ?? '',
      codeFilial: json['codeFilial'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'code': code,
      'designation': designation,
      'codeFilial': codeFilial,
    };
  }
}

class LocationApiService {
  static const String baseUrl = '${UrlApi}achats/locations';

  static Map<String, String> _headers() {
    return {
      'Content-Type': 'application/json',
      if (Constants.getToken() != null) 'Authorization': 'Bearer ${Constants.getToken()}',
    };
  }

  static Future<List<LocationDto>> getLocations() async {
    try {
      final response = await http.get(
        Uri.parse(baseUrl),
        headers: _headers(),
      );

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = json.decode(response.body);
        return jsonList.map((json) => LocationDto.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load locations: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching locations: $e');
    }
  }

  static Future<LocationDto?> getLocationByCode(String code) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/$code'),
        headers: _headers(),
      );

      if (response.statusCode == 200) {
        return LocationDto.fromJson(json.decode(response.body));
      } else if (response.statusCode == 404) {
        return null;
      } else {
        throw Exception('Failed to load location: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching location: $e');
    }
  }

  static Future<LocationDto> createLocation(LocationDto dto) async {
    try {
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: _headers(),
        body: json.encode(dto.toJson()),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        return LocationDto.fromJson(json.decode(response.body));
      } else {
        final errorBody = json.decode(response.body);
        final errorMessage = errorBody['error'] ?? 'Failed to create location';
        throw Exception('$errorMessage (${response.statusCode})');
      }
    } catch (e) {
      throw Exception('Error creating location: $e');
    }
  }

  static Future<LocationDto> updateLocation(String code, LocationDto dto) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/$code'),
        headers: _headers(),
        body: json.encode(dto.toJson()),
      );

      if (response.statusCode == 200) {
        return LocationDto.fromJson(json.decode(response.body));
      } else {
        final errorBody = json.decode(response.body);
        final errorMessage = errorBody['error'] ?? 'Failed to update location';
        throw Exception('$errorMessage (${response.statusCode})');
      }
    } catch (e) {
      throw Exception('Error updating location: $e');
    }
  }

  static Future<void> deleteLocation(String code) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/$code'),
        headers: _headers(),
      );

      if (response.statusCode == 204 || response.statusCode == 200) {
        return;
      } else {
        final errorBody = json.decode(response.body);
        final errorMessage = errorBody['error'] ?? 'Failed to delete location';
        throw Exception('$errorMessage (${response.statusCode})');
      }
    } catch (e) {
      throw Exception('Error deleting location: $e');
    }
  }
}


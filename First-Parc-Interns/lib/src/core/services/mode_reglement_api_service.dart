import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/constants.dart';

class ModeReglementDto {
  final String code;
  final String designation;

  ModeReglementDto({
    required this.code,
    required this.designation,
  });

  factory ModeReglementDto.fromJson(Map<String, dynamic> json) {
    return ModeReglementDto(
      code: json['code'] ?? '',
      designation: json['designation'] ?? '',
    );
  }
}

class ModeReglementApiService {
  static const String baseUrl = '${UrlApi}achats/modes-reglement';

  static Map<String, String> _headers() {
    return {
      'Content-Type': 'application/json',
      if (Constants.getToken() != null) 'Authorization': 'Bearer ${Constants.getToken()}',
    };
  }

  static Future<List<ModeReglementDto>> getModesReglement() async {
    try {
      final response = await http.get(
        Uri.parse(baseUrl),
        headers: _headers(),
      );

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = json.decode(response.body);
        return jsonList.map((json) => ModeReglementDto.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load modes reglement: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching modes reglement: $e');
    }
  }
}

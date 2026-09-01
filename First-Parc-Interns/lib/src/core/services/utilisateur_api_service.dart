import 'dart:convert';

import 'package:http/http.dart' as http;

import '../constants/constants.dart';

class UtilisateurDto {
  final String codeUser;
  final String fullName;

  UtilisateurDto({
    required this.codeUser,
    required this.fullName,
  });

  factory UtilisateurDto.fromJson(Map<String, dynamic> json) {
    return UtilisateurDto(
      codeUser: json['codeUser'] ?? json['CodeUser'] ?? '',
      fullName: json['fullName'] ??
          '${(json['prenomUser'] ?? json['PrenomUser'] ?? '').toString().trim()} '
              '${(json['nomUser'] ?? json['NomUser'] ?? '').toString().trim()}'
                  .trim(),
    );
  }
}

class UtilisateurApiService {
  static const String baseUrl = '${UrlApi}achats/utilisateurs';

  static Map<String, String> _headers() {
    return {
      'Content-Type': 'application/json',
      if (Constants.getToken() != null)
        'Authorization': 'Bearer ${Constants.getToken()}',
    };
  }

  static Future<List<UtilisateurDto>> getUtilisateurs() async {
    final response = await http.get(
      Uri.parse(baseUrl),
      headers: _headers(),
    );

    if (response.statusCode == 200) {
      final List<dynamic> jsonList = json.decode(response.body);
      return jsonList.map((e) => UtilisateurDto.fromJson(e)).toList();
    }

    throw Exception(
        'Failed to load utilisateurs: ${response.statusCode} - ${response.body}');
  }
}


import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/constants.dart';

class SousClientDto {
  final String code;
  final String intitule;
  final String? activite;
  final String? adresse;
  final String? ville;
  final String? codePostal;
  final String? region;
  final String? codePays;
  final String? telephone;
  final String? portable;
  final String? email;
  final String? site;
  final String? observations;
  final String? refDep;
  final bool etat;
  final String? codeClient;
  final String? intituleClient;
  final int? id;
  final String? codeType;

  SousClientDto({
    required this.code,
    required this.intitule,
    this.activite,
    this.adresse,
    this.ville,
    this.codePostal,
    this.region,
    this.codePays,
    this.telephone,
    this.portable,
    this.email,
    this.site,
    this.observations,
    this.refDep,
    required this.etat,
    this.codeClient,
    this.intituleClient,
    this.id,
    this.codeType,
  });

  factory SousClientDto.fromJson(Map<String, dynamic> json) {
    return SousClientDto(
      code: json['code'] ?? '',
      intitule: json['intitule'] ?? '',
      activite: json['activite'],
      adresse: json['adresse'],
      ville: json['ville'],
      codePostal: json['codePostal'],
      region: json['region'],
      codePays: json['codePays'],
      telephone: json['telephone'],
      portable: json['portable'],
      email: json['email'],
      site: json['site'],
      observations: json['observations'],
      refDep: json['refDep'],
      etat: json['etat'] ?? true,
      codeClient: json['codeClient'],
      intituleClient: json['intituleClient'],
      id: json['id'],
      codeType: json['codeType'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'code': code,
      'intitule': intitule,
      'activite': activite,
      'adresse': adresse,
      'ville': ville,
      'codePostal': codePostal,
      'region': region,
      'codePays': codePays,
      'telephone': telephone,
      'portable': portable,
      'email': email,
      'site': site,
      'observations': observations,
      'refDep': refDep,
      'etat': etat,
      'codeClient': codeClient,
      'intituleClient': intituleClient,
      'id': id,
      'codeType': codeType,
    };
  }
}

class PagedSousClientsResult {
  final List<SousClientDto> items;
  final int totalCount;
  final int pageNumber;
  final int pageSize;
  final int totalPages;
  final bool hasPreviousPage;
  final bool hasNextPage;

  PagedSousClientsResult({
    required this.items,
    required this.totalCount,
    required this.pageNumber,
    required this.pageSize,
    required this.totalPages,
    required this.hasPreviousPage,
    required this.hasNextPage,
  });

  factory PagedSousClientsResult.fromJson(Map<String, dynamic> json) {
    return PagedSousClientsResult(
      items: (json['items'] as List<dynamic>?)
              ?.map((item) => SousClientDto.fromJson(item))
              .toList() ??
          [],
      totalCount: json['totalCount'] ?? 0,
      pageNumber: json['pageNumber'] ?? 1,
      pageSize: json['pageSize'] ?? 50,
      totalPages: json['totalPages'] ?? 1,
      hasPreviousPage: json['hasPreviousPage'] ?? false,
      hasNextPage: json['hasNextPage'] ?? false,
    );
  }
}

class SousClientApiService {
  static const String baseUrl = '${UrlApi}achats/sous-clients';

  static Map<String, String> _headers() {
    return {
      'Content-Type': 'application/json',
      if (Constants.getToken() != null) 'Authorization': 'Bearer ${Constants.getToken()}',
    };
  }

  static Future<List<SousClientDto>> getSousClients({String? codeClient}) async {
    try {
      final uri = codeClient == null || codeClient.isEmpty
          ? Uri.parse(baseUrl)
          : Uri.parse('$baseUrl?codeClient=$codeClient');

      final response = await http.get(uri, headers: _headers());

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = json.decode(response.body);
        return jsonList.map((json) => SousClientDto.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load sous-clients: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching sous-clients: $e');
    }
  }

  static Future<PagedSousClientsResult> getSousClientsPaged({
    String? codeClient,
    int page = 1,
    int pageSize = 50,
  }) async {
    try {
      final queryParams = <String, String>{};
      if (codeClient != null && codeClient.isNotEmpty) {
        queryParams['codeClient'] = codeClient;
      }
      queryParams['page'] = page.toString();
      queryParams['pageSize'] = pageSize.toString();

      final uri = Uri.parse(baseUrl).replace(queryParameters: queryParams);

      final response = await http.get(uri, headers: _headers());

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = json.decode(response.body);
        return PagedSousClientsResult.fromJson(jsonData);
      } else {
        throw Exception('Failed to load sous-clients: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching sous-clients: $e');
    }
  }

  static Future<SousClientDto?> getSousClientByCode(String code) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/$code'),
        headers: _headers(),
      );

      if (response.statusCode == 200) {
        return SousClientDto.fromJson(json.decode(response.body));
      } else if (response.statusCode == 404) {
        return null;
      } else {
        throw Exception('Failed to load sous-client: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching sous-client: $e');
    }
  }

  static Future<SousClientDto> createSousClient(SousClientDto dto) async {
    try {
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: _headers(),
        body: json.encode(dto.toJson()),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        return SousClientDto.fromJson(json.decode(response.body));
      } else {
        final errorBody = json.decode(response.body);
        final errorMessage = errorBody['error'] ?? 'Failed to create sous-client';
        throw Exception('$errorMessage (${response.statusCode})');
      }
    } catch (e) {
      throw Exception('Error creating sous-client: $e');
    }
  }

  static Future<SousClientDto> updateSousClient(String code, SousClientDto dto) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/$code'),
        headers: _headers(),
        body: json.encode(dto.toJson()),
      );

      if (response.statusCode == 200) {
        return SousClientDto.fromJson(json.decode(response.body));
      } else {
        final errorBody = json.decode(response.body);
        final errorMessage = errorBody['error'] ?? 'Failed to update sous-client';
        throw Exception('$errorMessage (${response.statusCode})');
      }
    } catch (e) {
      throw Exception('Error updating sous-client: $e');
    }
  }

  static Future<void> deleteSousClient(String code) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/$code'),
        headers: _headers(),
      );

      if (response.statusCode == 204 || response.statusCode == 200) {
        return;
      } else {
        final errorBody = json.decode(response.body);
        final errorMessage = errorBody['error'] ?? 'Failed to delete sous-client';
        throw Exception('$errorMessage (${response.statusCode})');
      }
    } catch (e) {
      throw Exception('Error deleting sous-client: $e');
    }
  }
}

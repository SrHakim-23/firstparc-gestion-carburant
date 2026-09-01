import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/constants.dart';

class FournisseurDto {
  final String code;
  final String intitule;
  final String? activite;
  final String? codePays;
  final String? adresse;
  final String? ville;
  final String? codePostal;
  final String? region;
  final String? telephone;
  final String? nomContact;
  final String? portable;
  final String? fax;
  final String? email;
  final String? fonctionContact;
  final String? site;
  final String? observations;
  final bool etat;
  final String? matriculeFiscale;
  final double? tauxRetenu;
  final String? planComptable;
  final String? modeReglement;
  final int? nbreJours;
  final bool timbre;
  final double? montantTimbre;

  FournisseurDto({
    required this.code,
    required this.intitule,
    this.activite,
    this.codePays,
    this.adresse,
    this.ville,
    this.codePostal,
    this.region,
    this.telephone,
    this.nomContact,
    this.portable,
    this.fax,
    this.email,
    this.fonctionContact,
    this.site,
    this.observations,
    required this.etat,
    this.matriculeFiscale,
    this.tauxRetenu,
    this.planComptable,
    this.modeReglement,
    this.nbreJours,
    required this.timbre,
    this.montantTimbre,
  });

  factory FournisseurDto.fromJson(Map<String, dynamic> json) {
    return FournisseurDto(
      code: json['code'] ?? '',
      intitule: json['intitule'] ?? '',
      activite: json['activite'],
      codePays: json['codePays'],
      adresse: json['adresse'],
      ville: json['ville'],
      codePostal: json['codePostal'],
      region: json['region'],
      telephone: json['telephone'],
      nomContact: json['nomContact'],
      portable: json['portable'],
      fax: json['fax'],
      email: json['email'],
      fonctionContact: json['fonctionContact'],
      site: json['site'],
      observations: json['observations'],
      etat: json['etat'] ?? true,
      matriculeFiscale: json['matriculeFiscale'],
      tauxRetenu: json['tauxRetenu']?.toDouble(),
      planComptable: json['planComptable'],
      modeReglement: json['modeReglement'],
      nbreJours: json['nbreJours'],
      timbre: json['timbre'] ?? false,
      montantTimbre: json['montantTimbre']?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'code': code,
      'intitule': intitule,
      'activite': activite,
      'codePays': codePays,
      'adresse': adresse,
      'ville': ville,
      'codePostal': codePostal,
      'region': region,
      'telephone': telephone,
      'nomContact': nomContact,
      'portable': portable,
      'fax': fax,
      'email': email,
      'fonctionContact': fonctionContact,
      'site': site,
      'observations': observations,
      'etat': etat,
      'matriculeFiscale': matriculeFiscale,
      'tauxRetenu': tauxRetenu,
      'planComptable': planComptable,
      'modeReglement': modeReglement,
      'nbreJours': nbreJours,
      'timbre': timbre,
      'montantTimbre': montantTimbre,
    };
  }
}

class FournisseurApiService {
  static const String baseUrl = '${UrlApi}achats/fournisseurs';

  static Future<List<FournisseurDto>> getAllFournisseurs() async {
    try {
      final response = await http.get(
        Uri.parse(baseUrl),
        headers: {
          'Content-Type': 'application/json',
          if (Constants.getToken() != null) 'Authorization': 'Bearer ${Constants.getToken()}',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = json.decode(response.body);
        return jsonList.map((json) => FournisseurDto.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load fournisseurs: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching fournisseurs: $e');
    }
  }

  static Future<FournisseurDto?> getFournisseurByCode(String code) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/$code'),
        headers: {
          'Content-Type': 'application/json',
          if (Constants.getToken() != null) 'Authorization': 'Bearer ${Constants.getToken()}',
        },
      );

      if (response.statusCode == 200) {
        return FournisseurDto.fromJson(json.decode(response.body));
      } else if (response.statusCode == 404) {
        return null;
      } else {
        throw Exception('Failed to load fournisseur: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching fournisseur: $e');
    }
  }

  static Future<FournisseurDto> createFournisseur(FournisseurDto fournisseur) async {
    try {
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: {
          'Content-Type': 'application/json',
          if (Constants.getToken() != null) 'Authorization': 'Bearer ${Constants.getToken()}',
        },
        body: json.encode(fournisseur.toJson()),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        return FournisseurDto.fromJson(json.decode(response.body));
      } else {
        final errorBody = json.decode(response.body);
        final errorMessage = errorBody['error'] ?? 'Failed to create fournisseur';
        throw Exception('$errorMessage (${response.statusCode})');
      }
    } catch (e) {
      throw Exception('Error creating fournisseur: $e');
    }
  }

  static Future<FournisseurDto> updateFournisseur(String code, FournisseurDto fournisseur) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/$code'),
        headers: {
          'Content-Type': 'application/json',
          if (Constants.getToken() != null) 'Authorization': 'Bearer ${Constants.getToken()}',
        },
        body: json.encode(fournisseur.toJson()),
      );

      if (response.statusCode == 200) {
        return FournisseurDto.fromJson(json.decode(response.body));
      } else {
        final errorBody = json.decode(response.body);
        final errorMessage = errorBody['error'] ?? 'Failed to update fournisseur';
        throw Exception('$errorMessage (${response.statusCode})');
      }
    } catch (e) {
      throw Exception('Error updating fournisseur: $e');
    }
  }

  static Future<void> deleteFournisseur(String code) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/$code'),
        headers: {
          'Content-Type': 'application/json',
          if (Constants.getToken() != null) 'Authorization': 'Bearer ${Constants.getToken()}',
        },
      );

      if (response.statusCode == 204 || response.statusCode == 200) {
        return;
      } else {
        final errorBody = json.decode(response.body);
        final errorMessage = errorBody['error'] ?? 'Failed to delete fournisseur';
        throw Exception('$errorMessage (${response.statusCode})');
      }
    } catch (e) {
      throw Exception('Error deleting fournisseur: $e');
    }
  }
}


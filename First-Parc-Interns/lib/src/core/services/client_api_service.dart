import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/constants.dart';

class ClientDto {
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
  final int? etat;
  final String? type;
  final String? matriculeFiscale;
  final bool? principal;
  final String? codeCatCompta;
  final String? arIntitule;
  final String? typeParametre;
  final String? formule;
  final String? produit;
  final bool? timbre;
  final String? abreviation;
  final String? codeGoupClient;
  final bool? facturationParProduit;
  final bool? facturationParUnite;
  final double? tauxRetenu;
  final String? planComptable;
  final String? modeReglement;
  final int? nbreJours;
  final double? distanceConv;
  final double? distanceParClient;
  final String? numAttestationExo;
  final String? dateDebutExo;
  final String? dateFinExo;
  final bool? exonore;
  final double? tauxRetenuSurTVA;
  final double? plafondRetenu;
  final int? nbrJrs_DateDecharge;
  final int? nbrJrs_DateFC;

  ClientDto({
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
    this.etat,
    this.type,
    this.matriculeFiscale,
    this.principal,
    this.codeCatCompta,
    this.arIntitule,
    this.typeParametre,
    this.formule,
    this.produit,
    this.timbre,
    this.abreviation,
    this.codeGoupClient,
    this.facturationParProduit,
    this.facturationParUnite,
    this.tauxRetenu,
    this.planComptable,
    this.modeReglement,
    this.nbreJours,
    this.distanceConv,
    this.distanceParClient,
    this.numAttestationExo,
    this.dateDebutExo,
    this.dateFinExo,
    this.exonore,
    this.tauxRetenuSurTVA,
    this.plafondRetenu,
    this.nbrJrs_DateDecharge,
    this.nbrJrs_DateFC,
  });

  factory ClientDto.fromJson(Map<String, dynamic> json) {
    return ClientDto(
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
      etat: json['etat'],
      type: json['type'],
      matriculeFiscale: json['matriculeFiscale'],
      principal: json['principal'],
      codeCatCompta: json['codeCatCompta'],
      arIntitule: json['ar_Intitule'],
      typeParametre: json['typeParametre'],
      formule: json['formule'],
      produit: json['produit'],
      timbre: json['timbre'],
      abreviation: json['abreviation'],
      codeGoupClient: json['codeGoupClient'],
      facturationParProduit: json['facturationParProduit'],
      facturationParUnite: json['facturationParUnite'],
      tauxRetenu: json['tauxRetenu'] != null ? (json['tauxRetenu'] as num).toDouble() : null,
      planComptable: json['planComptable'],
      modeReglement: json['modeReglement'],
      nbreJours: json['nbreJours'],
      distanceConv: json['distanceConv'] != null ? (json['distanceConv'] as num).toDouble() : null,
      distanceParClient: json['distanceParClient'] != null ? (json['distanceParClient'] as num).toDouble() : null,
      numAttestationExo: json['numAttestationExo'],
      dateDebutExo: json['dateDebutExo'],
      dateFinExo: json['dateFinExo'],
      exonore: json['exonore'],
      tauxRetenuSurTVA: json['tauxRetenuSurTVA'] != null ? (json['tauxRetenuSurTVA'] as num).toDouble() : null,
      plafondRetenu: json['plafondRetenu'] != null ? (json['plafondRetenu'] as num).toDouble() : null,
      nbrJrs_DateDecharge: json['nbrJrs_DateDecharge'],
      nbrJrs_DateFC: json['nbrJrs_DateFC'],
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
      'type': type,
      'matriculeFiscale': matriculeFiscale,
      'principal': principal,
      'codeCatCompta': codeCatCompta,
      'ar_Intitule': arIntitule,
      'typeParametre': typeParametre,
      'formule': formule,
      'produit': produit,
      'timbre': timbre,
      'abreviation': abreviation,
      'codeGoupClient': codeGoupClient,
      'facturationParProduit': facturationParProduit,
      'facturationParUnite': facturationParUnite,
      'tauxRetenu': tauxRetenu,
      'planComptable': planComptable,
      'modeReglement': modeReglement,
      'nbreJours': nbreJours,
      'distanceConv': distanceConv,
      'distanceParClient': distanceParClient,
      'numAttestationExo': numAttestationExo,
      'dateDebutExo': dateDebutExo,
      'dateFinExo': dateFinExo,
      'exonore': exonore,
      'tauxRetenuSurTVA': tauxRetenuSurTVA,
      'plafondRetenu': plafondRetenu,
      'nbrJrs_DateDecharge': nbrJrs_DateDecharge,
      'nbrJrs_DateFC': nbrJrs_DateFC,
    };
  }
}

class ClientApiService {
  static const String baseUrl = UrlApi + 'achats/clients';

  static Map<String, String> _headers() {
    return {
      'Content-Type': 'application/json',
      if (Constants.getToken() != null) 'Authorization': 'Bearer ${Constants.getToken()}',
    };
  }

  static Future<List<ClientDto>> getClients() async {
    try {
      final response = await http.get(
        Uri.parse(baseUrl),
        headers: _headers(),
      );

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = json.decode(response.body);
        return jsonList.map((json) => ClientDto.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load clients: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching clients: $e');
    }
  }

  static Future<ClientDto> createClient(ClientDto client) async {
    try {
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: _headers(),
        body: json.encode(client.toJson()),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        return ClientDto.fromJson(json.decode(response.body));
      } else {
        final errorBody = response.body;
        throw Exception('Failed to create client: ${response.statusCode} - $errorBody');
      }
    } catch (e) {
      throw Exception('Error creating client: $e');
    }
  }

  static Future<ClientDto> updateClient(String code, ClientDto client) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/$code'),
        headers: _headers(),
        body: json.encode(client.toJson()),
      );

      if (response.statusCode == 200) {
        return ClientDto.fromJson(json.decode(response.body));
      } else {
        final errorBody = json.decode(response.body);
        final errorMessage = errorBody['error'] ?? 'Failed to update client';
        throw Exception('$errorMessage (${response.statusCode})');
      }
    } catch (e) {
      throw Exception('Error updating client: $e');
    }
  }

  static Future<void> deleteClient(String code) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/$code'),
        headers: _headers(),
      );

      if (response.statusCode == 204 || response.statusCode == 200) {
        return;
      } else {
        final errorBody = json.decode(response.body);
        final errorMessage = errorBody['error'] ?? 'Failed to delete client';
        throw Exception('$errorMessage (${response.statusCode})');
      }
    } catch (e) {
      throw Exception('Error deleting client: $e');
    }
  }
}

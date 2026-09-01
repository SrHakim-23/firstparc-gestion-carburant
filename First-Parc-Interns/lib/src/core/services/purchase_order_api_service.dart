import 'dart:convert';

import 'package:http/http.dart' as http;

import '../constants/constants.dart';

class PurchaseOrderLineDto {
  final String refArtic;
  final double qteCommand;
  final double prix;
  final double qteAlivrer;
  final double qteLivre;
  final double remise;
  final double tva;
  final double tht;
  final double tttc;
  final String? refArtExterne;

  PurchaseOrderLineDto({
    required this.refArtic,
    required this.qteCommand,
    required this.prix,
    required this.qteAlivrer,
    required this.qteLivre,
    required this.remise,
    required this.tva,
    required this.tht,
    required this.tttc,
    this.refArtExterne,
  });

  factory PurchaseOrderLineDto.fromJson(Map<String, dynamic> json) {
    double _toDouble(dynamic v) {
      if (v == null) return 0;
      if (v is num) return v.toDouble();
      return double.tryParse(v.toString()) ?? 0;
    }

    return PurchaseOrderLineDto(
      refArtic: json['refArtic'] ?? '',
      qteCommand: _toDouble(json['qteCommand']),
      prix: _toDouble(json['prix']),
      qteAlivrer: _toDouble(json['qteAlivrer']),
      qteLivre: _toDouble(json['qteLivre']),
      remise: _toDouble(json['remise']),
      tva: _toDouble(json['tva']),
      tht: _toDouble(json['tht']),
      tttc: _toDouble(json['tttc']),
      refArtExterne: json['refArtExterne'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'refArtic': refArtic,
      'qteCommand': qteCommand,
      'prix': prix,
      'qteAlivrer': qteAlivrer,
      'qteLivre': qteLivre,
      'remise': remise,
      'tva': tva,
      'tht': tht,
      'tttc': tttc,
      'refArtExterne': refArtExterne,
    };
  }
}

class PurchaseOrderDto {
  final int? nBonCde;
  final String codeFilial;
  final DateTime dateBon;
  final String codeFr;
  final DateTime dateBonEcheance;
  final String? vehicule;
  final String? observation;
  final String? demandeur;
  final String? entite;
  final String? lieuStockage;
  final String? adressLivr;
  final String utilisateur;
  final String? nDevis;
  final String? codeAct;
  final String statutBC;
  final String typeBC;
  final List<PurchaseOrderLineDto> lignes;

  PurchaseOrderDto({
    this.nBonCde,
    required this.codeFilial,
    required this.dateBon,
    required this.codeFr,
    required this.dateBonEcheance,
    this.vehicule,
    this.observation,
    this.demandeur,
    this.entite,
    this.lieuStockage,
    this.adressLivr,
    required this.utilisateur,
    this.nDevis,
    this.codeAct,
    required this.statutBC,
    required this.typeBC,
    required this.lignes,
  });

  factory PurchaseOrderDto.fromJson(Map<String, dynamic> json) {
    final lignesJson = (json['lignes'] as List<dynamic>?)
            ?.map((e) => PurchaseOrderLineDto.fromJson(e))
            .toList() ??
        <PurchaseOrderLineDto>[];

    return PurchaseOrderDto(
      nBonCde: (json['nBonCde'] as num?)?.toInt(),
      codeFilial: json['codeFilial'] ?? '',
      dateBon: DateTime.parse(json['dateBon'] as String),
      codeFr: json['codeFr'] ?? '',
      dateBonEcheance: DateTime.parse(json['dateBonEcheance'] as String),
      vehicule: json['vehicule'],
      observation: json['observation'],
      demandeur: json['demandeur'],
      entite: json['entite'],
      lieuStockage: json['lieuStockage'],
      adressLivr: json['adressLivr'],
      utilisateur: json['utilisateur'] ?? '',
      nDevis: json['nDevis'],
      codeAct: json['codeAct'],
      statutBC: json['statutBC'] ?? '',
      typeBC: json['typeBC'] ?? '',
      lignes: lignesJson,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nBonCde': nBonCde,
      'codeFilial': codeFilial,
      'dateBon': dateBon.toIso8601String(),
      'codeFr': codeFr,
      'dateBonEcheance': dateBonEcheance.toIso8601String(),
      'vehicule': vehicule,
      'observation': observation,
      'demandeur': demandeur,
      'entite': entite,
      'lieuStockage': lieuStockage,
      'adressLivr': adressLivr,
      'utilisateur': utilisateur,
      'nDevis': nDevis,
      'codeAct': codeAct,
      'statutBC': statutBC,
      'typeBC': typeBC,
      'lignes': lignes.map((e) => e.toJson()).toList(),
    };
  }
}

class PurchaseOrderApiService {
  static const String baseUrl = '${UrlApi}achats/bons-commande';

  static Map<String, String> _headers() {
    return {
      'Content-Type': 'application/json',
      if (Constants.getToken() != null)
        'Authorization': 'Bearer ${Constants.getToken()}',
    };
  }

  static Future<int> getNextNumber(String codeFilial) async {
    final uri = Uri.parse('$baseUrl/next-number')
        .replace(queryParameters: {'codeFilial': codeFilial});

    final response = await http.get(uri, headers: _headers());

    if (response.statusCode == 200) {
      final Map<String, dynamic> data =
          json.decode(response.body) as Map<String, dynamic>;
      return (data['nBonCde'] as num).toInt();
    }

    throw Exception(
        'Failed to load next purchase order number: ${response.statusCode}');
  }

  static Future<PurchaseOrderDto> createPurchaseOrder(
      PurchaseOrderDto dto) async {
    final body = json.encode(dto.toJson());

    final response = await http.post(
      Uri.parse(baseUrl),
      headers: _headers(),
      body: body,
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      final Map<String, dynamic> data =
          json.decode(response.body) as Map<String, dynamic>;
      return PurchaseOrderDto.fromJson(data);
    }

    throw Exception(
        'Failed to create purchase order: ${response.statusCode} - ${response.body}');
  }
}


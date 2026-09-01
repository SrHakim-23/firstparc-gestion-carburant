import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/constants.dart';

class MonthlyConsommationDto {
  final int mois;
  final String nomMois;
  final double litres;
  final double montant;

  MonthlyConsommationDto({
    required this.mois,
    required this.nomMois,
    required this.litres,
    required this.montant,
  });

  factory MonthlyConsommationDto.fromJson(Map<String, dynamic> json) {
    return MonthlyConsommationDto(
      mois: json['mois'] ?? 0,
      nomMois: json['nomMois'] ?? '',
      litres: (json['litres'] ?? 0).toDouble(),
      montant: (json['montant'] ?? 0).toDouble(),
    );
  }
}

class VehiculeConsommationDto {
  final String immatriculation;
  final String libelle;
  final double litres;
  final double montant;

  VehiculeConsommationDto({
    required this.immatriculation,
    required this.libelle,
    required this.litres,
    required this.montant,
  });

  factory VehiculeConsommationDto.fromJson(Map<String, dynamic> json) {
    return VehiculeConsommationDto(
      immatriculation: json['immatriculation'] ?? '',
      libelle: json['libelle'] ?? '',
      litres: (json['litres'] ?? 0).toDouble(),
      montant: (json['montant'] ?? 0).toDouble(),
    );
  }
}

class ChauffeurConsommationDto {
  final String matricule;
  final String nomComplet;
  final double litres;
  final double montant;

  ChauffeurConsommationDto({
    required this.matricule,
    required this.nomComplet,
    required this.litres,
    required this.montant,
  });

  factory ChauffeurConsommationDto.fromJson(Map<String, dynamic> json) {
    return ChauffeurConsommationDto(
      matricule: json['matricule'] ?? '',
      nomComplet: json['nomComplet'] ?? '',
      litres: (json['litres'] ?? 0).toDouble(),
      montant: (json['montant'] ?? 0).toDouble(),
    );
  }
}

class PrixRevientKilometriqueDto {
  final String vehiculeImmatriculation;
  final double totalKilometrage;
  final double totalCarburant;
  final double prixRevient;

  PrixRevientKilometriqueDto({
    required this.vehiculeImmatriculation,
    required this.totalKilometrage,
    required this.totalCarburant,
    required this.prixRevient,
  });

  factory PrixRevientKilometriqueDto.fromJson(Map<String, dynamic> json) {
    return PrixRevientKilometriqueDto(
      vehiculeImmatriculation: json['vehiculeImmatriculation'] ?? '',
      totalKilometrage: (json['totalKilometrage'] ?? 0).toDouble(),
      totalCarburant: (json['totalCarburant'] ?? 0).toDouble(),
      prixRevient: (json['prixRevient'] ?? 0).toDouble(),
    );
  }
}

class ConsommationDashboardDto {
  final int annee;
  final int mois;
  final double totalLitres;
  final double totalMontant;
  final int nombreOperations;
  final double consommationMoyenne;
  final List<MonthlyConsommationDto> monthlyConsommation;
  final List<VehiculeConsommationDto> topVehicules;
  final List<ChauffeurConsommationDto> topChauffeurs;
  final List<PrixRevientKilometriqueDto> prixRevientKilometrique;
  ConsommationDashboardDto({
    required this.annee,
    required this.mois,
    required this.totalLitres,
    required this.totalMontant,
    required this.nombreOperations,
    required this.consommationMoyenne,
    required this.monthlyConsommation,
    required this.topVehicules,
    required this.topChauffeurs,
    required this.prixRevientKilometrique,
  });

  factory ConsommationDashboardDto.fromJson(Map<String, dynamic> json) {
    return ConsommationDashboardDto(
      annee: json['annee'] ?? DateTime.now().year,
      mois: json['mois'] ?? DateTime.now().month,
      totalLitres: (json['totalLitres'] ?? 0).toDouble(),
      totalMontant: (json['totalMontant'] ?? 0).toDouble(),
      nombreOperations: json['nombreOperations'] ?? 0,
      consommationMoyenne: (json['consommationMoyenne'] ?? 0).toDouble(),
      monthlyConsommation: (json['monthlyConsommation'] as List? ?? [])
          .map((e) => MonthlyConsommationDto.fromJson(e))
          .toList(),
      topVehicules: (json['topVehicules'] as List? ?? [])
          .map((e) => VehiculeConsommationDto.fromJson(e))
          .toList(),
      topChauffeurs: (json['topChauffeurs'] as List? ?? [])
          .map((e) => ChauffeurConsommationDto.fromJson(e))
          .toList(),
      prixRevientKilometrique: (json['prixRevientKilometrique'] as List?)
          ?.map((e) => PrixRevientKilometriqueDto.fromJson(e))
          .toList() ?? [],
    );
  }
}

class DashboardApiService {
  static String get baseUrl => '${UrlApi}Dashboard';

  static Map<String, String> _headers() {
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (Constants.getToken() != null) 'Authorization': 'Bearer ${Constants.getToken()}',
    };
  }

  static Future<ConsommationDashboardDto> getConsommationDashboard({
    int? annee,
    int? mois,
  }) async {
    try {
      final queryParams = <String, String>{};
      if (annee != null) queryParams['annee'] = annee.toString();
      if (mois != null) queryParams['mois'] = mois.toString();

      final uri = Uri.parse('$baseUrl/consommation').replace(queryParameters: queryParams);
      print('📡 Appel API Dashboard: $uri');

      final response = await http.get(uri, headers: _headers());

      print('📥 Status code: ${response.statusCode}');
      print('📥 Response body: ${response.body}');

      if (response.statusCode == 200) {
        return ConsommationDashboardDto.fromJson(json.decode(response.body));
      } else {
        throw Exception('Failed to load dashboard: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Erreur: $e');
      throw Exception('Error fetching dashboard: $e');
    }
  }
}
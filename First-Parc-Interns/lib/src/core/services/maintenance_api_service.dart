import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/constants.dart';

class MaintenanceDto {
  final int id;
  final String vehiculeImmatriculation;
  final String? vehiculeLibelle;
  final DateTime? dateExpirationAssurance;
  final DateTime? dateExpirationVignette;
  final DateTime? dateExpirationVisiteTechnique;
  final int? kilometrageDernierVidange;
  final int? intervalleVidangeKm;
  final int? kilometrageDernierPneu;
  final int? intervallePneuKm;
  final DateTime createdAt;

  MaintenanceDto({
    required this.id,
    required this.vehiculeImmatriculation,
    this.vehiculeLibelle,
    this.dateExpirationAssurance,
    this.dateExpirationVignette,
    this.dateExpirationVisiteTechnique,
    this.kilometrageDernierVidange,
    this.intervalleVidangeKm,
    this.kilometrageDernierPneu,
    this.intervallePneuKm,
    required this.createdAt,
  });

  factory MaintenanceDto.fromJson(Map<String, dynamic> json) {
    return MaintenanceDto(
      id: json['id'],
      vehiculeImmatriculation: json['vehiculeImmatriculation'] ?? '',
      vehiculeLibelle: json['vehiculeLibelle'],
      dateExpirationAssurance: json['dateExpirationAssurance'] != null 
          ? DateTime.parse(json['dateExpirationAssurance']) 
          : null,
      dateExpirationVignette: json['dateExpirationVignette'] != null 
          ? DateTime.parse(json['dateExpirationVignette']) 
          : null,
      dateExpirationVisiteTechnique: json['dateExpirationVisiteTechnique'] != null 
          ? DateTime.parse(json['dateExpirationVisiteTechnique']) 
          : null,
      kilometrageDernierVidange: json['kilometrageDernierVidange'],
      intervalleVidangeKm: json['intervalleVidangeKm'],
      kilometrageDernierPneu: json['kilometrageDernierPneu'],
      intervallePneuKm: json['intervallePneuKm'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}

class CreateMaintenanceDto {
  final String vehiculeImmatriculation;
  final DateTime? dateExpirationAssurance;
  final DateTime? dateExpirationVignette;
  final DateTime? dateExpirationVisiteTechnique;
  final int? kilometrageDernierVidange;
  final int? intervalleVidangeKm;
  final int? kilometrageDernierPneu;
  final int? intervallePneuKm;

  CreateMaintenanceDto({
    required this.vehiculeImmatriculation,
    this.dateExpirationAssurance,
    this.dateExpirationVignette,
    this.dateExpirationVisiteTechnique,
    this.kilometrageDernierVidange,
    this.intervalleVidangeKm,
    this.kilometrageDernierPneu,
    this.intervallePneuKm,
  });

  Map<String, dynamic> toJson() {
    return {
      'vehiculeImmatriculation': vehiculeImmatriculation,
      'dateExpirationAssurance': dateExpirationAssurance?.toUtc().toIso8601String(),
      'dateExpirationVignette': dateExpirationVignette?.toUtc().toIso8601String(),
      'dateExpirationVisiteTechnique': dateExpirationVisiteTechnique?.toUtc().toIso8601String(),
      'kilometrageDernierVidange': kilometrageDernierVidange,
      'intervalleVidangeKm': intervalleVidangeKm,
      'kilometrageDernierPneu': kilometrageDernierPneu,
      'intervallePneuKm': intervallePneuKm,
    };
  }
}

class AlerteDto {
  final int id;
  final String type;
  final String message;
  final String niveau;
  final DateTime dateAlerte;
  final String vehiculeImmatriculation;
  final String? vehiculeLibelle;

  AlerteDto({
    required this.id,
    required this.type,
    required this.message,
    required this.niveau,
    required this.dateAlerte,
    required this.vehiculeImmatriculation,
    this.vehiculeLibelle,
  });

  factory AlerteDto.fromJson(Map<String, dynamic> json) {
    return AlerteDto(
      id: json['id'],
      type: json['type'] ?? '',
      message: json['message'] ?? '',
      niveau: json['niveau'] ?? '',
      dateAlerte: DateTime.parse(json['dateAlerte']),
      vehiculeImmatriculation: json['vehiculeImmatriculation'] ?? '',
      vehiculeLibelle: json['vehiculeLibelle'],
    );
  }
}

class MaintenanceApiService {
  static String get baseUrl => '${UrlApi}Maintenance';

  static Map<String, String> _headers() {
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (Constants.getToken() != null) 'Authorization': 'Bearer ${Constants.getToken()}',
    };
  }

  static Future<List<MaintenanceDto>> getAllMaintenances() async {
    final response = await http.get(
      Uri.parse(baseUrl),
      headers: _headers(),
    );

    if (response.statusCode == 200) {
      final List<dynamic> jsonList = json.decode(response.body);
      return jsonList.map((json) => MaintenanceDto.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load maintenances: ${response.statusCode}');
    }
  }

  static Future<MaintenanceDto?> getMaintenanceByVehicule(String immatriculation) async {
    final response = await http.get(
      Uri.parse('$baseUrl/vehicule/$immatriculation'),
      headers: _headers(),
    );

    if (response.statusCode == 200) {
      return MaintenanceDto.fromJson(json.decode(response.body));
    } else if (response.statusCode == 404) {
      return null;
    } else {
      throw Exception('Failed to load maintenance: ${response.statusCode}');
    }
  }

  static Future<MaintenanceDto> createOrUpdateMaintenance(CreateMaintenanceDto dto) async {
    final response = await http.post(
      Uri.parse(baseUrl),
      headers: _headers(),
      body: json.encode(dto.toJson()),
    );

    if (response.statusCode == 200) {
      return MaintenanceDto.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to save maintenance: ${response.statusCode}');
    }
  }

  static Future<void> deleteMaintenance(int id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/$id'),
      headers: _headers(),
    );

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Failed to delete maintenance: ${response.statusCode}');
    }
  }

  static Future<List<AlerteDto>> getAlertes() async {
    final response = await http.get(
      Uri.parse('$baseUrl/alertes'),
      headers: _headers(),
    );

    if (response.statusCode == 200) {
      final List<dynamic> jsonList = json.decode(response.body);
      return jsonList.map((json) => AlerteDto.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load alertes: ${response.statusCode}');
    }
  }
}
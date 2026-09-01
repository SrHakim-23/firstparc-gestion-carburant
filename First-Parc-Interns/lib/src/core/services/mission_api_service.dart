import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/constants.dart';

class MissionDto {
  final int id;
  final String numeroMission;
  final String chauffeurMatricule;
  final String? chauffeurNom;
  final String? chauffeurPrenom;
  final String vehiculeImmatriculation;
  final String? vehiculeLibelle;
  final String pointDepart;
  final double pointDepartLat;
  final double pointDepartLng;
  final String pointArrivee;
  final double pointArriveeLat;
  final double pointArriveeLng;
  final double distanceKm;
  final int dureeMinutes;
  final DateTime dateMission;
  final DateTime? dateDepartReel;
  final DateTime? dateArriveeReelle;
  final int kilometrageDepart;
  final int? kilometrageArrivee;
  final String? statut;
  final String? observations;

  MissionDto({
    required this.id,
    required this.numeroMission,
    required this.chauffeurMatricule,
    this.chauffeurNom,
    this.chauffeurPrenom,
    required this.vehiculeImmatriculation,
    this.vehiculeLibelle,
    required this.pointDepart,
    required this.pointDepartLat,
    required this.pointDepartLng,
    required this.pointArrivee,
    required this.pointArriveeLat,
    required this.pointArriveeLng,
    required this.distanceKm,
    required this.dureeMinutes,
    required this.dateMission,
    this.dateDepartReel,
    this.dateArriveeReelle,
    required this.kilometrageDepart,
    this.kilometrageArrivee,
    this.statut,
    this.observations,
  });

  factory MissionDto.fromJson(Map<String, dynamic> json) {
    return MissionDto(
      id: json['id'],
      numeroMission: json['numeroMission'] ?? '',
      chauffeurMatricule: json['chauffeurMatricule'] ?? '',
      chauffeurNom: json['chauffeurNom'],
      chauffeurPrenom: json['chauffeurPrenom'],
      vehiculeImmatriculation: json['vehiculeImmatriculation'] ?? '',
      vehiculeLibelle: json['vehiculeLibelle'],
      pointDepart: json['pointDepart'] ?? '',
      pointDepartLat: (json['pointDepartLat'] ?? 0).toDouble(),
      pointDepartLng: (json['pointDepartLng'] ?? 0).toDouble(),
      pointArrivee: json['pointArrivee'] ?? '',
      pointArriveeLat: (json['pointArriveeLat'] ?? 0).toDouble(),
      pointArriveeLng: (json['pointArriveeLng'] ?? 0).toDouble(),
      distanceKm: (json['distanceKm'] ?? 0).toDouble(),
      dureeMinutes: json['dureeMinutes'] ?? 0,
      dateMission: DateTime.parse(json['dateMission']),
      dateDepartReel: json['dateDepartReel'] != null ? DateTime.parse(json['dateDepartReel']) : null,
      dateArriveeReelle: json['dateArriveeReelle'] != null ? DateTime.parse(json['dateArriveeReelle']) : null,
      kilometrageDepart: json['kilometrageDepart'] ?? 0,
      kilometrageArrivee: json['kilometrageArrivee'],
      statut: json['statut'],
      observations: json['observations'],
    );
  }
}

class CreateMissionDto {
  final String chauffeurMatricule;
  final String pointDepart;
  final double pointDepartLat;
  final double pointDepartLng;
  final String pointArrivee;
  final double pointArriveeLat;
  final double pointArriveeLng;
  final double distanceKm;
  final int dureeMinutes;
  final DateTime dateMission;
  final int kilometrageDepart;
  final String? observations;

  CreateMissionDto({
    required this.chauffeurMatricule,
    required this.pointDepart,
    required this.pointDepartLat,
    required this.pointDepartLng,
    required this.pointArrivee,
    required this.pointArriveeLat,
    required this.pointArriveeLng,
    required this.distanceKm,
    required this.dureeMinutes,
    required this.dateMission,
    required this.kilometrageDepart,
    this.observations,
  });

  Map<String, dynamic> toJson() {
    return {
      'chauffeurMatricule': chauffeurMatricule,
      'pointDepart': pointDepart,
      'pointDepartLat': pointDepartLat,
      'pointDepartLng': pointDepartLng,
      'pointArrivee': pointArrivee,
      'pointArriveeLat': pointArriveeLat,
      'pointArriveeLng': pointArriveeLng,
      'distanceKm': distanceKm,
      'dureeMinutes': dureeMinutes,
      'dateMission': dateMission.toUtc().toIso8601String(),
      'kilometrageDepart': kilometrageDepart,
      'observations': observations,
    };
  }
}

class UpdateMissionStatutDto {
  final String statut;
  final DateTime? dateDepartReel;
  final DateTime? dateArriveeReelle;
  final int? kilometrageArrivee;

  UpdateMissionStatutDto({
    required this.statut,
    this.dateDepartReel,
    this.dateArriveeReelle,
    this.kilometrageArrivee,
  });

  Map<String, dynamic> toJson() {
    return {
      'statut': statut,
      'dateDepartReel': dateDepartReel?.toUtc().toIso8601String(),
      'dateArriveeReelle': dateArriveeReelle?.toUtc().toIso8601String(),
      'kilometrageArrivee': kilometrageArrivee,
    };
  }
}

class MissionApiService {
  static String get baseUrl => '${UrlApi}Mission';

  static Map<String, String> _headers() {
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (Constants.getToken() != null) 'Authorization': 'Bearer ${Constants.getToken()}',
    };
  }

  static Future<List<MissionDto>> getAllMissions() async {
    final response = await http.get(
      Uri.parse(baseUrl),
      headers: _headers(),
    );

    if (response.statusCode == 200) {
      final List<dynamic> jsonList = json.decode(response.body);
      return jsonList.map((json) => MissionDto.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load missions: ${response.statusCode}');
    }
  }

  // NOUVEAU: Récupérer une mission par son ID
  static Future<MissionDto?> getMissionById(int id) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/$id'),
        headers: _headers(),
      );

      if (response.statusCode == 200) {
        return MissionDto.fromJson(json.decode(response.body));
      } else if (response.statusCode == 404) {
        return null;
      } else {
        throw Exception('Failed to load mission: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching mission: $e');
    }
  }

  static Future<MissionDto> createMission(CreateMissionDto dto) async {
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    print('📤 URL: $baseUrl');
    print('📤 Méthode: POST');
    print('📤 Données: ${json.encode(dto.toJson())}');
    
    final response = await http.post(
      Uri.parse(baseUrl),
      headers: _headers(),
      body: json.encode(dto.toJson()),
    );
    
    print('📥 Status code: ${response.statusCode}');
    print('📥 Response: ${response.body}');
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');

    if (response.statusCode == 200 || response.statusCode == 201) {
      return MissionDto.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to create mission: ${response.statusCode} - ${response.body}');
    }
  }

  // NOUVEAU: Mettre à jour le statut d'une mission
  static Future<void> updateStatut(int id, String statut, {DateTime? dateDepartReel, DateTime? dateArriveeReelle, int? kilometrageArrivee}) async {
    final response = await http.put(
      Uri.parse('$baseUrl/$id/statut'),
      headers: _headers(),
      body: json.encode({
        'statut': statut,
        'dateDepartReel': dateDepartReel?.toUtc().toIso8601String(),
        'dateArriveeReelle': dateArriveeReelle?.toUtc().toIso8601String(),
        'kilometrageArrivee': kilometrageArrivee,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to update mission status: ${response.statusCode} - ${response.body}');
    }
  }

  // NOUVEAU: Supprimer une mission
  static Future<void> deleteMission(int id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/$id'),
      headers: _headers(),
    );

    if (response.statusCode != 204 && response.statusCode != 200) {
      throw Exception('Failed to delete mission: ${response.statusCode} - ${response.body}');
    }
  }
}
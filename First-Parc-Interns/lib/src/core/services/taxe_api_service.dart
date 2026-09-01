import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/constants.dart';

class TaxeDto {
  final String codeT;
  final double tauxT;

  TaxeDto({
    required this.codeT,
    required this.tauxT,
  });

  factory TaxeDto.fromJson(Map<String, dynamic> json) {
    // Handle both camelCase and PascalCase property names
    final codeTValue = json['codeT'] ?? json['CodeT'] ?? '';
    final tauxTValue = json['tauxT'] ?? json['TauxT'];
    
    // Convert tauxT to double, handling different number types
    double tauxT = 0.0;
    if (tauxTValue != null) {
      if (tauxTValue is double) {
        tauxT = tauxTValue;
      } else if (tauxTValue is int) {
        tauxT = tauxTValue.toDouble();
      } else if (tauxTValue is String) {
        tauxT = double.tryParse(tauxTValue) ?? 0.0;
      } else if (tauxTValue is num) {
        tauxT = tauxTValue.toDouble();
      }
    }
    
    return TaxeDto(
      codeT: codeTValue.toString(),
      tauxT: tauxT,
    );
  }

  // Format for display: "TauxT(CodeT)" e.g., "19.00(2)"
  String get displayLabel => '${tauxT.toStringAsFixed(2)}($codeT)';
}

class TaxeApiService {
  static const String baseUrl = '${UrlApi}achats/taxes';

  static Map<String, String> _headers() {
    return {
      'Content-Type': 'application/json',
      if (Constants.getToken() != null) 'Authorization': 'Bearer ${Constants.getToken()}',
    };
  }

  static Future<List<TaxeDto>> getTaxes() async {
    try {
      final response = await http.get(
        Uri.parse(baseUrl),
        headers: _headers(),
      );

      if (response.statusCode == 200) {
        final responseBody = response.body;
        if (responseBody.isEmpty) {
          return [];
        }
        
        final decoded = json.decode(responseBody);
        if (decoded is List) {
          return decoded.map((item) => TaxeDto.fromJson(item as Map<String, dynamic>)).toList();
        } else {
          throw Exception('Unexpected response format: expected List, got ${decoded.runtimeType}');
        }
      } else {
        throw Exception('Failed to load taxes: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      throw Exception('Error fetching taxes: $e');
    }
  }
}


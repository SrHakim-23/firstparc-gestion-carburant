import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/constants.dart';

class ArticleDto {
  final String refArtic;
  final String designationArt;
  final String? codeCatArt;
  final String? codePays;
  final bool? actifsArt;
  final double? stockMinArt;
  final double? stockInitArt;
  final double? qteEnStock;
  final double? prixHtArt;
  final double? tvaArt;
  final String? documentArt;
  final String? observationsArt;
  final bool? serial;
  final String? photoArt;
  final String? photoCam;
  final String? codeOrgane;
  final String? codeCategRep;
  final double? kilometrageTheori;
  final double? stockMaxiArt;
  final String? codeU;
  final double? prixVente;
  final double? qte;
  final double? marge;
  final String? arDesign;
  final bool? suiviEnStock;
  final bool? suiviParKM;
  final bool? suiviParLieu;
  final bool? typeArticleTransport;
  final bool? typeArticleMarchandise;
  final String? typeArticle;
  final bool? achat;
  final bool? vente;
  final bool? carburant;
  final bool? jet;
  final bool? autres;
  final bool? typeArticleService;
  final String? codeSFamille;
  final String? codeSSFamille;
  final String? typeArt;
  final bool? avoir;

  ArticleDto({
    required this.refArtic,
    required this.designationArt,
    this.codeCatArt,
    this.codePays,
    this.actifsArt,
    this.stockMinArt,
    this.stockInitArt,
    this.qteEnStock,
    this.prixHtArt,
    this.tvaArt,
    this.documentArt,
    this.observationsArt,
    this.serial,
    this.photoArt,
    this.photoCam,
    this.codeOrgane,
    this.codeCategRep,
    this.kilometrageTheori,
    this.stockMaxiArt,
    this.codeU,
    this.prixVente,
    this.qte,
    this.marge,
    this.arDesign,
    this.suiviEnStock,
    this.suiviParKM,
    this.suiviParLieu,
    this.typeArticleTransport,
    this.typeArticleMarchandise,
    this.typeArticle,
    this.achat,
    this.vente,
    this.carburant,
    this.jet,
    this.autres,
    this.typeArticleService,
    this.codeSFamille,
    this.codeSSFamille,
    this.typeArt,
    this.avoir,
  });

  factory ArticleDto.fromJson(Map<String, dynamic> json) {
    return ArticleDto(
      refArtic: json['refArtic'] ?? json['RefArtic'] ?? '',
      designationArt: json['designationArt'] ?? json['DesignationArt'] ?? '',
      codeCatArt: json['codeCatArt'],
      codePays: json['codePays'],
      actifsArt: json['actifsArt'] as bool?,
      stockMinArt: (json['stockMinArt'] as num?)?.toDouble(),
      stockInitArt: (json['stockInitArt'] as num?)?.toDouble(),
      qteEnStock: (json['qteEnStock'] as num?)?.toDouble(),
      prixHtArt: (json['prix_htArt'] ?? json['prixHtArt']) as double?,
      tvaArt: (json['tvaArt'] ?? json['TVAArt']) as double?,
      documentArt: json['documentArt'],
      observationsArt: json['observationsArt'],
      serial: json['serial'] as bool?,
      photoArt: json['photoArt'],
      photoCam: json['photoCam'],
      codeOrgane: json['codeOrgane'],
      codeCategRep: json['codeCategRep'],
      kilometrageTheori:
          ((json['kilometrageTheori'] ?? json['KilometrageTheori']) as num?)
              ?.toDouble(),
      stockMaxiArt: (json['stockMaxiArt'] as num?)?.toDouble(),
      codeU: json['codeU'],
      prixVente: (json['prixVente'] as num?)?.toDouble(),
      qte: (json['qte'] as num?)?.toDouble(),
      marge: (json['marge'] as num?)?.toDouble(),
      arDesign: json['ar_Design'] ?? json['arDesign'],
      suiviEnStock: json['suiviEnStock'] as bool?,
      suiviParKM: json['suiviParKM'] as bool?,
      suiviParLieu: json['suiviParLieu'] as bool?,
      typeArticleTransport: json['typeArticle_Transport'] ?? json['typeArticleTransport'] as bool?,
      typeArticleMarchandise: json['typeArticle_Marchandise'] ?? json['typeArticleMarchandise'] as bool?,
      typeArticle: json['typeArticle']?.toString(),
      achat: json['achat'] as bool?,
      vente: json['vente'] as bool?,
      carburant: json['carburant'] as bool?,
      jet: json['jet'] as bool?,
      autres: json['autres'] as bool?,
      typeArticleService: json['typeArticle_Service'] ?? json['typeArticleService'] as bool?,
      codeSFamille: json['codeSFamille'],
      codeSSFamille: json['codeSSFamille'],
      typeArt: json['typeArt'],
      avoir: json['avoir'] as bool?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'refArtic': refArtic,
      'designationArt': designationArt,
      'codeCatArt': codeCatArt,
      'codePays': codePays,
      'actifsArt': actifsArt,
      'stockMinArt': stockMinArt,
      'stockInitArt': stockInitArt,
      'qteEnStock': qteEnStock,
      'prix_htArt': prixHtArt,
      'tvaArt': tvaArt,
      'documentArt': documentArt,
      'observationsArt': observationsArt,
      'serial': serial,
      'photoArt': photoArt,
      'photoCam': photoCam,
      'codeOrgane': codeOrgane,
      'codeCategRep': codeCategRep,
      'kilometrageTheori': kilometrageTheori,
      // Also include PascalCase for backend compatibility (if camelCase policy isn't enabled)
      'KilometrageTheori': kilometrageTheori,
      'stockMaxiArt': stockMaxiArt,
      'codeU': codeU,
      'prixVente': prixVente,
      'qte': qte,
      'marge': marge,
      'ar_Design': arDesign,
      'suiviEnStock': suiviEnStock,
      'suiviParKM': suiviParKM,
      'suiviParLieu': suiviParLieu,
      'typeArticle_Transport': typeArticleTransport,
      'typeArticle_Marchandise': typeArticleMarchandise,
      'typeArticle': typeArticle,
      'achat': achat,
      'vente': vente,
      'carburant': carburant,
      'jet': jet,
      'autres': autres,
      'typeArticle_Service': typeArticleService,
      'codeSFamille': codeSFamille,
      'codeSSFamille': codeSSFamille,
      'typeArt': typeArt,
      'avoir': avoir,
    };
  }
}

class PagedArticlesResult {
  final List<ArticleDto> items;
  final int totalCount;
  final int pageNumber;
  final int pageSize;
  final int totalPages;
  final bool hasPreviousPage;
  final bool hasNextPage;

  PagedArticlesResult({
    required this.items,
    required this.totalCount,
    required this.pageNumber,
    required this.pageSize,
    required this.totalPages,
    required this.hasPreviousPage,
    required this.hasNextPage,
  });

  factory PagedArticlesResult.fromJson(Map<String, dynamic> json) {
    return PagedArticlesResult(
      items: (json['items'] as List<dynamic>?)
              ?.map((item) => ArticleDto.fromJson(item))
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

class ArticleApiService {
  static const String baseUrl = '${UrlApi}achats/articles';
  static const String _paramPneuBaseUrl = '${UrlApi}achats/param-pneu';

  static Map<String, String> _headers() {
    return {
      'Content-Type': 'application/json',
      if (Constants.getToken() != null) 'Authorization': 'Bearer ${Constants.getToken()}',
    };
  }

  static Future<List<ArticleDto>> getArticles() async {
    try {
      // Use paginated endpoint - backend has max page size of 200
      // Fetch multiple pages to get all articles
      List<ArticleDto> allArticles = [];
      int currentPage = 1;
      const int pageSize = 200; // Backend max is 200
      int? totalPages;
      bool hasMore = true;
      
      while (hasMore) {
        final pagedResult = await getArticlesPaged(page: currentPage, pageSize: pageSize);
        allArticles.addAll(pagedResult.items);
        
        // Use totalPages from the first page
        if (totalPages == null) {
          totalPages = pagedResult.totalPages;
        }
        
        // Check if we have more pages based on current page and total pages
        hasMore = currentPage < totalPages;
        currentPage++;
        
        // Safety limit to prevent infinite loops
        if (currentPage > 100) {
          break;
        }
      }
      
      return allArticles;
    } catch (e) {
      throw Exception('Error fetching articles: $e');
    }
  }

  static Future<PagedArticlesResult> getArticlesPaged({
    int page = 1,
    int pageSize = 50,
  }) async {
    try {
      final queryParams = <String, String>{
        'page': page.toString(),
        'pageSize': pageSize.toString(),
      };

      final uri = Uri.parse(baseUrl).replace(queryParameters: queryParams);

      final response = await http.get(uri, headers: _headers());

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = json.decode(response.body);
        return PagedArticlesResult.fromJson(jsonData);
      } else {
        throw Exception('Failed to load articles: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching articles: $e');
    }
  }

  static Future<ArticleDto> createArticle(ArticleDto dto) async {
    try {
      final jsonBody = json.encode(dto.toJson());
      
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: _headers(),
        body: jsonBody,
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        return ArticleDto.fromJson(json.decode(response.body));
      } else {
        final errorBody = response.body.isNotEmpty
            ? json.decode(response.body)
            : null;
        final errorMessage = errorBody?['error'] ?? 
            errorBody?['message'] ?? 
            'Failed to create article';
        throw Exception('$errorMessage (${response.statusCode})');
      }
    } catch (e) {
      if (e is Exception) {
        rethrow;
      }
      throw Exception('Error creating article: $e');
    }
  }

  static Future<ArticleDto> updateArticle(String reference, ArticleDto dto) async {
    try {
      final jsonBody = json.encode(dto.toJson());
      
      final response = await http.put(
        Uri.parse('$baseUrl/$reference'),
        headers: _headers(),
        body: jsonBody,
      );

      if (response.statusCode == 200) {
        return ArticleDto.fromJson(json.decode(response.body));
      } else {
        final errorBody = response.body.isNotEmpty
            ? json.decode(response.body)
            : null;
        final errorMessage = errorBody?['error'] ?? 
            errorBody?['message'] ?? 
            'Failed to update article';
        throw Exception('$errorMessage (${response.statusCode})');
      }
    } catch (e) {
      if (e is Exception) {
        rethrow;
      }
      throw Exception('Error updating article: $e');
    }
  }

  static Future<void> deleteArticle(String reference) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/$reference'),
        headers: _headers(),
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        return;
      } else {
        final errorBody = response.body.isNotEmpty
            ? json.decode(response.body)
            : null;
        final errorMessage = errorBody?['error'] ?? 
            errorBody?['message'] ?? 
            'Failed to delete article';
        throw Exception('$errorMessage (${response.statusCode})');
      }
    } catch (e) {
      if (e is Exception) {
        rethrow;
      }
      throw Exception('Error deleting article: $e');
    }
  }

  static Future<List<ArticleMinMaxDto>> getArticleMinMax(String reference) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/$reference/minmax'),
        headers: _headers(),
      );

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = json.decode(response.body);
        return jsonList.map((json) => ArticleMinMaxDto.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load article minmax: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching article minmax: $e');
    }
  }

  static Future<void> saveArticleMinMax({
    required String reference,
    required List<ArticleMinMaxDto> items,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/$reference/minmax'),
        headers: _headers(),
        body: json.encode({
          'reference': reference,
          'items': items.map((item) => item.toJson()).toList(),
        }),
      );

      if (response.statusCode != 200 && response.statusCode != 201) {
        final errorBody = response.body.isNotEmpty
            ? json.decode(response.body)
            : null;
        final errorMessage = errorBody?['error'] ?? 'Failed to save ArticleMinMax';
        throw Exception('$errorMessage (${response.statusCode})');
      }
    } catch (e) {
      throw Exception('Error saving ArticleMinMax: $e');
    }
  }

  static Future<void> saveParamPneu({
    required String reference,
    required ParamPneuDto paramPneu,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/$reference/parampneu'),
        headers: _headers(),
        body: json.encode(paramPneu.toJson()),
      );

      if (response.statusCode != 200 && response.statusCode != 201) {
        final errorBody = response.body.isNotEmpty
            ? json.decode(response.body)
            : null;
        final errorMessage = errorBody?['error'] ?? 'Failed to save ParamPneu';
        throw Exception('$errorMessage (${response.statusCode})');
      }
    } catch (e) {
      throw Exception('Error saving ParamPneu: $e');
    }
  }

  static Future<ParamPneuDto?> getParamPneu(String reference) async {
    try {
      final response = await http.get(
        Uri.parse('$_paramPneuBaseUrl/$reference'),
        headers: _headers(),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = json.decode(response.body);
        return ParamPneuDto.fromJson(jsonData);
      }

      if (response.statusCode == 404) {
        return null;
      }

      throw Exception('Failed to load ParamPneu: ${response.statusCode}');
    } catch (e) {
      throw Exception('Error fetching ParamPneu: $e');
    }
  }

  // -------------------------------
  // Article Locations (Emplacements)
  // -------------------------------

  static Future<List<ArticleLocationDto>> getArticleLocations(
      String reference) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/$reference/locations'),
        headers: _headers(),
      );

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = json.decode(response.body);
        return jsonList
            .map((json) => ArticleLocationDto.fromJson(json))
            .toList();
      } else {
        throw Exception(
            'Failed to load article locations: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching article locations: $e');
    }
  }

  static Future<void> saveArticleLocations({
    required String reference,
    required List<ArticleLocationDto> items,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/$reference/locations'),
        headers: _headers(),
        body: json.encode(items.map((item) => item.toJson()).toList()),
      );

      if (response.statusCode != 200 && response.statusCode != 201) {
        final errorBody =
            response.body.isNotEmpty ? json.decode(response.body) : null;
        final errorMessage =
            errorBody?['error'] ?? 'Failed to save ArticleLocations';
        throw Exception('$errorMessage (${response.statusCode})');
      }
    } catch (e) {
      throw Exception('Error saving ArticleLocations: $e');
    }
  }

  // -------------------------------
  // Article Marques (MarqueArticle)
  // -------------------------------

  static Future<List<ArticleMarqueDto>> getArticleMarques(
      String reference) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/$reference/marques'),
        headers: _headers(),
      );

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = json.decode(response.body);
        return jsonList
            .map((json) => ArticleMarqueDto.fromJson(json))
            .toList();
      } else {
        throw Exception(
            'Failed to load article marques: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching article marques: $e');
    }
  }

  static Future<void> saveArticleMarques({
    required String reference,
    required List<ArticleMarqueDto> items,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/$reference/marques'),
        headers: _headers(),
        body: json.encode(items.map((item) => item.toJson()).toList()),
      );

      if (response.statusCode != 200 && response.statusCode != 201) {
        final errorBody =
            response.body.isNotEmpty ? json.decode(response.body) : null;
        final errorMessage =
            errorBody?['error'] ?? 'Failed to save ArticleMarques';
        throw Exception('$errorMessage (${response.statusCode})');
      }
    } catch (e) {
      throw Exception('Error saving ArticleMarques: $e');
    }
  }

  // -------------------------------
  // Article Stock (StockArticle - Read Only)
  // -------------------------------

  static Future<List<ArticleStockDto>> getArticleStock(
      String reference) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/$reference/stock'),
        headers: _headers(),
      );

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = json.decode(response.body);
        return jsonList
            .map((json) => ArticleStockDto.fromJson(json))
            .toList();
      } else {
        throw Exception(
            'Failed to load article stock: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching article stock: $e');
    }
  }

  static Future<List<ArticleFournisseurDto>> getArticleFournisseurs(String reference) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/$reference/fournisseurs'),
        headers: _headers(),
      );

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = json.decode(response.body);
        return jsonList.map((json) => ArticleFournisseurDto.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load article fournisseurs: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching article fournisseurs: $e');
    }
  }

  /// Loads ArticleFournisseur rows for a fournisseur (CT_Num).
  /// GET api/achats/articles/fournisseurs?ctNum=XXXX
  static Future<List<ArticleFournisseurDto>> getArticleFournisseursByCtNum(String ctNum) async {
    try {
      final uri = Uri.parse('$baseUrl/fournisseurs')
          .replace(queryParameters: {'ctNum': ctNum});
      final response = await http.get(uri, headers: _headers());

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = json.decode(response.body);
        return jsonList.map((json) => ArticleFournisseurDto.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load article fournisseurs by ctNum: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching article fournisseurs by ctNum: $e');
    }
  }

  static Future<void> saveArticleFournisseurs({
    required String reference,
    required List<ArticleFournisseurDto> items,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/$reference/fournisseurs'),
        headers: _headers(),
        body: json.encode(items.map((item) => item.toJson()).toList()),
      );

      if (response.statusCode != 200 && response.statusCode != 201) {
        final errorBody = response.body.isNotEmpty
            ? json.decode(response.body)
            : null;
        final errorMessage = errorBody?['error'] ?? 'Failed to save ArticleFournisseurs';
        throw Exception('$errorMessage (${response.statusCode})');
      }
    } catch (e) {
      throw Exception('Error saving ArticleFournisseurs: $e');
    }
  }

  static Future<List<ArticleTaxeDto>> getArticleTaxes(String reference) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/$reference/taxes'),
        headers: _headers(),
      );

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = json.decode(response.body);
        return jsonList.map((json) => ArticleTaxeDto.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load article taxes: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching article taxes: $e');
    }
  }

  static Future<void> saveArticleTaxes({
    required String reference,
    required List<ArticleTaxeDto> items,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/$reference/taxes'),
        headers: _headers(),
        body: json.encode(items.map((item) => item.toJson()).toList()),
      );

      if (response.statusCode != 200 && response.statusCode != 201) {
        final errorBody = response.body.isNotEmpty
            ? json.decode(response.body)
            : null;
        final errorMessage = errorBody?['error'] ?? 'Failed to save ArticleTaxes';
        throw Exception('$errorMessage (${response.statusCode})');
      }
    } catch (e) {
      throw Exception('Error saving ArticleTaxes: $e');
    }
  }
}

class ArticleLocationDto {
  final String refArtic;
  final String codeLoc;
  final String desigLoc;
  final String filiale;

  ArticleLocationDto({
    required this.refArtic,
    required this.codeLoc,
    required this.desigLoc,
    required this.filiale,
  });

  factory ArticleLocationDto.fromJson(Map<String, dynamic> json) {
    return ArticleLocationDto(
      refArtic: json['refArtic'] ?? json['RefArtic'] ?? '',
      codeLoc: json['codeLoc'] ?? json['CodeLoc'] ?? '',
      desigLoc: json['desigLoc'] ?? json['DesigLoc'] ?? '',
      filiale: json['filiale'] ?? json['Filiale'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'refArtic': refArtic,
      'codeLoc': codeLoc,
      'desigLoc': desigLoc,
      'filiale': filiale,
    };
  }
}

class ArticleMarqueDto {
  final int? codeAuto;
  final String refArtic;
  final String code;

  ArticleMarqueDto({
    this.codeAuto,
    required this.refArtic,
    required this.code,
  });

  factory ArticleMarqueDto.fromJson(Map<String, dynamic> json) {
    int? parseCodeAuto(dynamic value) {
      if (value == null) return null;
      if (value is int) return value;
      if (value is String) {
        if (value.isEmpty) return null;
        return int.tryParse(value);
      }
      return null;
    }

    return ArticleMarqueDto(
      codeAuto: parseCodeAuto(json['codeAuto'] ?? json['CodeAuto']),
      refArtic: json['refArtic'] ?? json['RefArtic'] ?? '',
      code: json['code'] ?? json['Code'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (codeAuto != null) 'codeAuto': codeAuto,
      'refArtic': refArtic,
      'code': code,
    };
  }
}

class ArticleStockDto {
  final String refArtic;
  final String codeFilial;
  final double? prixU;
  final double? qteAchat;
  final double? qteConsommee;
  final double? qteEnStock;

  ArticleStockDto({
    required this.refArtic,
    required this.codeFilial,
    this.prixU,
    this.qteAchat,
    this.qteConsommee,
    this.qteEnStock,
  });

  factory ArticleStockDto.fromJson(Map<String, dynamic> json) {
    double? parseDouble(dynamic value) {
      if (value == null) return null;
      if (value is double) return value;
      if (value is int) return value.toDouble();
      if (value is String) {
        if (value.isEmpty) return null;
        return double.tryParse(value);
      }
      return null;
    }

    return ArticleStockDto(
      refArtic: json['refArtic'] ?? json['RefArtic'] ?? '',
      codeFilial: json['codeFilial'] ?? json['CodeFilial'] ?? '',
      prixU: parseDouble(json['prixU'] ?? json['PrixU']),
      qteAchat: parseDouble(json['qteAchat'] ?? json['QteAchat']),
      qteConsommee: parseDouble(json['qteConsommee'] ?? json['QteConsommee']),
      qteEnStock: parseDouble(json['qteEnStock'] ?? json['QteEnStock']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'refArtic': refArtic,
      'codeFilial': codeFilial,
      if (prixU != null) 'prixU': prixU,
      if (qteAchat != null) 'qteAchat': qteAchat,
      if (qteConsommee != null) 'qteConsommee': qteConsommee,
      if (qteEnStock != null) 'qteEnStock': qteEnStock,
    };
  }
}

class ArticleMinMaxDto {
  final String reference;
  final String filiale;
  final double? stkMin;
  final double? stkMax;

  ArticleMinMaxDto({
    required this.reference,
    required this.filiale,
    this.stkMin,
    this.stkMax,
  });

  factory ArticleMinMaxDto.fromJson(Map<String, dynamic> json) {
    double? parseDouble(dynamic value) {
      if (value == null) return null;
      if (value is double) return value;
      if (value is int) return value.toDouble();
      if (value is String) {
        if (value.isEmpty) return null;
        return double.tryParse(value);
      }
      return null;
    }

    return ArticleMinMaxDto(
      reference: json['reference'] ?? json['Reference'] ?? '',
      filiale: json['filiale'] ?? json['Filiale'] ?? '',
      stkMin: parseDouble(json['stkMin'] ?? json['StkMin']),
      stkMax: parseDouble(json['stkMax'] ?? json['StkMax']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'reference': reference,
      'filiale': filiale,
      'stkMin': stkMin,
      'stkMax': stkMax,
    };
  }
}

class ParamPneuDto {
  final String refArtPneu;
  final double? epaissMin;
  final double? epaissMax;

  ParamPneuDto({
    required this.refArtPneu,
    this.epaissMin,
    this.epaissMax,
  });

  factory ParamPneuDto.fromJson(Map<String, dynamic> json) {
    double? parseDouble(dynamic value) {
      if (value == null) return null;
      if (value is double) return value;
      if (value is int) return value.toDouble();
      if (value is num) return value.toDouble();
      if (value is String) {
        if (value.isEmpty) return null;
        return double.tryParse(value);
      }
      return null;
    }

    return ParamPneuDto(
      refArtPneu: json['refArtPneu'] ?? json['RefArtPneu'] ?? '',
      epaissMin: parseDouble(json['epaissMin'] ?? json['EpaissMin']),
      epaissMax: parseDouble(json['epaissMax'] ?? json['EpaissMax']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'refArtPneu': refArtPneu,
      'epaissMin': epaissMin,
      'epaissMax': epaissMax,
    };
  }
}

class ArticleFournisseurDto {
  final String arRef;
  final String ctNum;
  final String? intituleFRS;
  final String? afRefFourniss;
  final double? afPrixAch;
  final double? afRemise;
  final double? tva;
  final String? designationFrs;
  final String? designationArt;

  ArticleFournisseurDto({
    required this.arRef,
    required this.ctNum,
    this.intituleFRS,
    this.afRefFourniss,
    this.afPrixAch,
    this.afRemise,
    this.tva,
    this.designationFrs,
    this.designationArt,
  });

  factory ArticleFournisseurDto.fromJson(Map<String, dynamic> json) {
    // Handle both camelCase (default .NET JSON) and PascalCase
    return ArticleFournisseurDto(
      arRef: json['arRef'] ?? json['ArRef'] ?? json['AR_Ref'] ?? '',
      ctNum: json['ctNum'] ?? json['CtNum'] ?? json['CT_Num'] ?? '',
      intituleFRS: json['intituleFRS'] ?? json['IntituleFRS'],
      afRefFourniss: json['afRefFourniss'] ?? json['AfRefFourniss'] ?? json['AF_RefFourniss'],
      afPrixAch: _parseDouble(json['afPrixAch'] ?? json['AfPrixAch'] ?? json['AF_PrixAch']),
      afRemise: _parseDouble(json['afRemise'] ?? json['AfRemise'] ?? json['AF_Remise']),
      tva: _parseDouble(json['tva'] ?? json['Tva'] ?? json['TVA']),
      designationFrs: json['designationFrs'] ?? json['DesignationFrs'],
      designationArt: json['designationArt'] ?? json['DesignationArt'],
    );
  }

  static double? _parseDouble(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) {
      if (value.isEmpty) return null;
      return double.tryParse(value);
    }
    return null;
  }

  Map<String, dynamic> toJson() {
    return {
      'arRef': arRef,
      'ctNum': ctNum,
      'intituleFRS': intituleFRS,
      'afRefFourniss': afRefFourniss,
      'afPrixAch': afPrixAch,
      'afRemise': afRemise,
      'tva': tva,
      'designationFrs': designationFrs,
      'designationArt': designationArt,
    };
  }
}

class ArticleTaxeDto {
  final String refArticle;
  final String? codeCat;
  final String? codeF;
  final String? cgnum;
  final String? codeS;
  final String? codeTaxe1; // This will store CodeT from FA_Taxe
  final String? codeTaxe2; // This will store CodeT from FA_Taxe
  final String? codeTaxe3; // This will store CodeT from FA_Taxe

  ArticleTaxeDto({
    required this.refArticle,
    this.codeCat,
    this.codeF,
    this.cgnum,
    this.codeS,
    this.codeTaxe1,
    this.codeTaxe2,
    this.codeTaxe3,
  });

  factory ArticleTaxeDto.fromJson(Map<String, dynamic> json) {
    return ArticleTaxeDto(
      refArticle: json['refArticle'] ?? json['RefArticle'] ?? '',
      codeCat: json['codeCat'] ?? json['CodeCat'],
      codeF: json['codeF'] ?? json['CodeF'],
      cgnum: json['cgnum'] ?? json['CGNum'],
      codeS: json['codeS'] ?? json['CodeS'],
      codeTaxe1: json['codeTaxe1'] ?? json['CodeTaxe1'],
      codeTaxe2: json['codeTaxe2'] ?? json['CodeTaxe2'],
      codeTaxe3: json['codeTaxe3'] ?? json['CodeTaxe3'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'refArticle': refArticle,
      'codeCat': codeCat,
      'codeF': codeF,
      'cgnum': cgnum,
      'codeS': codeS,
      'codeTaxe1': codeTaxe1,
      'codeTaxe2': codeTaxe2,
      'codeTaxe3': codeTaxe3,
    };
  }
}

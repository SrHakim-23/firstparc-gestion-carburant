import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

import 'package:First_Parc_Web/src/core/constants/constants.dart';
import 'package:First_Parc_Web/src/core/services/article_api_service.dart';
import 'package:First_Parc_Web/src/core/services/pays_api_service.dart';
import 'package:First_Parc_Web/src/core/services/unite_api_service.dart';
import 'package:First_Parc_Web/src/core/services/categorie_article_api_service.dart';
import 'package:First_Parc_Web/src/core/services/organe_api_service.dart';
import 'package:First_Parc_Web/src/core/services/categorie_reparation_api_service.dart';
import 'package:First_Parc_Web/src/core/services/article_type_api_service.dart';
import 'package:First_Parc_Web/src/core/services/article_sous_famille_api_service.dart';
import 'package:First_Parc_Web/src/core/services/article_sous_sous_famille_api_service.dart';
import 'package:First_Parc_Web/src/core/services/location_api_service.dart';
import 'package:First_Parc_Web/src/core/services/filiale_api_service.dart';
import 'package:First_Parc_Web/src/core/services/marque_pneu_api_service.dart';
import 'package:First_Parc_Web/src/core/services/fournisseur_api_service.dart';
import 'package:First_Parc_Web/src/core/services/cat_compta_api_service.dart';
import 'package:First_Parc_Web/src/core/services/compte_g_api_service.dart';
import 'package:First_Parc_Web/src/core/services/section_api_service.dart';
import 'package:First_Parc_Web/src/core/services/taxe_api_service.dart';
import 'package:First_Parc_Web/src/shared/widgets/gradient_table_card.dart';
import 'package:First_Parc_Web/src/shared/widgets/searchable_dropdown.dart';
import 'package:First_Parc_Web/src/shared/widgets/toggle_list.dart';

const Color _articleAccentStart = Color(0xFF0D47A1);
const Color _articleAccentEnd = Color(0xFF42A5F5);
const Color _articleAccentDeep = Color(0xFF0D47A1);

class ArticlesPage extends StatefulWidget {
  const ArticlesPage({super.key});

  @override
  State<ArticlesPage> createState() => _ArticlesPageState();
}

class _ArticlesPageState extends State<ArticlesPage> {
  final ScrollController _tableScrollController = ScrollController();
  final Set<String> _selectedArticleRefs = {};

  bool _showForm = false;
  bool _showFilters = false;
  bool _isLoading = true;
  String? _loadError;

  // Form section navigation
  String _activeSection = 'Fiche'; 

  // Form controllers
  final _referenceController = TextEditingController();
  final _designationController = TextEditingController();
  final _arDesignationController = TextEditingController();
  final _prixAchatController = TextEditingController();
  final _margeController = TextEditingController();
  final _prixVenteController = TextEditingController();
  final _tvaController = TextEditingController(text: '0.00');
  final _documentationController = TextEditingController();
  final _observationController = TextEditingController();
  final _observation2Controller = TextEditingController();
  final _epaisseurMinController = TextEditingController();
  final _epaisseurMaxController = TextEditingController();
  final _kilometrageTheoriqueController = TextEditingController();

  // Image state
  XFile? _uploadedImage;
  XFile? _cameraImage;
  final ImagePicker _imagePicker = ImagePicker();

  // Dropdown selections
  String? _selectedUniteCode;
  int? _selectedTypeCode; 
  String? _selectedFamilleCode; 
  String? _selectedSousFamilleCode;
  String? _selectedSSFamilleCode;
  String? _selectedOrganeCode;
  String? _selectedCategorieReparationCode;
  String? _selectedPaysCode;

  // Dropdown data lists
  List<UniteDto> _unites = [];
  Map<String, String> _uniteLabels = {};
  List<ArticleTypeDto> _articleTypes = []; 
  List<CategorieArticleDto> _familles = []; 
  Map<String, String> _familleLabels = {};
  List<ArticleSousFamilleDto> _sousFamilles = [];
  List<ArticleSousSousFamilleDto> _ssFamilles = [];
  Map<String, String> _sousFamilleLabels = {};
  Map<String, String> _ssFamilleLabels = {};
  List<OrganeDto> _organes = [];
  List<CategorieReparationDto> _categoriesReparation = [];
  Map<String, String> _categorieReparationLabels = {};
  List<PaysDto> _pays = [];

  bool _achatActif = true;
  bool _venteActif = false;
  bool _serialise = false;
  bool _etatActif = true;
  bool _suiviEnStock = false;
  bool _typeTransport = false;
  bool _typeService = false;
  bool _typeMarchandise = false;

  String? _typeSuivi; 
  String? _natureArticle; 

  // Magasin section state
  List<LocationDto> _locations = [];
  List<FilialeDto> _filiales = [];
  Map<String, String> _filialeLabels = {};
  List<EmplacementMagasinRecord> _selectedEmplacements = [];
  List<FilialeStockRecord> _filialeStocks = [];

  // Marque section state
  List<MarquePneuDto> _marques = [];
  Map<String, String> _marqueCodeToDesignation = {}; 
  Map<String, String> _marqueDesignationToCode = {}; 
  List<MarqueRecord> _selectedMarques = [];

  // Fournisseurs section state
  Map<String, String> _fournisseurCodeToIntitule = {}; 
  Map<String, String> _fournisseurIntituleToCode = {}; 
  List<ArticleFournisseurRecord> _selectedArticleFournisseurs = [];

  // Comptabilité section state
  List<CatComptaDto> _categoriesCompta = [];
  List<CompteGDto> _comptesG = [];
  List<SectionDto> _sections = [];
  List<TaxeDto> _taxes = [];
  ArticleTaxeRecord? _selectedArticleTaxe; 

  // Stock section state 
  List<ArticleStockDto> _articleStockList = [];

  final Map<String, String> _columnFilters = {
    'reference': '',
    'designation': '',
    'typeArticle': '',
    'famille': '',
    'sousFamille': '',
    'ssFamille': '',
    'categorieReparation': '',
    'unite': '',
  };

  late final Map<String, TextEditingController> _columnFilterControllers;

  final List<ArticleRecord> _records = [];

  // Pagination state
  int _currentPage = 1;
  int _pageSize = 25; // Initial page size set to 25
  int _totalCount = 0;
  int _totalPages = 1;
  bool _hasNextPage = false;
  bool _hasPreviousPage = false;

  // Client-side filtering on all loaded records
  List<ArticleRecord> get _filteredRecords {
    return _records.where((ArticleRecord record) {
      return _matchesFilter('reference', record.reference) &&
          _matchesFilter('designation', record.designation) &&
          _matchesFilter('typeArticle', _labelType(record.typeArt)) &&
          _matchesFilter('famille', _labelFamille(record.codeCatArt)) &&
          _matchesFilter('sousFamille', _labelSousFamille(record.codeSFamille)) &&
          _matchesFilter('ssFamille', _labelSsFamille(record.codeSSFamille)) &&
          _matchesFilter('categorieReparation', _labelCategorieReparation(record.codeCategRep)) &&
          _matchesFilter('unite', _labelUnite(record.codeU));
    }).toList();
  }

  bool _matchesFilter(String key, String value) {
    final filter = _columnFilters[key];
    if (filter == null || filter.trim().isEmpty) return true;
    return value.toLowerCase().contains(filter.trim().toLowerCase());
  }

  // Client-side pagination on filtered records
  List<ArticleRecord> get _paginatedRecords {
    final filtered = _filteredRecords;
    _totalCount = filtered.length;
    _totalPages = (_totalCount / _pageSize).ceil();
    if (_totalPages == 0) _totalPages = 1;
    
    // Ensure current page is valid
    if (_currentPage > _totalPages) {
      _currentPage = _totalPages;
    }
    if (_currentPage < 1) {
      _currentPage = 1;
    }
    
    _hasPreviousPage = _currentPage > 1;
    _hasNextPage = _currentPage < _totalPages;
    
    final startIndex = (_currentPage - 1) * _pageSize;
    final endIndex = (startIndex + _pageSize).clamp(0, _totalCount);
    
    return filtered.sublist(
      startIndex.clamp(0, _totalCount),
      endIndex,
    );
  }

  @override
  void initState() {
    super.initState();
    _columnFilterControllers = {
      for (final entry in _columnFilters.entries)
        entry.key: TextEditingController(text: entry.value)
          ..addListener(() {
            setState(() {
              _columnFilters[entry.key] =
                  _columnFilterControllers[entry.key]!.text;
            // Reset to first page when filters change
            _currentPage = 1;
            });
          }),
    };
    // Add listener to reference controller to update section lock state
    _referenceController.addListener(() {
      setState(() {
        // If reference is cleared, switch back to Fiche section
        if (_referenceController.text.trim().isEmpty &&
            _activeSection != 'Fiche') {
          _activeSection = 'Fiche';
        }
      });
    });
    _loadArticles();
    _loadUnites();
    _loadArticleTypes();
    _loadFamilles();
    _loadAllSousFamilles();
    _loadAllSsFamilles();
    _loadOrganes();
    _loadCategoriesReparation();
    _loadPays();
    _loadLocations();
    _loadFiliales();
    _loadMarques();
    _loadAllFournisseurCodes(); 
    _loadCategoriesCompta();
    _loadComptesG();
    _loadSections();
    _loadTaxes();
  }

  Future<void> _loadAllFournisseurCodes() async {
    try {
      final fournisseurs = await FournisseurApiService.getAllFournisseurs();

      setState(() {
        _fournisseurCodeToIntitule = {
          for (final f in fournisseurs)
            if (f.code.isNotEmpty && f.intitule.isNotEmpty) f.code: f.intitule,
        };
        _fournisseurIntituleToCode = {
          for (final f in fournisseurs)
            if (f.intitule.isNotEmpty && f.code.isNotEmpty) f.intitule: f.code,
        };
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors du chargement des fournisseurs: $e'),
            backgroundColor: Colors.orange,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  Future<void> _loadArticleFournisseurs(String reference) async {
    if (reference.trim().isEmpty) {
      // Clear fournisseurs for new/empty articles
      setState(() {
        for (final fournisseur in _selectedArticleFournisseurs) {
          fournisseur.refFournissController.dispose();
          fournisseur.designationFrsController.dispose();
          fournisseur.prixAchatController.dispose();
          fournisseur.remiseController.dispose();
          fournisseur.tvaController.dispose();
        }
        _selectedArticleFournisseurs.clear();
      });
      return;
    }

    try {
      final fournisseurs = await ArticleApiService.getArticleFournisseurs(
        reference,
      );

      // Always clear existing and load fresh data from database
      setState(() {
        // Dispose existing controllers
        for (final fournisseur in _selectedArticleFournisseurs) {
          fournisseur.refFournissController.dispose();
          fournisseur.designationFrsController.dispose();
          fournisseur.prixAchatController.dispose();
          fournisseur.remiseController.dispose();
          fournisseur.tvaController.dispose();
        }
        
        _selectedArticleFournisseurs.clear();
        
        for (final f in fournisseurs) {
          _selectedArticleFournisseurs.add(
            ArticleFournisseurRecord(
              codeFRS: f.ctNum.isNotEmpty ? f.ctNum : null,
              intituleFRS: f.intituleFRS,
              refFournissController: TextEditingController(
                text: f.afRefFourniss ?? '',
              ),
              designationFrsController: TextEditingController(
                text: f.designationFrs ?? '',
              ),
              prixAchatController: TextEditingController(
                text: f.afPrixAch?.toString() ?? '',
              ),
              remiseController: TextEditingController(
                text: f.afRemise?.toString() ?? '',
              ),
              tvaController: TextEditingController(
                text: f.tva?.toString() ?? '',
              ),
            ),
          );
        }
      });
    } catch (e) {
      debugPrint('Error loading article fournisseurs: $e');
    }
  }

  Future<void> _loadArticleMagasin(String reference) async {
    if (reference.trim().isEmpty) {
      return;
    }

    try {
      // Clear existing filiale stocks before loading new data
      for (final stock in _filialeStocks) {
        stock.stockMinController.dispose();
        stock.stockMaxController.dispose();
      }
      
      final minMaxList = await ArticleApiService.getArticleMinMax(reference);

      final existingStocks = <FilialeStockRecord>[];
      for (final minMax in minMaxList) {
        if (minMax.filiale.isNotEmpty) {
          existingStocks.add(
            FilialeStockRecord(
              codeFilial: minMax.filiale,
              stockMinController: TextEditingController(
                text: minMax.stkMin?.toString() ?? '',
              ),
              stockMaxController: TextEditingController(
                text: minMax.stkMax?.toString() ?? '',
              ),
            ),
          );
        }
      }

      setState(() {
        _filialeStocks = existingStocks;
      });
    } catch (e) {
      if (mounted) {
        debugPrint('Error loading article magasin for reference $reference: $e');
      }
    }
  }

  Future<void> _loadArticleEmplacements(String reference) async {
    if (reference.trim().isEmpty) {
      return;
    }

    try {
      final emplacementList =
          await ArticleApiService.getArticleLocations(reference);

      final existingEmplacements = <EmplacementMagasinRecord>[];
      for (final loc in emplacementList) {
        if (loc.codeLoc.isNotEmpty) {
          existingEmplacements.add(
            EmplacementMagasinRecord(
              codeLocation: loc.codeLoc,
              designationLocation: loc.desigLoc,
              codeFilial: loc.filiale,
            ),
          );
        }
      }

      setState(() {
        _selectedEmplacements = existingEmplacements;
      });
    } catch (e) {
      if (mounted) {
        debugPrint(
            'Error loading article emplacements for reference $reference: $e');
      }
    }
  }

  Future<void> _loadArticleMarques(String reference) async {
    if (reference.trim().isEmpty) {
      return;
    }

    try {
      final marqueList =
          await ArticleApiService.getArticleMarques(reference);

      final existingMarques = <MarqueRecord>[];
      for (final m in marqueList) {
        if (m.code.isNotEmpty) {
          final designation = _marqueCodeToDesignation[m.code];
          existingMarques.add(
            MarqueRecord(
              codeMarque: m.code,
              designationMarque: designation,
            ),
          );
        }
      }

      setState(() {
        _selectedMarques = existingMarques;
      });
    } catch (e) {
      if (mounted) {
        debugPrint(
            'Error loading article marques for reference $reference: $e');
      }
    }
  }

  Future<void> _loadArticleStock(String reference) async {
    if (reference.trim().isEmpty) {
      return;
    }

    try {
      final stockList = await ArticleApiService.getArticleStock(reference);

      setState(() {
        _articleStockList = stockList;
      });
    } catch (e) {
      if (mounted) {
        debugPrint(
            'Error loading article stock for reference $reference: $e');
      }
      setState(() {
        _articleStockList = [];
      });
    }
  }

  Future<void> _loadParamPneu(String reference) async {
    if (reference.trim().isEmpty) return;

    try {
      final param = await ArticleApiService.getParamPneu(reference);
      if (!mounted) return;
      setState(() {
        _epaisseurMinController.text = param?.epaissMin?.toString() ?? '';
        _epaisseurMaxController.text = param?.epaissMax?.toString() ?? '';
      });
    } catch (e) {
      if (mounted) {
        debugPrint('Error loading ParamPneu for reference $reference: $e');
      }
      if (!mounted) return;
      setState(() {
        _epaisseurMinController.text = '';
        _epaisseurMaxController.text = '';
      });
    }
  }

  Future<void> _loadArticles() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });

    try {
      final allArticles = await ArticleApiService.getArticles();
      
      setState(() {
        _records
          ..clear()
          ..addAll(allArticles.map(ArticleRecord.fromDto));
        _currentPage = 1;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _loadError = e.toString();
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors du chargement des articles: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _goToPage(int page) {
    final _ = _paginatedRecords;
    if (page >= 1 && page <= _totalPages && page != _currentPage) {
      setState(() {
        _currentPage = page;
      });
    }
  }

  void _changePageSize(int newPageSize) {
    setState(() {
      _pageSize = newPageSize;
      _currentPage = 1;
    });
  }

  Future<void> _loadUnites() async {
    try {
      final unites = await UniteApiService.getUnites();
      setState(() {
        _unites = unites;
        _uniteLabels = {for (final u in unites) u.code: u.designation};
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors du chargement des unités: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _loadArticleTypes() async {
    try {
      final articleTypes = await ArticleTypeApiService.getArticleTypes();
      setState(() {
        _articleTypes = articleTypes;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Erreur lors du chargement des types d\'articles: $e',
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _loadFamilles() async {
    try {
      final familles = await CategorieArticleApiService.getCategoriesArticles();
      setState(() {
        _familles = familles;
        _familleLabels = {for (final f in familles) f.code: f.designation};
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors du chargement des familles: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _loadOrganes() async {
    try {
      final organes = await OrganeApiService.getOrganes();
      setState(() {
        _organes = organes;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors du chargement des organes: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _loadCategoriesReparation() async {
    try {
      final categories =
          await CategorieReparationApiService.getCategoriesReparation();
      setState(() {
        _categoriesReparation = categories;
        _categorieReparationLabels = {
          for (final c in categories) c.code: c.designation,
        };
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Erreur lors du chargement des catégories de réparation: $e',
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _loadPays() async {
    try {
      final pays = await PaysApiService.getPays();
      setState(() {
        _pays = pays;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors du chargement des pays: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _loadSousFamilles(String codeFamille) async {
    try {
      final sousFamilles =
          await ArticleSousFamilleApiService.getArticleSousFamilles(
            codeFamille: codeFamille,
          );
      setState(() {
        _sousFamilles = sousFamilles;
        _sousFamilleLabels.addAll({
          for (final s in sousFamilles) s.code: s.designation,
        });
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors du chargement des sous familles: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _loadSSFamilles(
    String codeFamille,
    String codeSousFamille,
  ) async {
    try {
      final ssFamilles =
          await ArticleSousSousFamilleApiService.getArticleSousSousFamilles(
            codeFamille: codeFamille,
            codeSousFamille: codeSousFamille,
          );
      setState(() {
        _ssFamilles = ssFamilles;
        _ssFamilleLabels.addAll({
          for (final s in ssFamilles) s.code: s.designation,
        });
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors du chargement des SS familles: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _loadAllSousFamilles() async {
    try {
      final sousFamilles =
          await ArticleSousFamilleApiService.getArticleSousFamilles();
      setState(() {
        _sousFamilleLabels.addAll({
          for (final s in sousFamilles) s.code: s.designation,
        });
      });
    } catch (_) {
     
    }
  }

  Future<void> _loadAllSsFamilles() async {
    try {
      final ssFamilles =
          await ArticleSousSousFamilleApiService.getArticleSousSousFamilles();
      setState(() {
        _ssFamilleLabels.addAll({
          for (final s in ssFamilles) s.code: s.designation,
        });
      });
    } catch (_) {
    }
  }

  Future<void> _loadLocations() async {
    try {
      final locations = await LocationApiService.getLocations();
      setState(() {
        _locations = locations;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors du chargement des emplacements: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _loadFiliales() async {
    try {
      final filiales = await FilialeApiService.getFiliales();
      setState(() {
        _filiales = filiales;
        _filialeLabels = {for (final f in filiales) f.code: f.designation};
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors du chargement des filiales: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _loadMarques() async {
    try {
      final marques = await MarquePneuApiService.getMarquesPneu();
      setState(() {
        _marques = marques;
        _marqueCodeToDesignation = {
          for (final m in marques)
            if (m.code.isNotEmpty && m.designation.isNotEmpty)
              m.code: m.designation,
        };
        _marqueDesignationToCode = {
          for (final m in marques)
            if (m.designation.isNotEmpty && m.code.isNotEmpty)
              m.designation: m.code,
        };
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors du chargement des marques: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _loadCategoriesCompta() async {
    try {
      final categories = await CatComptaApiService.getCatComptas();
      setState(() {
        _categoriesCompta = categories;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors du chargement des catégories comptables: $e'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    }
  }

  Future<void> _loadComptesG() async {
    try {
      final comptes = await CompteGApiService.getComptesG();
      setState(() {
        _comptesG = comptes;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors du chargement des comptes G: $e'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    }
  }

  Future<void> _loadSections() async {
    try {
      final sections = await SectionApiService.getSections();
      setState(() {
        _sections = sections;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors du chargement des sections: $e'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    }
  }

  Future<void> _loadTaxes() async {
    try {
      final taxes = await TaxeApiService.getTaxes();
      setState(() {
        _taxes = taxes;
      });
      if (taxes.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Aucune taxe trouvée dans la base de données'),
              backgroundColor: Colors.orange,
              duration: Duration(seconds: 3),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors du chargement des taxes: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    }
  }

  Future<void> _loadArticleTaxes(String reference) async {
    if (reference.trim().isEmpty) {
      return;
    }

    try {
      final taxes = await ArticleApiService.getArticleTaxes(reference);

      if (taxes.isNotEmpty && _selectedArticleTaxe == null) {
        final t = taxes.first;
        setState(() {
          _selectedArticleTaxe = ArticleTaxeRecord(
            codeCat: t.codeCat,
            codeF: t.codeF,
            cgnum: t.cgnum,
            codeS: t.codeS,
            codeTaxe1: t.codeTaxe1, 
            codeTaxe2: t.codeTaxe2,
            codeTaxe3: t.codeTaxe3, 
          );
        });
      }
    } catch (e) {
    }
  }

  @override
  void dispose() {
    _tableScrollController.dispose();
    for (final controller in _columnFilterControllers.values) {
      controller.dispose();
    }
    _referenceController.dispose();
    _designationController.dispose();
    _arDesignationController.dispose();
    _prixAchatController.dispose();
    _margeController.dispose();
    _prixVenteController.dispose();
    _tvaController.dispose();
    _documentationController.dispose();
    _observationController.dispose();
    _observation2Controller.dispose();
    _epaisseurMinController.dispose();
    _epaisseurMaxController.dispose();
    _kilometrageTheoriqueController.dispose();
    for (final fournisseur in _selectedArticleFournisseurs) {
      fournisseur.refFournissController.dispose();
      fournisseur.designationFrsController.dispose();
      fournisseur.prixAchatController.dispose();
      fournisseur.remiseController.dispose();
      fournisseur.tvaController.dispose();
    }
    for (final stock in _filialeStocks) {
      stock.stockMinController.dispose();
      stock.stockMaxController.dispose();
    }
    super.dispose();
  }

  InputDecoration _formFieldDecoration({Widget? suffixIcon}) {
    return InputDecoration(
      filled: true,
      fillColor: Colors.white,
      suffixIcon: suffixIcon,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: primaryColor, width: 1.4),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.of(context).size.width < 1000) {
      return Container(
        color: const Color(0xFFF7F8FC),
        child: _buildMobileLayout(context),
      );
    }
    return Container(
      color: const Color(0xFFF7F8FC),
      alignment: Alignment.topCenter,
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1400),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildHeader(context),
              if (_isLoading) ...[
                const SizedBox(height: 10),
                const LinearProgressIndicator(minHeight: 4),
              ],
              if (_loadError != null) ...[
                const SizedBox(height: 10),
                Text(_loadError!, style: const TextStyle(color: Colors.red)),
              ],
              const SizedBox(height: 20),
              if (_showForm) ...[
                _buildArticleForm(context),
                const SizedBox(height: 20),
              ],
              _buildTable(context),
              const SizedBox(height: 12),
              _buildPaginationControls(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMobileLayout(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async {
        await _loadArticles();
      },
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _buildHeader(context),
                if (_isLoading) ...[
                  const SizedBox(height: 10),
                  const LinearProgressIndicator(minHeight: 4),
                ],
                if (_loadError != null) ...[
                  const SizedBox(height: 10),
                  Text(_loadError!, style: const TextStyle(color: Colors.red)),
                ],
                if (_showFilters) ...[
                  const SizedBox(height: 16),
                  _buildMobileFilters(),
                ],
              ]),
            ),
          ),
          if (_filteredRecords.isNotEmpty)
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate((context, index) {
                  final record = _filteredRecords[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: ToggleListItem(
                      key: ValueKey(record.reference),
                      headerDecoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.5),
                            spreadRadius: 2,
                            blurRadius: 5,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      expandedHeaderDecoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [_articleAccentStart, _articleAccentEnd],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(10),
                        ),
                      ),
                      title: Padding(
                        padding: const EdgeInsets.all(10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment:
                                  CrossAxisAlignment.center,
                              children: [
                                Text(
                                  'Ref: ${record.reference}',
                                  style: Theme.of(
                                    context,
                                  ).textTheme.titleMedium!.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: _articleAccentDeep,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                _buildStockTrackingIndicator(record.suiviEnStock ?? false),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    _labelFamille(record.codeCatArt).isEmpty 
                                        ? '-' 
                                        : _labelFamille(record.codeCatArt),
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodyMedium!.copyWith(
                                      color: Colors.grey[600],
                                      fontWeight: FontWeight.w600,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              record.designation,
                              style: Theme.of(
                                context,
                              ).textTheme.bodyMedium!.copyWith(
                                color: Colors.grey[800],
                                fontWeight: FontWeight.w600,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      expandedTitle: Padding(
                        padding: const EdgeInsets.all(10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment:
                                  CrossAxisAlignment.center,
                              children: [
                                Text(
                                  'Ref: ${record.reference}',
                                  style: Theme.of(
                                    context,
                                  ).textTheme.titleMedium!.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                _buildStockTrackingIndicator(record.suiviEnStock ?? false, isExpanded: true),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    _labelFamille(record.codeCatArt).isEmpty 
                                        ? '-' 
                                        : _labelFamille(record.codeCatArt),
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodyMedium!.copyWith(
                                      color: Colors.white.withOpacity(0.9),
                                      fontWeight: FontWeight.w600,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              record.designation,
                              style: Theme.of(
                                context,
                              ).textTheme.bodyMedium!.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      trailing: const Padding(
                        padding: EdgeInsets.all(10),
                        child: Icon(Icons.expand_more, color: Colors.grey),
                      ),
                      content: Container(
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: _articleAccentDeep,
                            width: 2,
                          ),
                          borderRadius: const BorderRadius.vertical(
                            bottom: Radius.circular(10),
                          ),
                          color: Colors.transparent,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(10),
                              child: Column(
                                children: [
                                  _buildMobileDetailRow(
                                    'Suivi Stock',
                                    record.suiviEnStock == true ? 'Oui' : 'Non',
                                  ),
                                  _buildMobileDetailRow(
                                    'Type',
                                    _labelType(record.typeArt),
                                  ),
                                  _buildMobileDetailRow(
                                    'P.Achat HT',
                                    record.prixHtArt?.toStringAsFixed(3) ?? '-',
                                  ),
                                  _buildMobileDetailRow(
                                    'P.Vente',
                                    record.prixVente?.toStringAsFixed(3) ?? '-',
                                  ),
                                  _buildMobileDetailRow(
                                    'TVA',
                                    record.tvaArt?.toString() ?? '-',
                                  ),
                                  _buildMobileDetailRow(
                                    'Stock Min',
                                    record.stockMinArt?.toString() ?? '-',
                                  ),
                                  _buildMobileDetailRow(
                                    'Observations',
                                    record.observationsArt ?? '-',
                                  ),
                                  _buildMobileDetailRow(
                                    'Achat',
                                    record.achat == true ? 'Oui' : 'Non',
                                  ),
                                  _buildMobileDetailRow(
                                    'Vente',
                                    record.vente == true ? 'Oui' : 'Non',
                                  ),
                                ],
                              ),
                            ),
                            const Divider(
                              color: _articleAccentDeep,
                              height: 2,
                              thickness: 2,
                            ),
                            OverflowBar(
                              alignment: MainAxisAlignment.spaceAround,
                              children: [
                                TextButton.icon(
                                  onPressed: () async {
                                    setState(() {
                                      _selectedArticleRefs.clear();
                                      _selectedArticleRefs.add(
                                        record.reference,
                                      );
                                      _activeSection = 'Fiche';
                                    });
                                    _populateFormFromRecord(record);
                                    _showMobileFormDialog(context);
                                  },
                                  icon: const Icon(
                                    Icons.edit_outlined,
                                    color: Colors.green,
                                  ),
                                  label: const Text(
                                    'Modifier',
                                    style: TextStyle(color: Colors.green),
                                  ),
                                ),
                                TextButton.icon(
                                  onPressed: () {
                                    setState(() {
                                      _selectedArticleRefs.clear();
                                      _selectedArticleRefs.add(
                                        record.reference,
                                      );
                                    });
                                    _deleteSelectedArticles();
                                  },
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    color: Colors.red,
                                  ),
                                  label: const Text(
                                    'Supprimer',
                                    style: TextStyle(color: Colors.red),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }, childCount: _filteredRecords.length),
              ),
            ),
        ],
      ),
    );
  }


  Widget _buildStockTrackingIndicator(bool isTracked, {bool isExpanded = false}) {
    return Container(
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        color: isTracked
            ? Colors.green.withOpacity(isExpanded ? 0.25 : 0.15)
            : Colors.red.withOpacity(isExpanded ? 0.25 : 0.15),
        shape: BoxShape.circle,
        border: Border.all(
          color: isTracked
              ? Colors.green.withOpacity(isExpanded ? 0.6 : 0.5)
              : Colors.red.withOpacity(isExpanded ? 0.6 : 0.5),
          width: 1.2,
        ),
      ),
      child: Icon(
        isTracked ? Icons.inventory_2 : Icons.inventory_2_outlined,
        size: 12,
        color: isTracked 
            ? (isExpanded ? Colors.white : Colors.green[700])
            : (isExpanded ? Colors.white : Colors.red[700]),
      ),
    );
  }

  Widget _buildMobileDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label :',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Color(0xFF374151),
                fontSize: 14,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(color: Color(0xFF4B5563), fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  void _showMobileFormDialog(BuildContext context) {
    showDialog(
      context: context,
      builder:
          (context) => Dialog.fullscreen(
            child: Scaffold(
              appBar: AppBar(
                title: const Text('Article'),
                leading: IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                actions: [
                  TextButton(
                    onPressed: () {
                      _handleSubmitArticle();
                      Navigator.of(context).pop();
                    },
                    child: const Text(
                      'Valider',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ],
                backgroundColor: _articleAccentDeep,
                foregroundColor: Colors.white,
              ),
              body: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    ExpansionTile(
                      title: const Text(
                        'Identification',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      initiallyExpanded: true,
                      children: [_buildFicheSection()],
                    ),
                    ExpansionTile(
                      title: const Text(
                        'Magasin',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      children: [_buildMagasinSection()],
                    ),
                    ExpansionTile(
                      title: const Text(
                        'Marque et Param Pneu',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      children: [_buildMarqueSection()],
                    ),
                    ExpansionTile(
                      title: const Text(
                        'Stock',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      children: [_buildStockSection()],
                    ),
                    ExpansionTile(
                      title: const Text(
                        'Fournisseurs',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      children: [_buildFournisseursSection()],
                    ),
                    ExpansionTile(
                      title: const Text(
                        'Comptabilité',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      children: [_buildComptabiliteSection()],
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          side: const BorderSide(color: Colors.grey),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Annuler',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final bool isMobile = MediaQuery.of(context).size.width < 1000;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [_articleAccentStart, _articleAccentEnd],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: _articleAccentDeep.withOpacity(0.18),
            blurRadius: 28,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: isMobile
          ? Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Articles',
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall
                                ?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Gestion de la structure des articles',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  color: Colors.white.withOpacity(0.9),
                                ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _buildMobileHeaderActions(context),
              ],
            )
          : Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Articles',
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Gestion de la structure des articles',
                        style: Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.copyWith(
                              color: Colors.white.withOpacity(0.9),
                            ),
                      ),
                    ],
                  ),
                ),
                FilledButton.icon(
                  onPressed: () {
                    setState(() {
                      if (!_showForm) {
                        _resetForm(); // Reset form including taxes table
                        _showForm = true;
                        _activeSection = 'Fiche';
                      } else {
                        _showForm = false;
                      }
                    });
                  },
                  icon: const Icon(Icons.add_circle_outline),
                  label: Text(
                    _showForm ? 'Fermer le formulaire' : 'Nouvel article',
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: _articleAccentDeep,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildMobileHeaderActions(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton.icon(
          onPressed: () {
            _resetForm(); // Reset form including taxes table
            _showMobileFormDialog(context);
          },
          icon: const Icon(Icons.add_circle_outline),
          label: const Text('Nouveau'),
          style: FilledButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: _articleAccentDeep,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
        const SizedBox(height: 12),
        ElevatedButton.icon(
          onPressed: () {
            setState(() {
              _showFilters = !_showFilters;
            });
          },
          icon: const Icon(Icons.filter_alt),
          label: const Text('Filtrer'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.white.withOpacity(0.2),
            foregroundColor: Colors.white,
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: const BorderSide(color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildArticleForm(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [_articleAccentStart, _articleAccentEnd],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: _articleAccentDeep.withOpacity(0.18),
            blurRadius: 24,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFF7F9FF),
          borderRadius: BorderRadius.circular(12),
        ),
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildSectionNavigation(),
            const SizedBox(height: 20),
            _buildSectionContent(),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton.icon(
                  onPressed: () {
                    setState(() {
                      _showForm = false;
                    });
                  },
                  icon: const Icon(Icons.close),
                  label: const Text('Annuler'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 14,
                    ),
                    side: BorderSide(color: Colors.grey[400]!),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                FilledButton.icon(
                  onPressed: _handleSubmitArticle,
                  icon: const Icon(Icons.check_circle_outline),
                  label: const Text('Valider'),
                  style: FilledButton.styleFrom(
                    backgroundColor: _articleAccentDeep,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 14,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionNavigation() {
    final sections = [
      {'key': 'Fiche', 'label': 'Identification*'},
      {'key': 'Magasin', 'label': 'Magasin*'},
      {'key': 'Marque', 'label': 'Marque et Param Pneu'},
      {'key': 'Stock', 'label': 'Stock'},
      {'key': 'Fournisseurs', 'label': 'Fournisseurs'},
      {'key': 'Comptabilite', 'label': 'Comptabilité'},
    ];

    final hasReference = _referenceController.text.trim().isNotEmpty;
    final isFicheSection = _activeSection == 'Fiche';

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        child: Row(
          children:
              sections.map((section) {
                final isActive = _activeSection == section['key'];
                final isLocked = section['key'] != 'Fiche' && !hasReference;

                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: InkWell(
                    onTap:
                        isLocked
                            ? null
                            : () {
                              setState(() {
                                _activeSection = section['key']!;
                              });
                            },
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color:
                            isActive ? _articleAccentDeep : Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                        border:
                            isLocked
                                ? Border.all(color: Colors.grey[300]!, width: 1)
                                : null,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (isLocked)
                            Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: Icon(
                                Icons.lock_outline,
                                size: 14,
                                color: Colors.grey[500],
                              ),
                            ),
                          Text(
                            section['label']!,
                            style: TextStyle(
                              fontWeight:
                                  isActive ? FontWeight.w600 : FontWeight.w500,
                              fontSize: 13,
                              color:
                                  isLocked
                                      ? Colors.grey[400]
                                      : (isActive
                                          ? Colors.white
                                          : _articleAccentDeep),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
        ),
      ),
    );
  }

  Widget _buildSectionContent() {
    final hasReference = _referenceController.text.trim().isNotEmpty;

    if (_activeSection != 'Fiche' && !hasReference) {
      return _buildLockedSectionMessage();
    }

    switch (_activeSection) {
      case 'Fiche':
        return _buildFicheSection();
      case 'Magasin':
        return _buildMagasinSection();
      case 'Marque':
        return _buildMarqueSection();
      case 'Stock':
        return _buildStockSection();
      case 'Fournisseurs':
        return _buildFournisseursSection();
      case 'Comptabilite':
        return _buildComptabiliteSection();
      default:
        return _buildFicheSection();
    }
  }

  Widget _buildLockedSectionMessage() {
    return Container(
      padding: const EdgeInsets.all(40),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.lock_outline, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'Section verrouillée',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 18,
                color: _articleAccentDeep,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Veuillez d\'abord saisir une Référence dans la section Fiche pour accéder aux autres sections.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[600], fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFicheSection() {
    final isMobile = MediaQuery.of(context).size.width < 1000;
    final labelStyle = TextStyle(
      fontWeight: FontWeight.w600,
      color: _articleAccentDeep,
    );

    Widget buildField(String label, Widget child) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (label.isNotEmpty)
            Text(
              label,
              style: labelStyle.copyWith(fontSize: 11, letterSpacing: .2),
            ),
          if (label.isNotEmpty) const SizedBox(height: 4),
          child,
        ],
      );
    }

    const double sectionGap = 12;
    const double rowGap = 8;
    const double columnGap = 12;

    final leftColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Row(
                children: [
                  Checkbox(
                    value: _achatActif,
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _achatActif = value);
                      }
                    },
                  ),
                  Text('Achat', style: labelStyle.copyWith(fontSize: 11)),
                ],
              ),
            ),
            Expanded(
              child: Row(
                children: [
                  Checkbox(
                    value: _venteActif,
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _venteActif = value);
                      }
                    },
                  ),
                  Text('Vente', style: labelStyle.copyWith(fontSize: 11)),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: rowGap),
        buildField(
          '',
          TextFormField(
            controller: _referenceController,
            decoration: _formFieldDecoration().copyWith(
              labelText: 'Référence *',
            ),
            onChanged: (value) {
              setState(() {
                if (value.trim().isEmpty && _activeSection != 'Fiche') {
                  _activeSection = 'Fiche';
                }
              });
            },
          ),
        ),
        const SizedBox(height: rowGap),
        buildField(
          '',
          TextFormField(
            controller: _designationController,
            decoration: _formFieldDecoration().copyWith(
              labelText: 'Désignation *',
            ),
          ),
        ),
        const SizedBox(height: rowGap),
        buildField(
          '',
          TextFormField(
            controller: _arDesignationController,
            decoration: _formFieldDecoration().copyWith(
              labelText: 'AR Désignation',
            ),
          ),
        ),
        const SizedBox(height: rowGap),
        buildField(
          '',
          SearchableDropdown<String?>(
            value: _selectedUniteCode,
            options: [
              const DropdownOption(value: null, label: ''),
              ..._unites.map(
                (unite) =>
                    DropdownOption(value: unite.code, label: unite.designation),
              ),
            ],
            decoration: _formFieldDecoration().copyWith(labelText: 'Unité *'),
            searchHint: 'Rechercher une unité...',
            onChanged: (value) {
              setState(() => _selectedUniteCode = value);
            },
          ),
        ),
        const SizedBox(height: rowGap),
        buildField(
          '',
          SearchableDropdown<int?>(
            value: _selectedTypeCode,
            options: [
              const DropdownOption(value: null, label: ''),
              ..._articleTypes.map(
                (type) =>
                    DropdownOption(value: type.code, label: type.designation),
              ),
            ],
            decoration: _formFieldDecoration().copyWith(labelText: 'Type *'),
            searchHint: 'Rechercher un type...',
            onChanged: (value) {
              setState(() => _selectedTypeCode = value);
            },
          ),
        ),
        const SizedBox(height: rowGap),
        buildField(
          '',
          SearchableDropdown<String?>(
            value: _selectedFamilleCode,
            options: [
              const DropdownOption(value: null, label: ''),
              ..._familles.map(
                (famille) => DropdownOption(
                  value: famille.code,
                  label: famille.designation,
                ),
              ),
            ],
            decoration: _formFieldDecoration().copyWith(labelText: 'Famille *'),
            searchHint: 'Rechercher une famille...',
            onChanged: (value) {
              setState(() {
                _selectedFamilleCode = value;
                _selectedSousFamilleCode =
                    null; 
                _selectedSSFamilleCode =
                    null; 
              });
              if (value != null && value.isNotEmpty) {
                _loadSousFamilles(value);
              } else {
                setState(() {
                  _sousFamilles = [];
                  _ssFamilles = [];
                });
              }
            },
          ),
        ),
        const SizedBox(height: rowGap),
        buildField(
          '',
          SearchableDropdown<String?>(
            value: _selectedSousFamilleCode,
            options: [
              const DropdownOption(value: null, label: ''),
              ..._sousFamilles.map(
                (sousFamille) => DropdownOption(
                  value: sousFamille.code,
                  label: sousFamille.designation,
                ),
              ),
            ],
            decoration: _formFieldDecoration().copyWith(
              labelText: 'Sous famille',
            ),
            searchHint: 'Rechercher une sous famille...',
            onChanged: (value) {
              setState(() {
                _selectedSousFamilleCode = value;
                _selectedSSFamilleCode =
                    null; 
              });
              if (value != null &&
                  value.isNotEmpty &&
                  _selectedFamilleCode != null) {
                _loadSSFamilles(_selectedFamilleCode!, value);
              } else {
                setState(() {
                  _ssFamilles = [];
                });
              }
            },
          ),
        ),
        const SizedBox(height: rowGap),
        buildField(
          '',
          SearchableDropdown<String?>(
            value: _selectedSSFamilleCode,
            options: [
              const DropdownOption(value: null, label: ''),
              ..._ssFamilles.map(
                (ssFamille) => DropdownOption(
                  value: ssFamille.code,
                  label: ssFamille.designation,
                ),
              ),
            ],
            decoration: _formFieldDecoration().copyWith(
              labelText: 'SS Famille',
            ),
            searchHint: 'Rechercher une SS famille...',
            onChanged: (value) {
              setState(() => _selectedSSFamilleCode = value);
            },
          ),
        ),
        const SizedBox(height: rowGap),
        buildField(
          '',
          SearchableDropdown<String?>(
            value: _selectedOrganeCode,
            options: [
              const DropdownOption(value: null, label: ''),
              ..._organes.map(
                (organe) => DropdownOption(
                  value: organe.code,
                  label: organe.designation,
                ),
              ),
            ],
            decoration: _formFieldDecoration().copyWith(labelText: 'Organe'),
            searchHint: 'Rechercher un organe...',
            onChanged: (value) {
              setState(() => _selectedOrganeCode = value);
            },
          ),
        ),
        const SizedBox(height: rowGap),
        buildField(
          '',
          SearchableDropdown<String?>(
            value: _selectedCategorieReparationCode,
            options: [
              const DropdownOption(value: null, label: ''),
              ..._categoriesReparation.map(
                (categorie) => DropdownOption(
                  value: categorie.code,
                  label: categorie.designation,
                ),
              ),
            ],
            decoration: _formFieldDecoration().copyWith(
              labelText: 'Catégorie réparation',
            ),
            searchHint: 'Rechercher une catégorie de réparation...',
            onChanged: (value) {
              setState(() => _selectedCategorieReparationCode = value);
            },
          ),
        ),
        const SizedBox(height: rowGap),
        buildField(
          '',
          SearchableDropdown<String?>(
            value: _selectedPaysCode,
            options: [
              const DropdownOption(value: null, label: ''),
              ..._pays.map(
                (pays) =>
                    DropdownOption(value: pays.code, label: pays.designation),
              ),
            ],
            decoration: _formFieldDecoration().copyWith(labelText: 'Pays'),
            searchHint: 'Rechercher un pays...',
            onChanged: (value) {
              setState(() => _selectedPaysCode = value);
            },
          ),
        ),
        const SizedBox(height: rowGap),
        Row(
          children: [
            Expanded(
              child: buildField(
                '',
                TextFormField(
                  controller: _tvaController,
                  decoration: _formFieldDecoration().copyWith(
                    labelText: 'T.V.A',
                  ),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: rowGap),
        Row(
          children: [
            Expanded(
              child: Row(
                children: [
                  Checkbox(
                    value: _serialise,
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _serialise = value);
                      }
                    },
                  ),
                  Text('Sérialisé', style: labelStyle.copyWith(fontSize: 11)),
                ],
              ),
            ),
            Expanded(
              child: Row(
                children: [
                  Checkbox(
                    value: _etatActif,
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _etatActif = value);
                      }
                    },
                  ),
                  Text('État', style: labelStyle.copyWith(fontSize: 11)),
                ],
              ),
            ),
          ],
        ),
      ],
    );

    if (isMobile) {
      return Column(
        children: [
          leftColumn,
          const SizedBox(height: sectionGap * 2),
          _buildFicheRightSide(
            labelStyle,
            sectionGap,
            columnGap,
            rowGap,
            isMobile,
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header row with labels aligned
        Row(
          children: [
            Expanded(
              flex: 1,
              child: Text('Identification', style: labelStyle.copyWith(fontSize: 13)),
            ),
            SizedBox(width: columnGap * 2),
            Expanded(
              flex: 1,
              child: Text('Image', style: labelStyle.copyWith(fontSize: 13)),
            ),
            SizedBox(width: columnGap * 2),
            Expanded(
              flex: 1,
              child: Text('Documentation', style: labelStyle.copyWith(fontSize: 13)),
            ),
          ],
        ),
        const SizedBox(height: 6),
        // Content row
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Left column: fiche
            Expanded(flex: 1, child: leftColumn),
            const SizedBox(width: columnGap * 2),
            // Right side: Image and Documentation columns on top, then Type Article/Suivi/Nature
            Expanded(
              flex: 2,
              child: _buildFicheRightSide(
                labelStyle,
                sectionGap,
                columnGap,
                rowGap,
                isMobile,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildFicheRightSide(
    TextStyle labelStyle,
    double sectionGap,
    double columnGap,
    double rowGap,
    bool isMobile,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Image and Documentation columns
        if (isMobile)
          Column(
            children: [
              _buildFicheImageColumn(labelStyle, rowGap),
              SizedBox(height: sectionGap),
              _buildFicheDocColumn(labelStyle, rowGap),
            ],
          )
        else
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Middle column: Image upload and camera
              Expanded(
                flex: 1,
                child: _buildFicheImageColumn(labelStyle, rowGap),
              ),
              SizedBox(width: columnGap * 2),
              // Right column: Documentation and Observation
              Expanded(
                flex: 1,
                child: _buildFicheDocColumn(labelStyle, rowGap),
              ),
            ],
          ),
        SizedBox(height: sectionGap),
        // Type Article / Type Suivi / Nature Article (stacked vertically)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Type Article
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Type Article',
                    style: labelStyle.copyWith(fontSize: 12),
                  ),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Checkbox(
                            value: _suiviEnStock,
                            onChanged: (value) {
                              if (value != null) {
                                setState(() => _suiviEnStock = value);
                              }
                            },
                          ),
                          const Text(
                            'Suivi en Stock',
                            style: TextStyle(fontSize: 11),
                          ),
                        ],
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Checkbox(
                            value: _typeTransport,
                            onChanged: (value) {
                              if (value != null) {
                                setState(() => _typeTransport = value);
                              }
                            },
                          ),
                          const Text(
                            'Transport',
                            style: TextStyle(fontSize: 11),
                          ),
                        ],
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Checkbox(
                            value: _typeService,
                            onChanged: (value) {
                              if (value != null) {
                                setState(() => _typeService = value);
                              }
                            },
                          ),
                          const Text('Service', style: TextStyle(fontSize: 11)),
                        ],
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Checkbox(
                            value: _typeMarchandise,
                            onChanged: (value) {
                              if (value != null) {
                                setState(() => _typeMarchandise = value);
                              }
                            },
                          ),
                          const Text(
                            'Marchandise',
                            style: TextStyle(fontSize: 11),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Type Suivi
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Type Suivi', style: labelStyle.copyWith(fontSize: 12)),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Radio<String>(
                        value: 'km',
                        groupValue: _typeSuivi,
                        onChanged: (value) {
                          setState(() => _typeSuivi = value);
                        },
                      ),
                      const Text(
                        'Suivi par KM',
                        style: TextStyle(fontSize: 11),
                      ),
                      const SizedBox(width: 12),
                      Radio<String>(
                        value: 'lieu',
                        groupValue: _typeSuivi,
                        onChanged: (value) {
                          setState(() => _typeSuivi = value);
                        },
                      ),
                      const Text(
                        'Suivi par Lieu',
                        style: TextStyle(fontSize: 11),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Nature Article',
                    style: labelStyle.copyWith(fontSize: 12),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Radio<String>(
                        value: 'carburant',
                        groupValue: _natureArticle,
                        onChanged: (value) {
                          setState(() => _natureArticle = value);
                        },
                      ),
                      const Text('Carburant', style: TextStyle(fontSize: 11)),
                      const SizedBox(width: 12),
                      Radio<String>(
                        value: 'jet',
                        groupValue: _natureArticle,
                        onChanged: (value) {
                          setState(() => _natureArticle = value);
                        },
                      ),
                      const Text('Jet', style: TextStyle(fontSize: 11)),
                      const SizedBox(width: 12),
                      Radio<String>(
                        value: 'autres',
                        groupValue: _natureArticle,
                        onChanged: (value) {
                          setState(() => _natureArticle = value);
                        },
                      ),
                      const Text('Autres', style: TextStyle(fontSize: 11)),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFicheImageColumn(TextStyle labelStyle, double rowGap) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildFicheImageField(
          'Télécharger une image',
          _uploadedImage,
          _pickImageFromFile,
          () => setState(() => _uploadedImage = null),
        ),
        SizedBox(height: rowGap),
        _buildFicheImageField(
          'Prendre une photo',
          _cameraImage,
          _pickImageFromCamera,
          () => setState(() => _cameraImage = null),
        ),
      ],
    );
  }

  Widget _buildFicheImageField(
    String label,
    XFile? imageFile,
    VoidCallback onTap,
    VoidCallback onClear,
  ) {
    return Container(
      height: 150,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Color(0xFFE2E8F0)),
      ),
      child:
          imageFile != null
              ? Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: kIsWeb
                        ? Image.network(
                          imageFile.path,
                          width: double.infinity,
                          height: 150,
                          fit: BoxFit.cover,
                        )
                        : Image.file(
                          File(imageFile.path),
                          width: double.infinity,
                          height: 150,
                          fit: BoxFit.cover,
                        ),
                  ),
                  Positioned(
                    top: 4,
                    right: 4,
                    child: IconButton(
                      icon: const Icon(Icons.close, color: Colors.white),
                      onPressed: onClear,
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.black54,
                        padding: const EdgeInsets.all(4),
                        minimumSize: const Size(32, 32),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                    ),
                  ),
                ],
              )
              : InkWell(
                onTap: onTap,
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  width: double.infinity,
                  height: 150,
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: Color(0xFFE2E8F0),
                      style: BorderStyle.solid,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        label.contains('photo')
                            ? Icons.camera_alt
                            : Icons.upload_file,
                        size: 40,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        label,
                        style: TextStyle(color: Colors.grey[600], fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),
    );
  }

  Widget _buildFicheDocColumn(TextStyle labelStyle, double rowGap) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          controller: _documentationController,
          minLines: 6,
          maxLines: 8,
          decoration: _formFieldDecoration().copyWith(
            labelText: 'Documentation',
          ),
        ),
        SizedBox(height: rowGap),
        // Observation section
        Text('Observation', style: labelStyle.copyWith(fontSize: 13)),
        const SizedBox(height: 6),
        TextFormField(
          controller: _observationController,
          minLines: 6,
          maxLines: 8,
          decoration: _formFieldDecoration().copyWith(labelText: 'Observation'),
        ),
      ],
    );
  }

  Future<void> _pickImageFromFile() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
      );
      if (image != null) {
        setState(() {
          _uploadedImage = image;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors de la sélection de l\'image: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _pickImageFromCamera() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.camera,
      );
      if (image != null) {
        setState(() {
          _cameraImage = image;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors de la prise de photo: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Widget _buildMagasinSection() {
    final isMobile = MediaQuery.of(context).size.width < 1000;
    final labelStyle = TextStyle(
      fontWeight: FontWeight.w600,
      color: _articleAccentDeep,
    );

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // First table: Emplacements
        if (!isMobile) ...[
          Text('Emplacements', style: labelStyle.copyWith(fontSize: 16)),
          const SizedBox(height: 12),
        ],
        _buildEmplacementsTable(labelStyle),
        const SizedBox(height: 24),
        // Second table: Filiales Stock
        if (!isMobile) ...[
          Text('Stock par Filiale', style: labelStyle.copyWith(fontSize: 16)),
          const SizedBox(height: 12),
        ],
        _buildFilialeStockTable(labelStyle),
      ],
    );

    if (isMobile) return content;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: content,
    );
  }

  Widget _buildEmplacementsTable(TextStyle labelStyle) {
    final isMobile = MediaQuery.of(context).size.width < 1000;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFF),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(10),
                topRight: Radius.circular(10),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    isMobile ? 'Emplacements' : 'Emplacement',
                    style: labelStyle.copyWith(fontSize: 13),
                  ),
                ),
                if (!isMobile)
                  Expanded(
                    child: Text(
                      'Filiale',
                      style: labelStyle.copyWith(fontSize: 13),
                    ),
                  ),
                IconButton(
                  icon: const Icon(Icons.add_circle_outline, size: 20),
                  color: _articleAccentDeep,
                  onPressed: _addEmplacement,
                  tooltip: 'Ajouter un emplacement',
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
          ),
          // Rows
          if (_selectedEmplacements.isEmpty)
            Padding(
              padding: const EdgeInsets.all(40),
              child: Center(
                child: Text(
                  'Aucun emplacement sélectionné',
                  style: TextStyle(color: Colors.grey[600], fontSize: 14),
                ),
              ),
            )
          else
            ..._selectedEmplacements.asMap().entries.map((entry) {
              final index = entry.key;
              final emplacement = entry.value;

              if (isMobile) {
                return Container(
                  key: ValueKey('emplacement_mobile_$index'),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: Colors.grey[200]!, width: 1),
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: SearchableDropdown<String?>(
                              value: emplacement.codeLocation,
                              options: [
                                const DropdownOption(value: null, label: ''),
                                ..._locations.map(
                                  (loc) => DropdownOption(
                                    value: loc.code,
                                    label: '${loc.code} - ${loc.designation}',
                                  ),
                                ),
                              ],
                              decoration: _formFieldDecoration().copyWith(
                                labelText: 'Emplacement',
                                isDense: true,
                              ),
                              searchHint: 'Rechercher un emplacement...',
                              onChanged: (value) {
                                if (value != null) {
                                  final location = _locations.firstWhere(
                                    (l) => l.code == value,
                                  );
                                  setState(() {
                                    _selectedEmplacements[index] =
                                        EmplacementMagasinRecord(
                                          codeLocation: value,
                                          designationLocation:
                                              location.designation,
                                          codeFilial: location.codeFilial,
                                        );
                                  });
                                }
                              },
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline, size: 20),
                            color: Colors.red[400],
                            onPressed: () {
                              setState(() {
                                _selectedEmplacements.removeAt(index);
                              });
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        readOnly: true,
                        controller: TextEditingController(
                          text:
                              _filialeLabels[emplacement.codeFilial] ??
                              emplacement.codeFilial ??
                              '',
                        ),
                        decoration: _formFieldDecoration().copyWith(
                          labelText: 'Filiale',
                          filled: true,
                          fillColor: Colors.grey[100],
                          isDense: true,
                        ),
                      ),
                    ],
                  ),
                );
              }

              return Container(
                key: ValueKey('emplacement_desktop_$index'),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: Colors.grey[200]!, width: 1),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: SearchableDropdown<String?>(
                        value: emplacement.codeLocation,
                        options: [
                          const DropdownOption(value: null, label: ''),
                          ..._locations.map(
                            (loc) => DropdownOption(
                              value: loc.code,
                              label: '${loc.code} - ${loc.designation}',
                            ),
                          ),
                        ],
                        decoration: _formFieldDecoration().copyWith(
                          labelText: 'Emplacement',
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                        ),
                        searchHint: 'Rechercher un emplacement...',
                        onChanged: (value) {
                          if (value != null) {
                            final location = _locations.firstWhere(
                              (l) => l.code == value,
                            );
                            setState(() {
                              _selectedEmplacements[index] =
                                  EmplacementMagasinRecord(
                                    codeLocation: value,
                                    designationLocation: location.designation,
                                    codeFilial: location.codeFilial,
                                  );
                            });
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: TextFormField(
                        readOnly: true,
                        controller: TextEditingController(
                          text:
                              _filialeLabels[emplacement.codeFilial] ??
                              emplacement.codeFilial ??
                              '',
                        ),
                        decoration: _formFieldDecoration().copyWith(
                          labelText: 'Filiale',
                          filled: true,
                          fillColor: Colors.grey[100],
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 1,
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: IconButton(
                          icon: const Icon(Icons.delete_outline, size: 20),
                          color: Colors.red[400],
                          onPressed: () {
                            setState(() {
                              _selectedEmplacements.removeAt(index);
                            });
                          },
                          tooltip: 'Supprimer',
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _buildFilialeStockTable(TextStyle labelStyle) {
    final isMobile = MediaQuery.of(context).size.width < 1000;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFF),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(10),
                topRight: Radius.circular(10),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    isMobile ? 'Stock par Filiale' : 'Filiale',
                    style: labelStyle.copyWith(fontSize: 13),
                  ),
                ),
                if (!isMobile) ...[
                  Expanded(
                    child: Text(
                      'Stock Min',
                      style: labelStyle.copyWith(fontSize: 13),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      'Stock Max',
                      style: labelStyle.copyWith(fontSize: 13),
                    ),
                  ),
                ],
                IconButton(
                  icon: const Icon(Icons.add_circle_outline, size: 20),
                  color: _articleAccentDeep,
                  onPressed: _addFilialeStock,
                  tooltip: 'Ajouter une filiale',
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
          ),
          // Rows
          if (_filialeStocks.isEmpty)
            Padding(
              padding: const EdgeInsets.all(40),
              child: Center(
                child: Text(
                  'Aucune filiale ajoutée',
                  style: TextStyle(color: Colors.grey[600], fontSize: 14),
                ),
              ),
            )
          else
            ..._filialeStocks.asMap().entries.map((entry) {
              final index = entry.key;
              final stock = entry.value;

              if (isMobile) {
                return Container(
                  key: ValueKey('filiale_stock_mobile_$index'),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: Colors.grey[200]!, width: 1),
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: SearchableDropdown<String?>(
                              value: stock.codeFilial,
                              options: [
                                const DropdownOption(value: null, label: ''),
                                ..._filiales.map(
                                  (filiale) => DropdownOption(
                                    value: filiale.code,
                                    label:
                                        '${filiale.code} - ${filiale.designation}',
                                  ),
                                ),
                              ],
                              decoration: _formFieldDecoration().copyWith(
                                labelText: 'Filiale',
                                isDense: true,
                              ),
                              searchHint: 'Rechercher une filiale...',
                              onChanged: (value) {
                                setState(() {
                                  _filialeStocks[index] = FilialeStockRecord(
                                    codeFilial: value,
                                    stockMinController:
                                        stock.stockMinController,
                                    stockMaxController:
                                        stock.stockMaxController,
                                  );
                                });
                              },
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline, size: 20),
                            color: Colors.red[400],
                            onPressed: () {
                              stock.stockMinController.dispose();
                              stock.stockMaxController.dispose();
                              setState(() {
                                _filialeStocks.removeAt(index);
                              });
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: stock.stockMinController,
                              decoration: _formFieldDecoration().copyWith(
                                labelText: 'Stock Min',
                                isDense: true,
                              ),
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextFormField(
                              controller: stock.stockMaxController,
                              decoration: _formFieldDecoration().copyWith(
                                labelText: 'Stock Max',
                                isDense: true,
                              ),
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              }

              return Container(
                key: ValueKey('filiale_stock_desktop_$index'),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: Colors.grey[200]!, width: 1),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: SearchableDropdown<String?>(
                        value: stock.codeFilial,
                        options: [
                          const DropdownOption(value: null, label: ''),
                          ..._filiales.map(
                            (filiale) => DropdownOption(
                              value: filiale.code,
                              label: '${filiale.code} - ${filiale.designation}',
                            ),
                          ),
                        ],
                        decoration: _formFieldDecoration().copyWith(
                          labelText: 'Filiale',
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                        ),
                        searchHint: 'Rechercher une filiale...',
                        onChanged: (value) {
                          setState(() {
                            _filialeStocks[index] = FilialeStockRecord(
                              codeFilial: value,
                              stockMinController: stock.stockMinController,
                              stockMaxController: stock.stockMaxController,
                            );
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 1,
                      child: TextFormField(
                        controller: stock.stockMinController,
                        decoration: _formFieldDecoration().copyWith(
                          labelText: 'Stock Min',
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                        ),
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 1,
                      child: TextFormField(
                        controller: stock.stockMaxController,
                        decoration: _formFieldDecoration().copyWith(
                          labelText: 'Stock Max',
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                        ),
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 1,
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: IconButton(
                          icon: const Icon(Icons.delete_outline, size: 20),
                          color: Colors.red[400],
                          onPressed: () {
                            stock.stockMinController.dispose();
                            stock.stockMaxController.dispose();
                            setState(() {
                              _filialeStocks.removeAt(index);
                            });
                          },
                          tooltip: 'Supprimer',
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  void _addEmplacement() {
    setState(() {
      _selectedEmplacements.insert(
        0,
        EmplacementMagasinRecord(
          codeLocation: null,
          designationLocation: null,
          codeFilial: null,
        ),
      );
    });
  }

  void _addFilialeStock() {
    setState(() {
      _filialeStocks.insert(
        0,
        FilialeStockRecord(
          codeFilial: null,
          stockMinController: TextEditingController(),
          stockMaxController: TextEditingController(),
        ),
      );
    });
  }


  // Helper method to check if selected famille is PNEUMATIQUE
  bool get _isFamillePneumatique {
    if (_selectedFamilleCode == null || _selectedFamilleCode!.trim().isEmpty) {
      return false;
    }
    final designation = _familleLabels[_selectedFamilleCode] ?? '';
    // Accept "Pneumatique", "Pneumatiques", etc.
    return designation.trim().toUpperCase().contains('PNEUMAT');
  }

  Widget _buildMarqueSection() {
    final isMobile = MediaQuery.of(context).size.width < 1000;
    final labelStyle = TextStyle(
      fontWeight: FontWeight.w600,
      color: _articleAccentDeep,
    );

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Marque et Param Pneu',
            style: labelStyle.copyWith(fontSize: 16),
          ),
          const SizedBox(height: 20),
          // Top row: Epaisseur Min, Max, and Kilometrage
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _epaisseurMinController,
                  decoration: _formFieldDecoration().copyWith(
                    labelText: 'Epaisseur Min',
                  ),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  enabled: _isFamillePneumatique,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: _epaisseurMaxController,
                  decoration: _formFieldDecoration().copyWith(
                    labelText: 'Epaisseur Max',
                  ),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  enabled: _isFamillePneumatique,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: _kilometrageTheoriqueController,
                  decoration: _formFieldDecoration().copyWith(
                    labelText: 'Kilometrage théorique',
                  ),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          // Marques table
          _buildMarquesTable(labelStyle),
        ],
      ),
    );
  }

  Widget _buildMarquesTable(TextStyle labelStyle) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFF),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(10),
                topRight: Radius.circular(10),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  flex: 1,
                  child: Text(
                    'Code',
                    style: labelStyle.copyWith(fontSize: 13),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'Marque',
                    style: labelStyle.copyWith(fontSize: 13),
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: IconButton(
                      icon: const Icon(Icons.add_circle_outline, size: 20),
                      color: _articleAccentDeep,
                      onPressed: _addMarque,
                      tooltip: 'Ajouter une marque',
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Rows
          if (_selectedMarques.isEmpty)
            Padding(
              padding: const EdgeInsets.all(40),
              child: Center(
                child: Text(
                  'Aucune marque ajoutée',
                  style: TextStyle(color: Colors.grey[600], fontSize: 14),
                ),
              ),
            )
          else
            ..._selectedMarques.asMap().entries.map((entry) {
              final index = entry.key;
              final marque = entry.value;
              return Container(
                key: ValueKey('marque_$index'),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: Colors.grey[200]!,
                      width: 1,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      flex: 1,
                      child: SearchableDropdown<String?>(
                        value: marque.codeMarque,
                        options: [
                          const DropdownOption(value: null, label: ''),
                          ..._marques.map((m) => DropdownOption(
                            value: m.code,
                            label: m.code,
                          )),
                        ],
                        decoration: _formFieldDecoration().copyWith(
                          labelText: 'Code',
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        ),
                        searchHint: 'Rechercher un code...',
                        onChanged: (value) {
                          setState(() {
                            if (value != null && value.isNotEmpty) {
                              // When Code is selected, automatically fill Marque
                              final designation = _marqueCodeToDesignation[value];
                              _selectedMarques[index] = MarqueRecord(
                                codeMarque: value,
                                designationMarque: designation,
                              );
                            } else {
                              // Clear both if Code is cleared
                              _selectedMarques[index] = MarqueRecord(
                                codeMarque: null,
                                designationMarque: null,
                              );
                            }
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: SearchableDropdown<String?>(
                        value: marque.designationMarque,
                        options: [
                          const DropdownOption(value: null, label: ''),
                          ..._marqueDesignationToCode.keys.map((designation) => DropdownOption(
                            value: designation,
                            label: designation,
                          )),
                        ],
                        decoration: _formFieldDecoration().copyWith(
                          labelText: 'Marque',
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        ),
                        searchHint: 'Rechercher une marque...',
                        onChanged: (value) {
                          setState(() {
                            if (value != null && value.isNotEmpty) {
                              // When Marque is selected, automatically fill Code
                              final code = _marqueDesignationToCode[value];
                              _selectedMarques[index] = MarqueRecord(
                                codeMarque: code,
                                designationMarque: value,
                              );
                            } else {
                              // Clear both if Marque is cleared
                              _selectedMarques[index] = MarqueRecord(
                                codeMarque: null,
                                designationMarque: null,
                              );
                            }
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 1,
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: IconButton(
                          icon: const Icon(Icons.delete_outline, size: 20),
                          color: Colors.red[400],
                          onPressed: () {
                            setState(() {
                              _selectedMarques.removeAt(index);
                            });
                          },
                          tooltip: 'Supprimer',
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  void _addMarque() {
    setState(() {
      _selectedMarques.insert(0, MarqueRecord(
        codeMarque: null,
        designationMarque: null,
      ));
    });
  }

  Widget _buildStockSection() {
    final isMobile = MediaQuery.of(context).size.width < 1000;
    final labelStyle = TextStyle(
      fontWeight: FontWeight.w600,
      color: _articleAccentDeep,
    );

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!isMobile) ...[
          Text('Stock', style: labelStyle.copyWith(fontSize: 16)),
          const SizedBox(height: 12),
        ],
        _buildStockTable(labelStyle),
      ],
    );

    if (isMobile) return content;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: content,
    );
  }

  Widget _buildStockTable(TextStyle labelStyle) {
    final isMobile = MediaQuery.of(context).size.width < 1000;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFF),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(10),
                topRight: Radius.circular(10),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    isMobile ? 'Stock' : 'Filiale',
                    style: labelStyle.copyWith(fontSize: 13),
                  ),
                ),
                if (!isMobile) ...[
                  Expanded(
                    child: Text(
                      'Prix U',
                      style: labelStyle.copyWith(fontSize: 13),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      'Qté Achat',
                      style: labelStyle.copyWith(fontSize: 13),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      'Qté Consommée',
                      style: labelStyle.copyWith(fontSize: 13),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      'Qté en Stock',
                      style: labelStyle.copyWith(fontSize: 13),
                    ),
                  ),
                ],
              ],
            ),
          ),
          // Rows
          if (_articleStockList.isEmpty)
            Padding(
              padding: const EdgeInsets.all(40),
              child: Center(
                child: Text(
                  'Aucune donnée de stock disponible',
                  style: TextStyle(color: Colors.grey[600], fontSize: 14),
                ),
              ),
            )
          else
            ..._articleStockList.asMap().entries.map((entry) {
              final index = entry.key;
              final stock = entry.value;

              if (isMobile) {
                return Container(
                  key: ValueKey('stock_mobile_$index'),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: Colors.grey[200]!, width: 1),
                    ),
                  ),
                  child: Column(
                    children: [
                      TextFormField(
                        readOnly: true,
                        controller: TextEditingController(
                          text: _filialeLabels[stock.codeFilial] ?? stock.codeFilial,
                        ),
                        decoration: _formFieldDecoration().copyWith(
                          labelText: 'Filiale',
                          filled: true,
                          fillColor: Colors.grey[100],
                          isDense: true,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        readOnly: true,
                        controller: TextEditingController(
                          text: stock.prixU?.toStringAsFixed(3) ?? '',
                        ),
                        decoration: _formFieldDecoration().copyWith(
                          labelText: 'Prix U',
                          filled: true,
                          fillColor: Colors.grey[100],
                          isDense: true,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        readOnly: true,
                        controller: TextEditingController(
                          text: stock.qteAchat?.toStringAsFixed(3) ?? '',
                        ),
                        decoration: _formFieldDecoration().copyWith(
                          labelText: 'Qté Achat',
                          filled: true,
                          fillColor: Colors.grey[100],
                          isDense: true,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        readOnly: true,
                        controller: TextEditingController(
                          text: stock.qteConsommee?.toStringAsFixed(3) ?? '',
                        ),
                        decoration: _formFieldDecoration().copyWith(
                          labelText: 'Qté Consommée',
                          filled: true,
                          fillColor: Colors.grey[100],
                          isDense: true,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        readOnly: true,
                        controller: TextEditingController(
                          text: stock.qteEnStock?.toStringAsFixed(3) ?? '',
                        ),
                        decoration: _formFieldDecoration().copyWith(
                          labelText: 'Qté en Stock',
                          filled: true,
                          fillColor: Colors.grey[100],
                          isDense: true,
                        ),
                      ),
                    ],
                  ),
                );
              }

              return Container(
                key: ValueKey('stock_desktop_$index'),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: Colors.grey[200]!, width: 1),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: TextFormField(
                        readOnly: true,
                        controller: TextEditingController(
                          text: _filialeLabels[stock.codeFilial] ?? stock.codeFilial,
                        ),
                        decoration: _formFieldDecoration().copyWith(
                          labelText: 'Filiale',
                          filled: true,
                          fillColor: Colors.grey[100],
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: TextFormField(
                        readOnly: true,
                        controller: TextEditingController(
                          text: stock.prixU?.toStringAsFixed(3) ?? '',
                        ),
                        decoration: _formFieldDecoration().copyWith(
                          labelText: 'Prix U',
                          filled: true,
                          fillColor: Colors.grey[100],
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: TextFormField(
                        readOnly: true,
                        controller: TextEditingController(
                          text: stock.qteAchat?.toStringAsFixed(3) ?? '',
                        ),
                        decoration: _formFieldDecoration().copyWith(
                          labelText: 'Qté Achat',
                          filled: true,
                          fillColor: Colors.grey[100],
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: TextFormField(
                        readOnly: true,
                        controller: TextEditingController(
                          text: stock.qteConsommee?.toStringAsFixed(3) ?? '',
                        ),
                        decoration: _formFieldDecoration().copyWith(
                          labelText: 'Qté Consommée',
                          filled: true,
                          fillColor: Colors.grey[100],
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: TextFormField(
                        readOnly: true,
                        controller: TextEditingController(
                          text: stock.qteEnStock?.toStringAsFixed(3) ?? '',
                        ),
                        decoration: _formFieldDecoration().copyWith(
                          labelText: 'Qté en Stock',
                          filled: true,
                          fillColor: Colors.grey[100],
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _buildFournisseursSection() {
    final isMobile = MediaQuery.of(context).size.width < 1000;
    final labelStyle = TextStyle(
      fontWeight: FontWeight.w600,
      color: _articleAccentDeep,
    );

    // Note: Fournisseurs are loaded via _populateFormFromRecord when editing existing articles
    // For new articles, users can add fournisseurs manually without auto-loading

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!isMobile) ...[
          Text('Fournisseurs', style: labelStyle.copyWith(fontSize: 16)),
          const SizedBox(height: 12),
        ],
        _buildArticleFournisseursTable(labelStyle),
      ],
    );

    if (isMobile) return content;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: content,
    );
  }

  Widget _buildArticleFournisseursTable(TextStyle labelStyle) {
    final isMobile = MediaQuery.of(context).size.width < 1000;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFF),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(10),
                topRight: Radius.circular(10),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  flex: 2,
                  child: Text(
                    isMobile ? 'Fournisseurs' : 'Code FRS',
                    style: labelStyle.copyWith(fontSize: 13),
                  ),
                ),
                if (!isMobile) ...[
                  Expanded(
                    flex: 2,
                    child: Text(
                      'Fournisseur',
                      style: labelStyle.copyWith(fontSize: 13),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(
                      'Référence FRS',
                      style: labelStyle.copyWith(fontSize: 13),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(
                      'Désignation FRS',
                      style: labelStyle.copyWith(fontSize: 13),
                    ),
                  ),
                  Expanded(
                    flex: 1,
                    child: Text(
                      'P U H T',
                      style: labelStyle.copyWith(fontSize: 13),
                    ),
                  ),
                  Expanded(
                    flex: 1,
                    child: Text(
                      'Remise',
                      style: labelStyle.copyWith(fontSize: 13),
                    ),
                  ),
                  Expanded(
                    flex: 1,
                    child: Text(
                      'T.V.A',
                      style: labelStyle.copyWith(fontSize: 13),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 48,
                    child: Align(
                      alignment: Alignment.center,
                      child: IconButton(
                        icon: const Icon(Icons.add_circle_outline, size: 20),
                        color: _articleAccentDeep,
                        onPressed: _addArticleFournisseur,
                        tooltip: 'Ajouter un fournisseur',
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          // Rows
          if (_selectedArticleFournisseurs.isEmpty)
            Padding(
              padding: const EdgeInsets.all(40),
              child: Center(
                child: Text(
                  'Aucun fournisseur ajouté',
                  style: TextStyle(color: Colors.grey[600], fontSize: 14),
                ),
              ),
            )
          else
            ..._selectedArticleFournisseurs.asMap().entries.map((entry) {
              final index = entry.key;
              final fournisseur = entry.value;

              if (isMobile) {
                return Container(
                  key: ValueKey('fournisseur_mobile_$index'),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: Colors.grey[200]!, width: 1),
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: SearchableDropdown<String?>(
                              value: fournisseur.codeFRS,
                              options: [
                                const DropdownOption(value: null, label: ''),
                                ..._fournisseurCodeToIntitule.keys.map(
                                  (code) =>
                                      DropdownOption(value: code, label: code),
                                ),
                              ],
                              decoration: _formFieldDecoration().copyWith(
                                labelText: 'Code FRS',
                                isDense: true,
                              ),
                              searchHint: 'Rechercher un code FRS...',
                              onChanged: (value) {
                                setState(() {
                                  if (value != null && value.isNotEmpty) {
                                    final intitule =
                                        _fournisseurCodeToIntitule[value];
                                    _selectedArticleFournisseurs[index] =
                                        ArticleFournisseurRecord(
                                          codeFRS: value,
                                          intituleFRS: intitule,
                                          refFournissController:
                                              fournisseur.refFournissController,
                                          designationFrsController:
                                              fournisseur
                                                  .designationFrsController,
                                          prixAchatController:
                                              fournisseur.prixAchatController,
                                          remiseController:
                                              fournisseur.remiseController,
                                          tvaController:
                                              fournisseur.tvaController,
                                        );
                                  } else {
                                    _selectedArticleFournisseurs[index] =
                                        ArticleFournisseurRecord(
                                          codeFRS: null,
                                          intituleFRS: null,
                                          refFournissController:
                                              fournisseur.refFournissController,
                                          designationFrsController:
                                              fournisseur
                                                  .designationFrsController,
                                          prixAchatController:
                                              fournisseur.prixAchatController,
                                          remiseController:
                                              fournisseur.remiseController,
                                          tvaController:
                                              fournisseur.tvaController,
                                        );
                                  }
                                });
                              },
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline, size: 20),
                            color: Colors.red[400],
                            onPressed: () {
                              fournisseur.refFournissController.dispose();
                              fournisseur.designationFrsController.dispose();
                              fournisseur.prixAchatController.dispose();
                              fournisseur.remiseController.dispose();
                              fournisseur.tvaController.dispose();
                              setState(
                                () => _selectedArticleFournisseurs.removeAt(
                                  index,
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      SearchableDropdown<String?>(
                        value: fournisseur.intituleFRS,
                        options: [
                          const DropdownOption(value: null, label: ''),
                          ..._fournisseurIntituleToCode.keys.map(
                            (intitule) => DropdownOption(
                              value: intitule,
                              label: intitule,
                            ),
                          ),
                        ],
                        decoration: _formFieldDecoration().copyWith(
                          labelText: 'Fournisseur',
                          isDense: true,
                        ),
                        searchHint: 'Rechercher un fournisseur...',
                        onChanged: (value) {
                          setState(() {
                            if (value != null && value.isNotEmpty) {
                              final code = _fournisseurIntituleToCode[value];
                              _selectedArticleFournisseurs[index] =
                                  ArticleFournisseurRecord(
                                    codeFRS: code,
                                    intituleFRS: value,
                                    refFournissController:
                                        fournisseur.refFournissController,
                                    designationFrsController:
                                        fournisseur.designationFrsController,
                                    prixAchatController:
                                        fournisseur.prixAchatController,
                                    remiseController:
                                        fournisseur.remiseController,
                                    tvaController: fournisseur.tvaController,
                                  );
                            } else {
                              _selectedArticleFournisseurs[index] =
                                  ArticleFournisseurRecord(
                                    codeFRS: null,
                                    intituleFRS: null,
                                    refFournissController:
                                        fournisseur.refFournissController,
                                    designationFrsController:
                                        fournisseur.designationFrsController,
                                    prixAchatController:
                                        fournisseur.prixAchatController,
                                    remiseController:
                                        fournisseur.remiseController,
                                    tvaController: fournisseur.tvaController,
                                  );
                            }
                          });
                        },
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: fournisseur.refFournissController,
                              decoration: _formFieldDecoration().copyWith(
                                labelText: 'Référence FRS',
                                isDense: true,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextFormField(
                              controller: fournisseur.designationFrsController,
                              decoration: _formFieldDecoration().copyWith(
                                labelText: 'Désignation FRS',
                                isDense: true,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: fournisseur.prixAchatController,
                              decoration: _formFieldDecoration().copyWith(
                                labelText: 'P U H T',
                                isDense: true,
                              ),
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextFormField(
                              controller: fournisseur.remiseController,
                              decoration: _formFieldDecoration().copyWith(
                                labelText: 'Remise',
                                isDense: true,
                              ),
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextFormField(
                              controller: fournisseur.tvaController,
                              decoration: _formFieldDecoration().copyWith(
                                labelText: 'T.V.A',
                                isDense: true,
                              ),
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              }

              return Container(
                key: ValueKey('fournisseur_desktop_$index'),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: Colors.grey[200]!, width: 1),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Code FRS
                    Expanded(
                      flex: 2,
                      child: SearchableDropdown<String?>(
                        value: fournisseur.codeFRS,
                        options: [
                          const DropdownOption(value: null, label: ''),
                          ..._fournisseurCodeToIntitule.keys.map(
                            (code) => DropdownOption(value: code, label: code),
                          ),
                        ],
                        decoration: _formFieldDecoration().copyWith(
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 12,
                          ),
                        ),
                        searchHint: 'Rechercher un code FRS...',
                        onChanged: (value) {
                          setState(() {
                            if (value != null && value.isNotEmpty) {
                              final intitule =
                                  _fournisseurCodeToIntitule[value];
                              _selectedArticleFournisseurs[index] =
                                  ArticleFournisseurRecord(
                                    codeFRS: value,
                                    intituleFRS: intitule,
                                    refFournissController:
                                        fournisseur.refFournissController,
                                    designationFrsController:
                                        fournisseur.designationFrsController,
                                    prixAchatController:
                                        fournisseur.prixAchatController,
                                    remiseController:
                                        fournisseur.remiseController,
                                    tvaController: fournisseur.tvaController,
                                  );
                            } else {
                              // Clear both if Code FRS is cleared
                              _selectedArticleFournisseurs[index] =
                                  ArticleFournisseurRecord(
                                    codeFRS: null,
                                    intituleFRS: null,
                                    refFournissController:
                                        fournisseur.refFournissController,
                                    designationFrsController:
                                        fournisseur.designationFrsController,
                                    prixAchatController:
                                        fournisseur.prixAchatController,
                                    remiseController:
                                        fournisseur.remiseController,
                                    tvaController: fournisseur.tvaController,
                                  );
                            }
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Fournisseur
                    Expanded(
                      flex: 2,
                      child: SearchableDropdown<String?>(
                        value: fournisseur.intituleFRS,
                        options: [
                          const DropdownOption(value: null, label: ''),
                          ..._fournisseurIntituleToCode.keys.map(
                            (intitule) => DropdownOption(
                              value: intitule,
                              label: intitule,
                            ),
                          ),
                        ],
                        decoration: _formFieldDecoration().copyWith(
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 12,
                          ),
                        ),
                        searchHint: 'Rechercher un fournisseur...',
                        onChanged: (value) {
                          setState(() {
                            if (value != null && value.isNotEmpty) {
                              // When Fournisseur is selected, automatically fill Code FRS
                              final code = _fournisseurIntituleToCode[value];
                              _selectedArticleFournisseurs[index] =
                                  ArticleFournisseurRecord(
                                    codeFRS: code,
                                    intituleFRS: value,
                                    refFournissController:
                                        fournisseur.refFournissController,
                                    designationFrsController:
                                        fournisseur.designationFrsController,
                                    prixAchatController:
                                        fournisseur.prixAchatController,
                                    remiseController:
                                        fournisseur.remiseController,
                                    tvaController: fournisseur.tvaController,
                                  );
                            } else {
                              // Clear both if Fournisseur is cleared
                              _selectedArticleFournisseurs[index] =
                                  ArticleFournisseurRecord(
                                    codeFRS: null,
                                    intituleFRS: null,
                                    refFournissController:
                                        fournisseur.refFournissController,
                                    designationFrsController:
                                        fournisseur.designationFrsController,
                                    prixAchatController:
                                        fournisseur.prixAchatController,
                                    remiseController:
                                        fournisseur.remiseController,
                                    tvaController: fournisseur.tvaController,
                                  );
                            }
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Référence FRS
                    Expanded(
                      flex: 2,
                      child: TextFormField(
                        controller: fournisseur.refFournissController,
                        decoration: _formFieldDecoration().copyWith(
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 12,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Désignation FRS
                    Expanded(
                      flex: 2,
                      child: TextFormField(
                        controller: fournisseur.designationFrsController,
                        decoration: _formFieldDecoration().copyWith(
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 12,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // P U H T
                    Expanded(
                      flex: 1,
                      child: TextFormField(
                        controller: fournisseur.prixAchatController,
                        decoration: _formFieldDecoration().copyWith(
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 12,
                          ),
                        ),
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Remise
                    Expanded(
                      flex: 1,
                      child: TextFormField(
                        controller: fournisseur.remiseController,
                        decoration: _formFieldDecoration().copyWith(
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 12,
                          ),
                        ),
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // T.V.A
                    Expanded(
                      flex: 1,
                      child: TextFormField(
                        controller: fournisseur.tvaController,
                        decoration: _formFieldDecoration().copyWith(
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 12,
                          ),
                        ),
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 48,
                      child: Align(
                        alignment: Alignment.center,
                        child: IconButton(
                          icon: const Icon(Icons.delete_outline, size: 20),
                          color: Colors.red[400],
                          onPressed: () {
                            fournisseur.refFournissController.dispose();
                            fournisseur.designationFrsController.dispose();
                            fournisseur.prixAchatController.dispose();
                            fournisseur.remiseController.dispose();
                            fournisseur.tvaController.dispose();
                            setState(() {
                              _selectedArticleFournisseurs.removeAt(index);
                            });
                          },
                          tooltip: 'Supprimer',
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  void _addArticleFournisseur() {
    setState(() {
      _selectedArticleFournisseurs.insert(
        0,
        ArticleFournisseurRecord(
          codeFRS: null,
          intituleFRS: null,
          refFournissController: TextEditingController(),
          designationFrsController: TextEditingController(),
          prixAchatController: TextEditingController(),
          remiseController: TextEditingController(),
          tvaController: TextEditingController(),
        ),
      );
    });
  }

  Widget _buildComptabiliteSection() {
    final isMobile = MediaQuery.of(context).size.width < 1000;
    final labelStyle = TextStyle(
      fontWeight: FontWeight.w600,
      color: _articleAccentDeep,
    );

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!isMobile) ...[
          Text('Comptabilité', style: labelStyle.copyWith(fontSize: 16)),
          const SizedBox(height: 12),
        ],
        _buildArticleTaxeForm(labelStyle),
      ],
    );

    if (isMobile) return content;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: content,
    );
  }

  Widget _buildArticleTaxeForm(TextStyle labelStyle) {
    final isMobile = MediaQuery.of(context).size.width < 1000;
    final taxe = _selectedArticleTaxe ?? ArticleTaxeRecord(
      codeCat: null,
      codeF: null,
      cgnum: null,
      codeS: null,
      codeTaxe1: null,
      codeTaxe2: null,
      codeTaxe3: null,
    );

    if (isMobile) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SearchableDropdown<String?>(
            value: taxe.codeCat,
            options: [
              const DropdownOption(value: null, label: ''),
              ..._categoriesCompta.map(
                (cat) => DropdownOption(
                  value: cat.code,
                  label: cat.designation,
                ),
              ),
            ],
            decoration: _formFieldDecoration().copyWith(
              labelText: 'Catégorie',
            ),
            searchHint: 'Rechercher une catégorie...',
            onChanged: (value) {
              setState(() {
                _selectedArticleTaxe = ArticleTaxeRecord(
                  codeCat: value,
                  codeF: taxe.codeF,
                  cgnum: taxe.cgnum,
                  codeS: taxe.codeS,
                  codeTaxe1: taxe.codeTaxe1,
                  codeTaxe2: taxe.codeTaxe2,
                  codeTaxe3: taxe.codeTaxe3,
                );
              });
            },
          ),
          const SizedBox(height: 12),
          SearchableDropdown<String?>(
            value: taxe.cgnum,
            options: [
              const DropdownOption(value: null, label: ''),
              ..._comptesG.map(
                (compte) => DropdownOption(
                  value: compte.code,
                  label: compte.designation,
                ),
              ),
            ],
            decoration: _formFieldDecoration().copyWith(
              labelText: 'CompteG',
            ),
            searchHint: 'Rechercher un compte...',
            onChanged: (value) {
              setState(() {
                _selectedArticleTaxe = ArticleTaxeRecord(
                  codeCat: taxe.codeCat,
                  codeF: taxe.codeF,
                  cgnum: value,
                  codeS: taxe.codeS,
                  codeTaxe1: taxe.codeTaxe1,
                  codeTaxe2: taxe.codeTaxe2,
                  codeTaxe3: taxe.codeTaxe3,
                );
              });
            },
          ),
          const SizedBox(height: 12),
          SearchableDropdown<String?>(
            value: taxe.codeS,
            options: [
              const DropdownOption(value: null, label: ''),
              ..._sections.map(
                (section) => DropdownOption(
                  value: section.code,
                  label: section.designation,
                ),
              ),
            ],
            decoration: _formFieldDecoration().copyWith(
              labelText: 'Section',
            ),
            searchHint: 'Rechercher une section...',
            onChanged: (value) {
              setState(() {
                _selectedArticleTaxe = ArticleTaxeRecord(
                  codeCat: taxe.codeCat,
                  codeF: taxe.codeF,
                  cgnum: taxe.cgnum,
                  codeS: value,
                  codeTaxe1: taxe.codeTaxe1,
                  codeTaxe2: taxe.codeTaxe2,
                  codeTaxe3: taxe.codeTaxe3,
                );
              });
            },
          ),
          const SizedBox(height: 12),
          SearchableDropdown<String?>(
            value: taxe.codeTaxe1,
            options: [
              const DropdownOption(value: null, label: ''),
              ..._taxes.map(
                (t) => DropdownOption(
                  value: t.codeT,
                  label: t.displayLabel,
                ),
              ),
            ],
            decoration: _formFieldDecoration().copyWith(
              labelText: 'Taux Taxe 1',
            ),
            searchHint: 'Rechercher un taux...',
            onChanged: (value) {
              setState(() {
                _selectedArticleTaxe = ArticleTaxeRecord(
                  codeCat: taxe.codeCat,
                  codeF: taxe.codeF,
                  cgnum: taxe.cgnum,
                  codeS: taxe.codeS,
                  codeTaxe1: value,
                  codeTaxe2: taxe.codeTaxe2,
                  codeTaxe3: taxe.codeTaxe3,
                );
              });
            },
          ),
          const SizedBox(height: 12),
          SearchableDropdown<String?>(
            value: taxe.codeTaxe2,
            options: [
              const DropdownOption(value: null, label: ''),
              ..._taxes.map(
                (t) => DropdownOption(
                  value: t.codeT,
                  label: t.displayLabel,
                ),
              ),
            ],
            decoration: _formFieldDecoration().copyWith(
              labelText: 'Taux Taxe 2',
            ),
            searchHint: 'Rechercher un taux...',
            onChanged: (value) {
              setState(() {
                _selectedArticleTaxe = ArticleTaxeRecord(
                  codeCat: taxe.codeCat,
                  codeF: taxe.codeF,
                  cgnum: taxe.cgnum,
                  codeS: taxe.codeS,
                  codeTaxe1: taxe.codeTaxe1,
                  codeTaxe2: value,
                  codeTaxe3: taxe.codeTaxe3,
                );
              });
            },
          ),
          const SizedBox(height: 12),
          SearchableDropdown<String?>(
            value: taxe.codeTaxe3,
            options: [
              const DropdownOption(value: null, label: ''),
              ..._taxes.map(
                (t) => DropdownOption(
                  value: t.codeT,
                  label: t.displayLabel,
                ),
              ),
            ],
            decoration: _formFieldDecoration().copyWith(
              labelText: 'Taux Taxe 3',
            ),
            searchHint: 'Rechercher un taux...',
            onChanged: (value) {
              setState(() {
                _selectedArticleTaxe = ArticleTaxeRecord(
                  codeCat: taxe.codeCat,
                  codeF: taxe.codeF,
                  cgnum: taxe.cgnum,
                  codeS: taxe.codeS,
                  codeTaxe1: taxe.codeTaxe1,
                  codeTaxe2: taxe.codeTaxe2,
                  codeTaxe3: value,
                );
              });
            },
          ),
        ],
      );
    }

    // Desktop layout - single row
    return Row(
      children: [
        // Catégorie
        Expanded(
          flex: 1,
          child: Padding(
            padding: const EdgeInsets.only(right: 8),
            child: SearchableDropdown<String?>(
              value: taxe.codeCat,
              options: [
                const DropdownOption(value: null, label: ''),
                ..._categoriesCompta.map(
                  (cat) => DropdownOption(
                    value: cat.code,
                    label: cat.designation,
                  ),
                ),
              ],
              decoration: _formFieldDecoration().copyWith(
                labelText: 'Catégorie',
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
              ),
              searchHint: 'Rechercher une catégorie...',
              onChanged: (value) {
                setState(() {
                  _selectedArticleTaxe = ArticleTaxeRecord(
                    codeCat: value,
                    codeF: taxe.codeF,
                    cgnum: taxe.cgnum,
                    codeS: taxe.codeS,
                    codeTaxe1: taxe.codeTaxe1,
                    codeTaxe2: taxe.codeTaxe2,
                    codeTaxe3: taxe.codeTaxe3,
                  );
                });
              },
            ),
          ),
        ),
        // CompteG
        Expanded(
          flex: 1,
          child: Padding(
            padding: const EdgeInsets.only(right: 8),
            child: SearchableDropdown<String?>(
              value: taxe.cgnum,
              options: [
                const DropdownOption(value: null, label: ''),
                ..._comptesG.map(
                  (compte) => DropdownOption(
                    value: compte.code,
                    label: compte.designation,
                  ),
                ),
              ],
              decoration: _formFieldDecoration().copyWith(
                labelText: 'CompteG',
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
              ),
              searchHint: 'Rechercher un compte...',
              onChanged: (value) {
                setState(() {
                  _selectedArticleTaxe = ArticleTaxeRecord(
                    codeCat: taxe.codeCat,
                    codeF: taxe.codeF,
                    cgnum: value,
                    codeS: taxe.codeS,
                    codeTaxe1: taxe.codeTaxe1,
                    codeTaxe2: taxe.codeTaxe2,
                    codeTaxe3: taxe.codeTaxe3,
                  );
                });
              },
            ),
          ),
        ),
        // Section
        Expanded(
          flex: 1,
          child: Padding(
            padding: const EdgeInsets.only(right: 8),
            child: SearchableDropdown<String?>(
              value: taxe.codeS,
              options: [
                const DropdownOption(value: null, label: ''),
                ..._sections.map(
                  (section) => DropdownOption(
                    value: section.code,
                    label: section.designation,
                  ),
                ),
              ],
              decoration: _formFieldDecoration().copyWith(
                labelText: 'Section',
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
              ),
              searchHint: 'Rechercher une section...',
              onChanged: (value) {
                setState(() {
                  _selectedArticleTaxe = ArticleTaxeRecord(
                    codeCat: taxe.codeCat,
                    codeF: taxe.codeF,
                    cgnum: taxe.cgnum,
                    codeS: value,
                    codeTaxe1: taxe.codeTaxe1,
                    codeTaxe2: taxe.codeTaxe2,
                    codeTaxe3: taxe.codeTaxe3,
                  );
                });
              },
            ),
          ),
        ),
        // Taux Taxe 1
        Expanded(
          flex: 1,
          child: Padding(
            padding: const EdgeInsets.only(right: 8),
            child: SearchableDropdown<String?>(
              value: taxe.codeTaxe1,
              options: [
                const DropdownOption(value: null, label: ''),
                ..._taxes.map(
                  (t) => DropdownOption(
                    value: t.codeT,
                    label: t.displayLabel,
                  ),
                ),
              ],
              decoration: _formFieldDecoration().copyWith(
                labelText: 'Taux Taxe 1',
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
              ),
              searchHint: 'Rechercher un taux...',
              onChanged: (value) {
                setState(() {
                  _selectedArticleTaxe = ArticleTaxeRecord(
                    codeCat: taxe.codeCat,
                    codeF: taxe.codeF,
                    cgnum: taxe.cgnum,
                    codeS: taxe.codeS,
                    codeTaxe1: value,
                    codeTaxe2: taxe.codeTaxe2,
                    codeTaxe3: taxe.codeTaxe3,
                  );
                });
              },
            ),
          ),
        ),
        // Taux Taxe 2
        Expanded(
          flex: 1,
          child: Padding(
            padding: const EdgeInsets.only(right: 8),
            child: SearchableDropdown<String?>(
              value: taxe.codeTaxe2,
              options: [
                const DropdownOption(value: null, label: ''),
                ..._taxes.map(
                  (t) => DropdownOption(
                    value: t.codeT,
                    label: t.displayLabel,
                  ),
                ),
              ],
              decoration: _formFieldDecoration().copyWith(
                labelText: 'Taux Taxe 2',
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
              ),
              searchHint: 'Rechercher un taux...',
              onChanged: (value) {
                setState(() {
                  _selectedArticleTaxe = ArticleTaxeRecord(
                    codeCat: taxe.codeCat,
                    codeF: taxe.codeF,
                    cgnum: taxe.cgnum,
                    codeS: taxe.codeS,
                    codeTaxe1: taxe.codeTaxe1,
                    codeTaxe2: value,
                    codeTaxe3: taxe.codeTaxe3,
                  );
                });
              },
            ),
          ),
        ),
        // Taux Taxe 3
        Expanded(
          flex: 1,
          child: SearchableDropdown<String?>(
            value: taxe.codeTaxe3,
            options: [
              const DropdownOption(value: null, label: ''),
              ..._taxes.map(
                (t) => DropdownOption(
                  value: t.codeT,
                  label: t.displayLabel,
                ),
              ),
            ],
            decoration: _formFieldDecoration().copyWith(
              labelText: 'Taux Taxe 3',
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
              ),
            ),
            searchHint: 'Rechercher un taux...',
            onChanged: (value) {
              setState(() {
                _selectedArticleTaxe = ArticleTaxeRecord(
                  codeCat: taxe.codeCat,
                  codeF: taxe.codeF,
                  cgnum: taxe.cgnum,
                  codeS: taxe.codeS,
                  codeTaxe1: taxe.codeTaxe1,
                  codeTaxe2: taxe.codeTaxe2,
                  codeTaxe3: value,
                );
              });
            },
          ),
        ),
      ],
    );
  }

  Future<void> _handleSubmitArticle() async {
    if (_referenceController.text.trim().isEmpty ||
        _designationController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Référence et Désignation sont obligatoires'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final reference = _referenceController.text.trim();

    try {
      // Convert images to base64
      String? photoCamBase64;
      if (_cameraImage != null) {
        final bytes = await _cameraImage!.readAsBytes();
        photoCamBase64 = base64Encode(bytes);
      }
      String? photoArtBase64;
      if (_uploadedImage != null) {
        final bytes = await _uploadedImage!.readAsBytes();
        photoArtBase64 = base64Encode(bytes);
      }

      // Parse numeric values
      final prixHt = _prixAchatController.text.trim().isNotEmpty
          ? double.tryParse(_prixAchatController.text.trim())
          : null;
      final prixVente = _prixVenteController.text.trim().isNotEmpty
          ? double.tryParse(_prixVenteController.text.trim())
          : null;
      final marge = _margeController.text.trim().isNotEmpty
          ? double.tryParse(_margeController.text.trim())
          : null;
      final tva = _tvaController.text.trim().isNotEmpty
          ? double.tryParse(_tvaController.text.trim())
          : null;
      final kilometrageTheori = _kilometrageTheoriqueController.text.trim().isNotEmpty
          ? double.tryParse(_kilometrageTheoriqueController.text.trim())
          : null;

      double? stockMinArt;
      double? stockMaxiArt;
      double? stockInitArt;
      if (_filialeStocks.isNotEmpty) {
        final firstStock = _filialeStocks.first;
        stockMinArt = firstStock.stockMinController.text.trim().isNotEmpty
            ? double.tryParse(firstStock.stockMinController.text.trim())
            : 0.0;
        stockMaxiArt = firstStock.stockMaxController.text.trim().isNotEmpty
            ? double.tryParse(firstStock.stockMaxController.text.trim())
            : 0.0;
      }

      // Create ArticleDto
      final articleDto = ArticleDto(
        refArtic: reference,
        designationArt: _designationController.text.trim(),
        codeCatArt: _selectedFamilleCode,
        codePays: _selectedPaysCode,
        actifsArt: _etatActif,
        stockMinArt: stockMinArt,
        stockInitArt: stockInitArt,
        prixHtArt: prixHt,
        tvaArt: tva,
        documentArt: _documentationController.text.trim().isEmpty
            ? null
            : _documentationController.text.trim(),
        observationsArt: _observationController.text.trim().isEmpty
            ? null
            : _observationController.text.trim(),
        serial: _serialise,
        photoArt: photoArtBase64,
        photoCam: photoCamBase64,
        codeOrgane: _selectedOrganeCode,
        codeCategRep: _selectedCategorieReparationCode,
        kilometrageTheori: kilometrageTheori,
        stockMaxiArt: stockMaxiArt,
        codeU: _selectedUniteCode,
        prixVente: prixVente,
        marge: marge,
        arDesign: _arDesignationController.text.trim().isEmpty
            ? null
            : _arDesignationController.text.trim(),
        suiviEnStock: _suiviEnStock,
        suiviParKM: _typeSuivi == 'km',
        suiviParLieu: _typeSuivi == 'lieu',
        typeArticleTransport: _typeTransport,
        typeArticleMarchandise: _typeMarchandise,
        typeArticle: null, 
        achat: _achatActif,
        vente: _venteActif,
        carburant: _natureArticle == 'carburant',
        jet: _natureArticle == 'jet',
        autres: _natureArticle == 'autres',
        typeArticleService: _typeService,
        codeSFamille: _selectedSousFamilleCode,
        codeSSFamille: _selectedSSFamilleCode,
        typeArt: _selectedTypeCode?.toString(), // Use TypeArt for the Type dropdown
        avoir: null, // Not in form yet, can be added later
      );

      final articleExists = _records.any((record) => record.reference == reference);
      
      ArticleDto? savedArticle;
      try {
        if (articleExists) {
          // Update existing article
          savedArticle = await ArticleApiService.updateArticle(reference, articleDto);
        } else {
          // Create new article
          savedArticle = await ArticleApiService.createArticle(articleDto);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(articleExists 
                ? 'Erreur lors de la modification de l\'article: $e'
                : 'Erreur lors de la création de l\'article: $e'),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 5),
            ),
          );
        }
        return; 
      }

     
      final minMaxItems = _filialeStocks
          .where(
            (stock) =>
                stock.codeFilial != null &&
                stock.codeFilial!.isNotEmpty,
          )
          .map((stock) {
            final stkMin = stock.stockMinController.text.trim().isNotEmpty
                ? double.tryParse(stock.stockMinController.text.trim())
                : 0.0;
            final stkMax = stock.stockMaxController.text.trim().isNotEmpty
                ? double.tryParse(stock.stockMaxController.text.trim())
                : 0.0;

            return ArticleMinMaxDto(
              reference: reference,
              filiale: stock.codeFilial!,
              stkMin: stkMin,
              stkMax: stkMax,
            );
          }).toList();

      if (minMaxItems.isNotEmpty) {
        await ArticleApiService.saveArticleMinMax(
          reference: reference,
          items: minMaxItems,
        );
      }

      final emplacementItems = _selectedEmplacements
          .where(
              (e) => e.codeLocation != null && e.codeLocation!.trim().isNotEmpty)
          .map(
            (e) => ArticleLocationDto(
              refArtic: reference,
              codeLoc: e.codeLocation!.trim(),
              desigLoc: e.designationLocation ?? '',
              filiale: e.codeFilial ?? '',
            ),
          )
          .toList();

      if (emplacementItems.isNotEmpty) {
        await ArticleApiService.saveArticleLocations(
          reference: reference,
          items: emplacementItems,
        );
      }

      
      final epaissMin =
          _epaisseurMinController.text.trim().isNotEmpty
              ? double.tryParse(_epaisseurMinController.text.trim())
              : null;
      final epaissMax =
          _epaisseurMaxController.text.trim().isNotEmpty
              ? double.tryParse(_epaisseurMaxController.text.trim())
              : null;

      if (epaissMin != null || epaissMax != null) {
        await ArticleApiService.saveParamPneu(
          reference: reference,
          paramPneu: ParamPneuDto(
            refArtPneu: reference, 
            epaissMin: epaissMin,
            epaissMax: epaissMax,
          ),
        );
      }

      final marqueItems = _selectedMarques
          .where((m) => m.codeMarque != null && m.codeMarque!.trim().isNotEmpty)
          .map(
            (m) => ArticleMarqueDto(
              refArtic: reference,
              code: m.codeMarque!.trim(),
            ),
          )
          .toList();

      if (marqueItems.isNotEmpty) {
        await ArticleApiService.saveArticleMarques(
          reference: reference,
          items: marqueItems,
        );
      }

      final fournisseurItems =
          _selectedArticleFournisseurs
              .where((f) => f.codeFRS != null && f.codeFRS!.isNotEmpty)
              .map((f) {
                final prixAchat =
                    f.prixAchatController.text.trim().isNotEmpty
                        ? double.tryParse(f.prixAchatController.text.trim())
                        : null;
                final remise =
                    f.remiseController.text.trim().isNotEmpty
                        ? double.tryParse(f.remiseController.text.trim())
                        : null;
                final tva =
                    f.tvaController.text.trim().isNotEmpty
                        ? double.tryParse(f.tvaController.text.trim())
                        : null;

                return ArticleFournisseurDto(
                  arRef: reference,
                  ctNum: f.codeFRS!,
                  intituleFRS: f.intituleFRS,
                  afRefFourniss: f.refFournissController.text.trim().isEmpty
                      ? ''
                      : f.refFournissController.text.trim(),
                  afPrixAch: prixAchat,
                  afRemise: remise,
                  tva: tva,
                  designationFrs:
                      f.designationFrsController.text.trim().isEmpty
                          ? null
                          : f.designationFrsController.text.trim(),
                );
              })
              .toList();

      if (fournisseurItems.isNotEmpty) {
        await ArticleApiService.saveArticleFournisseurs(
          reference: reference,
          items: fournisseurItems,
        );
      }

      
      if (_selectedArticleTaxe != null &&
          _selectedArticleTaxe!.codeCat != null &&
          _selectedArticleTaxe!.codeCat!.isNotEmpty) {
        final taxeItem = ArticleTaxeDto(
          refArticle: reference,
          codeCat: _selectedArticleTaxe!.codeCat,
          codeF: _selectedArticleTaxe!.codeF ?? '',
          cgnum: _selectedArticleTaxe!.cgnum,
          codeS: _selectedArticleTaxe!.codeS,
          codeTaxe1: _selectedArticleTaxe!.codeTaxe1, 
          codeTaxe2: _selectedArticleTaxe!.codeTaxe2, 
          codeTaxe3: _selectedArticleTaxe!.codeTaxe3, 
        );

        await ArticleApiService.saveArticleTaxes(
          reference: reference,
          items: [taxeItem],
        );
      }

      setState(() {
        _showForm = false;
        _activeSection = 'Fiche'; 
      });

      _resetForm();

      await Future.delayed(const Duration(milliseconds: 500));
      
      setState(() {
        _currentPage = 1;
        for (var key in _columnFilters.keys) {
          _columnFilters[key] = '';
          _columnFilterControllers[key]?.clear();
        }
      });
      
      await _loadArticles();

      final List<String> savedSections = ['Article'];
      if (minMaxItems.isNotEmpty) {
        savedSections.add('Magasin');
      }
      if (epaissMin != null || epaissMax != null) {
        savedSections.add('Param Pneu');
      }
      if (fournisseurItems.isNotEmpty) {
        savedSections.add('Fournisseurs');
      }
      if (_selectedArticleTaxe != null &&
          _selectedArticleTaxe!.codeCat != null &&
          _selectedArticleTaxe!.codeCat!.isNotEmpty) {
        savedSections.add('Comptabilité');
      }

      final successMessage =
          'Article et données ${savedSections.join(', ')} enregistrés avec succès';

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(successMessage),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 3),
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors de l\'enregistrement: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    }
  }

  void _resetForm() {
    _referenceController.clear();
    _designationController.clear();
    _arDesignationController.clear();
    _prixAchatController.clear();
    _margeController.clear();
    _prixVenteController.clear();
    _tvaController.text = '0.00';
    _documentationController.clear();
    _observationController.clear();
    _observation2Controller.clear();
    setState(() {
      _selectedUniteCode = null;
      _selectedTypeCode = null;
      _selectedFamilleCode = null;
      _selectedSousFamilleCode = null;
      _selectedSSFamilleCode = null;
      _selectedOrganeCode = null;
      _selectedCategorieReparationCode = null;
      _selectedPaysCode = null;
      _sousFamilles = [];
      _ssFamilles = [];
      _achatActif = true;
      _venteActif = false;
      _serialise = false;
      _etatActif = true;
      _suiviEnStock = false;
      _typeTransport = false;
      _typeService = false;
      _typeMarchandise = false;
      _typeSuivi = null;
      _natureArticle = null;
      _uploadedImage = null;
      _cameraImage = null;
      _activeSection = 'Fiche'; 
      _selectedEmplacements.clear();
      for (final stock in _filialeStocks) {
        stock.stockMinController.dispose();
        stock.stockMaxController.dispose();
      }
      _filialeStocks.clear();
      _selectedMarques.clear();
      _epaisseurMinController.clear();
      _epaisseurMaxController.clear();
      _kilometrageTheoriqueController.clear();
      for (final fournisseur in _selectedArticleFournisseurs) {
        fournisseur.refFournissController.dispose();
        fournisseur.designationFrsController.dispose();
        fournisseur.prixAchatController.dispose();
        fournisseur.remiseController.dispose();
        fournisseur.tvaController.dispose();
      }
      _selectedArticleFournisseurs.clear();
      _selectedArticleTaxe = null;
      _articleStockList.clear();
    });
  }

  Widget _buildTable(BuildContext context) {
    const double tableMinWidth = 1900;

    return GradientTableCard(
      title: 'Liste des articles',
      minTableWidth: tableMinWidth,
      horizontalScrollController: _tableScrollController,
      showHorizontalScrollbar: true,
      leadingHeader: _buildSelectAllCheckbox(),
      trailingActions: _buildSelectionActions(),
      columnFilters: _buildColumnFilters(),
      columns: const [
        TableColumnDefinition(label: 'Référence', width: 120),
        TableColumnDefinition(label: 'Désignation', width: 260),
        TableColumnDefinition(label: 'Sérialisé', width: 90),
        TableColumnDefinition(label: 'Type article', width: 150),
        TableColumnDefinition(label: 'Famille', width: 150),
        TableColumnDefinition(label: 'Sous famille', width: 150),
        TableColumnDefinition(label: 'SS famille', width: 150),
        TableColumnDefinition(label: 'Catégorie de réparation', width: 190),
        TableColumnDefinition(label: 'Actif', width: 80),
        TableColumnDefinition(label: 'Unité', width: 100),
        TableColumnDefinition(label: 'Suivi en Stock', width: 120),
        TableColumnDefinition(label: 'Achat', width: 80),
        TableColumnDefinition(label: 'Vente', width: 80),
      ],
      rows: _isLoading
          ? <Widget>[]
          : _paginatedRecords
              .map(
                (record) => _ArticleRow(
                  record: record,
                  familleLabel: _labelFamille(record.codeCatArt),
                  sousFamilleLabel: _labelSousFamille(record.codeSFamille),
                  ssFamilleLabel: _labelSsFamille(record.codeSSFamille),
                  categorieReparationLabel: _labelCategorieReparation(record.codeCategRep),
                  uniteLabel: _labelUnite(record.codeU),
                  typeLabel: _labelType(record.typeArt),
                  isSelected: _selectedArticleRefs.contains(record.reference),
                  onSelected: (value) =>
                      _handleRowSelection(record.reference, value),
                  onEtatChanged: (value) =>
                      _toggleActif(record.reference, value),
                  onSerialiseChanged: (value) =>
                      _toggleSerialise(record.reference, value),
                  onSuiviEnStockChanged: (value) =>
                      _toggleSuiviEnStock(record.reference, value),
                ),
              )
              .toList(),
      emptyPlaceholder: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : (_filteredRecords.isEmpty && _records.isNotEmpty)
              ? _buildEmptyState()
              : _buildEmptyState(),
    );
  }

  String _labelFamille(String? code) {
    if (code == null || code.isEmpty) return '';
    return _familleLabels[code] ?? code;
  }

  String _labelSousFamille(String? code) {
    if (code == null || code.isEmpty) return '';
    return _sousFamilleLabels[code] ?? code;
  }

  String _labelSsFamille(String? code) {
    if (code == null || code.isEmpty) return '';
    return _ssFamilleLabels[code] ?? code;
  }

  String _labelCategorieReparation(String? code) {
    if (code == null || code.isEmpty) return '';
    return _categorieReparationLabels[code] ?? code;
  }

  String _labelUnite(String? code) {
    if (code == null || code.isEmpty) return '';
    return _uniteLabels[code] ?? code;
  }

  String _labelType(String? code) {
    if (code == null || code.isEmpty) return '';
    final typeCode = int.tryParse(code);
    if (typeCode == null) return code;
    final type = _articleTypes.firstWhere(
      (t) => t.code == typeCode,
      orElse: () => ArticleTypeDto(code: typeCode, designation: code, suivieEnStock: false),
    );
    return type.designation;
  }

  List<Widget> _buildSelectionActions() {
    final bool hasSelection = _selectedArticleRefs.isNotEmpty;
    final List<Widget> actions = [];

    if (hasSelection) {
      actions.add(
        _buildActionButton(
          Icons.edit_outlined,
          'Modifier',
          _handleEditSelected,
        ),
      );
      actions.add(
        _buildActionButton(
          Icons.delete_outline,
          'Supprimer',
          _deleteSelectedArticles,
        ),
      );
    }

    actions.add(
      _buildActionButton(Icons.file_download_outlined, 'Exporter', () {}),
    );
    actions.add(_buildActionButton(Icons.print_outlined, 'Imprimer', () {}));

    return actions;
  }

  Widget _buildActionButton(
    IconData icon,
    String label,
    VoidCallback onPressed,
  ) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 18),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        foregroundColor: _articleAccentDeep,
        side: const BorderSide(color: _articleAccentDeep),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      ),
    );
  }

  Widget _buildSelectAllCheckbox() {
    // Use filtered records for select all
    final filtered = _filteredRecords;
    final int visibleCount = filtered.length;
    final int selectedInFiltered = filtered
        .where((r) => _selectedArticleRefs.contains(r.reference))
        .length;
    final bool isIndeterminate =
        selectedInFiltered > 0 && selectedInFiltered < visibleCount;
    final bool showChecked =
        visibleCount > 0 && selectedInFiltered == visibleCount;

    return Checkbox(
      value: isIndeterminate ? null : showChecked,
      tristate: true,
      checkColor: _articleAccentDeep,
      fillColor: WidgetStateProperty.all(Colors.white),
      side: const BorderSide(color: _articleAccentDeep, width: 1.4),
      onChanged: (value) {
        setState(() {
          if (value == true) {
            // Select all filtered records
            for (final record in filtered) {
              _selectedArticleRefs.add(record.reference);
            }
          } else {
            // Deselect all filtered records
            for (final record in filtered) {
              _selectedArticleRefs.remove(record.reference);
            }
          }
        });
      },
    );
  }

  void _handleRowSelection(String reference, bool isSelected) {
    setState(() {
      if (isSelected) {
        _selectedArticleRefs.add(reference);
      } else {
        _selectedArticleRefs.remove(reference);
      }
    });
  }

  void _toggleActif(String reference, bool isActive) {
    final index = _records.indexWhere((r) => r.reference == reference);
    if (index == -1) return;

    setState(() {
      final record = _records[index];
      _records[index] = record.copyWith(actif: isActive);
    });
  }

  void _toggleSerialise(String reference, bool isSerialise) {
    final index = _records.indexWhere((r) => r.reference == reference);
    if (index == -1) return;

    setState(() {
      final record = _records[index];
      _records[index] = record.copyWith(serialise: isSerialise);
    });
  }

  void _toggleSuiviEnStock(String reference, bool value) {
    final index = _records.indexWhere((r) => r.reference == reference);
    if (index == -1) return;

    setState(() {
      final record = _records[index];
      _records[index] = record.copyWith(suiviEnStock: value);
    });
  }

  Future<void> _handleEditSelected() async {
    if (_selectedArticleRefs.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez sélectionner un article à modifier'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    if (_selectedArticleRefs.length > 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez sélectionner un seul article à modifier'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final reference = _selectedArticleRefs.first;
    final record = _records.firstWhere(
      (element) => element.reference == reference,
    );

    _populateFormFromRecord(record);

    setState(() {
      _showForm = true;
      _activeSection = 'Fiche'; 
    });
  }

  void _populateFormFromRecord(ArticleRecord record) async {
    _referenceController.text = record.reference;
    _designationController.text = record.designation;
    _prixAchatController.text = record.prixHtArt?.toStringAsFixed(2) ?? '';
    _prixVenteController.text = record.prixVente?.toStringAsFixed(2) ?? '';
    _margeController.text = record.marge?.toStringAsFixed(2) ?? '';
    _tvaController.text = record.tvaArt?.toStringAsFixed(2) ?? '0.00';
    _documentationController.text = record.documentArt ?? '';
    _observationController.text = record.observationsArt ?? '';
    _arDesignationController.text = record.arDesign ?? '';
    _kilometrageTheoriqueController.text = record.kilometrageTheori?.toStringAsFixed(0) ?? '';

    setState(() {
      _selectedUniteCode = record.codeU?.isEmpty ?? true ? null : record.codeU;
      if (record.typeArt != null && record.typeArt!.trim().isNotEmpty) {
        final trimmedValue = record.typeArt!.trim();
        final typeCode = int.tryParse(trimmedValue);
        if (typeCode != null) {
          _selectedTypeCode = typeCode;
        } else {
          _selectedTypeCode = null;
          debugPrint('Warning: Could not parse TypeArt value: "$trimmedValue" as int');
        }
      } else {
        _selectedTypeCode = null;
      }
      _selectedFamilleCode =
          record.codeCatArt?.isEmpty ?? true ? null : record.codeCatArt;
      _selectedSousFamilleCode =
          record.codeSFamille?.isEmpty ?? true ? null : record.codeSFamille;
      _selectedSSFamilleCode =
          record.codeSSFamille?.isEmpty ?? true ? null : record.codeSSFamille;
      _selectedCategorieReparationCode =
          record.codeCategRep?.isEmpty ?? true ? null : record.codeCategRep;
      _selectedOrganeCode = record.codeOrgane?.isEmpty ?? true ? null : record.codeOrgane;
      _selectedPaysCode = record.codePays?.isEmpty ?? true ? null : record.codePays;
      _serialise = record.serialise ?? false;
      _etatActif = record.actifsArt ?? false;
      _suiviEnStock = record.suiviEnStock ?? false;
      _achatActif = record.achat ?? false;
      _venteActif = record.vente ?? false;
      
      // Load Type Article fields
      _typeTransport = record.typeArticleTransport ?? false;
      _typeMarchandise = record.typeArticleMarchandise ?? false;
      _typeService = record.typeArticleService ?? false;
      
      // Load Suivi fields
      if (record.suiviParKM == true) {
        _typeSuivi = 'km';
      } else if (record.suiviParLieu == true) {
        _typeSuivi = 'lieu';
      } else {
        _typeSuivi = null;
      }
      
      // Load Nature Article fields
      if (record.carburant == true) {
        _natureArticle = 'carburant';
      } else if (record.jet == true) {
        _natureArticle = 'jet';
      } else if (record.autres == true) {
        _natureArticle = 'autres';
      } else {
        _natureArticle = null;
      }
    });

    if (record.codeCatArt != null && record.codeCatArt!.isNotEmpty) {
      await _loadSousFamilles(record.codeCatArt!);
      if (record.codeSFamille != null && record.codeSFamille!.isNotEmpty) {
        await _loadSSFamilles(record.codeCatArt!, record.codeSFamille!);
      }
    }

    await _loadArticleEmplacements(record.reference);
    await _loadArticleMarques(record.reference);
    await _loadParamPneu(record.reference);
    await _loadArticleFournisseurs(record.reference);
    await _loadArticleTaxes(record.reference);
    await _loadArticleMagasin(record.reference);
    await _loadArticleStock(record.reference);
  }

  Future<void> _deleteSelectedArticles() async {
    if (_selectedArticleRefs.isEmpty) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmer la suppression'),
        content: Text(
          'Êtes-vous sûr de vouloir supprimer ${_selectedArticleRefs.length} article(s) ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Supprimer', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      final count = _selectedArticleRefs.length;
      final referencesToDelete = List<String>.from(_selectedArticleRefs);

      for (final reference in referencesToDelete) {
        await ArticleApiService.deleteArticle(reference);
      }

      setState(() {
        _records.removeWhere(
          (record) => referencesToDelete.contains(record.reference),
        );
        _selectedArticleRefs.clear();
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$count article(s) supprimé(s) avec succès'),
            backgroundColor: Colors.green,
          ),
        );
      }

      await _loadArticles();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors de la suppression: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  List<Widget> _buildColumnFilters() {
    return [
      _buildColumnFilterField('reference', 'Filtrer'),
      _buildColumnFilterField('designation', 'Filtrer'),
      const SizedBox.shrink(),
      _buildColumnFilterField('typeArticle', 'Filtrer'),
      _buildColumnFilterField('famille', 'Filtrer'),
      _buildColumnFilterField('sousFamille', 'Filtrer'),
      _buildColumnFilterField('ssFamille', 'Filtrer'),
      _buildColumnFilterField('categorieReparation', 'Filtrer'),
      const SizedBox.shrink(),
      _buildColumnFilterField('unite', 'Filtrer'),
      const SizedBox.shrink(),
      const SizedBox.shrink(),
      const SizedBox.shrink(),
    ];
  }

  Widget _buildColumnFilterField(String key, String hint) {
    final controller = _columnFilterControllers[key];
    if (controller == null) {
      return const SizedBox.shrink();
    }
    final textField = TextField(
      controller: controller,
      decoration: InputDecoration(
        hintText: hint,
        isDense: true,
        filled: true,
        fillColor: const Color(0xFFF8FAFF),
        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: primaryColor, width: 1.3),
        ),
      ),
      style: const TextStyle(fontSize: 12),
    );

    return textField;
  }

  Widget _buildMobileFilters() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.filter_list, color: _articleAccentDeep),
              const SizedBox(width: 8),
              Text(
                'Filtres de recherche',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: _articleAccentDeep.withOpacity(0.8),
                  fontSize: 16,
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: () {
                  setState(() {
                    for (var controller in _columnFilterControllers.values) {
                      controller.clear();
                    }
                  });
                },
                child: const Text('Réinitialiser'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildMobileFilterGrid(),
        ],
      ),
    );
  }

  Widget _buildMobileFilterGrid() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildColumnFilterField('reference', 'Référence'),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildColumnFilterField('designation', 'Désignation'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildColumnFilterField('typeArticle', 'Type article'),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildColumnFilterField('famille', 'Famille'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildColumnFilterField('sousFamille', 'Sous famille'),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildColumnFilterField('ssFamille', 'SS famille'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildColumnFilterField(
                'categorieReparation',
                'Catégorie réparation',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildColumnFilterField('unite', 'Unité'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        children: [
          Icon(Icons.inventory_outlined, color: Colors.grey[400], size: 60),
          const SizedBox(height: 12),
          Text(
            'Aucun article ne correspond aux critères sélectionnés.',
            style: TextStyle(color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  Widget _buildPaginationControls() {
    if (_totalCount == 0) return const SizedBox.shrink();

    final startItem = ((_currentPage - 1) * _pageSize) + 1;
    final endItem = (_currentPage * _pageSize).clamp(0, _totalCount);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey[300]!, width: 1)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              const Text(
                'Afficher:',
                style: TextStyle(fontSize: 12, color: Color(0xFF475467)),
              ),
              const SizedBox(width: 8),
              DropdownButton<int>(
                value: _pageSize,
                items:
                    [25, 50, 100, 200]
                        .map(
                          (size) => DropdownMenuItem(
                            value: size,
                            child: Text(
                              '$size',
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                        )
                        .toList(),
                onChanged: (value) {
                  if (value != null) _changePageSize(value);
                },
                underline: const SizedBox(),
                style: const TextStyle(fontSize: 12, color: Color(0xFF1F2937)),
              ),
              const SizedBox(width: 16),
              Text(
                'Résultats $startItem-$endItem sur $_totalCount',
                style: const TextStyle(fontSize: 12, color: Color(0xFF475467)),
              ),
            ],
          ),

          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.first_page, size: 20),
                onPressed: _hasPreviousPage ? () => _goToPage(1) : null,
                color: _hasPreviousPage ? _articleAccentDeep : Colors.grey,
                padding: const EdgeInsets.all(8),
                constraints: const BoxConstraints(),
              ),
              const SizedBox(width: 4),

              IconButton(
                icon: const Icon(Icons.chevron_left, size: 20),
                onPressed:
                    _hasPreviousPage ? () => _goToPage(_currentPage - 1) : null,
                color: _hasPreviousPage ? _articleAccentDeep : Colors.grey,
                padding: const EdgeInsets.all(8),
                constraints: const BoxConstraints(),
              ),
              const SizedBox(width: 8),

              Text(
                'Page $_currentPage sur $_totalPages',
                style: const TextStyle(fontSize: 12, color: Color(0xFF1F2937)),
              ),
              const SizedBox(width: 8),

              // Next page
              IconButton(
                icon: const Icon(Icons.chevron_right, size: 20),
                onPressed:
                    _hasNextPage ? () => _goToPage(_currentPage + 1) : null,
                color: _hasNextPage ? _articleAccentDeep : Colors.grey,
                padding: const EdgeInsets.all(8),
                constraints: const BoxConstraints(),
              ),
              const SizedBox(width: 4),

              // Last page
              IconButton(
                icon: const Icon(Icons.last_page, size: 20),
                onPressed: _hasNextPage ? () => _goToPage(_totalPages) : null,
                color: _hasNextPage ? _articleAccentDeep : Colors.grey,
                padding: const EdgeInsets.all(8),
                constraints: const BoxConstraints(),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class EmplacementMagasinRecord {
  String? codeLocation;
  String? designationLocation;
  String? codeFilial;

  EmplacementMagasinRecord({
    this.codeLocation,
    this.designationLocation,
    this.codeFilial,
  });
}

class FilialeStockRecord {
  String? codeFilial;
  final TextEditingController stockMinController;
  final TextEditingController stockMaxController;

  FilialeStockRecord({
    this.codeFilial,
    required this.stockMinController,
    required this.stockMaxController,
  });
}

class ArticleFournisseurRecord {
  String? codeFRS;
  String? intituleFRS;
  final TextEditingController refFournissController;
  final TextEditingController designationFrsController;
  final TextEditingController prixAchatController;
  final TextEditingController remiseController;
  final TextEditingController tvaController;

  ArticleFournisseurRecord({
    this.codeFRS,
    this.intituleFRS,
    required this.refFournissController,
    required this.designationFrsController,
    required this.prixAchatController,
    required this.remiseController,
    required this.tvaController,
  });
}

class MarqueRecord {
  String? codeMarque;
  String? designationMarque;

  MarqueRecord({
    this.codeMarque,
    this.designationMarque,
  });
}

class ArticleTaxeRecord {
  String? codeCat;
  String? codeF;
  String? cgnum;
  String? codeS;
  String? codeTaxe1; 
  String? codeTaxe2; 
  String? codeTaxe3;

  ArticleTaxeRecord({
    this.codeCat,
    this.codeF,
    this.cgnum,
    this.codeS,
    this.codeTaxe1,
    this.codeTaxe2,
    this.codeTaxe3,
  });
}

class ArticleStockRecord {
  String? codeFiliale;
  final TextEditingController prixUnitaireController;
  final TextEditingController qteAcheterController;
  final TextEditingController qteConsommeeController;
  final TextEditingController qteEnStockController;

  ArticleStockRecord({
    this.codeFiliale,
    TextEditingController? prixUnitaireController,
    TextEditingController? qteAcheterController,
    TextEditingController? qteConsommeeController,
    TextEditingController? qteEnStockController,
  })  : prixUnitaireController = prixUnitaireController ?? TextEditingController(),
        qteAcheterController = qteAcheterController ?? TextEditingController(),
        qteConsommeeController = qteConsommeeController ?? TextEditingController(),
        qteEnStockController = qteEnStockController ?? TextEditingController();

  ArticleStockRecord copyWith({String? codeFiliale}) {
    return ArticleStockRecord(
      codeFiliale: codeFiliale ?? this.codeFiliale,
      prixUnitaireController: prixUnitaireController,
      qteAcheterController: qteAcheterController,
      qteConsommeeController: qteConsommeeController,
      qteEnStockController: qteEnStockController,
    );
  }

  void dispose() {
    prixUnitaireController.dispose();
    qteAcheterController.dispose();
    qteConsommeeController.dispose();
    qteEnStockController.dispose();
  }
}

class ArticleRecord {
  ArticleRecord({
    required this.reference,
    required this.designation,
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
    this.serialise,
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
  });

  final String reference;
  final String designation;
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
  final bool? serialise;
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

  // Computed properties for table display
  String get typeArticleDisplay => typeArt ?? '';
  String get famille => codeCatArt ?? '';
  String get sousFamille => codeSFamille ?? '';
  String get ssFamille => codeSSFamille ?? '';
  String get categorieReparation => codeCategRep ?? '';
  bool get actif => actifsArt ?? false;
  String get unite => codeU ?? '';

  factory ArticleRecord.fromDto(ArticleDto dto) {
    return ArticleRecord(
      reference: dto.refArtic,
      designation: dto.designationArt,
      codeCatArt: dto.codeCatArt,
      codePays: dto.codePays,
      actifsArt: dto.actifsArt,
      stockMinArt: dto.stockMinArt,
      stockInitArt: dto.stockInitArt,
      qteEnStock: dto.qteEnStock,
      prixHtArt: dto.prixHtArt,
      tvaArt: dto.tvaArt,
      documentArt: dto.documentArt,
      observationsArt: dto.observationsArt,
      serialise: dto.serial,
      photoArt: dto.photoArt,
      photoCam: dto.photoCam,
      codeOrgane: dto.codeOrgane,
      codeCategRep: dto.codeCategRep,
      kilometrageTheori: dto.kilometrageTheori,
      stockMaxiArt: dto.stockMaxiArt,
      codeU: dto.codeU,
      prixVente: dto.prixVente,
      qte: dto.qte,
      marge: dto.marge,
      arDesign: dto.arDesign,
      suiviEnStock: dto.suiviEnStock,
      suiviParKM: dto.suiviParKM,
      suiviParLieu: dto.suiviParLieu,
      typeArticleTransport: dto.typeArticleTransport,
      typeArticleMarchandise: dto.typeArticleMarchandise,
      typeArticle: dto.typeArticle,
      achat: dto.achat,
      vente: dto.vente,
      carburant: dto.carburant,
      jet: dto.jet,
      autres: dto.autres,
      typeArticleService: dto.typeArticleService,
      codeSFamille: dto.codeSFamille,
      codeSSFamille: dto.codeSSFamille,
      typeArt: dto.typeArt,
    );
  }

  ArticleRecord copyWith({
    bool? serialise,
    bool? actif,
    bool? suiviEnStock,
    bool? achat,
    bool? vente,
  }) {
    return ArticleRecord(
      reference: reference,
      designation: designation,
      codeCatArt: codeCatArt,
      codePays: codePays,
      actifsArt: actif ?? actifsArt,
      stockMinArt: stockMinArt,
      stockInitArt: stockInitArt,
      qteEnStock: qteEnStock,
      prixHtArt: prixHtArt,
      tvaArt: tvaArt,
      documentArt: documentArt,
      observationsArt: observationsArt,
      serialise: serialise ?? this.serialise,
      photoArt: photoArt,
      photoCam: photoCam,
      codeOrgane: codeOrgane,
      codeCategRep: codeCategRep,
      kilometrageTheori: kilometrageTheori,
      stockMaxiArt: stockMaxiArt,
      codeU: codeU,
      prixVente: prixVente,
      qte: qte,
      marge: marge,
      arDesign: arDesign,
      suiviEnStock: suiviEnStock ?? this.suiviEnStock,
      suiviParKM: suiviParKM,
      suiviParLieu: suiviParLieu,
      typeArticleTransport: typeArticleTransport,
      typeArticleMarchandise: typeArticleMarchandise,
      typeArticle: typeArticle,
      achat: achat ?? this.achat,
      vente: vente ?? this.vente,
      carburant: carburant,
      jet: jet,
      autres: autres,
      typeArticleService: typeArticleService,
      codeSFamille: codeSFamille,
      codeSSFamille: codeSSFamille,
      typeArt: typeArt,
    );
  }
}

class _ArticleRow extends StatelessWidget {
  const _ArticleRow({
    required this.record,
    required this.familleLabel,
    required this.sousFamilleLabel,
    required this.ssFamilleLabel,
    required this.categorieReparationLabel,
    required this.uniteLabel,
    required this.typeLabel,
    required this.isSelected,
    required this.onSelected,
    required this.onEtatChanged,
    required this.onSerialiseChanged,
    required this.onSuiviEnStockChanged,
  });

  final ArticleRecord record;
  final String familleLabel;
  final String sousFamilleLabel;
  final String ssFamilleLabel;
  final String categorieReparationLabel;
  final String uniteLabel;
  final String typeLabel;
  final bool isSelected;
  final ValueChanged<bool> onSelected;
  final ValueChanged<bool> onEtatChanged;
  final ValueChanged<bool> onSerialiseChanged;
  final ValueChanged<bool> onSuiviEnStockChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 3),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 42,
            child: Checkbox(
              value: isSelected,
              onChanged: (value) => onSelected(value ?? false),
              checkColor: _articleAccentDeep,
              fillColor: WidgetStateProperty.all(Colors.white),
              side: const BorderSide(color: _articleAccentDeep, width: 1.4),
            ),
          ),
          const SizedBox(width: 12),
          _buildTextCell(record.reference, width: 120, isCode: true),
          const SizedBox(width: 20),
          _buildTextCell(record.designation, width: 260, isBold: true),
          const SizedBox(width: 20),
          SizedBox(
            width: 90,
            child: Center(
              child: Checkbox(
                value: record.serialise ?? false,
                onChanged: (value) {
                  if (value != null) onSerialiseChanged(value);
                },
              ),
            ),
          ),
          const SizedBox(width: 20),
          _buildTextCell(typeLabel, width: 150),
          const SizedBox(width: 20),
          _buildTextCell(familleLabel, width: 150),
          const SizedBox(width: 20),
          _buildTextCell(sousFamilleLabel, width: 150),
          const SizedBox(width: 20),
          _buildTextCell(ssFamilleLabel, width: 150),
          const SizedBox(width: 20),
          _buildTextCell(categorieReparationLabel, width: 190),
          const SizedBox(width: 20),
          SizedBox(
            width: 80,
            child: Center(
              child: Checkbox(
                value: record.actif,
                onChanged: (value) {
                  if (value != null) onEtatChanged(value);
                },
              ),
            ),
          ),
          const SizedBox(width: 20),
          _buildTextCell(uniteLabel, width: 100),
          const SizedBox(width: 20),
          SizedBox(
            width: 120,
            child: Center(
              child: Checkbox(
                value: record.suiviEnStock ?? false,
                onChanged: (value) {
                  if (value != null) onSuiviEnStockChanged(value);
                },
              ),
            ),
          ),
          const SizedBox(width: 20),
          SizedBox(
            width: 80,
            child: Center(
              child: Checkbox(value: record.achat ?? false, onChanged: (_) {}),
            ),
          ),
          const SizedBox(width: 20),
          SizedBox(
            width: 80,
            child: Center(
              child: Checkbox(value: record.vente ?? false, onChanged: (_) {}),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextCell(
    String text, {
    required double width,
    bool isBold = false,
    bool isCode = false,
  }) {
    return SizedBox(
      width: width,
      child: Text(
        text,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontWeight: isBold || isCode ? FontWeight.w600 : FontWeight.w400,
          color: isCode ? _articleAccentDeep : const Color(0xFF111827),
        ),
      ),
    );
  }
}

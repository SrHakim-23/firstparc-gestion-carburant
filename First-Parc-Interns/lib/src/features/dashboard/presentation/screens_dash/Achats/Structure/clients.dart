// ignore_for_file: unused_element

import 'package:flutter/material.dart';
import 'package:First_Parc_Web/src/core/constants/constants.dart';
import 'package:First_Parc_Web/src/core/services/client_api_service.dart';
import 'package:First_Parc_Web/src/core/services/pays_api_service.dart';
import 'package:First_Parc_Web/src/core/services/region_api_service.dart';
import 'package:First_Parc_Web/src/core/services/mode_reglement_api_service.dart';
import 'package:First_Parc_Web/src/core/services/compte_g_api_service.dart';
import 'package:First_Parc_Web/src/core/services/cat_compta_api_service.dart';
import 'package:First_Parc_Web/src/core/services/article_api_service.dart';
import 'package:First_Parc_Web/src/shared/widgets/gradient_table_card.dart';
import 'package:First_Parc_Web/src/shared/widgets/searchable_dropdown.dart';
import 'package:First_Parc_Web/src/shared/widgets/toggle_list.dart';

// Color scheme aligned with fournisseur page
const Color customPrimaryColor = Color(0xFF1565C0);
const Color customSecondaryColor = Color(0xFF0D47A1);
const Color customAccentColor = Color(0xFF2196F3);
const Color customBackgroundColor = Color(0xFFE3F2FD);
const Color customSurfaceColor = Color(0xFFFFFFFF);
const Color customTextColor = Color(0xFF212121);
const Color customSubtextColor = Color(0xFF757575);

class ClientsPage extends StatefulWidget {
  const ClientsPage({super.key});

  @override
  State<ClientsPage> createState() => _ClientsPageState();
}

class _ClientsPageState extends State<ClientsPage> with TickerProviderStateMixin {
  final ScrollController _tableScrollController = ScrollController();
  final Set<String> _selectedClientCodes = {};
  bool _showForm = false;
  bool _isLoading = true;
  bool _showFilters = false;
  String? _editingClientCode; // null when creating, client code when editing

  // Form controllers
  final _codeController = TextEditingController();
  final _intituleController = TextEditingController();
  final _activiteController = TextEditingController();
  final _typeController = TextEditingController();
  final _groupeController = TextEditingController();
  final _emailController = TextEditingController();
  final _telephoneController = TextEditingController();
  final _gsmController = TextEditingController();
  final _siteController = TextEditingController();
  final _adresseController = TextEditingController();
  final _villeController = TextEditingController();
  final _codePostalController = TextEditingController();
  final _matriculeFiscaleController = TextEditingController();
  final _abreviationController = TextEditingController();
  final _observationsController = TextEditingController();
  final _arIntituleController = TextEditingController();
  final _typeParametreController = TextEditingController();
  final _formuleController = TextEditingController();
  final _distanceConventionnelleController = TextEditingController();
  final _distanceParClientController = TextEditingController();
  final _dateFinExoController = TextEditingController();
  final _dateRechargeController = TextEditingController();
  final _dateFCController = TextEditingController();
  final _tauxRetenuController = TextEditingController();
  final _tauxRetenuSurTVAController = TextEditingController();
  final _plafondRetenuController = TextEditingController();
  final _nbreJoursController = TextEditingController();
  final _timbreMontantController = TextEditingController();
  final _numAttestationExoController = TextEditingController();
  final _dateDebutExoController = TextEditingController();

  bool _etatActif = true;
  bool _principalActif = false;
  bool _facturationProduit = false;
  bool _facturationUnite = false;
  bool _exonereActif = false;
  String? _selectedDateType; // 'decharge' or 'fc' for radio buttons
  String?
  _selectedDistanceType; // 'conventionnelle' or 'parClient' for radio buttons

  // Pays, Region, ModeReglement, CompteG, CatCompta, Articles and other dropdowns
  List<PaysDto> _pays = [];
  List<RegionDto> _regions = [];
  List<ModeReglementDto> _modesReglement = [];
  List<CompteGDto> _comptesG = [];
  List<CatComptaDto> _catComptas = [];
  List<ArticleDto> _produits = [];
  String? _selectedPaysCode;
  String? _selectedRegionCode;
  String? _selectedModeReglementCode;
  String? _selectedCompteGCode;
  String? _selectedPlanComptableCode;
  String? _selectedProduitDesignation;

  final Map<String, String> _columnFilters = {
    'code': '',
    'intitule': '',
    'activite': '',
    'adresse': '',
    'ville': '',
    'codePostal': '',
    'region': '',
    'pays': '',
    'telephone': '',
    'gsm': '',
    'email': '',
    'site': '',
    'observations': '',
    'type': '',
    'matriculeFiscale': '',
    'arIntitule': '',
    'typeParametre': '',
    'formule': '',
    'articleFacturation': '',
    'abreviation': '',
    'groupeClient': '',
    'modeReglement': '',
    'distanceConventionnelle': '',
    'distanceParClient': '',
    'dateFinExo': '',
    'dateRecharge': '',
    'dateFC': '',
  };

  late final Map<String, TextEditingController> _columnFilterControllers;
  final List<ClientRecord> _records = [];

  // Pagination state
  int _currentPage = 1;
  int _pageSize = 25; // Initial page size set to 25
  int _totalCount = 0;
  int _totalPages = 1;
  bool _hasNextPage = false;
  bool _hasPreviousPage = false;

  List<ClientRecord> get _filteredRecords {
    return _records.where((record) {
      return _matchesFilter('code', record.code) &&
          _matchesFilter('intitule', record.intitule) &&
          _matchesFilter('activite', record.activite) &&
          _matchesFilter('adresse', record.adresse) &&
          _matchesFilter('ville', record.ville) &&
          _matchesFilter('codePostal', record.codePostal) &&
          _matchesFilter('region', record.region) &&
          _matchesFilter('pays', record.pays) &&
          _matchesFilter('telephone', record.telephone) &&
          _matchesFilter('gsm', record.gsm) &&
          _matchesFilter('email', record.email) &&
          _matchesFilter('site', record.site) &&
          _matchesFilter('observations', record.observations) &&
          _matchesFilter('type', record.type) &&
          _matchesFilter('matriculeFiscale', record.matriculeFiscale) &&
          _matchesFilter('arIntitule', record.arIntitule) &&
          _matchesFilter('typeParametre', record.typeParametre) &&
          _matchesFilter('formule', record.formule) &&
          _matchesFilter('articleFacturation', record.articleFacturation) &&
          _matchesFilter('abreviation', record.abreviation) &&
          _matchesFilter('groupeClient', record.groupeClient) &&
          _matchesFilter('modeReglement', record.modeReglement) &&
          _matchesFilter('distanceConventionnelle', record.distanceConventionnelle) &&
          _matchesFilter('distanceParClient', record.distanceParClient) &&
          _matchesFilter('dateFinExo', record.dateFinExo) &&
          _matchesFilter('dateRecharge', record.dateRecharge) &&
          _matchesFilter('dateFC', record.dateFC);
    }).toList();
  }

  List<ClientRecord> get _paginatedRecords {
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

  void _goToPage(int page) {
    if (page < 1 || page > _totalPages) return;
    setState(() {
      _currentPage = page;
    });
  }

  void _changePageSize(int newSize) {
    setState(() {
      _pageSize = newSize;
      _currentPage = 1; // Reset to first page when changing page size
    });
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
  void initState() {
    super.initState();
    _columnFilterControllers = {
      for (final entry in _columnFilters.entries)
        entry.key: TextEditingController(text: entry.value)..addListener(() {
          setState(() {
            _columnFilters[entry.key] =
                _columnFilterControllers[entry.key]!.text;
            // Reset to first page when filters change
            _currentPage = 1;
          });
        }),
    };
    _loadClients();
    _loadPays();
    _loadRegions();
    _loadModesReglement();
    _loadComptesG();
    _loadCatComptas();
    _loadProduits();
  }

  Future<void> _loadCatComptas() async {
    try {
      final catComptas = await CatComptaApiService.getCatComptas();
      setState(() {
        _catComptas = catComptas;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Erreur lors du chargement des catégories comptables: $e',
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _loadComptesG() async {
    try {
      final comptesG = await CompteGApiService.getComptesG();
      setState(() {
        _comptesG = comptesG;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors du chargement des comptes: $e'),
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

  Future<void> _loadRegions() async {
    try {
      final regions = await RegionApiService.getRegions();
      setState(() {
        _regions = regions;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors du chargement des régions: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _loadModesReglement() async {
    try {
      final modesReglement = await ModeReglementApiService.getModesReglement();
      setState(() {
        _modesReglement = modesReglement;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Erreur lors du chargement des modes de règlement: $e',
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _loadProduits() async {
    try {
      final produits = await ArticleApiService.getArticles();
      setState(() {
        _produits = produits;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors du chargement des produits: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _loadClients() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final clients = await ClientApiService.getClients();
      setState(() {
        _records.clear();
        _records.addAll(
          clients.map(
            (dto) => ClientRecord(
              code: dto.code,
              intitule: dto.intitule,
              activite: dto.activite ?? '',
              adresse: dto.adresse ?? '',
              ville: dto.ville ?? '',
              codePostal: dto.codePostal ?? '',
              region: dto.region ?? '',
              pays: dto.codePays ?? '',
              etat: dto.etat == 1,
              type: dto.type ?? '',
              matriculeFiscale: dto.matriculeFiscale ?? '',
              groupeClient: dto.codeGoupClient ?? '',
              modeReglement: dto.modeReglement ?? '',
              timbre: dto.timbre ?? false,
              principal: dto.principal ?? false,
              facturationParProduit: dto.facturationParProduit ?? false,
              facturationParUnite: dto.facturationParUnite ?? false,
              exonere: dto.exonore ?? false,
              articleFacturation: dto.produit ?? '',
              arIntitule: dto.arIntitule ?? '',
              typeParametre: dto.typeParametre ?? '',
              formule: dto.formule ?? '',
              distanceConventionnelle: dto.distanceConv?.toString() ?? '',
              distanceParClient: dto.distanceParClient?.toString() ?? '',
              dateFinExo: dto.dateFinExo ?? '',
              dateRecharge: dto.nbrJrs_DateDecharge?.toString() ?? '',
              dateFC: dto.nbrJrs_DateFC?.toString() ?? '',
              email: dto.email ?? '',
              telephone: dto.telephone ?? '',
              gsm: dto.portable ?? '',
              abreviation: dto.abreviation ?? '',
              site: dto.site ?? '',
              observations: dto.observations ?? '',
            ),
          ),
        );
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors du chargement des clients: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _tableScrollController.dispose();
    for (final controller in _columnFilterControllers.values) {
      controller.dispose();
    }
    _codeController.dispose();
    _intituleController.dispose();
    _activiteController.dispose();
    _typeController.dispose();
    _groupeController.dispose();
    _emailController.dispose();
    _telephoneController.dispose();
    _gsmController.dispose();
    _siteController.dispose();
    _adresseController.dispose();
    _villeController.dispose();
    _codePostalController.dispose();
    _matriculeFiscaleController.dispose();
    _abreviationController.dispose();
    _observationsController.dispose();
    _arIntituleController.dispose();
    _typeParametreController.dispose();
    _formuleController.dispose();
    _distanceConventionnelleController.dispose();
    _distanceParClientController.dispose();
    _dateFinExoController.dispose();
    _dateRechargeController.dispose();
    _dateFCController.dispose();
    _tauxRetenuController.dispose();
    _tauxRetenuSurTVAController.dispose();
    _plafondRetenuController.dispose();
    _nbreJoursController.dispose();
    _timbreMontantController.dispose();
    _numAttestationExoController.dispose();
    _dateDebutExoController.dispose();
    super.dispose();
  }

  bool _matchesFilter(String key, String value) {
    final filter = _columnFilters[key];
    if (filter == null || filter.trim().isEmpty) return true;
    return value.toLowerCase().contains(filter.trim().toLowerCase());
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.of(context).size.width < 1000) {
      return Container(
        color: const Color(0xFFF7F8FC),
        width: double.infinity,
        height: double.infinity,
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
              const SizedBox(height: 20),
              if (_showForm) ...[
                _buildClientForm(context),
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
        await _loadClients();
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
                if (_showFilters) ...[
                  const SizedBox(height: 20),
                  _buildMobileFilters(),
                ],
                const SizedBox(height: 20),
                if (_filteredRecords.isEmpty && !_isLoading && _records.isNotEmpty) _buildEmptyState(),
                if (_records.isEmpty && !_isLoading) _buildEmptyState(),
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
                          colors: [customSecondaryColor, customAccentColor],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(10),
                        ),
                      ),
                      title: Padding(
                        padding: const EdgeInsets.all(10),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Code : ${record.code}',
                                        style: Theme.of(
                                          context,
                                        ).textTheme.titleMedium!.copyWith(
                                          fontWeight: FontWeight.bold,
                                          color: customSecondaryColor,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          record.intitule,
                                          style: Theme.of(
                                            context,
                                          ).textTheme.bodyMedium!.copyWith(
                                            color: Colors.grey[800],
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Activité : ${record.activite.isEmpty ? "-" : record.activite}',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodyMedium!.copyWith(
                                      color: Colors.grey[600],
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            _buildStatusBadge(record.etat),
                          ],
                        ),
                      ),
                      expandedTitle: Padding(
                        padding: const EdgeInsets.all(10),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Code : ${record.code}',
                                        style: Theme.of(
                                          context,
                                        ).textTheme.titleMedium!.copyWith(
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          record.intitule,
                                          style: Theme.of(
                                            context,
                                          ).textTheme.bodyMedium!.copyWith(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Activité : ${record.activite.isEmpty ? "-" : record.activite}',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodyMedium!.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            _buildStatusBadge(record.etat),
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
                            color: customSecondaryColor,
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
                                    'Adresse',
                                    record.adresse,
                                  ),
                                  _buildMobileDetailRow('Ville', record.ville),
                                  _buildMobileDetailRow(
                                    'Code Postal',
                                    record.codePostal,
                                  ),
                                  _buildMobileDetailRow(
                                    'Région',
                                    record.region,
                                  ),
                                  _buildMobileDetailRow('Pays', record.pays),
                                  _buildMobileDetailRow(
                                    'N°Téléphone',
                                    record.telephone,
                                  ),
                                  _buildMobileDetailRow('N° GSM', record.gsm),
                                  _buildMobileDetailRow('E-mail', record.email),
                                  _buildMobileDetailRow('Site', record.site),
                                  _buildMobileDetailRow(
                                    'Observations',
                                    record.observations,
                                  ),
                                  _buildMobileDetailRow('Type', record.type),
                                  _buildMobileDetailRow(
                                    'Matricule Fiscale',
                                    record.matriculeFiscale,
                                  ),
                                  _buildMobileDetailRow(
                                    'Principal',
                                    record.principal ? 'Oui' : 'Non',
                                  ),
                                  _buildMobileDetailRow(
                                    'AR_Intitulé',
                                    record.arIntitule,
                                  ),
                                  _buildMobileDetailRow(
                                    'TypeParametre',
                                    record.typeParametre,
                                  ),
                                  _buildMobileDetailRow(
                                    'Formule',
                                    record.formule,
                                  ),
                                  _buildMobileDetailRow(
                                    'Article Facturation',
                                    record.articleFacturation,
                                  ),
                                  _buildMobileDetailRow(
                                    'Timbre',
                                    record.timbre ? 'Oui' : 'Non',
                                  ),
                                  _buildMobileDetailRow(
                                    'Abreviation',
                                    record.abreviation,
                                  ),
                                  _buildMobileDetailRow(
                                    'Groupe Client',
                                    record.groupeClient,
                                  ),
                                  _buildMobileDetailRow(
                                    'Facturation produit',
                                    record.facturationParProduit
                                        ? 'Oui'
                                        : 'Non',
                                  ),
                                  _buildMobileDetailRow(
                                    'Facturation unité',
                                    record.facturationParUnite ? 'Oui' : 'Non',
                                  ),
                                  _buildMobileDetailRow(
                                    'Mode règlement',
                                    record.modeReglement,
                                  ),
                                  _buildMobileDetailRow(
                                    'Distance Conv.',
                                    record.distanceConventionnelle,
                                  ),
                                  _buildMobileDetailRow(
                                    'Distance Client',
                                    record.distanceParClient,
                                  ),
                                  _buildMobileDetailRow(
                                    'Date Fin Exo',
                                    record.dateFinExo,
                                  ),
                                  _buildMobileDetailRow(
                                    'Exonéré',
                                    record.exonere ? 'Oui' : 'Non',
                                  ),
                                  _buildMobileDetailRow(
                                    'Date Décharge',
                                    record.dateRecharge,
                                  ),
                                  _buildMobileDetailRow(
                                    'Date FC',
                                    record.dateFC,
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      const Text(
                                        'État :',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w600,
                                          color: Color(0xFF374151),
                                          fontSize: 14,
                                        ),
                                      ),
                                      Switch(
                                        value: record.etat,
                                        onChanged:
                                            (value) =>
                                                _toggleEtat(record.code, value),
                                        activeColor: customSecondaryColor,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const Divider(
                              color: customSecondaryColor,
                              height: 2,
                              thickness: 2,
                            ),
                            OverflowBar(
                              alignment: MainAxisAlignment.spaceAround,
                              children: [
                                TextButton(
                                  onPressed: () {
                                    setState(() {
                                      _selectedClientCodes.clear();
                                      _selectedClientCodes.add(record.code);
                                    });
                                    _handleModify();
                                  },
                                  child: const Icon(
                                    Icons.edit_outlined,
                                    color: Colors.green,
                                  ),
                                ),
                                TextButton(
                                  onPressed: () {
                                    setState(() {
                                      _selectedClientCodes.clear();
                                      _selectedClientCodes.add(record.code);
                                    });
                                    _handleDelete();
                                  },
                                  child: const Icon(
                                    Icons.delete_outline,
                                    color: Colors.red,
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

  Widget _buildStatusBadge(bool isActive) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color:
            isActive
                ? Colors.green.withOpacity(0.12)
                : Colors.grey.withOpacity(0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color:
              isActive
                  ? Colors.green.withOpacity(0.4)
                  : Colors.grey.withOpacity(0.4),
          width: 0.8,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isActive ? Icons.check_circle_rounded : Icons.do_not_disturb_on,
            size: 14,
            color: isActive ? Colors.green[700] : Colors.grey[700],
          ),
          const SizedBox(width: 4),
          Text(
            isActive ? 'Actif' : 'Désactivé',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: isActive ? Colors.green[700] : Colors.grey[700],
            ),
          ),
        ],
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
              value.isEmpty ? '-' : value,
              style: const TextStyle(color: Color(0xFF4B5563), fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final bool isMobile = MediaQuery.of(context).size.width < 1000;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0D47A1), Color(0xFF42A5F5)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0D47A1).withOpacity(0.18),
            blurRadius: 28,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child:
          isMobile
              ? Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Clients',
                              style: Theme.of(
                                context,
                              ).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Gestion de la structure des clients',
                              style: Theme.of(
                                context,
                              ).textTheme.bodyMedium?.copyWith(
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
                          'Clients',
                          style: Theme.of(
                            context,
                          ).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Gestion de la structure des clients',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: Colors.white.withOpacity(0.9)),
                        ),
                      ],
                    ),
                  ),
                  FilledButton.icon(
                        onPressed: () {
                          if (MediaQuery.of(context).size.width < 1000) {
                            if (_showForm && _editingClientCode != null) {
                              _clearForm();
                              setState(() {
                                _showForm = false;
                              });
                            } else {
                              _showMobileFormDialog();
                            }
                            return;
                          }
                          if (_showForm && _editingClientCode != null) {
                            // Cancel editing
                            _clearForm();
                            setState(() {
                              _showForm = false;
                            });
                          } else {
                            setState(() {
                              _showForm = !_showForm;
                              if (!_showForm) {
                                _clearForm();
                              }
                            });
                          }
                        },
                        icon: Icon(
                          _editingClientCode != null
                              ? Icons.close
                              : Icons.person_add_alt_1,
                        ),
                        label: Text(
                          _editingClientCode != null
                              ? 'Annuler la modification'
                              : (_showForm
                                  ? 'Fermer le formulaire'
                                  : 'Nouveau client'),
                        ),
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: const Color(0xFF0D47A1),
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
    );
  }

  Widget _buildMobileHeaderActions(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton.icon(
          onPressed: () {
            if (_showForm && _editingClientCode != null) {
              _clearForm();
              setState(() {
                _showForm = false;
              });
            } else {
              _showMobileFormDialog();
            }
          },
          icon: Icon(
            _editingClientCode != null ? Icons.close : Icons.person_add_alt_1,
          ),
          label: Text(
            _editingClientCode != null
                ? 'Annuler la modification'
                : (_showForm ? 'Fermer le formulaire' : 'Nouveau client'),
          ),
          style: FilledButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: const Color(0xFF0D47A1),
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

  Future<void> _showMobileFormDialog() async {
    await showDialog(
      context: context,
      builder:
          (context) => Dialog(
            insetPadding: const EdgeInsets.all(16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: SingleChildScrollView(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: _buildClientForm(context),
              ),
            ),
          ),
    );
    _clearForm();
    setState(() {
      _showForm = false;
    });
  }

  Widget _buildClientForm(BuildContext context) {
    final bool isMobile = MediaQuery.of(context).size.width < 1000;
    final labelStyle = TextStyle(
      fontWeight: FontWeight.w600,
      color: customSecondaryColor,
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

    Widget buildIdentificationColumn() {
      // Define the content of the identification column
      Widget content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          buildField(
            '',
            TextFormField(
              controller: _codeController,
              enabled: _editingClientCode == null, // Disable when editing
              decoration: _formFieldDecoration().copyWith(labelText: 'Code *'),
            ),
          ),
          const SizedBox(height: rowGap),
          buildField(
            '',
            TextFormField(
              controller: _intituleController,
              decoration: _formFieldDecoration().copyWith(
                labelText: 'Intitulé *',
              ),
            ),
          ),
          const SizedBox(height: rowGap),
          buildField(
            '',
            TextFormField(
              controller: _activiteController,
              decoration: _formFieldDecoration().copyWith(
                labelText: 'Activité *',
              ),
            ),
          ),
          const SizedBox(height: rowGap),
          Row(
            children: [
              Expanded(
                child: buildField(
                  '',
                  TextFormField(
                    controller: _siteController,
                    decoration: _formFieldDecoration().copyWith(
                      labelText: 'Site',
                    ),
                  ),
                ),
              ),
              const SizedBox(width: columnGap),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('État :', style: labelStyle.copyWith(fontSize: 11)),
                      Checkbox(
                        value: _etatActif,
                        onChanged: (value) {
                          if (value != null) {
                            setState(() {
                              _etatActif = value;
                            });
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: rowGap),
          buildField(
            '',
            TextFormField(
              controller: _matriculeFiscaleController,
              decoration: _formFieldDecoration().copyWith(
                labelText: 'Mat Fisc',
              ),
            ),
          ),
          const SizedBox(height: rowGap),
          buildField(
            '',
            TextFormField(
              controller: _typeController,
              decoration: _formFieldDecoration().copyWith(labelText: 'Type'),
            ),
          ),
          const SizedBox(height: rowGap),
          Row(
            children: [
              Expanded(
                child: buildField(
                  '',
                  TextFormField(
                    controller: _groupeController,
                    decoration: _formFieldDecoration().copyWith(
                      labelText: 'Groupe Client',
                    ),
                  ),
                ),
              ),
              const SizedBox(width: columnGap),
              Expanded(
                child: buildField(
                  '',
                  TextFormField(
                    controller: _abreviationController,
                    decoration: _formFieldDecoration().copyWith(
                      labelText: 'Abréviation',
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
                child: buildField(
                  '',
                  SearchableDropdown<String?>(
                    value: _selectedModeReglementCode,
                    options: [
                      const DropdownOption(value: null, label: ''),
                      ..._modesReglement.map(
                        (mode) => DropdownOption(
                          value: mode.code,
                          label: mode.designation,
                        ),
                      ),
                    ],
                    decoration: _formFieldDecoration().copyWith(
                      labelText: 'Mode Règlement',
                    ),
                    searchHint: 'Rechercher un mode de règlement...',
                    onChanged: (value) {
                      setState(() => _selectedModeReglementCode = value);
                    },
                  ),
                ),
              ),
              const SizedBox(width: columnGap),
              Expanded(
                child: buildField(
                  '',
                  TextFormField(
                    controller: _timbreMontantController,
                    decoration: _formFieldDecoration().copyWith(
                      labelText: 'Timbre',
                    ),
                    keyboardType: TextInputType.numberWithOptions(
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
                      value: _principalActif,
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            _principalActif = value;
                          });
                        }
                      },
                    ),
                    Text('Principal', style: labelStyle.copyWith(fontSize: 11)),
                  ],
                ),
              ),
              const SizedBox(width: columnGap),
              Expanded(
                child: TextFormField(
                  controller: _arIntituleController,
                  decoration: _formFieldDecoration().copyWith(
                    labelText: 'AR Intitulé',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: rowGap),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _typeParametreController,
                  decoration: _formFieldDecoration().copyWith(
                    labelText: 'Type Paramètre',
                  ),
                ),
              ),
              const SizedBox(width: columnGap),
              Expanded(
                child: TextFormField(
                  controller: _formuleController,
                  decoration: _formFieldDecoration().copyWith(
                    labelText: 'Formule',
                  ),
                ),
              ),
            ],
          ),
        ],
      );

      if (isMobile) {
        return Theme(
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            tilePadding: EdgeInsets.zero,
            title: Text(
              'Identification',
              style: labelStyle.copyWith(fontSize: 13),
            ),
            initiallyExpanded: true,
            children: [content],
          ),
        );
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Identification', style: labelStyle.copyWith(fontSize: 13)),
          const SizedBox(height: 6),
          content,
        ],
      );
    }

    Widget buildContactColumn() {
      Widget contactContent = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          buildField(
            '',
            TextFormField(
              controller: _telephoneController,
              decoration: _formFieldDecoration().copyWith(
                labelText: 'N° Téléphone',
              ),
            ),
          ),
          const SizedBox(height: rowGap),
          buildField(
            '',
            TextFormField(
              controller: _gsmController,
              decoration: _formFieldDecoration().copyWith(labelText: 'N° GSM'),
            ),
          ),
          const SizedBox(height: rowGap),
          buildField(
            '',
            TextFormField(
              controller: _emailController,
              decoration: _formFieldDecoration().copyWith(labelText: 'E-mail'),
            ),
          ),
          const SizedBox(height: rowGap),
          buildField(
            '',
            TextFormField(
              controller: _siteController,
              decoration: _formFieldDecoration().copyWith(
                labelText: 'Site web',
              ),
            ),
          ),
        ],
      );

      Widget localisationContent = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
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
          buildField(
            '',
            SearchableDropdown<String?>(
              value: _selectedRegionCode,
              options: [
                const DropdownOption(value: null, label: ''),
                ..._regions.map(
                  (region) => DropdownOption(
                    value: region.code,
                    label: region.designation,
                  ),
                ),
              ],
              decoration: _formFieldDecoration().copyWith(labelText: 'Région'),
              searchHint: 'Rechercher une région...',
              onChanged: (value) {
                setState(() => _selectedRegionCode = value);
              },
            ),
          ),
          const SizedBox(height: rowGap),
          buildField(
            '',
            SearchableDropdown<String?>(
              value: _selectedProduitDesignation,
              options: [
                const DropdownOption(value: null, label: ''),
                ..._produits.map(
                  (produit) => DropdownOption(
                    value: produit.designationArt,
                    label: produit.designationArt,
                  ),
                ),
              ],
              decoration: _formFieldDecoration().copyWith(labelText: 'Produit'),
              searchHint: 'Rechercher un produit...',
              onChanged: (value) {
                setState(() => _selectedProduitDesignation = value);
              },
            ),
          ),
          const SizedBox(height: rowGap),
          buildField(
            '',
            TextFormField(
              controller: _villeController,
              decoration: _formFieldDecoration().copyWith(labelText: 'Ville'),
            ),
          ),
          const SizedBox(height: rowGap),
          buildField(
            '',
            TextFormField(
              controller: _adresseController,
              decoration: _formFieldDecoration().copyWith(labelText: 'Adresse'),
            ),
          ),
          const SizedBox(height: rowGap),
          buildField(
            '',
            TextFormField(
              controller: _codePostalController,
              decoration: _formFieldDecoration().copyWith(
                labelText: 'Code postal',
              ),
            ),
          ),
          const SizedBox(height: rowGap),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _distanceConventionnelleController,
                  decoration: _formFieldDecoration().copyWith(
                    labelText: 'Distance Conventionnelle',
                  ),
                ),
              ),
              const SizedBox(width: columnGap),
              Expanded(
                child: TextFormField(
                  controller: _distanceParClientController,
                  decoration: _formFieldDecoration().copyWith(
                    labelText: 'Distance par client',
                  ),
                ),
              ),
            ],
          ),
        ],
      );

      if (isMobile) {
        return Column(
          children: [
            Theme(
              data: Theme.of(
                context,
              ).copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                tilePadding: EdgeInsets.zero,
                title: Text(
                  'Contact',
                  style: labelStyle.copyWith(fontSize: 13),
                ),
                children: [contactContent],
              ),
            ),
            const SizedBox(height: sectionGap),
            Theme(
              data: Theme.of(
                context,
              ).copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                tilePadding: EdgeInsets.zero,
                title: Text(
                  'Localisation',
                  style: labelStyle.copyWith(fontSize: 13),
                ),
                children: [localisationContent],
              ),
            ),
          ],
        );
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Contact', style: labelStyle.copyWith(fontSize: 13)),
          const SizedBox(height: 6),
          contactContent,
          const SizedBox(height: sectionGap),
          Text('Localisation', style: labelStyle.copyWith(fontSize: 13)),
          const SizedBox(height: 6),
          localisationContent,
        ],
      );
    }

    Widget buildFinancialColumn() {
      Widget content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          buildField(
            '',
            SearchableDropdown<String?>(
              value: _selectedCompteGCode,
              options: [
                const DropdownOption(value: null, label: ''),
                ..._catComptas.map(
                  (catCompta) => DropdownOption(
                    value: catCompta.code,
                    label: catCompta.designation,
                  ),
                ),
              ],
              decoration: _formFieldDecoration().copyWith(
                labelText: 'Compte Comptable',
              ),
              searchHint: 'Rechercher un compte comptable...',
              onChanged: (value) {
                setState(() => _selectedCompteGCode = value);
              },
            ),
          ),
          const SizedBox(height: rowGap),
          buildField(
            '',
            SearchableDropdown<String?>(
              value: _selectedPlanComptableCode,
              options: [
                const DropdownOption(value: null, label: ''),
                ..._comptesG.map(
                  (compte) => DropdownOption(
                    value: compte.code,
                    label: '${compte.designation}(${compte.code})',
                  ),
                ),
              ],
              decoration: _formFieldDecoration().copyWith(
                labelText: 'Plan Comptable',
              ),
              searchHint: 'Rechercher un plan comptable...',
              onChanged: (value) {
                setState(() => _selectedPlanComptableCode = value);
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
                    controller: _tauxRetenuSurTVAController,
                    decoration: _formFieldDecoration().copyWith(
                      labelText: 'Taux Retenu sur TVA',
                    ),
                    keyboardType: TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: columnGap),
              Expanded(
                child: buildField(
                  '',
                  TextFormField(
                    controller: _tauxRetenuController,
                    decoration: _formFieldDecoration().copyWith(
                      labelText: 'Taux Retenu',
                    ),
                    keyboardType: TextInputType.numberWithOptions(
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
                child: buildField(
                  '',
                  TextFormField(
                    controller: _plafondRetenuController,
                    decoration: _formFieldDecoration().copyWith(
                      labelText: 'Plafond Retenu',
                    ),
                    keyboardType: TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: columnGap),
              Expanded(
                child: buildField(
                  '',
                  TextFormField(
                    controller: _nbreJoursController,
                    decoration: _formFieldDecoration().copyWith(
                      labelText: 'Nbre Jours',
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: rowGap),
          Text('Date', style: labelStyle.copyWith(fontSize: 11)),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Radio<String>(
                      value: 'decharge',
                      groupValue: _selectedDateType,
                      onChanged: (value) {
                        setState(() => _selectedDateType = value);
                      },
                    ),
                    Text(
                      'Date Décharge',
                      style: labelStyle.copyWith(fontSize: 11),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Row(
                  children: [
                    Radio<String>(
                      value: 'fc',
                      groupValue: _selectedDateType,
                      onChanged: (value) {
                        setState(() => _selectedDateType = value);
                      },
                    ),
                    Text('Date FC', style: labelStyle.copyWith(fontSize: 11)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: rowGap),
          Text('Afficher Distance', style: labelStyle.copyWith(fontSize: 11)),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Radio<String>(
                      value: 'conventionnelle',
                      groupValue: _selectedDistanceType,
                      onChanged: (value) {
                        setState(() => _selectedDistanceType = value);
                      },
                    ),
                    Text(
                      'Conventionnelle',
                      style: labelStyle.copyWith(fontSize: 11),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Row(
                  children: [
                    Radio<String>(
                      value: 'parClient',
                      groupValue: _selectedDistanceType,
                      onChanged: (value) {
                        setState(() => _selectedDistanceType = value);
                      },
                    ),
                    Text(
                      'Par Client',
                      style: labelStyle.copyWith(fontSize: 11),
                    ),
                  ],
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
                      value: _facturationProduit,
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            _facturationProduit = value;
                          });
                        }
                      },
                    ),
                    Text(
                      'Facturation produit',
                      style: labelStyle.copyWith(fontSize: 11),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: columnGap),
              Expanded(
                child: Row(
                  children: [
                    Checkbox(
                      value: _facturationUnite,
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            _facturationUnite = value;
                          });
                        }
                      },
                    ),
                    Text(
                      'Facturation unité',
                      style: labelStyle.copyWith(fontSize: 11),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: sectionGap),
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Checkbox(
                      value: _exonereActif,
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            _exonereActif = value;
                          });
                        }
                      },
                    ),
                    Text(
                      'Exonération',
                      style: labelStyle.copyWith(fontSize: 11),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (_exonereActif) ...[
            const SizedBox(height: rowGap),
            buildField(
              '',
              TextFormField(
                controller: _numAttestationExoController,
                decoration: _formFieldDecoration().copyWith(
                  labelText: 'Num Attestation',
                ),
              ),
            ),
            const SizedBox(height: rowGap),
            Row(
              children: [
                Expanded(
                  child: buildField(
                    '',
                    TextFormField(
                      controller: _dateDebutExoController,
                      decoration: _formFieldDecoration().copyWith(
                        labelText: 'Date début',
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: columnGap),
                Expanded(
                  child: buildField(
                    '',
                    TextFormField(
                      controller: _dateFinExoController,
                      decoration: _formFieldDecoration().copyWith(
                        labelText: 'Date fin',
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: sectionGap),
          buildField(
            '',
            TextFormField(
              controller: _typeParametreController,
              decoration: _formFieldDecoration().copyWith(
                labelText: 'Type parametre',
              ),
            ),
          ),
          const SizedBox(height: rowGap),
          buildField(
            '',
            TextFormField(
              controller: _groupeController,
              decoration: _formFieldDecoration().copyWith(
                labelText: 'Groupe Client',
              ),
            ),
          ),
        ],
      );

      if (isMobile) {
        return Theme(
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            tilePadding: EdgeInsets.zero,
            title: Text(
              'Comptable/Financier',
              style: labelStyle.copyWith(fontSize: 13),
            ),
            children: [content],
          ),
        );
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Comptable/Financier', style: labelStyle.copyWith(fontSize: 13)),
          const SizedBox(height: 6),
          content,
        ],
      );
    }

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [customSecondaryColor, customAccentColor],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: customSecondaryColor.withOpacity(0.18),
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
          mainAxisSize: MainAxisSize.min,
          children: [
            isMobile
                ? Column(
                  children: [
                    buildIdentificationColumn(),
                    // const SizedBox(height: sectionGap), // Spacing handled by ExpansionTiles or not needed
                    const SizedBox(height: 4),
                    buildContactColumn(), // Includes Localisation
                    // const SizedBox(height: sectionGap),
                    const SizedBox(height: 4),
                    buildFinancialColumn(),
                  ],
                )
                : Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 1, child: buildIdentificationColumn()),
                    const SizedBox(width: columnGap * 2),
                    Expanded(flex: 1, child: buildContactColumn()),
                    const SizedBox(width: columnGap * 2),
                    Expanded(flex: 1, child: buildFinancialColumn()),
                  ],
                ),
            const SizedBox(height: sectionGap),
            const SizedBox(height: sectionGap),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (isMobile) ...[
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    child: Text(
                      'Annuler',
                      style: TextStyle(
                        color: Colors.red.shade700,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                FilledButton.icon(
                  onPressed: _handleSubmitClient,
                  icon: const Icon(Icons.check_circle_outline),
                  label: Text(
                    _editingClientCode != null ? 'Modifier' : 'Valider',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTable(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final bool isSmallScreen = screenWidth < 1200;

    final double tableMinWidth = isSmallScreen ? 1000 : 2800;
    final bool hasSelection = _selectedClientCodes.isNotEmpty;

    final List<TableColumnDefinition> allColumns = [
      TableColumnDefinition(label: 'Code', width: isSmallScreen ? 60 : 110),
      TableColumnDefinition(label: 'Intitulé', width: isSmallScreen ? 80 : 180),
      TableColumnDefinition(label: 'Activité', width: isSmallScreen ? 80 : 180),
      const TableColumnDefinition(label: 'Adresse', width: 200),
      const TableColumnDefinition(label: 'Ville', width: 130),
      const TableColumnDefinition(label: 'Code Postal', width: 110),
      const TableColumnDefinition(label: 'Région', width: 120),
      const TableColumnDefinition(label: 'Pays', width: 110),
      const TableColumnDefinition(label: 'N°Téléphone', width: 130),
      const TableColumnDefinition(label: 'N° GSM', width: 130),
      const TableColumnDefinition(label: 'E-mail', width: 180),
      const TableColumnDefinition(label: 'Site', width: 160),
      const TableColumnDefinition(label: 'Observations', width: 200),
      const TableColumnDefinition(label: 'État', width: 70),
      const TableColumnDefinition(label: 'Type', width: 120),
      const TableColumnDefinition(label: 'Matricule Fiscale', width: 170),
      const TableColumnDefinition(label: 'Principal', width: 90),
      const TableColumnDefinition(label: 'AR_Intitulé', width: 160),
      const TableColumnDefinition(label: 'TypeParametre', width: 150),
      const TableColumnDefinition(label: 'Formule', width: 120),
      const TableColumnDefinition(label: 'Article Facturation', width: 170),
      const TableColumnDefinition(label: 'Timbre', width: 80),
      const TableColumnDefinition(label: 'Abreviation', width: 130),
      const TableColumnDefinition(label: 'Groupe Client', width: 140),
      const TableColumnDefinition(label: 'Facturation produit', width: 160),
      const TableColumnDefinition(label: 'Facturation unité', width: 160),
      const TableColumnDefinition(label: 'Mode règlement', width: 150),
      const TableColumnDefinition(label: 'Distance Conv.', width: 150),
      const TableColumnDefinition(label: 'Distance Client', width: 150),
      const TableColumnDefinition(label: 'Date Fin Exo', width: 130),
      const TableColumnDefinition(label: 'Exonéré', width: 90),
      const TableColumnDefinition(label: 'Date Décharge', width: 140),
      const TableColumnDefinition(label: 'Date FC', width: 110),
    ];

    List<TableColumnDefinition> currentColumns;
    if (isSmallScreen) {
      currentColumns = allColumns.sublist(0, 3);
      currentColumns.add(
        const TableColumnDefinition(label: 'Détails', width: 90),
      );
    } else {
      currentColumns = allColumns;
    }

    return GradientTableCard(
      title: 'Liste des clients',
      minTableWidth: tableMinWidth,
      horizontalScrollController: _tableScrollController,
      showHorizontalScrollbar: true,
      leadingHeader: _buildSelectAllCheckbox(),
      trailingActions: _buildSelectionActions(),
      columnFilters: _buildColumnFilters(currentColumns),
      columns: currentColumns,
      rows:
          _isLoading
              ? []
              : _paginatedRecords
                  .map(
                    (record) => _ClientRow(
                      record: record,
                      isSelected: _selectedClientCodes.contains(record.code),
                      onSelected:
                          (value) => _handleRowSelection(record.code, value),
                      onEtatChanged: (value) => _toggleEtat(record.code, value),
                      onTimbreChanged:
                          (value) => _toggleTimbre(record.code, value),
                      isSmallScreen: isSmallScreen,
                      onShowDetails: () => _showClientDetails(record),
                    ),
                  )
                  .toList(),
      emptyPlaceholder:
          _isLoading
              ? const Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Center(child: CircularProgressIndicator()),
              )
              : (_filteredRecords.isEmpty && _records.isNotEmpty)
                  ? _buildEmptyState()
                  : _buildEmptyState(),
    );
  }

  List<Widget> _buildSelectionActions() {
    final bool hasSelection = _selectedClientCodes.isNotEmpty;
    final List<Widget> actions = [];

    // Add selection-specific actions only when there's a selection
    if (hasSelection) {
      actions.add(
        _buildActionButton(Icons.edit_outlined, 'Modifier', _handleModify),
      );
      actions.add(
        _buildActionButton(Icons.delete_outline, 'Supprimer', _handleDelete),
      );
    }

    final double screenWidth = MediaQuery.of(context).size.width;
    final bool isSmallScreen = screenWidth < 1200;
    // Always add Exporter and Imprimer buttons
    actions.add(
      _buildActionButton(
        Icons.file_download_outlined,
        isSmallScreen ? ' ' : 'Exporter',
        () {},
      ),
    );
    actions.add(
      _buildActionButton(
        Icons.print_outlined,
        isSmallScreen ? ' ' : 'Imprimer',
        () {},
      ),
    );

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
        foregroundColor: const Color(0xFF0D47A1),
        side: const BorderSide(color: Color(0xFF0D47A1)),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      ),
    );
  }

  Widget _buildSelectAllCheckbox() {
    // Use filtered records for select all
    final filtered = _filteredRecords;
    final int visibleCount = filtered.length;
    final int selectedInFiltered = filtered
        .where((r) => _selectedClientCodes.contains(r.code))
        .length;
    final bool isIndeterminate =
        selectedInFiltered > 0 && selectedInFiltered < visibleCount;
    final bool showChecked =
        visibleCount > 0 && selectedInFiltered == visibleCount;

    return Checkbox(
      value: isIndeterminate ? null : showChecked,
      tristate: true,
      checkColor: const Color(0xFF0D47A1),
      fillColor: WidgetStateProperty.all(Colors.white),
      side: const BorderSide(color: Color(0xFF0D47A1), width: 1.4),
      onChanged: (value) {
        setState(() {
          if (value == true) {
            // Select all filtered records
            for (final record in filtered) {
              _selectedClientCodes.add(record.code);
            }
          } else {
            // Deselect all filtered records
            for (final record in filtered) {
              _selectedClientCodes.remove(record.code);
            }
          }
        });
      },
    );
  }

  void _handleRowSelection(String code, bool isSelected) {
    setState(() {
      if (isSelected) {
        _selectedClientCodes.add(code);
      } else {
        _selectedClientCodes.remove(code);
      }
    });
  }

  void _toggleEtat(String code, bool isActive) {
    final index = _records.indexWhere((r) => r.code == code);
    if (index == -1) return;

    setState(() {
      final record = _records[index];
      _records[index] = record.copyWith(etat: isActive);
    });
  }

  void _toggleTimbre(String code, bool hasTimbre) {
    final index = _records.indexWhere((r) => r.code == code);
    if (index == -1) return;

    setState(() {
      final record = _records[index];
      _records[index] = record.copyWith(timbre: hasTimbre);
    });
  }

  Future<void> _handleSubmitClient() async {
    if (_codeController.text.trim().isEmpty ||
        _intituleController.text.trim().isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Le code et l\'intitulé sont obligatoires'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    try {
      // Parse numeric values
      double? distanceConv;
      if (_distanceConventionnelleController.text.trim().isNotEmpty) {
        distanceConv = double.tryParse(
          _distanceConventionnelleController.text.trim(),
        );
      }

      double? distanceParClient;
      if (_distanceParClientController.text.trim().isNotEmpty) {
        distanceParClient = double.tryParse(
          _distanceParClientController.text.trim(),
        );
      }

      double? tauxRetenu;
      if (_tauxRetenuController.text.trim().isNotEmpty) {
        tauxRetenu = double.tryParse(_tauxRetenuController.text.trim());
      }

      double? tauxRetenuSurTVA;
      if (_tauxRetenuSurTVAController.text.trim().isNotEmpty) {
        tauxRetenuSurTVA = double.tryParse(
          _tauxRetenuSurTVAController.text.trim(),
        );
      }

      double? plafondRetenu;
      if (_plafondRetenuController.text.trim().isNotEmpty) {
        plafondRetenu = double.tryParse(_plafondRetenuController.text.trim());
      }

      int? nbreJours;
      if (_nbreJoursController.text.trim().isNotEmpty) {
        nbreJours = int.tryParse(_nbreJoursController.text.trim());
      }

      int? nbrJrs_DateDecharge;
      if (_selectedDateType == 'decharge' &&
          _dateRechargeController.text.trim().isNotEmpty) {
        nbrJrs_DateDecharge = int.tryParse(_dateRechargeController.text.trim());
      }

      int? nbrJrs_DateFC;
      if (_selectedDateType == 'fc' &&
          _dateFCController.text.trim().isNotEmpty) {
        nbrJrs_DateFC = int.tryParse(_dateFCController.text.trim());
      }

      // Create ClientDto from form data
      final clientDto = ClientDto(
        code: _codeController.text.trim(),
        intitule: _intituleController.text.trim(),
        activite:
            _activiteController.text.trim().isEmpty
                ? null
                : _activiteController.text.trim(),
        adresse:
            _adresseController.text.trim().isEmpty
                ? null
                : _adresseController.text.trim(),
        ville:
            _villeController.text.trim().isEmpty
                ? 'TUNIS'
                : _villeController.text.trim(),
        codePostal:
            _codePostalController.text.trim().isEmpty
                ? null
                : _codePostalController.text.trim(),
        region:
            _selectedRegionCode?.isEmpty ?? true ? null : _selectedRegionCode,
        codePays: _selectedPaysCode?.isEmpty ?? true ? null : _selectedPaysCode,
        telephone:
            _telephoneController.text.trim().isEmpty
                ? null
                : _telephoneController.text.trim(),
        portable:
            _gsmController.text.trim().isEmpty
                ? null
                : _gsmController.text.trim(),
        email:
            _emailController.text.trim().isEmpty
                ? null
                : _emailController.text.trim(),
        site:
            _siteController.text.trim().isEmpty
                ? null
                : _siteController.text.trim(),
        observations:
            _observationsController.text.trim().isEmpty
                ? null
                : _observationsController.text.trim(),
        etat: _etatActif ? 1 : 0,
        type:
            _typeController.text.trim().isEmpty
                ? 'Entreprise'
                : _typeController.text.trim(),
        matriculeFiscale:
            _matriculeFiscaleController.text.trim().isEmpty
                ? null
                : _matriculeFiscaleController.text.trim(),
        principal: _principalActif,
        codeCatCompta:
            _selectedCompteGCode?.isEmpty ?? true ? null : _selectedCompteGCode,
        arIntitule:
            _arIntituleController.text.trim().isEmpty
                ? null
                : _arIntituleController.text.trim(),
        typeParametre:
            _typeParametreController.text.trim().isEmpty
                ? null
                : _typeParametreController.text.trim(),
        formule:
            _formuleController.text.trim().isEmpty
                ? null
                : _formuleController.text.trim(),
        produit:
            _selectedProduitDesignation?.isEmpty ?? true
                ? null
                : _selectedProduitDesignation,
        timbre: _timbreMontantController.text.trim().isNotEmpty,
        abreviation:
            _abreviationController.text.trim().isEmpty
                ? null
                : _abreviationController.text.trim(),
        codeGoupClient:
            _groupeController.text.trim().isEmpty
                ? null
                : _groupeController.text.trim(),
        facturationParProduit: _facturationProduit,
        facturationParUnite: _facturationUnite,
        tauxRetenu: tauxRetenu,
        planComptable:
            _selectedPlanComptableCode?.isEmpty ?? true
                ? null
                : _selectedPlanComptableCode,
        modeReglement:
            _selectedModeReglementCode?.isEmpty ?? true
                ? null
                : _selectedModeReglementCode,
        nbreJours: nbreJours,
        distanceConv: distanceConv,
        distanceParClient: distanceParClient,
        numAttestationExo:
            _numAttestationExoController.text.trim().isEmpty
                ? null
                : _numAttestationExoController.text.trim(),
        dateDebutExo:
            _dateDebutExoController.text.trim().isEmpty
                ? null
                : _dateDebutExoController.text.trim(),
        dateFinExo:
            _dateFinExoController.text.trim().isEmpty
                ? null
                : _dateFinExoController.text.trim(),
        exonore: _exonereActif,
        tauxRetenuSurTVA: tauxRetenuSurTVA,
        plafondRetenu: plafondRetenu,
        nbrJrs_DateDecharge: nbrJrs_DateDecharge,
        nbrJrs_DateFC: nbrJrs_DateFC,
      );

      // Call API to create or update client
      if (_editingClientCode != null) {
        await ClientApiService.updateClient(_editingClientCode!, clientDto);
        // Show success message
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Client modifié avec succès'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        await ClientApiService.createClient(clientDto);
        // Show success message
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Client créé avec succès'),
              backgroundColor: Colors.green,
            ),
          );
        }
      }

      // Clear form
      _clearForm();

      if (mounted && MediaQuery.of(context).size.width < 1000) {
        Navigator.of(context).pop();
      }

      // Reload clients list
      await _loadClients();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _editingClientCode != null
                  ? 'Erreur lors de la modification du client: $e'
                  : 'Erreur lors de la création du client: $e',
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _handleModify() {
    if (_selectedClientCodes.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Veuillez sélectionner un client à modifier'),
            backgroundColor: Colors.orange,
          ),
        );
      }
      return;
    }

    if (_selectedClientCodes.length > 1) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Veuillez sélectionner un seul client à modifier'),
            backgroundColor: Colors.orange,
          ),
        );
      }
      return;
    }

    // Get the selected client
    final selectedCode = _selectedClientCodes.first;
    final client = _records.firstWhere((r) => r.code == selectedCode);

    // Populate form with client data
    _populateForm(client);

    // Set editing mode
    setState(() {
      _editingClientCode = selectedCode;
      if (MediaQuery.of(context).size.width >= 1000) {
        _showForm = true;
      }
    });

    if (MediaQuery.of(context).size.width < 1000) {
      _showMobileFormDialog();
    }
  }

  void _populateForm(ClientRecord client) {
    setState(() {
      _codeController.text = client.code;
      _intituleController.text = client.intitule;
      _activiteController.text = client.activite;
      _adresseController.text = client.adresse;
      _villeController.text = client.ville;
      _codePostalController.text = client.codePostal;
      _selectedRegionCode = client.region.isEmpty ? null : client.region;
      _selectedPaysCode = client.pays.isEmpty ? null : client.pays;
      _telephoneController.text = client.telephone;
      _gsmController.text = client.gsm;
      _emailController.text = client.email;
      _siteController.text = client.site;
      _observationsController.text = client.observations;
      _etatActif = client.etat;
      _typeController.text = client.type;
      _matriculeFiscaleController.text = client.matriculeFiscale;
      _principalActif = client.principal;
      _arIntituleController.text = client.arIntitule;
      _typeParametreController.text = client.typeParametre;
      _formuleController.text = client.formule;
      _selectedProduitDesignation =
          client.articleFacturation.isEmpty ? null : client.articleFacturation;
      _timbreMontantController.text = client.timbre ? '1' : '';
      _abreviationController.text = client.abreviation;
      _groupeController.text = client.groupeClient;
      _facturationProduit = client.facturationParProduit;
      _facturationUnite = client.facturationParUnite;
      _distanceConventionnelleController.text = client.distanceConventionnelle;
      _distanceParClientController.text = client.distanceParClient;
      _dateFinExoController.text = client.dateFinExo;
      _exonereActif = client.exonere;

      // Handle date type
      if (client.dateRecharge.isNotEmpty) {
        _selectedDateType = 'decharge';
        _dateRechargeController.text = client.dateRecharge;
      } else if (client.dateFC.isNotEmpty) {
        _selectedDateType = 'fc';
        _dateFCController.text = client.dateFC;
      } else {
        _selectedDateType = null;
      }

      // Note: Some fields like tauxRetenu, nbreJours, etc. are not in ClientRecord
      // They would need to be added to ClientRecord or fetched separately
    });
  }

  Future<void> _handleDelete() async {
    if (_selectedClientCodes.isEmpty) return;

    // Show confirmation dialog
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Confirmer la suppression'),
            content: Text(
              'Êtes-vous sûr de vouloir supprimer ${_selectedClientCodes.length} client(s) sélectionné(s) ?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Annuler'),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                style: TextButton.styleFrom(foregroundColor: Colors.red),
                child: const Text('Supprimer'),
              ),
            ],
          ),
    );

    if (confirmed != true) return;

    try {
      // Delete all selected clients
      for (final code in _selectedClientCodes) {
        await ClientApiService.deleteClient(code);
      }

      // Show success message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${_selectedClientCodes.length} client(s) supprimé(s) avec succès',
            ),
            backgroundColor: Colors.green,
          ),
        );
      }

      // Clear selection
      setState(() {
        _selectedClientCodes.clear();
      });

      // Reload clients list
      await _loadClients();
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

  void _showClientDetails(ClientRecord record) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            backgroundColor: Colors.white,
            title: Row(
              children: [
                const Icon(Icons.info_outline, color: Color(0xFF0D47A1)),
                const SizedBox(width: 10),
                Text(
                  'Détails du client : ${record.code}',
                  style: const TextStyle(
                    color: Color(0xFF0D47A1),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            content: SizedBox(
              width: 500,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildDetailItem('Intitulé', record.intitule),
                    _buildDetailItem('Activité', record.activite),
                    _buildDetailItem('Adresse', record.adresse),
                    _buildDetailItem('Ville', record.ville),
                    _buildDetailItem('Code Postal', record.codePostal),
                    _buildDetailItem('Région', record.region),
                    _buildDetailItem('Pays', record.pays),
                    _buildDetailItem('GSM', record.gsm),
                    _buildDetailItem('Téléphone', record.telephone),
                    _buildDetailItem('Email', record.email),
                    _buildDetailItem('Site', record.site),
                    _buildDetailItem('Observations', record.observations),
                    _buildDetailItem('Type', record.type),
                    _buildDetailItem(
                      'Matricule Fiscale',
                      record.matriculeFiscale,
                    ),
                    _buildDetailItem('Groupe Client', record.groupeClient),
                    _buildDetailItem('Mode Règlement', record.modeReglement),
                    _buildDetailCheckbox('État', record.etat),
                    _buildDetailCheckbox('Principal', record.principal),
                    _buildDetailCheckbox('Exonéré', record.exonere),
                    _buildDetailCheckbox('Timbre', record.timbre),
                    _buildDetailCheckbox(
                      'Facturation par Produit',
                      record.facturationParProduit,
                    ),
                    _buildDetailCheckbox(
                      'Facturation par Unité',
                      record.facturationParUnite,
                    ),
                    _buildDetailItem('Abreviation', record.abreviation),
                    _buildDetailItem('AR Intitulé', record.arIntitule),
                    _buildDetailItem('Type Paramètre', record.typeParametre),
                    _buildDetailItem('Formule', record.formule),
                    _buildDetailItem(
                      'Article Facturation',
                      record.articleFacturation,
                    ),
                    _buildDetailItem(
                      'Distance Conv.',
                      record.distanceConventionnelle,
                    ),
                    _buildDetailItem(
                      'Distance Client',
                      record.distanceParClient,
                    ),
                    _buildDetailItem('Date Fin Exo', record.dateFinExo),
                    _buildDetailItem('Date Décharge', record.dateRecharge),
                    _buildDetailItem('Date FC', record.dateFC),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Fermer'),
              ),
            ],
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
    );
  }

  Widget _buildDetailItem(String label, String value) {
    if (value.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              '$label :',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Color(0xFF475467),
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(color: Color(0xFF111827)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailCheckbox(String label, bool value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 140,
            child: Text(
              '$label :',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Color(0xFF475467),
              ),
            ),
          ),
          Checkbox(
            value: value,
            onChanged: null, // Read-only in details
          ),
        ],
      ),
    );
  }

  void _clearForm() {
    setState(() {
      _editingClientCode = null;
      _selectedClientCodes.clear(); // Clear selection when clearing form
      _codeController.clear();
      _intituleController.clear();
      _activiteController.clear();
      _villeController.clear();
      _matriculeFiscaleController.clear();
      _typeController.clear();
      _groupeController.clear();
      _selectedPaysCode = null;
      _selectedRegionCode = null;
      _selectedModeReglementCode = null;
      _emailController.clear();
      _telephoneController.clear();
      _gsmController.clear();
      _abreviationController.clear();
      _siteController.clear();
      _adresseController.clear();
      _codePostalController.clear();
      _observationsController.clear();
      _arIntituleController.clear();
      _typeParametreController.clear();
      _formuleController.clear();
      _selectedProduitDesignation = null;
      _distanceConventionnelleController.clear();
      _distanceParClientController.clear();
      _dateFinExoController.clear();
      _tauxRetenuController.clear();
      _tauxRetenuSurTVAController.clear();
      _plafondRetenuController.clear();
      _nbreJoursController.clear();
      _timbreMontantController.clear();
      _numAttestationExoController.clear();
      _dateDebutExoController.clear();
      _dateRechargeController.clear();
      _dateFCController.clear();
      _selectedCompteGCode = null;
      _selectedPlanComptableCode = null;
      _selectedDateType = null;
      _selectedDistanceType = null;
      _etatActif = true;
      _principalActif = false;
      _facturationProduit = false;
      _facturationUnite = false;
      _exonereActif = false;
    });
  }

  List<Widget> _buildColumnFilters(List<TableColumnDefinition> columns) {
    // Map column labels to filter keys
    final Map<String, String> columnLabelToFilterKey = {
      'Code': 'code',
      'Intitulé': 'intitule',
      'Activité': 'activite',
      'Adresse': 'adresse',
      'Ville': 'ville',
      'Code Postal': 'codePostal',
      'Région': 'region',
      'Pays': 'pays',
      'N°Téléphone': 'telephone',
      'N° GSM': 'gsm',
      'E-mail': 'email',
      'Site': 'site',
      'Observations': 'observations',
      'Type': 'type',
      'Matricule Fiscale': 'matriculeFiscale',
      'AR_Intitulé': 'arIntitule',
      'TypeParametre': 'typeParametre',
      'Formule': 'formule',
      'Article Facturation': 'articleFacturation',
      'Abreviation': 'abreviation',
      'Groupe Client': 'groupeClient',
      'Mode règlement': 'modeReglement',
      'Distance Conv.': 'distanceConventionnelle',
      'Distance Client': 'distanceParClient',
      'Date Fin Exo': 'dateFinExo',
      'Date Décharge': 'dateRecharge',
      'Date FC': 'dateFC',
    };

    // Build filters for each column
    return columns.map((column) {
      final filterKey = columnLabelToFilterKey[column.label];
      if (filterKey != null) {
        return _buildColumnFilterField(filterKey, 'Filtrer');
      }
      // No filter for this column (checkboxes, buttons, etc.)
      return const SizedBox.shrink();
    }).toList();
  }

  Widget _buildColumnFilterField(String key, String hint) {
    final controller = _columnFilterControllers[key];
    if (controller == null) {
      return const SizedBox.shrink();
    }
    return TextField(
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
              const Icon(Icons.filter_list, color: customSecondaryColor),
              const SizedBox(width: 8),
              Text(
                'Filtres de recherche',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: customSecondaryColor.withOpacity(0.8),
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
            Expanded(child: _buildColumnFilterField('code', 'Code')),
            const SizedBox(width: 12),
            Expanded(child: _buildColumnFilterField('intitule', 'Intitulé')),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _buildColumnFilterField('activite', 'Activité')),
            const SizedBox(width: 12),
            Expanded(child: _buildColumnFilterField('ville', 'Ville')),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _buildColumnFilterField('region', 'Région')),
            const SizedBox(width: 12),
            Expanded(child: _buildColumnFilterField('type', 'Type')),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildColumnFilterField('modeReglement', 'Mode Régl.'),
            ),
            const SizedBox(width: 12),
            Expanded(child: _buildColumnFilterField('groupeClient', 'Groupe')),
          ],
        ),
        const SizedBox(height: 12),
        _buildColumnFilterField('matriculeFiscale', 'Matricule Fiscale'),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        children: [
          Icon(Icons.people_outline, color: Colors.grey[400], size: 60),
          const SizedBox(height: 12),
          Text(
            'Aucun client ne correspond aux critères sélectionnés.',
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
          // Page size selector
          Row(
            children: [
              const Text(
                'Afficher:',
                style: TextStyle(fontSize: 12, color: Color(0xFF475467)),
              ),
              const SizedBox(width: 8),
              DropdownButton<int>(
                value: _pageSize,
                items: [25, 50, 100, 200]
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

          // Pagination buttons
          Row(
            children: [
              // First page
              IconButton(
                icon: const Icon(Icons.first_page, size: 20),
                onPressed: _hasPreviousPage ? () => _goToPage(1) : null,
                color: _hasPreviousPage ? const Color(0xFF0D47A1) : Colors.grey,
                padding: const EdgeInsets.all(8),
                constraints: const BoxConstraints(),
              ),
              const SizedBox(width: 4),

              // Previous page
              IconButton(
                icon: const Icon(Icons.chevron_left, size: 20),
                onPressed:
                    _hasPreviousPage ? () => _goToPage(_currentPage - 1) : null,
                color: _hasPreviousPage ? const Color(0xFF0D47A1) : Colors.grey,
                padding: const EdgeInsets.all(8),
                constraints: const BoxConstraints(),
              ),
              const SizedBox(width: 8),

              // Page number display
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
                color: _hasNextPage ? const Color(0xFF0D47A1) : Colors.grey,
                padding: const EdgeInsets.all(8),
                constraints: const BoxConstraints(),
              ),
              const SizedBox(width: 4),

              // Last page
              IconButton(
                icon: const Icon(Icons.last_page, size: 20),
                onPressed: _hasNextPage ? () => _goToPage(_totalPages) : null,
                color: _hasNextPage ? const Color(0xFF0D47A1) : Colors.grey,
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

class ClientRecord {
  ClientRecord({
    required this.code,
    required this.intitule,
    required this.activite,
    required this.adresse,
    required this.ville,
    required this.codePostal,
    required this.region,
    required this.pays,
    required this.etat,
    required this.type,
    required this.matriculeFiscale,
    required this.groupeClient,
    required this.modeReglement,
    required this.timbre,
    required this.principal,
    required this.facturationParProduit,
    required this.facturationParUnite,
    required this.exonere,
    required this.articleFacturation,
    this.arIntitule = '',
    this.typeParametre = '',
    this.formule = '',
    this.distanceConventionnelle = '',
    this.distanceParClient = '',
    this.dateFinExo = '',
    this.dateRecharge = '',
    this.dateFC = '',
    this.email = '',
    this.telephone = '',
    this.gsm = '',
    this.abreviation = '',
    this.site = '',
    this.observations = '',
  });

  final String code;
  final String intitule;
  final String activite;
  final String adresse;
  final String ville;
  final String codePostal;
  final String region;
  final String pays;
  final bool etat;
  final String type;
  final String matriculeFiscale;
  final String groupeClient;
  final String modeReglement;
  final bool timbre;
  final bool principal;
  final bool facturationParProduit;
  final bool facturationParUnite;
  final bool exonere;
  final String articleFacturation;
  final String arIntitule;
  final String typeParametre;
  final String formule;
  final String distanceConventionnelle;
  final String distanceParClient;
  final String dateFinExo;
  final String dateRecharge;
  final String dateFC;
  final String email;
  final String telephone;
  final String gsm;
  final String abreviation;
  final String site;
  final String observations;

  ClientRecord copyWith({
    bool? etat,
    bool? timbre,
    bool? principal,
    bool? facturationParProduit,
    bool? facturationParUnite,
    bool? exonere,
  }) {
    return ClientRecord(
      code: code,
      intitule: intitule,
      activite: activite,
      adresse: adresse,
      ville: ville,
      codePostal: codePostal,
      region: region,
      pays: pays,
      etat: etat ?? this.etat,
      type: type,
      matriculeFiscale: matriculeFiscale,
      groupeClient: groupeClient,
      modeReglement: modeReglement,
      timbre: timbre ?? this.timbre,
      principal: principal ?? this.principal,
      facturationParProduit:
          facturationParProduit ?? this.facturationParProduit,
      facturationParUnite: facturationParUnite ?? this.facturationParUnite,
      exonere: exonere ?? this.exonere,
      articleFacturation: articleFacturation,
      arIntitule: arIntitule,
      typeParametre: typeParametre,
      formule: formule,
      distanceConventionnelle: distanceConventionnelle,
      distanceParClient: distanceParClient,
      dateFinExo: dateFinExo,
      dateRecharge: dateRecharge,
      dateFC: dateFC,
      email: email,
      telephone: telephone,
      gsm: gsm,
      abreviation: abreviation,
      site: site,
      observations: observations,
    );
  }
}

class _ClientRow extends StatelessWidget {
  const _ClientRow({
    required this.record,
    required this.isSelected,
    required this.onSelected,
    required this.onEtatChanged,
    required this.onTimbreChanged,
    required this.isSmallScreen,
    required this.onShowDetails,
  });

  final ClientRecord record;
  final bool isSelected;
  final ValueChanged<bool> onSelected;
  final ValueChanged<bool> onEtatChanged;
  final ValueChanged<bool> onTimbreChanged;
  final bool isSmallScreen;
  final VoidCallback onShowDetails;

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
              checkColor: const Color(0xFF0D47A1),
              fillColor: WidgetStateProperty.all(Colors.white),
              side: const BorderSide(color: Color(0xFF0D47A1), width: 1.4),
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: isSmallScreen ? 60 : 110,
            child: Text(
              record.code,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Color(0xFF0D47A1),
              ),
            ),
          ),
          const SizedBox(width: 20),
          SizedBox(
            width: isSmallScreen ? 90 : 180,
            child: Text(
              record.intitule,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Color(0xFF111827),
              ),
            ),
          ),
          const SizedBox(width: 20),
          SizedBox(
            width: isSmallScreen ? 90 : 180,
            child: Text(
              record.activite,
              style: const TextStyle(color: Color(0xFF475467)),
            ),
          ),
          if (isSmallScreen) ...[
            const SizedBox(width: 20),
            SizedBox(
              width: 90,
              child: IconButton(
                onPressed: onShowDetails,
                icon: const Icon(Icons.visibility_outlined, size: 20),
                //label: const Text('Voir plus'),
                style: IconButton.styleFrom(
                  foregroundColor: const Color(0xFF0D47A1),
                  padding: EdgeInsets.zero,
                ),
              ),
            ),
          ] else ...[
            const SizedBox(width: 20),
            SizedBox(
              width: 200,
              child: Text(
                record.adresse,
                style: const TextStyle(color: Color(0xFF475467)),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 20),
            SizedBox(
              width: 130,
              child: Text(
                record.ville,
                style: const TextStyle(color: Color(0xFF475467)),
              ),
            ),
            const SizedBox(width: 20),
            SizedBox(
              width: 110,
              child: Text(
                record.codePostal,
                style: const TextStyle(color: Color(0xFF475467)),
              ),
            ),
            const SizedBox(width: 20),
            SizedBox(
              width: 120,
              child: Text(
                record.region,
                style: const TextStyle(color: Color(0xFF475467)),
              ),
            ),
            const SizedBox(width: 20),
            SizedBox(
              width: 110,
              child: Text(
                record.pays,
                style: const TextStyle(color: Color(0xFF475467)),
              ),
            ),
            const SizedBox(width: 20),
            SizedBox(
              width: 130,
              child: Text(
                record.telephone,
                style: const TextStyle(color: Color(0xFF475467)),
              ),
            ),
            const SizedBox(width: 20),
            SizedBox(
              width: 130,
              child: Text(
                record.gsm,
                style: const TextStyle(color: Color(0xFF475467)),
              ),
            ),
            const SizedBox(width: 20),
            SizedBox(
              width: 180,
              child: Text(
                record.email,
                style: const TextStyle(color: Color(0xFF475467)),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 20),
            SizedBox(
              width: 160,
              child: Text(
                record.site,
                style: const TextStyle(color: Color(0xFF475467)),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 20),
            SizedBox(
              width: 200,
              child: Text(
                record.observations,
                style: const TextStyle(color: Color(0xFF475467)),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 20),
            SizedBox(
              width: 70,
              child: Center(
                child: Checkbox(
                  value: record.etat,
                  onChanged: (value) {
                    if (value != null) {
                      onEtatChanged(value);
                    }
                  },
                ),
              ),
            ),
            const SizedBox(width: 20),
            SizedBox(
              width: 120,
              child: Text(
                record.type,
                style: const TextStyle(color: Color(0xFF111827)),
              ),
            ),
            const SizedBox(width: 20),
            SizedBox(
              width: 170,
              child: Text(
                record.matriculeFiscale,
                style: const TextStyle(color: Color(0xFF111827)),
              ),
            ),
            const SizedBox(width: 20),
            SizedBox(
              width: 90,
              child: Center(
                child: Checkbox(value: record.principal, onChanged: (_) {}),
              ),
            ),
            const SizedBox(width: 20),
            SizedBox(
              width: 160,
              child: Text(
                record.arIntitule,
                style: const TextStyle(color: Color(0xFF475467)),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 20),
            SizedBox(
              width: 150,
              child: Text(
                record.typeParametre,
                style: const TextStyle(color: Color(0xFF475467)),
              ),
            ),
            const SizedBox(width: 20),
            SizedBox(
              width: 120,
              child: Text(
                record.formule,
                style: const TextStyle(color: Color(0xFF475467)),
              ),
            ),
            const SizedBox(width: 20),
            SizedBox(
              width: 170,
              child: Text(
                record.articleFacturation,
                style: const TextStyle(color: Color(0xFF475467)),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 20),
            SizedBox(
              width: 80,
              child: Center(
                child: Checkbox(
                  value: record.timbre,
                  onChanged: (value) {
                    if (value != null) {
                      onTimbreChanged(value);
                    }
                  },
                ),
              ),
            ),
            const SizedBox(width: 20),
            SizedBox(
              width: 130,
              child: Text(
                record.abreviation,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF0D47A1),
                ),
              ),
            ),
            const SizedBox(width: 20),
            SizedBox(
              width: 140,
              child: Text(
                record.groupeClient,
                style: const TextStyle(color: Color(0xFF475467)),
              ),
            ),
            const SizedBox(width: 20),
            SizedBox(
              width: 160,
              child: Center(
                child: Checkbox(
                  value: record.facturationParProduit,
                  onChanged: (_) {},
                ),
              ),
            ),
            const SizedBox(width: 20),
            SizedBox(
              width: 160,
              child: Center(
                child: Checkbox(
                  value: record.facturationParUnite,
                  onChanged: (_) {},
                ),
              ),
            ),
            const SizedBox(width: 20),
            SizedBox(
              width: 150,
              child: Text(
                record.modeReglement,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF111827),
                ),
              ),
            ),
            const SizedBox(width: 20),
            SizedBox(
              width: 150,
              child: Text(
                record.distanceConventionnelle,
                style: const TextStyle(color: Color(0xFF475467)),
              ),
            ),
            const SizedBox(width: 20),
            SizedBox(
              width: 150,
              child: Text(
                record.distanceParClient,
                style: const TextStyle(color: Color(0xFF475467)),
              ),
            ),
            const SizedBox(width: 20),
            SizedBox(
              width: 130,
              child: Text(
                record.dateFinExo,
                style: const TextStyle(color: Color(0xFF475467)),
              ),
            ),
            const SizedBox(width: 20),
            SizedBox(
              width: 90,
              child: Center(
                child: Checkbox(value: record.exonere, onChanged: (_) {}),
              ),
            ),
            const SizedBox(width: 20),
            SizedBox(
              width: 140,
              child: Text(
                record.dateRecharge,
                style: const TextStyle(color: Color(0xFF475467)),
              ),
            ),
            const SizedBox(width: 20),
            SizedBox(
              width: 110,
              child: Text(
                record.dateFC,
                style: const TextStyle(color: Color(0xFF475467)),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

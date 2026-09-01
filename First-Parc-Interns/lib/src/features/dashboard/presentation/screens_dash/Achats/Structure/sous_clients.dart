import 'package:flutter/material.dart';

import 'package:First_Parc_Web/src/core/constants/constants.dart';
import 'package:First_Parc_Web/src/core/services/sous_client_api_service.dart';
import 'package:First_Parc_Web/src/core/services/client_api_service.dart';
import 'package:First_Parc_Web/src/core/services/pays_api_service.dart';
import 'package:First_Parc_Web/src/core/services/region_api_service.dart';
import 'package:First_Parc_Web/src/shared/widgets/gradient_table_card.dart';
import 'package:First_Parc_Web/src/shared/widgets/searchable_dropdown.dart';
import 'package:First_Parc_Web/src/shared/widgets/toggle_list.dart';

const Color _sousClientAccentStart = Color(0xFF0D47A1);
const Color _sousClientAccentEnd = Color(0xFF42A5F5);
const Color _sousClientAccentDeep = Color(0xFF0D47A1);

class SousClientsPage extends StatefulWidget {
  const SousClientsPage({super.key});

  @override
  State<SousClientsPage> createState() => _SousClientsPageState();
}

class _SousClientsPageState extends State<SousClientsPage> with TickerProviderStateMixin {
  final ScrollController _tableScrollController = ScrollController();
  final Set<String> _selectedSousClientCodes = {};
  bool _showForm = false;
  bool _isLoading = true;
  String? _loadError;
  String? _editingSousClientCode; // null when creating, sous-client code when editing

  // Form controllers
  final _codeController = TextEditingController();
  final _codeClientController = TextEditingController();
  final _idController = TextEditingController();
  final _intituleController = TextEditingController();
  final _activiteController = TextEditingController();
  final _telephoneController = TextEditingController();
  final _gsmController = TextEditingController();
  final _emailController = TextEditingController();
  final _siteController = TextEditingController();
  final _adresseController = TextEditingController();
  final _villeController = TextEditingController();
  final _codePostalController = TextEditingController();
  final _observationsController = TextEditingController();
  bool _etatActif = true;

  final Map<String, String> _columnFilters = {
    'code': '',
    'intitule': '',
    'activite': '',
    'adresse': '',
    'telephone': '',
    'gsm': '',
    'email': '',
    'site': '',
    'intituleClient': '',
  };

  late final Map<String, TextEditingController> _columnFilterControllers;
  bool _showFilters = false;

  final List<SousClientRecord> _records = [];
  List<ClientDto> _clients = [];
  String? _selectedClientCode;
  List<PaysDto> _pays = [];
  List<RegionDto> _regions = [];
  String? _selectedPaysCode;
  String? _selectedRegionCode;

  // Pagination state
  int _currentPage = 1;
  int _pageSize = 25; // Initial page size set to 25
  int _totalCount = 0;
  int _totalPages = 1;
  bool _hasNextPage = false;
  bool _hasPreviousPage = false;

  // Client-side filtering on all loaded records
  List<SousClientRecord> get _filteredRecords {
    return _records.where((SousClientRecord record) {
      return _matchesFilter('code', record.code) &&
          _matchesFilter('intitule', record.intitule) &&
          _matchesFilter('activite', record.activite) &&
          _matchesFilter('adresse', record.adresse) &&
          _matchesFilter('telephone', record.telephone) &&
          _matchesFilter('gsm', record.gsm) &&
          _matchesFilter('email', record.email) &&
          _matchesFilter('site', record.site) &&
          _matchesFilter('intituleClient', record.intituleClient);
    }).toList();
  }

  bool _matchesFilter(String key, String value) {
    final filter = _columnFilters[key];
    if (filter == null || filter.trim().isEmpty) return true;
    return value.toLowerCase().contains(filter.trim().toLowerCase());
  }

  // Client-side pagination on filtered records
  List<SousClientRecord> get _paginatedRecords {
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
        entry.key: TextEditingController(text: entry.value)..addListener(() {
          setState(() {
            _columnFilters[entry.key] =
                _columnFilterControllers[entry.key]!.text;
            // Reset to first page when filters change
            _currentPage = 1;
          });
        }),
    };
    _loadSousClients();
    _loadClients();
    _loadPays();
    _loadRegions();
  }

  Future<void> _loadClients() async {
    try {
      final clients = await ClientApiService.getClients();
      setState(() {
        _clients = clients;
      });
    } catch (e) {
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

  @override
  void dispose() {
    _tableScrollController.dispose();
    for (final controller in _columnFilterControllers.values) {
      controller.dispose();
    }
    _codeController.dispose();
    _codeClientController.dispose();
    _idController.dispose();
    _intituleController.dispose();
    _activiteController.dispose();
    _telephoneController.dispose();
    _gsmController.dispose();
    _emailController.dispose();
    _siteController.dispose();
    _adresseController.dispose();
    _villeController.dispose();
    _codePostalController.dispose();
    _observationsController.dispose();
    super.dispose();
  }

  Future<void> _loadSousClients({String? codeClient}) async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });

    try {
      final effectiveCodeClient =
          (codeClient ?? _codeClientController.text).trim();

      // Load all records (non-paginated) for client-side filtering
      final allSousClients = await SousClientApiService.getSousClients(
        codeClient: effectiveCodeClient.isEmpty ? null : effectiveCodeClient,
      );

      setState(() {
        _records
          ..clear()
          ..addAll(allSousClients.map(SousClientRecord.fromDto));
        _currentPage = 1; // Reset to first page after loading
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
            content: Text('Erreur lors du chargement des sous-clients: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _goToPage(int page) {
    // Access _paginatedRecords to update pagination state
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

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 1000;

    if (isMobile) {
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
              if (_isLoading) ...[
                const SizedBox(height: 10),
                const LinearProgressIndicator(minHeight: 4),
              ],
              if (_loadError != null) ...[
                const SizedBox(height: 10),
                Text(
                  _loadError!,
                  style: const TextStyle(color: Colors.red),
                ),
              ],
              const SizedBox(height: 20),
              if (_showForm) ...[
                _buildSousClientForm(context),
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
        await _loadSousClients();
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
                const SizedBox(height: 20),
                if (_showFilters) ...[
                  _buildMobileFilters(),
                  const SizedBox(height: 20),
                ],
                if (_showForm) ...[
                  _buildSousClientForm(context),
                  const SizedBox(height: 20),
                ],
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
                          colors: [
                            _sousClientAccentStart,
                            _sousClientAccentEnd,
                          ],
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
                                          color: _sousClientAccentDeep,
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
                            color: _sousClientAccentDeep,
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
                                  _buildMobileDetailRow(
                                    'Ville',
                                    record.ville ?? '',
                                  ),
                                  _buildMobileDetailRow(
                                    'Téléphone',
                                    record.telephone,
                                  ),
                                  _buildMobileDetailRow('GSM', record.gsm),
                                  _buildMobileDetailRow('E-mail', record.email),
                                  _buildMobileDetailRow('Site', record.site),
                                  _buildMobileDetailRow(
                                    'Dépendant du client',
                                    record.intituleClient,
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
                                        activeColor: _sousClientAccentDeep,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const Divider(
                              color: _sousClientAccentDeep,
                              height: 2,
                              thickness: 2,
                            ),
                            OverflowBar(
                              alignment: MainAxisAlignment.spaceAround,
                              children: [
                                TextButton(
                                  onPressed: () {
                                    _selectedSousClientCodes.clear();
                                    _selectedSousClientCodes.add(record.code);
                                    _handleEditSelected();
                                  },
                                  child: const Icon(
                                    Icons.edit_outlined,
                                    color: Colors.green,
                                  ),
                                ),
                                TextButton(
                                  onPressed: () {
                                    _selectedSousClientCodes.clear();
                                    _selectedSousClientCodes.add(record.code);
                                    _deleteSelectedSousClients();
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

  Widget _buildHeader(BuildContext context) {
    final bool isMobile = MediaQuery.of(context).size.width < 1000;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 22),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [_sousClientAccentDeep, _sousClientAccentEnd],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: _sousClientAccentDeep.withOpacity(0.18),
            blurRadius: 28,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: isMobile
          ? Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Sous‑clients',
                            style: Theme.of(
                              context,
                            ).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Gestion de la structure des sous‑clients',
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
                        'Sous‑clients',
                        style: Theme.of(
                          context,
                        ).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Gestion de la structure des sous‑clients',
                        style: Theme.of(context).textTheme.bodyMedium
                            ?.copyWith(color: Colors.white.withOpacity(0.9)),
                      ),
                    ],
                  ),
                ),
                FilledButton.icon(
                  onPressed: () {
                    if (_showForm && _editingSousClientCode != null) {
                      // Cancel editing
                      _resetForm();
                      setState(() {
                        _showForm = false;
                      });
                    } else {
                      setState(() {
                        _showForm = !_showForm;
                        if (!_showForm) {
                          _resetForm();
                        }
                      });
                    }
                  },
                  icon: Icon(
                    _editingSousClientCode != null ? Icons.close : Icons.person_add_alt_1_outlined,
                  ),
                  label: Text(
                    _editingSousClientCode != null
                        ? 'Annuler la modification'
                        : (_showForm ? 'Fermer le formulaire' : 'Nouveau sous‑client'),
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
            setState(() {
              _showForm = !_showForm;
            });
          },
          icon: const Icon(Icons.person_add_alt_1),
          label: const Text('Nouveau sous-client'),
          style: FilledButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: _sousClientAccentDeep,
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

  void _showMobileFormDialog() {
    showDialog(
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
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Text(
                            _editingSousClientCode != null
                                ? 'Modifier Sous-Client'
                                : 'Nouveau Sous-Client',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Spacer(),
                          IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: () {
                              Navigator.of(context).pop();
                              _resetForm();
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _buildSousClientForm(context),
                    ],
                  ),
                ),
              ),
            ),
          ),
    );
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

  Widget _buildSousClientForm(BuildContext context) {
    final bool isMobile = MediaQuery.of(context).size.width < 1000;
    final labelStyle = TextStyle(
      fontWeight: FontWeight.w600,
      color: _sousClientAccentDeep,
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

    Widget buildIdentificationColumn() => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Identification', style: labelStyle.copyWith(fontSize: 13)),
        const SizedBox(height: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            buildField(
              '',
              TextFormField(
                controller: _codeController,
                enabled: _editingSousClientCode == null, // Disable when editing
                decoration: _formFieldDecoration().copyWith(
                  labelText: 'Code *',
                ),
              ),
            ),
            const SizedBox(height: rowGap),
            buildField(
              '',
              SearchableDropdown<String?>(
                value: _selectedClientCode,
                options: [
                  const DropdownOption(value: null, label: ''),
                  ..._clients.map(
                    (client) => DropdownOption(
                      value: client.code,
                      label: '${client.intitule} (${client.code})',
                    ),
                  ),
                ],
                decoration: _formFieldDecoration().copyWith(
                  labelText: 'Client *',
                ),
                searchHint: 'Rechercher un client...',
                onChanged: (value) {
                  setState(() {
                    _selectedClientCode = value;
                    if (value != null) {
                      final selectedClient = _clients.firstWhere(
                        (c) => c.code == value,
                      );
                      _codeClientController.text = selectedClient.code;
                      _activiteController.text = selectedClient.activite ?? '';
                    } else {
                      _codeClientController.clear();
                      _activiteController.clear();
                    }
                  });
                },
              ),
            ),
            const SizedBox(height: rowGap),
            buildField(
              '',
              TextFormField(
                controller: _idController,
                decoration: _formFieldDecoration().copyWith(labelText: 'Id'),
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
                readOnly: true,
                decoration: _formFieldDecoration().copyWith(
                  labelText: 'Activité *',
                  filled: true,
                  fillColor: Colors.grey[100],
                ),
              ),
            ),
            const SizedBox(height: sectionGap),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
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
                        setState(() => _etatActif = value);
                      }
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );

    Widget buildContactColumn() => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Contact
        Text('Contact', style: labelStyle.copyWith(fontSize: 13)),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: buildField(
                '',
                TextFormField(
                  controller: _telephoneController,
                  decoration: _formFieldDecoration().copyWith(
                    labelText: 'N° Téléphone',
                  ),
                ),
              ),
            ),
            const SizedBox(width: columnGap),
            Expanded(
              child: buildField(
                '',
                TextFormField(
                  controller: _gsmController,
                  decoration: _formFieldDecoration().copyWith(
                    labelText: 'N° GSM',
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
                  controller: _emailController,
                  decoration: _formFieldDecoration().copyWith(
                    labelText: 'E‑mail',
                  ),
                ),
              ),
            ),
            const SizedBox(width: columnGap),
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
          ],
        ),
        const SizedBox(height: sectionGap),
        // Localisation
        Text('Localisation', style: labelStyle.copyWith(fontSize: 13)),
        const SizedBox(height: 6),
        buildField(
          '',
          TextFormField(
            controller: _adresseController,
            decoration: _formFieldDecoration().copyWith(labelText: 'Adresse'),
          ),
        ),
        const SizedBox(height: rowGap),
        Row(
          children: [
            Expanded(
              child: buildField(
                '',
                TextFormField(
                  controller: _villeController,
                  decoration: _formFieldDecoration().copyWith(
                    labelText: 'Ville',
                  ),
                ),
              ),
            ),
            const SizedBox(width: columnGap),
            Expanded(
              child: buildField(
                '',
                TextFormField(
                  controller: _codePostalController,
                  decoration: _formFieldDecoration().copyWith(
                    labelText: 'Code postal',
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
                  decoration: _formFieldDecoration().copyWith(
                    labelText: 'Région *',
                  ),
                  searchHint: 'Rechercher une région...',
                  onChanged: (value) {
                    setState(() => _selectedRegionCode = value);
                  },
                ),
              ),
            ),
            const SizedBox(width: columnGap),
            Expanded(
              child: buildField(
                '',
                SearchableDropdown<String?>(
                  value: _selectedPaysCode,
                  options: [
                    const DropdownOption(value: null, label: ''),
                    ..._pays.map(
                      (pays) => DropdownOption(
                        value: pays.code,
                        label: pays.designation,
                      ),
                    ),
                  ],
                  decoration: _formFieldDecoration().copyWith(
                    labelText: 'Pays',
                  ),
                  searchHint: 'Rechercher un pays...',
                  onChanged: (value) {
                    setState(() => _selectedPaysCode = value);
                  },
                ),
              ),
            ),
          ],
        ),
      ],
    );

    Widget buildObservationColumn() => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Observation', style: labelStyle.copyWith(fontSize: 13)),
        const SizedBox(height: 6),
        buildField(
          '',
          TextFormField(
            controller: _observationsController,
            minLines: 4,
            maxLines: 6,
            decoration: _formFieldDecoration().copyWith(
              labelText: 'Observations',
            ),
          ),
        ),
      ],
    );

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [_sousClientAccentStart, _sousClientAccentEnd],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: _sousClientAccentDeep.withOpacity(0.18),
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
            if (isMobile)
              Column(
                children: [
                  buildIdentificationColumn(),
                  const SizedBox(height: sectionGap),
                  buildContactColumn(),
                  const SizedBox(height: sectionGap),
                  buildObservationColumn(),
                ],
              )
            else
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 1, child: buildIdentificationColumn()),
                  const SizedBox(width: columnGap * 2),
                  Expanded(flex: 1, child: buildContactColumn()),
                  const SizedBox(width: columnGap * 2),
                  Expanded(flex: 1, child: buildObservationColumn()),
                ],
              ),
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
                  onPressed: _handleSubmitSousClient,
                  icon: Icon(
                    _editingSousClientCode != null
                        ? Icons.save_outlined
                        : Icons.check_circle_outline,
                  ),
                  label: Text(_editingSousClientCode != null ? 'Modifier' : 'Valider'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTable(BuildContext context) {
    const double tableMinWidth = 1900;
    final bool hasSelection = _selectedSousClientCodes.isNotEmpty;

    return GradientTableCard(
      title: 'Liste des sous‑clients',
      minTableWidth: tableMinWidth,
      horizontalScrollController: _tableScrollController,
      showHorizontalScrollbar: true,
      leadingHeader: _buildSelectAllCheckbox(),
      trailingActions: _buildSelectionActions(),
      columnFilters: _buildColumnFilters(),
      columns: const [
        TableColumnDefinition(label: 'Code', width: 90),
        TableColumnDefinition(label: 'Intitulé', width: 230),
        TableColumnDefinition(label: 'Activité', width: 200),
        TableColumnDefinition(label: 'Adresse', width: 260),
        TableColumnDefinition(label: 'N° Téléphone', width: 150),
        TableColumnDefinition(label: 'N° GSM', width: 150),
        TableColumnDefinition(label: 'E‑mail', width: 220),
        TableColumnDefinition(label: 'Site', width: 160),
        TableColumnDefinition(label: 'État', width: 80),
        TableColumnDefinition(label: 'Intitulé Client', width: 230),
      ],
      rows:
          _isLoading
              ? <Widget>[]
              : _paginatedRecords
                  .map(
                    (record) => _SousClientRow(
                      record: record,
                      isSelected: _selectedSousClientCodes.contains(
                        record.code,
                      ),
                      onSelected:
                          (value) => _handleRowSelection(record.code, value),
                      onEtatChanged: (value) => _toggleEtat(record.code, value),
                    ),
                  )
                  .toList(),
      emptyPlaceholder:
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : (_filteredRecords.isEmpty && _records.isNotEmpty)
                  ? _buildEmptyState()
                  : _buildEmptyState(),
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
    if (value.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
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
              style: const TextStyle(color: Color(0xFF6B7280), fontSize: 14),
            ),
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

  List<Widget> _buildSelectionActions() {
    final bool hasSelection = _selectedSousClientCodes.isNotEmpty;
    final List<Widget> actions = [];

    // Add selection-specific actions only when there's a selection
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
          _deleteSelectedSousClients,
        ),
      );
    }

    // Always add Exporter and Imprimer buttons
    actions.add(
      _buildActionButton(Icons.file_download_outlined, 'Exporter', () {}),
    );
    actions.add(_buildActionButton(Icons.print_outlined, 'Imprimer', () {}));

    return actions;
  }

  Future<void> _deleteSelectedSousClients() async {
    if (_selectedSousClientCodes.isEmpty) return;

    setState(() {
      _isLoading = true;
      _loadError = null;
    });

    try {
      final codesToDelete = List<String>.from(_selectedSousClientCodes);
      for (final code in codesToDelete) {
        await SousClientApiService.deleteSousClient(code);
      }
      setState(() {
        _records.removeWhere((record) => codesToDelete.contains(record.code));
        _selectedSousClientCodes.clear();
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
            content: Text('Erreur lors de la suppression: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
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
        .where((r) => _selectedSousClientCodes.contains(r.code))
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
              _selectedSousClientCodes.add(record.code);
            }
          } else {
            // Deselect all filtered records
            for (final record in filtered) {
              _selectedSousClientCodes.remove(record.code);
            }
          }
        });
      },
    );
  }

  void _handleRowSelection(String code, bool isSelected) {
    setState(() {
      if (isSelected) {
        _selectedSousClientCodes.add(code);
      } else {
        _selectedSousClientCodes.remove(code);
      }
    });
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
              const Icon(Icons.filter_list, color: _sousClientAccentDeep),
              const SizedBox(width: 8),
              Text(
                'Filtres de recherche',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: _sousClientAccentDeep.withOpacity(0.8),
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
            Expanded(child: _buildColumnFilterField('adresse', 'Adresse')),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _buildColumnFilterField('telephone', 'Téléphone')),
            const SizedBox(width: 12),
            Expanded(child: _buildColumnFilterField('intituleClient', 'Client')),
          ],
        ),
      ],
    );
  }

  void _toggleEtat(String code, bool isActive) {
    final index = _records.indexWhere((r) => r.code == code);
    if (index == -1) return;

    setState(() {
      final record = _records[index];
      _records[index] = SousClientRecord(
        code: record.code,
        intitule: record.intitule,
        activite: record.activite,
        adresse: record.adresse,
        telephone: record.telephone,
        gsm: record.gsm,
        email: record.email,
        site: record.site,
        etat: isActive,
        intituleClient: record.intituleClient,
        codeClient: record.codeClient,
        codePostal: record.codePostal,
        region: record.region,
        codePays: record.codePays,
        observations: record.observations,
        id: record.id,
        codeType: record.codeType,
        refDep: record.refDep,
        ville: record.ville,
      );
    });
  }

  Future<void> _handleEditSelected() async {
    if (_selectedSousClientCodes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez sélectionner un sous-client à modifier'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    if (_selectedSousClientCodes.length > 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez sélectionner un seul sous-client à modifier'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    // Get the selected sous-client from the records list
    final selectedCode = _selectedSousClientCodes.first;
    final sousClient = _records.firstWhere((r) => r.code == selectedCode);

    // Populate form with sous-client data
    _populateFormFromRecord(sousClient);

    // Set editing mode
    setState(() {
      _editingSousClientCode = selectedCode;
      if (MediaQuery.of(context).size.width >= 1000) {
        _showForm = true;
      }
    });

    if (MediaQuery.of(context).size.width < 1000) {
      _showMobileFormDialog();
    }
  }

  void _populateFormFromRecord(SousClientRecord record) {
    setState(() {
      _codeController.text = record.code;
      _intituleController.text = record.intitule;
      _activiteController.text = record.activite;
      _adresseController.text = record.adresse;
      _villeController.text = record.ville ?? '';
      _codePostalController.text = record.codePostal ?? '';
      _telephoneController.text = record.telephone;
      _gsmController.text = record.gsm;
      _emailController.text = record.email;
      _siteController.text = record.site;
      _observationsController.text = record.observations ?? '';
      _etatActif = record.etat;

      // Set client selection
      if (record.codeClient != null && record.codeClient!.isNotEmpty) {
        _selectedClientCode = record.codeClient;
        _codeClientController.text = record.codeClient!;
        // Find and set activity from client
        try {
          final selectedClient = _clients.firstWhere(
            (c) => c.code == record.codeClient,
          );
          _activiteController.text = selectedClient.activite ?? '';
        } catch (e) {
          // Client not found in list, keep existing activity
        }
      } else {
        _selectedClientCode = null;
        _codeClientController.clear();
      }

      // Set region and pays
      _selectedRegionCode = record.region;
      _selectedPaysCode = record.codePays;

      // Set ID if available (not in record, so leave empty or fetch if needed)
      // _idController.text = record.id?.toString() ?? '';
    });
  }

  Future<void> _handleSubmitSousClient() async {
    if (_codeController.text.trim().isEmpty ||
        _intituleController.text.trim().isEmpty ||
        _selectedClientCode == null ||
        _selectedClientCode!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Code, Client et Intitulé sont obligatoires'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    try {
      final dto = SousClientDto(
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
                ? null
                : _villeController.text.trim(),
        codePostal:
            _codePostalController.text.trim().isEmpty
                ? null
                : _codePostalController.text.trim(),
        region: _selectedRegionCode,
        codePays: _selectedPaysCode,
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
        refDep: null,
        etat: _etatActif,
        codeClient: _codeClientController.text.trim(),
        intituleClient:
            _clients.firstWhere((c) => c.code == _selectedClientCode).intitule,
        id: int.tryParse(_idController.text.trim()),
        codeType: null,
      );

      if (_editingSousClientCode != null) {
        // Update existing sous-client
        await SousClientApiService.updateSousClient(
          _editingSousClientCode!,
          dto,
        );
        
        // Clear form
        _resetForm();

        if (mounted && MediaQuery.of(context).size.width < 1000) {
          Navigator.of(context).pop();
        }

        // Reload all records to show updated data
        await _loadSousClients();

        // Show success message
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Sous-client modifié avec succès'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        // Create new sous-client
        await SousClientApiService.createSousClient(dto);
        
        // Clear form
        _resetForm();

        if (mounted && MediaQuery.of(context).size.width < 1000) {
          Navigator.of(context).pop();
        }

        // Reload all records to show the new item
        await _loadSousClients();

        // Show success message
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Sous-client créé avec succès'),
              backgroundColor: Colors.green,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _editingSousClientCode != null
                  ? 'Erreur lors de la modification du sous-client: $e'
                  : 'Erreur lors de la création du sous-client: $e',
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _resetForm() {
    setState(() {
      _editingSousClientCode = null;
      _selectedSousClientCodes.clear(); // Clear selection when clearing form
      _codeController.clear();
      _codeClientController.clear();
      _idController.clear();
      _intituleController.clear();
      _activiteController.clear();
      _telephoneController.clear();
      _gsmController.clear();
      _emailController.clear();
      _siteController.clear();
      _adresseController.clear();
      _villeController.clear();
      _codePostalController.clear();
      _observationsController.clear();
      _etatActif = true;
      _selectedClientCode = null;
      _selectedPaysCode = null;
      _selectedRegionCode = null;
    });
  }

  List<Widget> _buildColumnFilters() {
    return [
      _buildColumnFilterField('code', 'Filtrer'),
      _buildColumnFilterField('intitule', 'Filtrer'),
      _buildColumnFilterField('activite', 'Filtrer'),
      _buildColumnFilterField('adresse', 'Filtrer'),
      _buildColumnFilterField('telephone', 'Filtrer'),
      _buildColumnFilterField('gsm', 'Filtrer'),
      _buildColumnFilterField('email', 'Filtrer'),
      _buildColumnFilterField('site', 'Filtrer'),
      const SizedBox.shrink(),
      _buildColumnFilterField('intituleClient', 'Filtrer'),
    ];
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

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        children: [
          Icon(Icons.people_outline, color: Colors.grey[400], size: 60),
          const SizedBox(height: 12),
          Text(
            'Aucun sous‑client ne correspond aux critères sélectionnés.',
            style: TextStyle(color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }
}

class SousClientRecord {
  const SousClientRecord({
    required this.code,
    required this.intitule,
    required this.activite,
    required this.adresse,
    required this.telephone,
    required this.gsm,
    required this.email,
    required this.site,
    required this.etat,
    required this.intituleClient,
    this.codeClient,
    this.codePostal,
    this.region,
    this.codePays,
    this.observations,
    this.id,
    this.codeType,
    this.refDep,
    this.ville,
  });

  final String code;
  final String intitule;
  final String activite;
  final String adresse;
  final String telephone;
  final String gsm;
  final String email;
  final String site;
  final bool etat;
  final String intituleClient;
  final String? codeClient;
  final String? codePostal;
  final String? region;
  final String? codePays;
  final String? observations;
  final int? id;
  final String? codeType;
  final String? refDep;
  final String? ville;

  factory SousClientRecord.fromDto(SousClientDto dto) {
    return SousClientRecord(
      code: dto.code,
      intitule: dto.intitule,
      activite: dto.activite ?? '',
      adresse: dto.adresse ?? '',
      telephone: dto.telephone ?? '',
      gsm: dto.portable ?? '',
      email: dto.email ?? '',
      site: dto.site ?? '',
      etat: dto.etat,
      intituleClient: dto.intituleClient ?? '',
      codeClient: dto.codeClient,
      codePostal: dto.codePostal,
      region: dto.region,
      codePays: dto.codePays,
      observations: dto.observations,
      id: dto.id,
      codeType: dto.codeType,
      refDep: dto.refDep,
      ville: dto.ville,
    );
  }
}

class _SousClientRow extends StatelessWidget {
  const _SousClientRow({
    required this.record,
    required this.isSelected,
    required this.onSelected,
    required this.onEtatChanged,
  });

  final SousClientRecord record;
  final bool isSelected;
  final ValueChanged<bool> onSelected;
  final ValueChanged<bool> onEtatChanged;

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
          _buildTextCell(record.code, width: 90, isCode: true),
          const SizedBox(width: 20),
          _buildTextCell(record.intitule, width: 230, isBold: true),
          const SizedBox(width: 20),
          _buildTextCell(record.activite, width: 200),
          const SizedBox(width: 20),
          _buildTextCell(record.adresse, width: 260),
          const SizedBox(width: 20),
          _buildTextCell(record.telephone, width: 150),
          const SizedBox(width: 20),
          _buildTextCell(record.gsm, width: 150),
          const SizedBox(width: 20),
          _buildTextCell(record.email, width: 220),
          const SizedBox(width: 20),
          _buildTextCell(record.site, width: 160),
          const SizedBox(width: 20),
          SizedBox(
            width: 80,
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
          _buildTextCell(record.intituleClient, width: 230),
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
          color: isCode ? const Color(0xFF0D47A1) : const Color(0xFF111827),
        ),
      ),
    );
  }
}

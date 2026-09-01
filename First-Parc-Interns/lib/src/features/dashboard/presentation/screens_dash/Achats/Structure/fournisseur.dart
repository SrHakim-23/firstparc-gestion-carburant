import 'package:flutter/material.dart';

import 'package:First_Parc_Web/src/core/constants/constants.dart';
import 'package:First_Parc_Web/src/core/services/fournisseur_api_service.dart';
import 'package:First_Parc_Web/src/core/services/pays_api_service.dart';
import 'package:First_Parc_Web/src/core/services/region_api_service.dart';
import 'package:First_Parc_Web/src/core/services/mode_reglement_api_service.dart';
import 'package:First_Parc_Web/src/core/services/compte_g_api_service.dart';
import 'package:First_Parc_Web/src/shared/widgets/gradient_table_card.dart';
import 'package:First_Parc_Web/src/shared/widgets/searchable_dropdown.dart';
import 'package:First_Parc_Web/src/shared/widgets/toggle_list.dart';

// Enhanced color scheme
const Color customPrimaryColor = Color(0xFF1565C0);
const Color customSecondaryColor = Color(0xFF0D47A1);
const Color customAccentColor = Color(0xFF2196F3);
const Color customBackgroundColor = Color(0xFFE3F2FD);
const Color customSurfaceColor = Color(0xFFFFFFFF);
const Color customTextColor = Color(0xFF212121);
const Color customSubtextColor = Color(0xFF757575);
const Color customBorderColor = Color(0xFFE0E0E0);

class FournisseursPage extends StatefulWidget {
  const FournisseursPage({super.key});

  @override
  State<FournisseursPage> createState() => _FournisseursPageState();
}

class _FournisseursPageState extends State<FournisseursPage> with TickerProviderStateMixin {
  final ScrollController _tableScrollController = ScrollController();
  final Set<String> _selectedFournisseurCodes = {};
  bool _showForm = false;
  bool _showFilters = false;
  bool _isLoading = true;
  String? _editingFournisseurCode; // null when creating, fournisseur code when editing

  // Form controllers
  final _codeController = TextEditingController();
  final _intituleController = TextEditingController();
  final _activiteController = TextEditingController();
  final _villeController = TextEditingController();
  final _matriculeFiscaleController = TextEditingController();
  final _tauxRetenuController = TextEditingController();
  final _siteFormController = TextEditingController();
  final _nbreJoursController = TextEditingController();
  final _timbreMontantController = TextEditingController();
  final _adresseController = TextEditingController();
  final _codePostalController = TextEditingController();
  final _observationsController = TextEditingController();
  final _fonctionContactController = TextEditingController();
  final _emailController = TextEditingController();
  final _telephoneController = TextEditingController();
  final _gsmController = TextEditingController();
  final _faxController = TextEditingController();

  bool _etatActif = true;
  bool _timbreActif = false;

  // Pays, Region, ModeReglement and CompteG dropdowns
  List<PaysDto> _pays = [];
  List<RegionDto> _regions = [];
  List<ModeReglementDto> _modesReglement = [];
  List<CompteGDto> _comptesG = [];
  String? _selectedPaysCode;
  String? _selectedRegionCode;
  String? _selectedModeReglementCode;
  String? _selectedCompteGCode;

  final Map<String, String> _columnFilters = {
    'code': '',
    'intitule': '',
    'activite': '',
    'ville': '',
    'region': '',
    'matriculeFiscale': '',
    'tauxRetenu': '',
    'planComptable': '',
    'modeReglement': '',
    'mttTimbre': '',
  };

  late final Map<String, TextEditingController> _columnFilterControllers;

  List<FournisseurRecord> _records = [];

  // Pagination state
  int _currentPage = 1;
  int _pageSize = 25; // Initial page size set to 25
  int _totalCount = 0;
  int _totalPages = 1;
  bool _hasNextPage = false;
  bool _hasPreviousPage = false;

  List<FournisseurRecord> get _filteredRecords {
    return _records.where((FournisseurRecord record) {
      return _matchesFilter('code', record.code) &&
          _matchesFilter('intitule', record.intitule) &&
          _matchesFilter('activite', record.activite) &&
          _matchesFilter('ville', record.ville) &&
          _matchesFilter('region', record.region) &&
          _matchesFilter('matriculeFiscale', record.matriculeFiscale) &&
          _matchesFilter(
            'tauxRetenu',
            record.tauxRetenu?.toStringAsFixed(1) ?? '',
          ) &&
          _matchesFilter('planComptable', record.planComptable) &&
          _matchesFilter('modeReglement', record.modeReglement) &&
          _matchesFilter(
            'mttTimbre',
            record.montantTimbre?.toStringAsFixed(3) ?? '',
          );
    }).toList();
  }

  List<FournisseurRecord> get _paginatedRecords {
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

  Widget _buildFournisseurForm(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 1000;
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

    Widget buildIdentificationContent() {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          buildField(
            '',
            TextFormField(
              controller: _codeController,
              readOnly: _editingFournisseurCode != null,
              decoration: _formFieldDecoration().copyWith(
                labelText: 'Code *',
                filled: _editingFournisseurCode != null,
                fillColor: _editingFournisseurCode != null ? Colors.grey[100] : null,
              ),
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
                    controller: _siteFormController,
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
              controller: _tauxRetenuController,
              decoration: _formFieldDecoration().copyWith(
                labelText: 'Taux retenu',
              ),
            ),
          ),
          const SizedBox(height: rowGap),
          buildField(
            '',
            SearchableDropdown<String?>(
              value: _selectedCompteGCode,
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
                setState(() => _selectedCompteGCode = value);
              },
            ),
          ),
          const SizedBox(height: rowGap),
          buildField(
            '',
            SearchableDropdown<String?>(
              value: _selectedModeReglementCode,
              options: [
                const DropdownOption(value: null, label: ''),
                ..._modesReglement.map(
                  (mode) =>
                      DropdownOption(value: mode.code, label: mode.designation),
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
          const SizedBox(height: rowGap),
          Row(
            children: [
              Expanded(
                child: buildField(
                  '',
                  TextFormField(
                    controller: _nbreJoursController,
                    decoration: _formFieldDecoration().copyWith(
                      labelText: 'Nbre Jours',
                    ),
                  ),
                ),
              ),
              const SizedBox(width: columnGap),
              Expanded(
                child: Row(
                  children: [
                    Checkbox(
                      value: _timbreActif,
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            _timbreActif = value;
                          });
                        }
                      },
                    ),
                    Text('Timbre', style: labelStyle.copyWith(fontSize: 11)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextFormField(
                        controller: _timbreMontantController,
                        decoration: _formFieldDecoration().copyWith(
                          labelText: 'Montant',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      );
    }

    Widget buildContactContent() {
      return Column(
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
              controller: _faxController,
              decoration: _formFieldDecoration().copyWith(labelText: 'Fax'),
            ),
          ),
        ],
      );
    }

    Widget buildLocalisationContent() {
      return Column(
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
        ],
      );
    }

    Widget buildObservationContent() {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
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
          const SizedBox(height: rowGap),
          buildField(
            '',
            TextFormField(
              controller: _fonctionContactController,
              decoration: _formFieldDecoration().copyWith(
                labelText: 'Fonction Contact Fournisseur',
              ),
            ),
          ),
        ],
      );
    }

    Widget buildActionButtons() {
      return Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          if (_editingFournisseurCode != null)
            OutlinedButton.icon(
              onPressed: () {
                setState(() {
                  _showForm = false;
                });
                _resetForm();
                if (isMobile) {
                  Navigator.of(context).pop();
                }
              },
              icon: const Icon(Icons.cancel_outlined),
              label: const Text('Annuler'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.grey[700],
                side: BorderSide(color: Colors.grey[400]!),
              ),
            ),
          if (_editingFournisseurCode != null) const SizedBox(width: 12),
          FilledButton.icon(
            onPressed: () async {
              await _handleSubmitFournisseur();
              if (mounted && isMobile && !_showForm) {
                Navigator.of(context).pop();
              }
            },
            icon: Icon(
              _editingFournisseurCode != null ? Icons.save_outlined : Icons.check_circle_outline,
            ),
            label: Text(_editingFournisseurCode != null ? 'Enregistrer' : 'Valider'),
          ),
        ],
      );
    }

    if (isMobile) {
      return Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: Column(
          children: [
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              title: Text(
                'Identification',
                style: labelStyle.copyWith(fontSize: 13),
              ),
              initiallyExpanded: true,
              children: [buildIdentificationContent()],
            ),
            const SizedBox(height: sectionGap),
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              title: Text('Contact', style: labelStyle.copyWith(fontSize: 13)),
              children: [buildContactContent()],
            ),
            const SizedBox(height: sectionGap),
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              title: Text(
                'Localisation',
                style: labelStyle.copyWith(fontSize: 13),
              ),
              children: [buildLocalisationContent()],
            ),
            const SizedBox(height: sectionGap),
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              title: Text(
                'Observation',
                style: labelStyle.copyWith(fontSize: 13),
              ),
              children: [buildObservationContent()],
            ),
            const SizedBox(height: sectionGap),
            buildActionButtons(),
          ],
        ),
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
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Left column: Identification
                Expanded(
                  flex: 1,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Identification',
                        style: labelStyle.copyWith(fontSize: 13),
                      ),
                      const SizedBox(height: 6),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
      children: [
                          buildField(
                            '',
                            TextFormField(
                              controller: _codeController,
                              enabled: _editingFournisseurCode == null, // Disable when editing
                              decoration: _formFieldDecoration().copyWith(
                                labelText: 'Code *',
                              ),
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
                                    controller: _siteFormController,
                                    decoration:
                                        _formFieldDecoration().copyWith(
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
        border: Border.all(
                                      color: const Color(0xFFE2E8F0),
                                    ),
                                  ),
            child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
              children: [
                Text(
                                        'État :',
                                        style: labelStyle.copyWith(
                                          fontSize: 11,
                                        ),
                                      ),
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
                              controller: _tauxRetenuController,
                              decoration: _formFieldDecoration().copyWith(
                                labelText: 'Taux retenu',
                              ),
                            ),
                          ),
                          const SizedBox(height: rowGap),
                          buildField(
                            '',
                            SearchableDropdown<String?>(
                              value: _selectedCompteGCode,
                              options: [
                                const DropdownOption(value: null, label: ''),
                                ..._comptesG.map((compte) => DropdownOption(
                                  value: compte.code,
                                  label: '${compte.designation}(${compte.code})',
                                )),
                              ],
                              decoration: _formFieldDecoration().copyWith(
                                labelText: 'Plan Comptable',
                              ),
                              searchHint: 'Rechercher un plan comptable...',
                              onChanged: (value) {
                                setState(() => _selectedCompteGCode = value);
                              },
                            ),
                          ),
                          const SizedBox(height: rowGap),
                          buildField(
                            '',
                            SearchableDropdown<String?>(
                              value: _selectedModeReglementCode,
                              options: [
                                const DropdownOption(value: null, label: ''),
                                ..._modesReglement.map((mode) => DropdownOption(
                                  value: mode.code,
                                  label: mode.designation,
                                )),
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
                          const SizedBox(height: rowGap),
                          Row(
                            children: [
                              Expanded(
                                child: buildField(
                                  '',
                                  TextFormField(
                                    controller: _nbreJoursController,
                                    decoration:
                                        _formFieldDecoration().copyWith(
                                      labelText: 'Nbre Jours',
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: columnGap),
                              Expanded(
                                child: Row(
                                  children: [
                                    Checkbox(
                                      value: _timbreActif,
                                      onChanged: (value) {
                                        if (value != null) {
            setState(() {
                                            _timbreActif = value;
                                          });
                                        }
                                      },
                                    ),
                                    Text(
                                      'Timbre',
                                      style: labelStyle.copyWith(fontSize: 11),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: TextFormField(
                                        controller: _timbreMontantController,
                                        decoration:
                                            _formFieldDecoration().copyWith(
                                          labelText: 'Montant',
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: columnGap * 2),
                // Middle column: Contact + Localisation
                Expanded(
                  flex: 1,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Contact', style: labelStyle.copyWith(fontSize: 13)),
                      const SizedBox(height: 6),
                      buildContactContent(),
                      const SizedBox(height: sectionGap),
                      Text(
                        'Localisation',
                        style: labelStyle.copyWith(fontSize: 13),
                      ),
                      const SizedBox(height: 6),
                      buildLocalisationContent(),
                    ],
                  ),
                ),
                const SizedBox(width: columnGap * 2),
                // Right column: Observation
                Expanded(
                  flex: 1,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Observation',
                        style: labelStyle.copyWith(fontSize: 13),
                      ),
                      const SizedBox(height: 6),
                      buildObservationContent(),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: sectionGap),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                FilledButton.icon(
                  onPressed: _handleSubmitFournisseur,
                  icon: Icon(
                    _editingFournisseurCode != null
                        ? Icons.save_outlined
                        : Icons.check_circle_outline,
                  ),
                  label: Text(_editingFournisseurCode != null ? 'Modifier' : 'Valider'),
                ),
              ],
            ),
          ],
        ),
      ),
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
    _loadFournisseurs();
    _loadPays();
    _loadRegions();
    _loadModesReglement();
    _loadComptesG();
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

  Future<void> _loadFournisseurs() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final List<FournisseurDto> fournisseurs =
          await FournisseurApiService.getAllFournisseurs();
      setState(() {
        _records =
            fournisseurs
                .map<FournisseurRecord>(
                  (FournisseurDto dto) => FournisseurRecord(
                    code: dto.code,
                    intitule: dto.intitule,
                    activite: dto.activite ?? '',
                    ville: dto.ville ?? '',
                    region: dto.region ?? '',
                    etat: dto.etat,
                    matriculeFiscale: dto.matriculeFiscale ?? '',
                    tauxRetenu: dto.tauxRetenu,
                    planComptable: dto.planComptable ?? '',
                    modeReglement: dto.modeReglement ?? '',
                    timbre: dto.timbre,
                    montantTimbre: dto.montantTimbre,
                  ),
                )
                .toList();
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors du chargement des fournisseurs: $e'),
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
    _villeController.dispose();
    _matriculeFiscaleController.dispose();
    _tauxRetenuController.dispose();
    _siteFormController.dispose();
    _nbreJoursController.dispose();
    _timbreMontantController.dispose();
    _adresseController.dispose();
    _codePostalController.dispose();
    _observationsController.dispose();
    _fonctionContactController.dispose();
    _emailController.dispose();
    _telephoneController.dispose();
    _gsmController.dispose();
    _faxController.dispose();
    super.dispose();
  }

  bool _matchesFilter(String key, String value) {
    final filter = _columnFilters[key];
    if (filter == null || filter.trim().isEmpty) return true;
    return value.toLowerCase().contains(filter.trim().toLowerCase());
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
              const SizedBox(height: 20),
              if (_showForm) ...[
                _buildFournisseurForm(context),
                const SizedBox(height: 20),
              ],
              _buildTable(context),
              _buildPaginationControls(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMobileLayout(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _loadFournisseurs,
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
                const SizedBox(height: 20),
                if (_showFilters) ...[
                  _buildMobileFilters(),
                  const SizedBox(height: 20),
                ],
                if (_filteredRecords.isEmpty && !_isLoading) _buildEmptyState(),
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
                      key: ValueKey(record.code),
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
                          colors: [customPrimaryColor, customAccentColor],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(10),
                        ),
                      ),
                      title: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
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
                                          ).textTheme.titleMedium!.copyWith(
                                            fontWeight: FontWeight.bold,
                                            color: Colors.black87,
                                          ),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Activité : ${record.activite}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall!
                                        .copyWith(color: Colors.grey[600]),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            _buildStatusBadge(record.etat),
                          ],
                        ),
                      ),
                      expandedTitle: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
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
                                          ).textTheme.titleMedium!.copyWith(
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white,
                                          ),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Activité : ${record.activite}',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodySmall!.copyWith(
                                      color: Colors.white.withOpacity(0.9),
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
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
                            color: customPrimaryColor,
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
                                  _buildMobileDetailRow('Ville', record.ville),
                                  _buildMobileDetailRow(
                                    'Région',
                                    record.region,
                                  ),
                                  _buildMobileDetailRow(
                                    'Matricule Fiscale',
                                    record.matriculeFiscale,
                                  ),
                                  _buildMobileDetailRow(
                                    'Taux retenu',
                                    record.tauxRetenu?.toStringAsFixed(1) ?? '',
                                  ),
                                  _buildMobileDetailRow(
                                    'Plan Comptable',
                                    record.planComptable,
                                  ),
                                  _buildMobileDetailRow(
                                    'Mode règlement',
                                    record.modeReglement,
                                  ),
                                  _buildMobileDetailRow(
                                    'Montant Timbre',
                                    record.montantTimbre?.toStringAsFixed(3) ??
                                        '',
                                  ),
                                  _buildMobileSwitchRow(
                                    'État',
                                    record.etat,
                                    (value) => _toggleEtat(record.code, value),
                                  ),
                                  _buildMobileSwitchRow(
                                    'Timbre',
                                    record.timbre,
                                    (value) =>
                                        _toggleTimbre(record.code, value),
                                  ),
                                  const SizedBox(height: 16),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      IconButton(
                                        icon: const Icon(
                                          Icons.edit_outlined,
                                          color: Colors.blue,
                                        ),
                                        onPressed: () {
                                          _loadFournisseurForEdit(record.code);
                                        },
                                      ),
                                      IconButton(
                                        icon: const Icon(
                                          Icons.delete_outline,
                                          color: Colors.red,
                                        ),
                                        onPressed: () {
                                          setState(() {
                                            _selectedFournisseurCodes
                                              ..clear()
                                              ..add(record.code);
                                          });
                                          _handleDeleteSelected();
                                        },
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }, childCount: _filteredRecords.length),
              ),
            ),
          const SliverToBoxAdapter(child: SizedBox(height: 80)),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 1000;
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
                              'Fournisseurs',
                              style: Theme.of(
                                context,
                              ).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Gestion de la structure des fournisseurs',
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
                          'Fournisseurs',
                          style: Theme.of(
                            context,
                          ).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Gestion de la structure des fournisseurs',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: Colors.white.withOpacity(0.9)),
                        ),
                      ],
                    ),
                  ),
                  FilledButton.icon(
                    onPressed: () {
                      setState(() {
                        _showForm = !_showForm;
                      });
                    },
                    icon: const Icon(Icons.add_business_outlined),
                    label: Text(
                      _showForm
                          ? 'Fermer le formulaire'
                          : 'Nouveau fournisseur',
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
            _showMobileFormDialog();
          },
          icon: Icon(
            _editingFournisseurCode != null
                ? Icons.close
                : Icons.store_mall_directory_outlined,
          ),
          label: Text(
            _editingFournisseurCode != null
                ? 'Annuler la modification'
                : (_showForm ? 'Fermer le formulaire' : 'Nouveau fournisseur'),
          ),
          style: FilledButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: customSecondaryColor,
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

  Widget _buildTable(BuildContext context) {
    const double tableMinWidth = 1800;
    final bool hasSelection = _selectedFournisseurCodes.isNotEmpty;

    return GradientTableCard(
      title: 'Liste des fournisseurs',
      minTableWidth: tableMinWidth,
      horizontalScrollController: _tableScrollController,
      showHorizontalScrollbar: true,
      leadingHeader: _buildSelectAllCheckbox(),
      trailingActions: _buildSelectionActions(),
      columnFilters: _buildColumnFilters(),
      columns: const [
        TableColumnDefinition(label: 'Code', width: 110),
        TableColumnDefinition(label: 'Intitulé', width: 200),
        TableColumnDefinition(label: 'Activité', width: 210),
        TableColumnDefinition(label: 'Ville', width: 150),
        TableColumnDefinition(label: 'Région', width: 120),
        TableColumnDefinition(label: 'État', width: 80),
        TableColumnDefinition(label: 'Matricule Fiscale', width: 170),
        TableColumnDefinition(label: 'Taux retenu', width: 110),
        TableColumnDefinition(label: 'Plan Comptable', width: 130),
        TableColumnDefinition(label: 'Mode règlement', width: 160),
        TableColumnDefinition(label: 'Timbre', width: 90),
        TableColumnDefinition(label: 'Mtt timbre', width: 130),
      ],
      rows: _isLoading 
          ? <Widget>[]
          : _paginatedRecords
              .map<Widget>(
                (FournisseurRecord record) => _FournisseurRow(
                  record: record,
                  isSelected: _selectedFournisseurCodes.contains(record.code),
                  onSelected: (value) =>
                      _handleRowSelection(record.code, value),
                  onEtatChanged: (value) => _toggleEtat(record.code, value),
                  onTimbreChanged: (value) => _toggleTimbre(record.code, value),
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

  List<Widget> _buildSelectionActions() {
    final bool hasSelection = _selectedFournisseurCodes.isNotEmpty;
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
          _handleDeleteSelected,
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

  Future<void> _handleDeleteSelected() async {
    if (_selectedFournisseurCodes.isEmpty) {
      return;
    }

    // Show confirmation dialog
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Confirmer la suppression'),
            content: Text(
              'Êtes-vous sûr de vouloir supprimer ${_selectedFournisseurCodes.length} fournisseur(s) ?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Annuler'),
              ),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(true),
                style: FilledButton.styleFrom(backgroundColor: Colors.red),
                child: const Text('Supprimer'),
              ),
            ],
          ),
    );

    if (confirmed != true) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Delete all selected fournisseurs
      final codesToDelete = List<String>.from(_selectedFournisseurCodes);
      for (final code in codesToDelete) {
        await FournisseurApiService.deleteFournisseur(code);
      }

      // Clear selection
      setState(() {
        _selectedFournisseurCodes.clear();
      });

      // Reload the list
      await _loadFournisseurs();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${codesToDelete.length} fournisseur(s) supprimé(s) avec succès',
            ),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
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
        .where((r) => _selectedFournisseurCodes.contains(r.code))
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
              _selectedFournisseurCodes.add(record.code);
            }
          } else {
            // Deselect all filtered records
            for (final record in filtered) {
              _selectedFournisseurCodes.remove(record.code);
            }
          }
        });
      },
    );
  }

  void _handleRowSelection(String code, bool isSelected) {
    setState(() {
      if (isSelected) {
        _selectedFournisseurCodes.add(code);
      } else {
        _selectedFournisseurCodes.remove(code);
      }
    });
  }

  void _toggleEtat(String code, bool isActive) {
    final index = _records.indexWhere((FournisseurRecord r) => r.code == code);
    if (index == -1) return;

    setState(() {
      final record = _records[index];
      _records[index] = FournisseurRecord(
        code: record.code,
        intitule: record.intitule,
        activite: record.activite,
        ville: record.ville,
        region: record.region,
        etat: isActive,
        matriculeFiscale: record.matriculeFiscale,
        tauxRetenu: record.tauxRetenu,
        planComptable: record.planComptable,
        modeReglement: record.modeReglement,
        timbre: record.timbre,
        montantTimbre: record.montantTimbre,
      );
    });
  }

  void _toggleTimbre(String code, bool hasTimbre) {
    final index = _records.indexWhere((FournisseurRecord r) => r.code == code);
    if (index == -1) return;

    setState(() {
      final record = _records[index];
      _records[index] = FournisseurRecord(
        code: record.code,
        intitule: record.intitule,
        activite: record.activite,
        ville: record.ville,
        region: record.region,
        etat: record.etat,
        matriculeFiscale: record.matriculeFiscale,
        tauxRetenu: record.tauxRetenu,
        planComptable: record.planComptable,
        modeReglement: record.modeReglement,
        timbre: hasTimbre,
        montantTimbre: record.montantTimbre,
      );
    });
  }

  Future<void> _handleEditSelected() async {
    if (_selectedFournisseurCodes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez sélectionner un fournisseur à modifier'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    if (_selectedFournisseurCodes.length > 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez sélectionner un seul fournisseur à modifier'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    // Get the selected fournisseur code
    final selectedCode = _selectedFournisseurCodes.first;
    
    // Load full fournisseur details from API (without reloading the list)
    await _loadFournisseurForEdit(selectedCode);
  }

  Future<void> _loadFournisseurForEdit(String code) async {
    try {
      final fournisseur = await FournisseurApiService.getFournisseurByCode(
        code,
      );
      if (fournisseur == null) {
        throw Exception('Fournisseur non trouvé');
      }

      // Populate form with fournisseur data
      _codeController.text = fournisseur.code;
      _intituleController.text = fournisseur.intitule;
      _activiteController.text = fournisseur.activite ?? '';
      _adresseController.text = fournisseur.adresse ?? '';
      _villeController.text = fournisseur.ville ?? '';
      _codePostalController.text = fournisseur.codePostal ?? '';
      _selectedRegionCode = fournisseur.region;
      _telephoneController.text = fournisseur.telephone ?? '';
      _gsmController.text = fournisseur.portable ?? '';
      _faxController.text = fournisseur.fax ?? '';
      _emailController.text = fournisseur.email ?? '';
      _fonctionContactController.text = fournisseur.fonctionContact ?? '';
      _siteFormController.text = fournisseur.site ?? '';
      _observationsController.text = fournisseur.observations ?? '';
      _etatActif = fournisseur.etat;
      _matriculeFiscaleController.text = fournisseur.matriculeFiscale ?? '';
      _tauxRetenuController.text = fournisseur.tauxRetenu?.toString() ?? '';
      _selectedCompteGCode = fournisseur.planComptable;
      _selectedModeReglementCode = fournisseur.modeReglement;
      _nbreJoursController.text = fournisseur.nbreJours?.toString() ?? '';
      _timbreActif = fournisseur.timbre;
      _timbreMontantController.text =
          fournisseur.montantTimbre?.toString() ?? '';
      _selectedPaysCode = fournisseur.codePays;

      setState(() {
        _editingFournisseurCode = code;
        _showForm = true;
        // Don't clear selection - keep it so user can see which one is being edited
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors du chargement du fournisseur: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _handleSubmitFournisseur() async {
    if (_codeController.text.trim().isEmpty ||
        _intituleController.text.trim().isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Le code et l\'intitulé sont obligatoires'),
            backgroundColor: Colors.orange,
          ),
        );
      }
      return;
    }

    try {
      final fournisseurDto = FournisseurDto(
        code: _codeController.text.trim(),
        intitule: _intituleController.text.trim(),
        activite:
            _activiteController.text.trim().isEmpty
                ? null
                : _activiteController.text.trim(),
        codePays: _selectedPaysCode,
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
        telephone:
            _telephoneController.text.trim().isEmpty
                ? null
                : _telephoneController.text.trim(),
        portable:
            _gsmController.text.trim().isEmpty
                ? null
                : _gsmController.text.trim(),
        fax:
            _faxController.text.trim().isEmpty
                ? null
                : _faxController.text.trim(),
        email:
            _emailController.text.trim().isEmpty
                ? null
                : _emailController.text.trim(),
        fonctionContact:
            _fonctionContactController.text.trim().isEmpty
                ? null
                : _fonctionContactController.text.trim(),
        site:
            _siteFormController.text.trim().isEmpty
                ? null
                : _siteFormController.text.trim(),
        observations:
            _observationsController.text.trim().isEmpty
                ? null
                : _observationsController.text.trim(),
        etat: _etatActif,
        matriculeFiscale:
            _matriculeFiscaleController.text.trim().isEmpty
                ? null
                : _matriculeFiscaleController.text.trim(),
        tauxRetenu:
            _tauxRetenuController.text.trim().isEmpty
                ? null
                : double.tryParse(_tauxRetenuController.text.trim()),
        planComptable: _selectedCompteGCode,
        modeReglement: _selectedModeReglementCode,
        nbreJours:
            _nbreJoursController.text.trim().isEmpty
                ? null
                : int.tryParse(_nbreJoursController.text.trim()),
        timbre: _timbreActif,
        montantTimbre:
            _timbreMontantController.text.trim().isEmpty
                ? null
                : double.tryParse(_timbreMontantController.text.trim()),
      );

      if (_editingFournisseurCode != null) {
        // Update existing fournisseur
        await FournisseurApiService.updateFournisseur(_editingFournisseurCode!, fournisseurDto);
        
        // Clear form
        _resetForm();

        // Reload the list
        await _loadFournisseurs();
        
        // Show success message
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Fournisseur modifié avec succès'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        // Create new fournisseur
        await FournisseurApiService.createFournisseur(fournisseurDto);
        
        // Clear form
        _resetForm();

        // Reload the list
        await _loadFournisseurs();
        
        // Show success message
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Fournisseur ajouté avec succès'),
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
              _editingFournisseurCode != null
                  ? 'Erreur lors de la modification du fournisseur: $e'
                  : 'Erreur lors de la création du fournisseur: $e',
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _resetForm() {
    setState(() {
      _editingFournisseurCode = null;
      _selectedFournisseurCodes.clear(); // Clear selection when clearing form
      _codeController.clear();
      _intituleController.clear();
      _activiteController.clear();
      _villeController.clear();
      _matriculeFiscaleController.clear();
      _tauxRetenuController.clear();
      _nbreJoursController.clear();
      _timbreMontantController.clear();
      _adresseController.clear();
      _codePostalController.clear();
      _observationsController.clear();
      _fonctionContactController.clear();
      _emailController.clear();
      _telephoneController.clear();
      _gsmController.clear();
      _faxController.clear();
      _siteFormController.clear();
      _etatActif = true;
      _timbreActif = false;
      _selectedPaysCode = null;
      _selectedRegionCode = null;
      _selectedModeReglementCode = null;
      _selectedCompteGCode = null;
    });
  }

  List<Widget> _buildColumnFilters() {
    return [
      _buildColumnFilterField('code', 'Filtrer'),
      _buildColumnFilterField('intitule', 'Filtrer'),
      _buildColumnFilterField('activite', 'Filtrer'),
      _buildColumnFilterField('ville', 'Filtrer'),
      _buildColumnFilterField('region', 'Filtrer'),
      const SizedBox.shrink(),
      _buildColumnFilterField('matriculeFiscale', 'Filtrer'),
      _buildColumnFilterField('tauxRetenu', 'Filtrer'),
      _buildColumnFilterField('planComptable', 'Filtrer'),
      _buildColumnFilterField('modeReglement', 'Filtrer'),
      const SizedBox.shrink(),
      _buildColumnFilterField('mttTimbre', 'Filtrer'),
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
            Expanded(child: _buildColumnFilterField('matriculeFiscale', 'Mat Fisc')),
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
          Icon(
            Icons.store_mall_directory_outlined,
            color: Colors.grey[400],
            size: 60,
          ),
          const SizedBox(height: 12),
          Text(
            'Aucun fournisseur ne correspond aux critères sélectionnés.',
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
              fontWeight: FontWeight.w700,
              color: isActive ? Colors.green[800] : Colors.grey[800],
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
              label,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.grey[600],
                fontSize: 13,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value.isEmpty ? '-' : value,
              style: const TextStyle(
                color: Colors.black87,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileSwitchRow(
    String label,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.grey[600],
                fontSize: 13,
              ),
            ),
          ),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: Switch(
                value: value,
                onChanged: onChanged,
                activeColor: Colors.green,
              ),
            ),
          ),
        ],
      ),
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
                            _editingFournisseurCode != null
                                ? 'Modifier Fournisseur'
                                : 'Nouveau Fournisseur',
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
                      _buildFournisseurForm(context),
                    ],
                  ),
                ),
              ),
            ),
          ),
    );
  }
}

class FournisseurRecord {
  FournisseurRecord({
    required this.code,
    required this.intitule,
    required this.activite,
    required this.ville,
    required this.region,
    required this.etat,
    required this.matriculeFiscale,
    required this.tauxRetenu,
    required this.planComptable,
    required this.modeReglement,
    required this.timbre,
    required this.montantTimbre,
  });

  final String code;
  final String intitule;
  final String activite;
  final String ville;
  final String region;
  final bool etat;
  final String matriculeFiscale;
  final double? tauxRetenu;
  final String planComptable;
  final String modeReglement;
  final bool timbre;
  final double? montantTimbre;
}

class _FournisseurRow extends StatelessWidget {
  const _FournisseurRow({
    required this.record,
    required this.isSelected,
    required this.onSelected,
    required this.onEtatChanged,
    required this.onTimbreChanged,
  });

  final FournisseurRecord record;
  final bool isSelected;
  final ValueChanged<bool> onSelected;
  final ValueChanged<bool> onEtatChanged;
  final ValueChanged<bool> onTimbreChanged;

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
            width: 110,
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
            width: 200,
            child: Text(
              record.intitule,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Color(0xFF111827),
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 20),
          SizedBox(
            width: 210,
            child: Text(
              record.activite,
              style: const TextStyle(color: Color(0xFF475467)),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 20),
          SizedBox(
            width: 150,
            child: Text(
              record.ville,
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
          SizedBox(
            width: 170,
            child: Text(
              record.matriculeFiscale,
              style: const TextStyle(color: Color(0xFF111827)),
            ),
          ),
          const SizedBox(width: 20),
          SizedBox(
            width: 110,
            child: Text(
              record.tauxRetenu != null
                  ? record.tauxRetenu!.toStringAsFixed(1)
                  : '',
              style: const TextStyle(color: Color(0xFF475467)),
            ),
          ),
          const SizedBox(width: 20),
          SizedBox(
            width: 130,
            child: Text(
              record.planComptable,
              style: const TextStyle(color: Color(0xFF475467)),
            ),
          ),
          const SizedBox(width: 20),
          SizedBox(
            width: 160,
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
            width: 90,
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
              record.montantTimbre != null
                  ? record.montantTimbre!.toStringAsFixed(3)
                  : '',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Color(0xFF0D47A1),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

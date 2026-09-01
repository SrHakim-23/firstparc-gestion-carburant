import 'package:flutter/material.dart';
import 'package:First_Parc_Web/src/core/constants/constants.dart';
import 'package:First_Parc_Web/src/core/services/location_api_service.dart';
import 'package:First_Parc_Web/src/core/services/filiale_api_service.dart';
import 'package:First_Parc_Web/src/shared/widgets/gradient_table_card.dart';
import 'package:First_Parc_Web/src/shared/widgets/searchable_dropdown.dart';

const Color _locationAccentStart = Color(0xFF0D47A1);
const Color _locationAccentEnd = Color(0xFF42A5F5);
const Color _locationAccentDeep = Color(0xFF0D47A1);

class EmplacementParDepotPage extends StatefulWidget {
  const EmplacementParDepotPage({super.key});

  @override
  State<EmplacementParDepotPage> createState() =>
      _EmplacementParDepotPageState();
}

class _EmplacementParDepotPageState extends State<EmplacementParDepotPage> {
  final ScrollController _tableScrollController = ScrollController();
  final Set<String> _selectedCodes = {};
  bool _showForm = false;
  bool _showFilters = false;
  bool _isLoading = true;
  String? _loadError;
  bool _isEditMode = false;
  String? _editingCode;

  // Form controllers
  final _codeController = TextEditingController();
  final _designationController = TextEditingController();
  String? _selectedFilialeCode;

  final Map<String, String> _columnFilters = {
    'code': '',
    'designation': '',
    'filiale': '',
  };

  late final Map<String, TextEditingController> _columnFilterControllers;

  final List<LocationRecord> _records = [];
  List<FilialeDto> _filiales = [];
  Map<String, String> _filialeLabels = {};

  // Pagination state
  int _currentPage = 1;
  int _pageSize = 25; // Initial page size set to 25
  int _totalCount = 0;
  int _totalPages = 1;
  bool _hasNextPage = false;
  bool _hasPreviousPage = false;

  // Client-side filtering on all loaded records
  List<LocationRecord> get _filteredRecords {
    return _records.where((LocationRecord record) {
      final filialeLabel = _filialeLabels[record.codeFilial] ?? record.codeFilial;
      return _matchesFilter('code', record.code) &&
          _matchesFilter('designation', record.designation) &&
          _matchesFilter('filiale', filialeLabel);
    }).toList();
  }

  bool _matchesFilter(String key, String value) {
    final filter = _columnFilters[key];
    if (filter == null || filter.trim().isEmpty) return true;
    return value.toLowerCase().contains(filter.trim().toLowerCase());
  }

  // Client-side pagination on filtered records
  List<LocationRecord> get _paginatedRecords {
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
    _loadFiliales();
    _loadLocations();
  }

  @override
  void dispose() {
    _tableScrollController.dispose();
    for (final controller in _columnFilterControllers.values) {
      controller.dispose();
    }
    _codeController.dispose();
    _designationController.dispose();
    super.dispose();
  }

  Future<void> _loadFiliales() async {
    try {
      final filiales = await FilialeApiService.getFiliales();
      setState(() {
        _filiales = filiales;
        _filialeLabels = {for (var f in filiales) f.code: f.designation};
      });
    } catch (e) {
      // Silently fail - filiales might not be critical for initial load
    }
  }

  Future<void> _loadLocations() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });

    try {
      final locations = await LocationApiService.getLocations();
      setState(() {
        _records
          ..clear()
          ..addAll(
            locations.map(
              (l) => LocationRecord(
                code: l.code,
                designation: l.designation,
                codeFilial: l.codeFilial,
              )));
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
            content: Text('Erreur lors du chargement des emplacements: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 1000;

    return Container(
      color: const Color(0xFFF7F8FC),
      alignment: Alignment.topCenter,
      child:
          isMobile
              ? _buildMobileLayout(context)
              : SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 24,
                ),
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
                        _buildForm(context),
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
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: _buildHeader(context),
        ),
        if (_isLoading) const LinearProgressIndicator(minHeight: 4),
        if (_loadError != null)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(_loadError!, style: const TextStyle(color: Colors.red)),
          ),
        if (_showFilters) ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: _buildMobileFilters(),
          ),
        ],
        if (_showForm)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: _buildForm(context),
          ),
        Expanded(
          child:
              _filteredRecords.isEmpty && !_isLoading
                  ? _buildEmptyState()
                  : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _filteredRecords.length,
                    itemBuilder: (context, index) {
                      final record = _filteredRecords[index];
                      return _buildMobileCard(record);
                    },
                  ),
        ),
      ],
    );
  }

  Widget _buildMobileCard(LocationRecord record) {
    final filialeLabel = _filialeLabels[record.codeFilial] ?? record.codeFilial;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF0D47A1).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  record.code,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0D47A1),
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  record.designation,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF111827),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          RichText(
            text: TextSpan(
              style: const TextStyle(color: Colors.black87, fontSize: 14),
              children: [
                const TextSpan(
                  text: 'Filiale : ',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                TextSpan(text: filialeLabel),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton.icon(
                onPressed: () {
                  _loadLocationForEdit(record.code);
                  if (context.mounted) {
                    Scrollable.ensureVisible(
                      context,
                      duration: const Duration(milliseconds: 300),
                    );
                  }
                },
                icon: const Icon(Icons.edit_outlined, size: 18),
                label: const Text('Modifier'),
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFF0D47A1),
                ),
              ),
              const SizedBox(width: 8),
              TextButton.icon(
                onPressed: () async {
                  setState(() {
                    _selectedCodes.clear();
                    _selectedCodes.add(record.code);
                  });

                  final confirm = await showDialog<bool>(
                    context: context,
                    builder:
                        (context) => AlertDialog(
                          title: const Text('Confirmer la suppression'),
                          content: const Text(
                            'Voulez-vous vraiment supprimer cet emplacement ?',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context, false),
                              child: const Text('Annuler'),
                            ),
                            FilledButton(
                              onPressed: () => Navigator.pop(context, true),
                              style: FilledButton.styleFrom(
                                backgroundColor: Colors.red,
                              ),
                              child: const Text('Supprimer'),
                            ),
                          ],
                        ),
                  );

                  if (confirm == true) {
                    await _deleteSelected();
                  } else {
                    setState(() {
                      _selectedCodes.clear();
                    });
                  }
                },
                icon: const Icon(Icons.delete_outline, size: 18),
                label: const Text('Supprimer'),
                style: TextButton.styleFrom(foregroundColor: Colors.red),
              ),
            ],
          ),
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
                            'Emplacement par dépot',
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
                            'Gestion des emplacements par dépot',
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
                        'Emplacement par dépot',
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
                        'Gestion des emplacements par dépot',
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
                      _showForm = !_showForm;
                      if (!_showForm) {
                        _resetForm();
                      }
                    });
                  },
                  icon: const Icon(Icons.add_outlined),
                  label: Text(
                    _showForm ? 'Fermer le formulaire' : 'Nouvel emplacement',
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFF0D47A1),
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
            setState(() {
              _showForm = !_showForm;
              if (!_showForm) {
                _resetForm();
              }
            });
          },
          icon: const Icon(Icons.add_outlined),
          label:
              Text(_showForm ? 'Fermer le formulaire' : 'Nouvel emplacement'),
          style: FilledButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: _locationAccentDeep,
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
        borderSide: BorderSide(color: _locationAccentDeep, width: 1.4),
      ),
    );
  }

  Widget _buildForm(BuildContext context) {
    final labelStyle = TextStyle(
      fontWeight: FontWeight.w600,
      color: _locationAccentDeep,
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

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [_locationAccentStart, _locationAccentEnd],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: _locationAccentDeep.withOpacity(0.18),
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
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Informations',
                        style: labelStyle.copyWith(fontSize: 13),
                      ),
                      const SizedBox(height: 6),
                      buildField(
                        '',
                        TextFormField(
                          controller: _codeController,
                          readOnly: _isEditMode,
                          decoration: _formFieldDecoration().copyWith(
                            labelText: 'Code *',
                            filled: _isEditMode,
                            fillColor: _isEditMode ? Colors.grey[100] : null,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      buildField(
                        '',
                        TextFormField(
                          controller: _designationController,
                          decoration: _formFieldDecoration().copyWith(
                            labelText: 'Désignation *',
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      buildField(
                        '',
                        SearchableDropdown<String?>(
                          value: _selectedFilialeCode,
                          options: [
                            const DropdownOption(value: null, label: ''),
                            ..._filiales.map(
                              (filiale) => DropdownOption(
                                value: filiale.code,
                                label: filiale.designation,
                              ),
                            ),
                          ],
                          decoration: _formFieldDecoration().copyWith(
                            labelText: 'Filiale *',
                          ),
                          searchHint: 'Rechercher une filiale...',
                          onChanged: (value) {
                            setState(() {
                              _selectedFilialeCode = value;
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (_isEditMode)
                  OutlinedButton.icon(
                    onPressed: () {
                      setState(() {
                        _showForm = false;
                      });
                      _resetForm();
                    },
                    icon: const Icon(Icons.cancel_outlined),
                    label: const Text('Annuler'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.grey[700],
                      side: BorderSide(color: Colors.grey[400]!),
                    ),
                  ),
                if (_isEditMode) const SizedBox(width: 12),
                FilledButton.icon(
                  onPressed: _handleSubmit,
                  icon: Icon(
                    _isEditMode
                        ? Icons.save_outlined
                        : Icons.check_circle_outline,
                  ),
                  label: Text(_isEditMode ? 'Enregistrer' : 'Valider'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleSubmit() async {
    if (_codeController.text.trim().isEmpty ||
        _designationController.text.trim().isEmpty ||
        _selectedFilialeCode == null ||
        _selectedFilialeCode!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Code, Désignation et Filiale sont obligatoires'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
      _loadError = null;
    });

    try {
      final dto = LocationDto(
        code: _codeController.text.trim(),
        designation: _designationController.text.trim(),
        codeFilial: _selectedFilialeCode!,
      );

      if (_isEditMode) {
        await LocationApiService.updateLocation(_editingCode!, dto);
        setState(() {
          _isLoading = false;
          _showForm = false;
        });
        _resetForm();
        await _loadLocations();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Emplacement modifié avec succès'),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 3),
            ),
          );
        }
      } else {
        await LocationApiService.createLocation(dto);
        setState(() {
          _isLoading = false;
          _showForm = false;
        });
        _resetForm();
        await _loadLocations();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Emplacement créé avec succès'),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 3),
            ),
          );
        }
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        _loadError = e.toString();
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors de l\'enregistrement: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _resetForm() {
    _codeController.clear();
    _designationController.clear();
    setState(() {
      _isEditMode = false;
      _editingCode = null;
      _selectedFilialeCode = null;
    });
  }

  Widget _buildTable(BuildContext context) {
    return GradientTableCard(
      title: 'Liste des emplacements',
      minTableWidth: 1200,
      horizontalScrollController: _tableScrollController,
      showHorizontalScrollbar: false,
      leadingHeader: _buildSelectAllCheckbox(),
      trailingActions: _buildSelectionActions(),
      columnFilters: _buildColumnFilters(),
      columns: const [
        TableColumnDefinition(label: 'Code', width: 200),
        TableColumnDefinition(label: 'Désignation', width: 500),
        TableColumnDefinition(label: 'Filiale', width: 500),
      ],
      rows: _isLoading
          ? <Widget>[]
          : _paginatedRecords
              .map(
                (record) => _LocationRow(
                  record: record,
                  filialeLabel: _filialeLabels[record.codeFilial] ?? record.codeFilial,
                  isSelected: _selectedCodes.contains(record.code),
                  onSelected: (value) =>
                      _handleRowSelection(record.code, value),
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

  Widget _buildSelectAllCheckbox() {
    // Use filtered records for select all
    final filtered = _filteredRecords;
    final int visibleCount = filtered.length;
    final int selectedInFiltered = filtered
        .where((r) => _selectedCodes.contains(r.code))
        .length;
    final bool isIndeterminate =
        selectedInFiltered > 0 && selectedInFiltered < visibleCount;
    final bool showChecked =
        visibleCount > 0 && selectedInFiltered == visibleCount;

    return Checkbox(
      value: isIndeterminate ? null : showChecked,
      tristate: true,
      checkColor: _locationAccentDeep,
      fillColor: WidgetStateProperty.all(Colors.white),
      side: BorderSide(color: _locationAccentDeep, width: 1.4),
      onChanged: (value) {
        setState(() {
          if (value == true) {
            // Select all filtered records
            for (final record in filtered) {
              _selectedCodes.add(record.code);
            }
          } else {
            // Deselect all filtered records
            for (final record in filtered) {
              _selectedCodes.remove(record.code);
            }
          }
        });
      },
    );
  }

  List<Widget> _buildSelectionActions() {
    final bool hasSelection = _selectedCodes.isNotEmpty;
    final List<Widget> actions = [];

    if (hasSelection) {
      actions.add(
        _buildActionButton(
          Icons.edit_outlined,
          'Modifier',
          _handleEditSelected,
        ),
      );
    }
    if (hasSelection) {
      actions.add(
        _buildActionButton(Icons.delete_outline, 'Supprimer', _deleteSelected),
      );
    }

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
        foregroundColor: _locationAccentDeep,
        side: BorderSide(color: _locationAccentDeep),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      ),
    );
  }

  void _handleRowSelection(String code, bool isSelected) {
    setState(() {
      if (isSelected) {
        _selectedCodes.add(code);
      } else {
        _selectedCodes.remove(code);
      }
    });
  }

  Future<void> _handleEditSelected() async {
    if (_selectedCodes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez sélectionner un emplacement à modifier'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    if (_selectedCodes.length > 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez sélectionner un seul emplacement à modifier'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final codeToEdit = _selectedCodes.first;
    await _loadLocationForEdit(codeToEdit);
  }

  Future<void> _loadLocationForEdit(String code) async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });

    try {
      final location = await LocationApiService.getLocationByCode(code);
      if (location == null) {
        throw Exception('Emplacement non trouvé');
      }

      setState(() {
        _codeController.text = location.code;
        _designationController.text = location.designation;
        _selectedFilialeCode = location.codeFilial;
        _isEditMode = true;
        _editingCode = code;
        _showForm = true;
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
            content: Text('Erreur lors du chargement: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _deleteSelected() async {
    if (_selectedCodes.isEmpty) return;

    setState(() {
      _isLoading = true;
      _loadError = null;
    });

    try {
      final codesToDelete = List<String>.from(_selectedCodes);
      for (final code in codesToDelete) {
        await LocationApiService.deleteLocation(code);
      }
      setState(() {
        _records.removeWhere((record) => codesToDelete.contains(record.code));
        _selectedCodes.clear();
        _isLoading = false;
      });
      await _loadLocations();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Emplacements supprimés avec succès'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 3),
          ),
        );
      }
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
      _currentPage = 1; // Reset to first page when changing page size
    });
  }

  List<Widget> _buildColumnFilters() {
    return [
      _buildColumnFilterField('code', 'Filtrer'),
      _buildColumnFilterField('designation', 'Filtrer'),
      _buildColumnFilterField('filiale', 'Filtrer'),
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
              const Icon(Icons.filter_list, color: _locationAccentDeep),
              const SizedBox(width: 8),
              Text(
                'Filtres de recherche',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: _locationAccentDeep.withOpacity(0.8),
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
            Expanded(
                child:
                    _buildColumnFilterField('designation', 'Désignation')),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _buildColumnFilterField('filiale', 'Filiale')),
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
          Icon(Icons.location_on_outlined, color: Colors.grey[400], size: 60),
          const SizedBox(height: 12),
          Text(
            'Aucun emplacement ne correspond aux critères sélectionnés.',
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
                color: _hasPreviousPage ? _locationAccentDeep : Colors.grey,
                padding: const EdgeInsets.all(8),
                constraints: const BoxConstraints(),
              ),
              const SizedBox(width: 4),

              // Previous page
              IconButton(
                icon: const Icon(Icons.chevron_left, size: 20),
                onPressed:
                    _hasPreviousPage ? () => _goToPage(_currentPage - 1) : null,
                color: _hasPreviousPage ? _locationAccentDeep : Colors.grey,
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
                color: _hasNextPage ? _locationAccentDeep : Colors.grey,
                padding: const EdgeInsets.all(8),
                constraints: const BoxConstraints(),
              ),
              const SizedBox(width: 4),

              // Last page
              IconButton(
                icon: const Icon(Icons.last_page, size: 20),
                onPressed: _hasNextPage ? () => _goToPage(_totalPages) : null,
                color: _hasNextPage ? _locationAccentDeep : Colors.grey,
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

class _LocationRow extends StatelessWidget {
  final LocationRecord record;
  final String filialeLabel;
  final bool isSelected;
  final ValueChanged<bool> onSelected;

  const _LocationRow({
    required this.record,
    required this.filialeLabel,
    required this.isSelected,
    required this.onSelected,
  });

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
          _buildTextCell(record.code, width: 200, isCode: true),
          const SizedBox(width: 20),
          _buildTextCell(record.designation, width: 500, isBold: true),
          const SizedBox(width: 20),
          _buildTextCell(filialeLabel, width: 500),
        ],
      ),
    );
  }

  Widget _buildTextCell(
    String text, {
    double? width,
    bool isBold = false,
    bool isCode = false,
  }) {
    Widget textWidget = Text(
      text,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontWeight: isBold || isCode ? FontWeight.w600 : FontWeight.w400,
        color: isCode ? const Color(0xFF0D47A1) : const Color(0xFF111827),
      ),
    );

    if (width != null) {
      return SizedBox(width: width, child: textWidget);
    }
    return textWidget;
  }
}

class LocationRecord {
  const LocationRecord({
    required this.code,
    required this.designation,
    required this.codeFilial,
  });

  final String code;
  final String designation;
  final String codeFilial;
}

import 'package:flutter/material.dart';
import 'package:First_Parc_Web/src/core/constants/constants.dart';
import 'package:First_Parc_Web/src/core/services/type_vehicule_api_service.dart';
import 'package:First_Parc_Web/src/shared/widgets/gradient_table_card.dart';

const Color _typeVehiculeAccentStart = Color(0xFF0D47A1);
const Color _typeVehiculeAccentEnd = Color(0xFF42A5F5);
const Color _typeVehiculeAccentDeep = Color(0xFF0D47A1);

class TypeVehiculeRecord {
  final String designation;

  const TypeVehiculeRecord({
    required this.designation,
  });
}

class TypesVehiculePage extends StatefulWidget {
  const TypesVehiculePage({super.key});

  @override
  State<TypesVehiculePage> createState() => _TypesVehiculePageState();
}

class _TypesVehiculePageState extends State<TypesVehiculePage> {
  final ScrollController _tableScrollController = ScrollController();
  final Set<String> _selectedDesignations = {};
  bool _showForm = false;
  bool _showFilters = false;
  bool _isLoading = true;
  String? _loadError;
  bool _isEditMode = false;
  String? _editingDesignation;

  // Form controllers
  final _designationController = TextEditingController();

  // Filtre
  String _filterText = '';
  final TextEditingController _filterController = TextEditingController();

  final List<TypeVehiculeRecord> _records = [];

  // Pagination state
  int _currentPage = 1;
  int _pageSize = 25;
  int _totalCount = 0;
  int _totalPages = 1;
  bool _hasNextPage = false;
  bool _hasPreviousPage = false;

  // Client-side filtering
  List<TypeVehiculeRecord> get _filteredRecords {
    if (_filterText.trim().isEmpty) {
      return _records;
    }
    return _records.where((record) {
      return record.designation.toLowerCase().contains(_filterText.trim().toLowerCase());
    }).toList();
  }

  // Client-side pagination
  List<TypeVehiculeRecord> get _paginatedRecords {
    final filtered = _filteredRecords;
    _totalCount = filtered.length;
    _totalPages = (_totalCount / _pageSize).ceil();
    if (_totalPages == 0) _totalPages = 1;
    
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
    _filterController.addListener(() {
      setState(() {
        _filterText = _filterController.text;
        _currentPage = 1;
      });
    });
    _loadTypesVehicule();
  }

  @override
  void dispose() {
    _tableScrollController.dispose();
    _filterController.dispose();
    _designationController.dispose();
    super.dispose();
  }

  Future<void> _loadTypesVehicule() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });

    try {
      final types = await TypeVehiculeApiService.getTypesVehicule();
      setState(() {
        _records
          ..clear()
          ..addAll(
            types.map((c) => TypeVehiculeRecord(
                  designation: c.designation,
                )));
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
            content: Text('Erreur lors du chargement des types de véhicule: $e'),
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
      child: isMobile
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
          child: _filteredRecords.isEmpty && !_isLoading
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

  Widget _buildMobileCard(TypeVehiculeRecord record) {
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
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF0D47A1).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(
                  Icons.directions_car,
                  size: 16,
                  color: Color(0xFF0D47A1),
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
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton.icon(
                onPressed: () {
                  _loadTypeForEdit(record);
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
                    _selectedDesignations.clear();
                    _selectedDesignations.add(record.designation);
                  });

                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Confirmer la suppression'),
                      content: const Text(
                        'Voulez-vous vraiment supprimer ce type de véhicule ?',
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
                      _selectedDesignations.clear();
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
                            'Types de véhicule',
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
                            'Gestion des types de véhicule',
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
                        'Types de véhicule',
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
                        'Gestion des types de véhicule',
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
                    _showForm ? 'Fermer le formulaire' : 'Nouveau type',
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
          label: Text(
            _showForm ? 'Fermer le formulaire' : 'Nouveau type',
          ),
          style: FilledButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: _typeVehiculeAccentDeep,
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
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
          color: _typeVehiculeAccentDeep,
          width: 1.5,
        ),
      ),
    );
  }

  Widget _buildForm(BuildContext context) {
    final labelStyle = TextStyle(
      fontWeight: FontWeight.w600,
      color: _typeVehiculeAccentDeep,
    );

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            _typeVehiculeAccentStart,
            _typeVehiculeAccentEnd,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: _typeVehiculeAccentDeep.withOpacity(0.18),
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
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  Icons.directions_car,
                  color: _typeVehiculeAccentDeep,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Text(
                  _isEditMode ? 'Modifier le type' : 'Ajouter un type de véhicule',
                  style: labelStyle.copyWith(fontSize: 18),
                ),
              ],
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _designationController,
              decoration: _formFieldDecoration().copyWith(
                labelText: 'Désignation *',
                hintText: 'Ex: Véhicule léger, Véhicule utilitaire, Poids lourd...',
              ),
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 24),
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
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                    ),
                  ),
                if (_isEditMode) const SizedBox(width: 12),
                FilledButton.icon(
                  onPressed: _handleSubmit,
                  icon: Icon(
                    _isEditMode ? Icons.save_outlined : Icons.check_circle_outline,
                  ),
                  label: Text(_isEditMode ? 'Enregistrer' : 'Ajouter'),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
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

  Future<void> _handleSubmit() async {
    if (_designationController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez saisir la désignation'),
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
      final dto = TypeVehiculeDto(
        designation: _designationController.text.trim(),
      );

      if (_isEditMode) {
        await TypeVehiculeApiService.updateTypeVehicule(
          _editingDesignation!,
          dto,
        );
        setState(() {
          _isLoading = false;
          _showForm = false;
        });
        _resetForm();
        await _loadTypesVehicule();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Type de véhicule modifié avec succès'),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 3),
            ),
          );
        }
      } else {
        await TypeVehiculeApiService.createTypeVehicule(dto);
        setState(() {
          _isLoading = false;
          _showForm = false;
        });
        _resetForm();
        await _loadTypesVehicule();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Type de véhicule ajouté avec succès'),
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
    _designationController.clear();
    setState(() {
      _isEditMode = false;
      _editingDesignation = null;
    });
  }

  void _loadTypeForEdit(TypeVehiculeRecord record) {
    setState(() {
      _designationController.text = record.designation;
      _isEditMode = true;
      _editingDesignation = record.designation;
      _showForm = true;
    });
  }

  Future<void> _deleteSelected() async {
    if (_selectedDesignations.isEmpty) return;

    setState(() {
      _isLoading = true;
      _loadError = null;
    });

    try {
      final designationsToDelete = List<String>.from(_selectedDesignations);
      for (final designation in designationsToDelete) {
        await TypeVehiculeApiService.deleteTypeVehicule(designation);
      }
      setState(() {
        _records.removeWhere((record) => designationsToDelete.contains(record.designation));
        _selectedDesignations.clear();
        _isLoading = false;
      });
      await _loadTypesVehicule();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Types de véhicule supprimés avec succès'),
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

  void _handleRowSelection(String designation, bool isSelected) {
    setState(() {
      if (isSelected) {
        _selectedDesignations.add(designation);
      } else {
        _selectedDesignations.remove(designation);
      }
    });
  }

  Widget _buildTable(BuildContext context) {
    return GradientTableCard(
      title: 'Liste des types de véhicule',
      minTableWidth: 600,
      horizontalScrollController: _tableScrollController,
      showHorizontalScrollbar: true,
      leadingHeader: _buildSelectAllCheckbox(),
      trailingActions: _buildSelectionActions(),
      columnFilters: _buildColumnFilters(),
      columns: const [
        TableColumnDefinition(label: 'Désignation', width: 800),
      ],
      rows: _isLoading
          ? <Widget>[]
          : _paginatedRecords
              .map(
                (record) => _TypeVehiculeRow(
                  record: record,
                  isSelected: _selectedDesignations.contains(record.designation),
                  onSelected: (value) => _handleRowSelection(record.designation, value),
                ),
              )
              .toList(),
      emptyPlaceholder: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _buildEmptyState(),
    );
  }

  List<Widget> _buildColumnFilters() {
    return [
      _buildFilterField(),
    ];
  }

  Widget _buildFilterField() {
    return TextField(
      controller: _filterController,
      decoration: InputDecoration(
        hintText: 'Filtrer par désignation',
        prefixIcon: const Icon(Icons.search, size: 18),
        isDense: true,
        filled: true,
        fillColor: const Color(0xFFF8FAFF),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: primaryColor, width: 1.3),
        ),
      ),
      style: const TextStyle(fontSize: 14),
    );
  }

  Widget _buildSelectAllCheckbox() {
    final filtered = _filteredRecords;
    final int visibleCount = filtered.length;
    final int selectedInFiltered = filtered
        .where((r) => _selectedDesignations.contains(r.designation))
        .length;
    final bool isIndeterminate =
        selectedInFiltered > 0 && selectedInFiltered < visibleCount;
    final bool showChecked =
        visibleCount > 0 && selectedInFiltered == visibleCount;

    return Checkbox(
      value: isIndeterminate ? null : showChecked,
      tristate: true,
      checkColor: _typeVehiculeAccentDeep,
      fillColor: WidgetStateProperty.all(Colors.white),
      side: BorderSide(color: _typeVehiculeAccentDeep, width: 1.4),
      onChanged: (value) {
        setState(() {
          if (value == true) {
            for (final record in filtered) {
              _selectedDesignations.add(record.designation);
            }
          } else {
            for (final record in filtered) {
              _selectedDesignations.remove(record.designation);
            }
          }
        });
      },
    );
  }

  List<Widget> _buildSelectionActions() {
    final bool hasSelection = _selectedDesignations.isNotEmpty;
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
        foregroundColor: _typeVehiculeAccentDeep,
        side: BorderSide(color: _typeVehiculeAccentDeep),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      ),
    );
  }

  Future<void> _handleEditSelected() async {
    if (_selectedDesignations.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez sélectionner un type à modifier'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    if (_selectedDesignations.length > 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez sélectionner un seul type à modifier'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final designationToEdit = _selectedDesignations.first;
    final recordToEdit = _records.firstWhere((r) => r.designation == designationToEdit);
    _loadTypeForEdit(recordToEdit);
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
              const Icon(Icons.filter_list, color: _typeVehiculeAccentDeep),
              const SizedBox(width: 8),
              Text(
                'Rechercher',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: _typeVehiculeAccentDeep.withOpacity(0.8),
                  fontSize: 16,
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: () {
                  _filterController.clear();
                },
                child: const Text('Effacer'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildFilterField(),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        children: [
          Icon(Icons.directions_car_outlined, color: Colors.grey[400], size: 60),
          const SizedBox(height: 12),
          Text(
            _filterText.isEmpty
                ? 'Aucun type de véhicule enregistré.'
                : 'Aucun type de véhicule ne correspond à votre recherche.',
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
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.first_page, size: 20),
                onPressed: _hasPreviousPage ? () => _goToPage(1) : null,
                color: _hasPreviousPage ? _typeVehiculeAccentDeep : Colors.grey,
                padding: const EdgeInsets.all(8),
                constraints: const BoxConstraints(),
              ),
              const SizedBox(width: 4),
              IconButton(
                icon: const Icon(Icons.chevron_left, size: 20),
                onPressed: _hasPreviousPage ? () => _goToPage(_currentPage - 1) : null,
                color: _hasPreviousPage ? _typeVehiculeAccentDeep : Colors.grey,
                padding: const EdgeInsets.all(8),
                constraints: const BoxConstraints(),
              ),
              const SizedBox(width: 8),
              Text(
                'Page $_currentPage sur $_totalPages',
                style: const TextStyle(fontSize: 12, color: Color(0xFF1F2937)),
              ),
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(Icons.chevron_right, size: 20),
                onPressed: _hasNextPage ? () => _goToPage(_currentPage + 1) : null,
                color: _hasNextPage ? _typeVehiculeAccentDeep : Colors.grey,
                padding: const EdgeInsets.all(8),
                constraints: const BoxConstraints(),
              ),
              const SizedBox(width: 4),
              IconButton(
                icon: const Icon(Icons.last_page, size: 20),
                onPressed: _hasNextPage ? () => _goToPage(_totalPages) : null,
                color: _hasNextPage ? _typeVehiculeAccentDeep : Colors.grey,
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
class _TypeVehiculeRow extends StatelessWidget {
  final TypeVehiculeRecord record;
  final bool isSelected;
  final ValueChanged<bool> onSelected;

  const _TypeVehiculeRow({
    required this.record,
    required this.isSelected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 3),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,  // ← IMPORTANT
        children: [
          // Checkbox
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
          // Icône
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFF0D47A1).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.directions_car,
              size: 20,
              color: Color(0xFF0D47A1),
            ),
          ),
          const SizedBox(width: 16),
          // Texte - avec largeur fixe
          SizedBox(
            width: 400,  // Largeur fixe au lieu de Expanded/Flexible
            child: Text(
              record.designation,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: Color(0xFF111827),
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
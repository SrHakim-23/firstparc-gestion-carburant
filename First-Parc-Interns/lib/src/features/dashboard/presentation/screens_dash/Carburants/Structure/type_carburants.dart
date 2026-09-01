import 'package:flutter/material.dart';
import 'package:First_Parc_Web/src/core/constants/constants.dart';
import 'package:First_Parc_Web/src/core/services/type_carburant_api_service.dart';
import 'package:First_Parc_Web/src/shared/widgets/gradient_table_card.dart';

const Color _typeCarburantAccentStart = Color(0xFF0D47A1);
const Color _typeCarburantAccentEnd = Color(0xFF42A5F5);
const Color _typeCarburantAccentDeep = Color(0xFF0D47A1);

class TypesCarburantPage extends StatefulWidget {
  const TypesCarburantPage({super.key});

  @override
  State<TypesCarburantPage> createState() => _TypesCarburantPageState();
}

class _TypesCarburantPageState extends State<TypesCarburantPage> {
  final ScrollController _tableScrollController = ScrollController();
  final Set<String> _selectedIds = {};
  bool _showForm = false;
  bool _showFilters = false;
  bool _isLoading = true;
  String? _loadError;
  bool _isEditMode = false;
  String? _editingId;

  // Form controllers
  final _typeController = TextEditingController();
  final _prixLitreController = TextEditingController();  // NOUVEAU

  // Filtre
  String _filterText = '';
  final TextEditingController _filterController = TextEditingController();

  final List<TypeCarburantRecord> _records = [];

  // Pagination state
  int _currentPage = 1;
  int _pageSize = 25;
  int _totalCount = 0;
  int _totalPages = 1;
  bool _hasNextPage = false;
  bool _hasPreviousPage = false;

  // Client-side filtering
  List<TypeCarburantRecord> get _filteredRecords {
    if (_filterText.trim().isEmpty) {
      return _records;
    }
    return _records.where((record) {
      return record.type.toLowerCase().contains(_filterText.trim().toLowerCase());
    }).toList();
  }

  // Client-side pagination
  List<TypeCarburantRecord> get _paginatedRecords {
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
    _loadTypesCarburant();
  }

  @override
  void dispose() {
    _tableScrollController.dispose();
    _filterController.dispose();
    _typeController.dispose();
    _prixLitreController.dispose();  // NOUVEAU
    super.dispose();
  }

  Future<void> _loadTypesCarburant() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });

    try {
      final types = await TypeCarburantApiService.getTypesCarburant();
      setState(() {
        _records
          ..clear()
          ..addAll(
            types.map((c) => TypeCarburantRecord(
                  id: c.type,
                  type: c.type,
                  prixLitre: c.prixLitre,  // NOUVEAU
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
            content: Text('Erreur lors du chargement des types de carburant: $e'),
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

  Widget _buildMobileCard(TypeCarburantRecord record) {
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
                  Icons.local_gas_station,
                  size: 16,
                  color: Color(0xFF0D47A1),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      record.type,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF111827),
                      ),
                    ),
                    if (record.prixLitre != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        '${record.prixLitre!.toStringAsFixed(3)} TND/L',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.green[700],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ],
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
                  _selectedIds.clear();
                  _selectedIds.add(record.id);

                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Confirmer la suppression'),
                      content: const Text(
                        'Voulez-vous vraiment supprimer ce type de carburant ?',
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
                      _selectedIds.clear();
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
                            'Types de carburant',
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
                            'Gestion des types de carburant et leurs prix',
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
                        'Types de carburant',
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
                        'Gestion des types de carburant et leurs prix',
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
            foregroundColor: _typeCarburantAccentDeep,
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
          color: _typeCarburantAccentDeep,
          width: 1.5,
        ),
      ),
    );
  }

  Widget _buildForm(BuildContext context) {
    final labelStyle = TextStyle(
      fontWeight: FontWeight.w600,
      color: _typeCarburantAccentDeep,
    );

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            _typeCarburantAccentStart,
            _typeCarburantAccentEnd,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: _typeCarburantAccentDeep.withOpacity(0.18),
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
                  Icons.local_gas_station,
                  color: _typeCarburantAccentDeep,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Text(
                  _isEditMode ? 'Modifier le type' : 'Ajouter un type',
                  style: labelStyle.copyWith(fontSize: 18),
                ),
              ],
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _typeController,
              decoration: _formFieldDecoration().copyWith(
                labelText: 'Type de carburant *',
              ),
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _prixLitreController,
              keyboardType: TextInputType.numberWithOptions(decimal: true),
              decoration: _formFieldDecoration().copyWith(
                labelText: 'Prix litre (TND)',
                suffixText: 'TND/L',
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
    if (_typeController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez saisir un type de carburant'),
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
      final prixLitre = _prixLitreController.text.trim().isEmpty
          ? null
          : double.tryParse(_prixLitreController.text.trim());

      final dto = TypeCarburantDto(
        type: _typeController.text.trim(),
        prixLitre: prixLitre,
      );

      if (_isEditMode) {
        await TypeCarburantApiService.updateTypeCarburant(
          _editingId!,
          dto,
        );
        setState(() {
          _isLoading = false;
          _showForm = false;
        });
        _resetForm();
        await _loadTypesCarburant();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Type de carburant modifié avec succès'),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 3),
            ),
          );
        }
      } else {
        await TypeCarburantApiService.createTypeCarburant(dto);
        setState(() {
          _isLoading = false;
          _showForm = false;
        });
        _resetForm();
        await _loadTypesCarburant();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Type de carburant ajouté avec succès'),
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
    _typeController.clear();
    _prixLitreController.clear();
    setState(() {
      _isEditMode = false;
      _editingId = null;
    });
  }

Widget _buildTable(BuildContext context) {
  return GradientTableCard(
    title: 'Liste des types de carburant',
    minTableWidth: 600,
    horizontalScrollController: _tableScrollController,
    showHorizontalScrollbar: true,
    leadingHeader: _buildSelectAllCheckbox(),
    trailingActions: _buildSelectionActions(),
    columnFilters: _buildColumnFilters(),
    columns: const [
      TableColumnDefinition(label: 'Type de carburant', width: 400),
      TableColumnDefinition(label: 'Prix litre (TND)', width: 150),
    ],
    rows: _isLoading
        ? <Widget>[]
        : _paginatedRecords
            .map(
              (record) => _TypeCarburantRow(
                record: record,
                isSelected: _selectedIds.contains(record.id),
                onSelected: (value) => _handleRowSelection(record.id, value),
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
      const SizedBox.shrink(),
    ];
  }

  Widget _buildFilterField() {
    return TextField(
      controller: _filterController,
      decoration: InputDecoration(
        hintText: 'Filtrer par type',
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
        .where((r) => _selectedIds.contains(r.id))
        .length;
    final bool isIndeterminate =
        selectedInFiltered > 0 && selectedInFiltered < visibleCount;
    final bool showChecked =
        visibleCount > 0 && selectedInFiltered == visibleCount;

    return Checkbox(
      value: isIndeterminate ? null : showChecked,
      tristate: true,
      checkColor: _typeCarburantAccentDeep,
      fillColor: WidgetStateProperty.all(Colors.white),
      side: BorderSide(color: _typeCarburantAccentDeep, width: 1.4),
      onChanged: (value) {
        setState(() {
          if (value == true) {
            for (final record in filtered) {
              _selectedIds.add(record.id);
            }
          } else {
            for (final record in filtered) {
              _selectedIds.remove(record.id);
            }
          }
        });
      },
    );
  }

  List<Widget> _buildSelectionActions() {
    final bool hasSelection = _selectedIds.isNotEmpty;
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
        foregroundColor: _typeCarburantAccentDeep,
        side: BorderSide(color: _typeCarburantAccentDeep),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      ),
    );
  }

  void _handleRowSelection(String id, bool isSelected) {
    setState(() {
      if (isSelected) {
        _selectedIds.add(id);
      } else {
        _selectedIds.remove(id);
      }
    });
  }

  Future<void> _handleEditSelected() async {
    if (_selectedIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez sélectionner un type à modifier'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    if (_selectedIds.length > 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez sélectionner un seul type à modifier'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final idToEdit = _selectedIds.first;
    final recordToEdit = _records.firstWhere((r) => r.id == idToEdit);
    await _loadTypeForEdit(recordToEdit);
  }

  Future<void> _loadTypeForEdit(TypeCarburantRecord record) async {
    setState(() {
      _typeController.text = record.type;
      _prixLitreController.text = record.prixLitre?.toStringAsFixed(3) ?? '';
      _isEditMode = true;
      _editingId = record.id;
      _showForm = true;
    });
  }

  Future<void> _deleteSelected() async {
    if (_selectedIds.isEmpty) return;

    setState(() {
      _isLoading = true;
      _loadError = null;
    });

    try {
      final idsToDelete = List<String>.from(_selectedIds);
      for (final id in idsToDelete) {
        await TypeCarburantApiService.deleteTypeCarburant(id);
      }
      setState(() {
        _records.removeWhere((record) => idsToDelete.contains(record.id));
        _selectedIds.clear();
        _isLoading = false;
      });
      await _loadTypesCarburant();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Types de carburant supprimés avec succès'),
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
              const Icon(Icons.filter_list, color: _typeCarburantAccentDeep),
              const SizedBox(width: 8),
              Text(
                'Rechercher',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: _typeCarburantAccentDeep.withOpacity(0.8),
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
          Icon(Icons.local_gas_station_outlined, color: Colors.grey[400], size: 60),
          const SizedBox(height: 12),
          Text(
            _filterText.isEmpty
                ? 'Aucun type de carburant enregistré.'
                : 'Aucun type de carburant ne correspond à votre recherche.',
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
                color: _hasPreviousPage ? _typeCarburantAccentDeep : Colors.grey,
                padding: const EdgeInsets.all(8),
                constraints: const BoxConstraints(),
              ),
              const SizedBox(width: 4),
              IconButton(
                icon: const Icon(Icons.chevron_left, size: 20),
                onPressed: _hasPreviousPage ? () => _goToPage(_currentPage - 1) : null,
                color: _hasPreviousPage ? _typeCarburantAccentDeep : Colors.grey,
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
                color: _hasNextPage ? _typeCarburantAccentDeep : Colors.grey,
                padding: const EdgeInsets.all(8),
                constraints: const BoxConstraints(),
              ),
              const SizedBox(width: 4),
              IconButton(
                icon: const Icon(Icons.last_page, size: 20),
                onPressed: _hasNextPage ? () => _goToPage(_totalPages) : null,
                color: _hasNextPage ? _typeCarburantAccentDeep : Colors.grey,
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
class _TypeCarburantRow extends StatelessWidget {
  final TypeCarburantRecord record;
  final bool isSelected;
  final ValueChanged<bool> onSelected;

  const _TypeCarburantRow({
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
        mainAxisSize: MainAxisSize.min,  // ← IMPORTANT: rétrécir au minimum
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
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFF0D47A1).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.local_gas_station,
              size: 20,
              color: Color(0xFF0D47A1),
            ),
          ),
          const SizedBox(width: 16),
          // Type de carburant - largeur fixe (pas de Expanded)
          SizedBox(
            width: 350,
            child: Text(
              record.type,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: Color(0xFF111827),
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 20),
          // Prix litre - largeur fixe
          if (record.prixLitre != null)
            Container(
              width: 130,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${record.prixLitre!.toStringAsFixed(3)} TND/L',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.green[700],
                ),
                textAlign: TextAlign.center,
              ),
            ),
        ],
      ),
    );
  }
}

class TypeCarburantRecord {
  const TypeCarburantRecord({
    required this.id,
    required this.type,
    required this.prixLitre,  // NOUVEAU
  });

  final String id;
  final String type;
  final double? prixLitre;  // NOUVEAU
}
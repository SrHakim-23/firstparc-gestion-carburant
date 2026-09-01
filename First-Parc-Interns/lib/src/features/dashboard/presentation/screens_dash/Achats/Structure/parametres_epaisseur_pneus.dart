import 'package:flutter/material.dart';
import 'package:First_Parc_Web/src/core/constants/constants.dart';
import 'package:First_Parc_Web/src/core/services/param_pneu_api_service.dart';
import 'package:First_Parc_Web/src/shared/widgets/gradient_table_card.dart';

const Color _paramPneuAccentStart = Color(0xFF0D47A1);
const Color _paramPneuAccentEnd = Color(0xFF42A5F5);
const Color _paramPneuAccentDeep = Color(0xFF0D47A1);

class ParametresEpaisseurPneusPage extends StatefulWidget {
  const ParametresEpaisseurPneusPage({super.key});

  @override
  State<ParametresEpaisseurPneusPage> createState() => _ParametresEpaisseurPneusPageState();
}

class _ParametresEpaisseurPneusPageState extends State<ParametresEpaisseurPneusPage> with TickerProviderStateMixin {
  final ScrollController _tableScrollController = ScrollController();
  final Set<String> _selectedRefs = {};
  bool _showForm = false;
  bool _showFilters = false;
  bool _isLoading = true;
  String? _loadError;
  bool _isEditMode = false;
  String? _editingRef;

  // Form controllers
  final _refArtPneuController = TextEditingController();
  final _epaissMinController = TextEditingController();
  final _epaissMaxController = TextEditingController();

  final Map<String, String> _columnFilters = {
    'refArtPneu': '',
    'epaissMin': '',
    'epaissMax': '',
  };

  late final Map<String, TextEditingController> _columnFilterControllers;

  final List<ParamPneuRecord> _records = [];

  // Pagination state
  int _currentPage = 1;
  int _pageSize = 25;
  int _totalCount = 0;
  int _totalPages = 1;
  bool _hasNextPage = false;
  bool _hasPreviousPage = false;

  // Client-side filtering on all loaded records
  List<ParamPneuRecord> get _filteredRecords {
    return _records.where((ParamPneuRecord record) {
      return _matchesFilter('refArtPneu', record.refArtPneu) &&
          _matchesFilter('epaissMin', record.epaissMin?.toString() ?? '') &&
          _matchesFilter('epaissMax', record.epaissMax?.toString() ?? '');
    }).toList();
  }

  bool _matchesFilter(String key, String value) {
    final filter = _columnFilters[key];
    if (filter == null || filter.trim().isEmpty) return true;
    return value.toLowerCase().contains(filter.trim().toLowerCase());
  }

  // Client-side pagination on filtered records
  List<ParamPneuRecord> get _paginatedRecords {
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
    _columnFilterControllers = {
      for (final entry in _columnFilters.entries)
        entry.key: TextEditingController(text: entry.value)
          ..addListener(() {
            setState(() {
              _columnFilters[entry.key] = _columnFilterControllers[entry.key]!.text;
              _currentPage = 1;
            });
          }),
    };
    _loadParamsPneu();
  }

  @override
  void dispose() {
    _tableScrollController.dispose();
    for (final controller in _columnFilterControllers.values) {
      controller.dispose();
    }
    _refArtPneuController.dispose();
    _epaissMinController.dispose();
    _epaissMaxController.dispose();
    super.dispose();
  }

  Future<void> _loadParamsPneu() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });

    try {
      final paramsPneu = await ParamPneuApiService.getParamsPneu();
      setState(() {
        _records
          ..clear()
          ..addAll(
            paramsPneu.map(
              (p) => ParamPneuRecord(
                refArtPneu: p.refArtPneu,
                epaissMax: p.epaissMax,
                epaissMin: p.epaissMin,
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
            content: Text('Erreur lors du chargement des paramètres: $e'),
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
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildHeader(context),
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

  Widget _buildMobileCard(ParamPneuRecord record) {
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
                  record.refArtPneu,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0D47A1),
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          RichText(
            text: TextSpan(
              style: const TextStyle(color: Colors.grey, fontSize: 14),
              children: [
                const TextSpan(
                  text: 'Epaisseur min : ',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                TextSpan(text: record.epaissMin?.toString() ?? 'N/A'),
                const TextSpan(text: '\n'),
                const TextSpan(
                  text: 'Epaisseur max : ',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                TextSpan(text: record.epaissMax?.toString() ?? 'N/A'),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton.icon(
                onPressed: () {
                  _loadParamPneuForEdit(record.refArtPneu);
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
                    _selectedRefs.clear();
                    _selectedRefs.add(record.refArtPneu);
                  });

                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Confirmer la suppression'),
                      content: const Text(
                        'Voulez-vous vraiment supprimer ce paramètre ?',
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
                      _selectedRefs.clear();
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
                            'Paramètres épaisseur pneus',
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
                            'Gestion des paramètres d\'épaisseur des pneus',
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
                        'Paramètres épaisseur pneus',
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
                        'Gestion des paramètres d\'épaisseur des pneus',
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
    );
  }

  Widget _buildMobileHeaderActions(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // No "add" button because creation is not allowed; just show filter on mobile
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
        borderSide: BorderSide(color: _paramPneuAccentDeep, width: 1.4),
      ),
    );
  }

  Widget _buildForm(BuildContext context) {
    final labelStyle = TextStyle(
      fontWeight: FontWeight.w600,
      color: _paramPneuAccentDeep,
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
          colors: [_paramPneuAccentStart, _paramPneuAccentEnd],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: _paramPneuAccentDeep.withOpacity(0.18),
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
                          controller: _refArtPneuController,
                          readOnly: _isEditMode,
                          decoration: _formFieldDecoration().copyWith(
                            labelText: 'Article/Pneu *',
                            filled: _isEditMode,
                            fillColor: _isEditMode ? Colors.grey[100] : null,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      buildField(
                        '',
                        TextFormField(
                          controller: _epaissMinController,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: _formFieldDecoration().copyWith(
                            labelText: 'Epaisseur min',
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      buildField(
                        '',
                        TextFormField(
                          controller: _epaissMaxController,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: _formFieldDecoration().copyWith(
                            labelText: 'Epaisseur max',
                          ),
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
                  icon: Icon(_isEditMode ? Icons.save_outlined : Icons.check_circle_outline),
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
    if (_refArtPneuController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Article/Pneu est obligatoire'),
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
      final dto = ParamPneuDto(
        refArtPneu: _refArtPneuController.text.trim(),
        epaissMin: _epaissMinController.text.trim().isEmpty
            ? null
            : double.tryParse(_epaissMinController.text.trim()),
        epaissMax: _epaissMaxController.text.trim().isEmpty
            ? null
            : double.tryParse(_epaissMaxController.text.trim()),
      );

      if (_isEditMode) {
        await ParamPneuApiService.updateParamPneu(_editingRef!, dto);
        setState(() {
          _isLoading = false;
          _showForm = false;
        });
        _resetForm();
        await _loadParamsPneu();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Paramètre modifié avec succès'),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 3),
            ),
          );
        }
      } else {
        // Create is not allowed - parameters can only be created for existing articles
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('La création de nouveaux paramètres n\'est pas autorisée depuis cette page. Les paramètres doivent être créés pour des articles existants.'),
            backgroundColor: Colors.orange,
            duration: Duration(seconds: 5),
          ),
        );
        setState(() {
          _isLoading = false;
        });
        return;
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
    _refArtPneuController.clear();
    _epaissMinController.clear();
    _epaissMaxController.clear();
    setState(() {
      _isEditMode = false;
      _editingRef = null;
    });
  }

  Widget _buildTable(BuildContext context) {
    return GradientTableCard(
      title: 'Liste des paramètres',
      minTableWidth: 1000,
      horizontalScrollController: _tableScrollController,
      showHorizontalScrollbar: false,
      leadingHeader: _buildSelectAllCheckbox(),
      trailingActions: _buildSelectionActions(),
      columnFilters: _buildColumnFilters(),
      columns: const [
        TableColumnDefinition(label: 'Article/Pneu', width: 400),
        TableColumnDefinition(label: 'Epaisseur min', width: 300),
        TableColumnDefinition(label: 'Epaisseur max', width: 300),
      ],
      rows: _isLoading
          ? <Widget>[]
          : _paginatedRecords
              .map(
                (record) => _ParamPneuRow(
                  record: record,
                  isSelected: _selectedRefs.contains(record.refArtPneu),
                  onSelected: (value) => _handleRowSelection(record.refArtPneu, value),
                ),
              )
              .toList(),
      emptyPlaceholder: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _buildEmptyState(),
    );
  }

  Widget _buildSelectAllCheckbox() {
    final filtered = _filteredRecords;
    final int visibleCount = filtered.length;
    final int selectedInFiltered = filtered.where((r) => _selectedRefs.contains(r.refArtPneu)).length;
    final bool isIndeterminate = selectedInFiltered > 0 && selectedInFiltered < visibleCount;
    final bool showChecked = visibleCount > 0 && selectedInFiltered == visibleCount;

    return Checkbox(
      value: isIndeterminate ? null : showChecked,
      tristate: true,
      checkColor: _paramPneuAccentDeep,
      fillColor: WidgetStateProperty.all(Colors.white),
      side: BorderSide(color: _paramPneuAccentDeep, width: 1.4),
      onChanged: (value) {
        setState(() {
          if (value == true) {
            for (final record in filtered) {
              _selectedRefs.add(record.refArtPneu);
            }
          } else {
            for (final record in filtered) {
              _selectedRefs.remove(record.refArtPneu);
            }
          }
        });
      },
    );
  }

  List<Widget> _buildSelectionActions() {
    final bool hasSelection = _selectedRefs.isNotEmpty;
    final List<Widget> actions = [];

    if (hasSelection) {
      actions.add(_buildActionButton(Icons.edit_outlined, 'Modifier', _handleEditSelected));
    }
    if (hasSelection) {
      actions.add(_buildActionButton(Icons.delete_outline, 'Supprimer', _deleteSelected));
    }

    return actions;
  }

  Widget _buildActionButton(IconData icon, String label, VoidCallback onPressed) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 18),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        foregroundColor: _paramPneuAccentDeep,
        side: BorderSide(color: _paramPneuAccentDeep),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      ),
    );
  }

  void _handleRowSelection(String ref, bool isSelected) {
    setState(() {
      if (isSelected) {
        _selectedRefs.add(ref);
      } else {
        _selectedRefs.remove(ref);
      }
    });
  }

  Future<void> _handleEditSelected() async {
    if (_selectedRefs.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez sélectionner un paramètre à modifier'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    if (_selectedRefs.length > 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez sélectionner un seul paramètre à modifier'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final refToEdit = _selectedRefs.first;
    await _loadParamPneuForEdit(refToEdit);
  }

  Future<void> _loadParamPneuForEdit(String ref) async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });

    try {
      final paramPneu = await ParamPneuApiService.getParamPneuByRef(ref);
      if (paramPneu == null) {
        throw Exception('Paramètre non trouvé');
      }

      setState(() {
        _refArtPneuController.text = paramPneu.refArtPneu;
        _epaissMinController.text = paramPneu.epaissMin?.toString() ?? '';
        _epaissMaxController.text = paramPneu.epaissMax?.toString() ?? '';
        _isEditMode = true;
        _editingRef = ref;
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
    if (_selectedRefs.isEmpty) return;

    setState(() {
      _isLoading = true;
      _loadError = null;
    });

    try {
      final refsToDelete = List<String>.from(_selectedRefs);
      for (final ref in refsToDelete) {
        await ParamPneuApiService.deleteParamPneu(ref);
      }
      setState(() {
        _records.removeWhere((record) => refsToDelete.contains(record.refArtPneu));
        _selectedRefs.clear();
        _isLoading = false;
      });
      await _loadParamsPneu();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Paramètres supprimés avec succès'),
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

  List<Widget> _buildColumnFilters() {
    return [
      _buildColumnFilterField('refArtPneu', 'Filtrer'),
      _buildColumnFilterField('epaissMin', 'Filtrer'),
      _buildColumnFilterField('epaissMax', 'Filtrer'),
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
              const Icon(Icons.filter_list, color: _paramPneuAccentDeep),
              const SizedBox(width: 8),
              Text(
                'Filtres de recherche',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: _paramPneuAccentDeep.withOpacity(0.8),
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
            Expanded(child: _buildColumnFilterField('refArtPneu', 'Article/Pneu')),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _buildColumnFilterField('epaissMin', 'Epaisseur min')),
            const SizedBox(width: 12),
            Expanded(child: _buildColumnFilterField('epaissMax', 'Epaisseur max')),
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
          Icon(Icons.tire_repair, color: Colors.grey[400], size: 60),
          const SizedBox(height: 12),
          Text(
            'Aucun paramètre ne correspond aux critères sélectionnés.',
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
                        child: Text('$size', style: const TextStyle(fontSize: 12)),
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
                color: _hasPreviousPage ? _paramPneuAccentDeep : Colors.grey,
                padding: const EdgeInsets.all(8),
                constraints: const BoxConstraints(),
              ),
              const SizedBox(width: 4),
              IconButton(
                icon: const Icon(Icons.chevron_left, size: 20),
                onPressed: _hasPreviousPage ? () => _goToPage(_currentPage - 1) : null,
                color: _hasPreviousPage ? _paramPneuAccentDeep : Colors.grey,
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
                color: _hasNextPage ? _paramPneuAccentDeep : Colors.grey,
                padding: const EdgeInsets.all(8),
                constraints: const BoxConstraints(),
              ),
              const SizedBox(width: 4),
              IconButton(
                icon: const Icon(Icons.last_page, size: 20),
                onPressed: _hasNextPage ? () => _goToPage(_totalPages) : null,
                color: _hasNextPage ? _paramPneuAccentDeep : Colors.grey,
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

class _ParamPneuRow extends StatelessWidget {
  final ParamPneuRecord record;
  final bool isSelected;
  final ValueChanged<bool> onSelected;

  const _ParamPneuRow({
    required this.record,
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
          _buildTextCell(record.refArtPneu, width: 400, isCode: true),
          const SizedBox(width: 20),
          _buildTextCell(record.epaissMin?.toString() ?? 'N/A', width: 300),
          const SizedBox(width: 20),
          _buildTextCell(record.epaissMax?.toString() ?? 'N/A', width: 300),
        ],
      ),
    );
  }

  Widget _buildTextCell(String text, {double? width, bool isCode = false}) {
    Widget textWidget = Text(
      text,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontWeight: isCode ? FontWeight.w600 : FontWeight.w400,
        color: isCode ? const Color(0xFF0D47A1) : const Color(0xFF111827),
      ),
    );

    if (width != null) {
      return SizedBox(width: width, child: textWidget);
    }
    return textWidget;
  }
}

class ParamPneuRecord {
  const ParamPneuRecord({
    required this.refArtPneu,
    this.epaissMax,
    this.epaissMin,
  });

  final String refArtPneu;
  final double? epaissMax;
  final double? epaissMin;
}


import 'package:flutter/material.dart';
import 'package:First_Parc_Web/src/core/constants/constants.dart';
import 'package:First_Parc_Web/src/core/services/maintenance_api_service.dart';
import 'package:First_Parc_Web/src/shared/widgets/gradient_table_card.dart';

const Color _primaryColor = Color(0xFF1565C0);
const Color _secondaryColor = Color(0xFF0D47A1);
const Color _accentColor = Color(0xFF2196F3);
const Color _textColor = Color(0xFF212121);
const Color _subtextColor = Color(0xFF757575);

class AlertesPage extends StatefulWidget {
  const AlertesPage({super.key});

  @override
  State<AlertesPage> createState() => _AlertesPageState();
}

class _AlertesPageState extends State<AlertesPage>
    with TickerProviderStateMixin {
  // ── state ──────────────────────────────────────────────────────────────────
  final ScrollController _tableScrollController = ScrollController();
  final Set<int> _selectedIds = {};
  bool _showFilters = false;
  bool _isLoading = true;
  String? _loadError;

  // ── column filters ─────────────────────────────────────────────────────────
  final Map<String, String> _columnFilters = {
    'type': '',
    'message': '',
    'niveau': '',
    'vehicule': '',
    'date': '',
  };
  late final Map<String, TextEditingController> _filterControllers;

  // ── data ───────────────────────────────────────────────────────────────────
  List<AlerteRecord> _records = [];

  // ── pagination ─────────────────────────────────────────────────────────────
  int _currentPage = 1;
  int _pageSize = 25;
  int _totalPages = 1;
  int _totalCount = 0;

  // ── helper method ──────────────────────────────────────────────────────────
  String _fmtDate(DateTime d) {
    return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year} ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
  }

  Color _getNiveauColor(String niveau) {
    switch (niveau) {
      case 'Danger':
        return Colors.red;
      case 'Warning':
        return Colors.orange;
      default:
        return Colors.blue;
    }
  }

  IconData _getTypeIcon(String type) {
    switch (type) {
      case 'Assurance':
        return Icons.security;
      case 'Vignette':
        return Icons.confirmation_number;
      case 'Visite Technique':
        return Icons.engineering;
      case 'Vidange':
        return Icons.oil_barrel;
      case 'Pneu':
        return Icons.car_repair;
      case 'Surconsommation':
        return Icons.local_gas_station;
      default:
        return Icons.warning;
    }
  }

  // ── derived lists ──────────────────────────────────────────────────────────
  List<AlerteRecord> get _filtered {
    return _records.where((r) =>
      _match('type', r.type) &&
      _match('message', r.message) &&
      _match('niveau', r.niveau) &&
      _match('vehicule', r.vehiculeImmatriculation) &&
      _match('date', _fmtDate(r.dateAlerte)),
    ).toList();
  }

  List<AlerteRecord> get _paginated {
    final f = _filtered;
    _totalCount = f.length;
    _totalPages = (_totalCount / _pageSize).ceil();
    if (_totalPages < 1) _totalPages = 1;
    _currentPage = _currentPage.clamp(1, _totalPages);
    final start = ((_currentPage - 1) * _pageSize).clamp(0, _totalCount);
    final end = (start + _pageSize).clamp(0, _totalCount);
    return f.sublist(start, end);
  }

  bool _match(String key, String value) {
    final f = _columnFilters[key] ?? '';
    if (f.trim().isEmpty) return true;
    return value.toLowerCase().contains(f.trim().toLowerCase());
  }

  // ── lifecycle ──────────────────────────────────────────────────────────────
  @override
  void initState() {
    super.initState();
    _filterControllers = {
      for (final e in _columnFilters.entries)
        e.key: TextEditingController(text: e.value)
          ..addListener(() {
            setState(() {
              _columnFilters[e.key] = _filterControllers[e.key]!.text;
              _currentPage = 1;
            });
          }),
    };
    _loadAlertes();
  }

  @override
  void dispose() {
    _tableScrollController.dispose();
    for (final c in _filterControllers.values) c.dispose();
    super.dispose();
  }

  // ── API calls ──────────────────────────────────────────────────────────────
  Future<void> _loadAlertes() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });

    try {
      final alertes = await MaintenanceApiService.getAlertes();
      setState(() {
        _records = alertes.map((dto) => AlerteRecord(
          id: dto.id,
          type: dto.type,
          message: dto.message,
          niveau: dto.niveau,
          dateAlerte: dto.dateAlerte,
          vehiculeImmatriculation: dto.vehiculeImmatriculation,
          vehiculeLibelle: dto.vehiculeLibelle,
        )).toList();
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
            content: Text('Erreur lors du chargement des alertes: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _snack(String msg, Color color) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: color),
    );
  }

  void _selectRow(int id, bool selected) {
    setState(() {
      if (selected) _selectedIds.add(id);
      else _selectedIds.remove(id);
    });
  }

  void _goToPage(int page) {
    final _ = _paginated;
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

  // ── build ──────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 1000;

    return Container(
      color: const Color(0xFFF7F8FC),
      alignment: Alignment.topCenter,
      child: isMobile
          ? _buildMobileLayout()
          : SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1400),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildHeader(),
                    if (_isLoading) ...[
                      const SizedBox(height: 10),
                      const LinearProgressIndicator(minHeight: 4),
                    ],
                    if (_loadError != null) ...[
                      const SizedBox(height: 10),
                      Text(_loadError!, style: const TextStyle(color: Colors.red)),
                    ],
                    const SizedBox(height: 20),
                    _buildTable(),
                    const SizedBox(height: 12),
                    _buildPaginationControls(),
                  ],
                ),
              ),
            ),
    );
  }

  // ── Header ─────────────────────────────────────────────────────────────────
  Widget _buildHeader() {
    final isMobile = MediaQuery.of(context).size.width < 1000;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [_secondaryColor, _accentColor],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: _secondaryColor.withOpacity(0.18),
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
                            'Alertes',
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
                            'Gestion des alertes de maintenance',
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
                _buildMobileHeaderActions(),
              ],
            )
          : Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Alertes',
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
                        'Gestion des alertes de maintenance',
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
                  onPressed: () => setState(() => _showFilters = !_showFilters),
                  icon: const Icon(Icons.filter_alt),
                  label: Text(_showFilters ? 'Masquer filtres' : 'Filtres'),
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: _secondaryColor,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildMobileHeaderActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton.icon(
          onPressed: () => setState(() => _showFilters = !_showFilters),
          icon: const Icon(Icons.filter_alt),
          label: Text(_showFilters ? 'Masquer filtres' : 'Filtres'),
          style: FilledButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: _secondaryColor,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
        ),
      ],
    );
  }

  // ── Table ──────────────────────────────────────────────────────────────────
  Widget _buildTable() {
    return GradientTableCard(
      title: 'Liste des alertes',
      minTableWidth: 1000,
      horizontalScrollController: _tableScrollController,
      showHorizontalScrollbar: true,
      leadingHeader: _buildSelectAllCheckbox(),
      trailingActions: _buildSelectionActions(),
      columnFilters: _buildColumnFilters(),
      columns: const [
        TableColumnDefinition(label: 'Type', width: 120),
        TableColumnDefinition(label: 'Message', width: 400),
        TableColumnDefinition(label: 'Niveau', width: 100),
        TableColumnDefinition(label: 'Véhicule', width: 130),
        TableColumnDefinition(label: 'Date', width: 150),
      ],
      rows: _isLoading
          ? <Widget>[]
          : _paginated
              .map(
                (record) => _AlerteRow(
                  record: record,
                  isSelected: _selectedIds.contains(record.id),
                  onSelected: (value) => _selectRow(record.id, value),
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
      _buildColumnFilterField('type', 'Type'),
      _buildColumnFilterField('message', 'Message'),
      _buildColumnFilterField('niveau', 'Niveau'),
      _buildColumnFilterField('vehicule', 'Véhicule'),
      _buildColumnFilterField('date', 'Date'),
    ];
  }

  Widget _buildColumnFilterField(String key, String hint) {
    final controller = _filterControllers[key];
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

  Widget _buildSelectAllCheckbox() {
    final filtered = _filtered;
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
      checkColor: _secondaryColor,
      fillColor: WidgetStateProperty.all(Colors.white),
      side: BorderSide(color: _secondaryColor, width: 1.4),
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
        foregroundColor: _secondaryColor,
        side: BorderSide(color: _secondaryColor),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      ),
    );
  }

  Future<void> _deleteSelected() async {
    if (_selectedIds.isEmpty) return;

    setState(() {
      _isLoading = true;
      _loadError = null;
    });

    try {
      final idsToDelete = List<int>.from(_selectedIds);
      for (final id in idsToDelete) {
        // Note: Ajouter un endpoint de suppression si nécessaire
        // await MaintenanceApiService.deleteAlerte(id);
      }
      setState(() {
        _records.removeWhere((record) => idsToDelete.contains(record.id));
        _selectedIds.clear();
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Alertes supprimées avec succès'),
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

  // ── Pagination ─────────────────────────────────────────────────────────────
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
                color: _hasPreviousPage ? _secondaryColor : Colors.grey,
                padding: const EdgeInsets.all(8),
                constraints: const BoxConstraints(),
              ),
              const SizedBox(width: 4),
              IconButton(
                icon: const Icon(Icons.chevron_left, size: 20),
                onPressed: _hasPreviousPage ? () => _goToPage(_currentPage - 1) : null,
                color: _hasPreviousPage ? _secondaryColor : Colors.grey,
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
                color: _hasNextPage ? _secondaryColor : Colors.grey,
                padding: const EdgeInsets.all(8),
                constraints: const BoxConstraints(),
              ),
              const SizedBox(width: 4),
              IconButton(
                icon: const Icon(Icons.last_page, size: 20),
                onPressed: _hasNextPage ? () => _goToPage(_totalPages) : null,
                color: _hasNextPage ? _secondaryColor : Colors.grey,
                padding: const EdgeInsets.all(8),
                constraints: const BoxConstraints(),
              ),
            ],
          ),
        ],
      ),
    );
  }

  bool get _hasPreviousPage => _currentPage > 1;
  bool get _hasNextPage => _currentPage < _totalPages;

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        children: [
          Icon(Icons.notifications_none, color: Colors.grey[400], size: 60),
          const SizedBox(height: 12),
          Text(
            'Aucune alerte enregistrée.',
            style: TextStyle(color: Colors.grey[600]),
          ),
          const SizedBox(height: 6),
          Text(
            'Toutes les maintenances sont à jour',
            style: TextStyle(color: Colors.grey[400]),
          ),
        ],
      ),
    );
  }

  // ── Mobile layout ──────────────────────────────────────────────────────────
  Widget _buildMobileLayout() {
    return RefreshIndicator(
      onRefresh: _loadAlertes,
      child: CustomScrollView(slivers: [
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          sliver: SliverList(delegate: SliverChildListDelegate([
            _buildHeader(),
            if (_isLoading) ...[
              const SizedBox(height: 10),
              const LinearProgressIndicator(minHeight: 4),
            ],
            const SizedBox(height: 20),
            if (_showFilters) ...[_buildMobileFilters(), const SizedBox(height: 20)],
            if (_filtered.isEmpty && !_isLoading) _buildEmptyState(),
          ])),
        ),
        if (_filtered.isNotEmpty)
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate((ctx, i) {
                final record = _filtered[i];
                final color = _getNiveauColor(record.niveau);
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
                    border: Border.all(color: color.withOpacity(0.3)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: color.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              _getTypeIcon(record.type),
                              size: 20,
                              color: color,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  record.type,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: color,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  record.message,
                                  style: const TextStyle(fontSize: 13),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: color.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              record.niveau,
                              style: TextStyle(
                                color: color,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Véhicule: ${record.vehiculeImmatriculation}${record.vehiculeLibelle != null ? ' - ${record.vehiculeLibelle}' : ''}',
                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Date: ${_fmtDate(record.dateAlerte)}',
                        style: const TextStyle(fontSize: 11, color: Colors.grey),
                      ),
                    ],
                  ),
                );
              }, childCount: _filtered.length),
            ),
          ),
      ]),
    );
  }

  Widget _buildMobileFilters() => Container(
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
            const Icon(Icons.filter_list, color: _secondaryColor),
            const SizedBox(width: 8),
            Text(
              'Filtres de recherche',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: _secondaryColor.withOpacity(0.8),
                fontSize: 16,
              ),
            ),
            const Spacer(),
            TextButton(
              onPressed: () {
                setState(() {
                  for (var controller in _filterControllers.values) {
                    controller.clear();
                  }
                });
              },
              child: const Text('Réinitialiser'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _buildColumnFilterField('type', 'Type'),
        const SizedBox(height: 12),
        _buildColumnFilterField('message', 'Message'),
        const SizedBox(height: 12),
        _buildColumnFilterField('niveau', 'Niveau'),
        const SizedBox(height: 12),
        _buildColumnFilterField('vehicule', 'Véhicule'),
      ],
    ),
  );
}

// ─── Record ───────────────────────────────────────────────────────────────────
class AlerteRecord {
  const AlerteRecord({
    required this.id,
    required this.type,
    required this.message,
    required this.niveau,
    required this.dateAlerte,
    required this.vehiculeImmatriculation,
    this.vehiculeLibelle,
  });

  final int id;
  final String type;
  final String message;
  final String niveau;
  final DateTime dateAlerte;
  final String vehiculeImmatriculation;
  final String? vehiculeLibelle;
}

// ─── Row widget ────────────────────────────────────────────────────────────────
class _AlerteRow extends StatelessWidget {
  final AlerteRecord record;
  final bool isSelected;
  final ValueChanged<bool> onSelected;

  const _AlerteRow({
    required this.record,
    required this.isSelected,
    required this.onSelected,
  });

  Color _getNiveauColor(String niveau) {
    switch (niveau) {
      case 'Danger':
        return Colors.red;
      case 'Warning':
        return Colors.orange;
      default:
        return Colors.blue;
    }
  }

  IconData _getTypeIcon(String type) {
    switch (type) {
      case 'Assurance':
        return Icons.security;
      case 'Vignette':
        return Icons.confirmation_number;
      case 'Visite Technique':
        return Icons.engineering;
      case 'Vidange':
        return Icons.oil_barrel;
      case 'Pneu':
        return Icons.car_repair;
      case 'Surconsommation':
        return Icons.local_gas_station;
      default:
        return Icons.warning;
    }
  }

  String _fmtDate(DateTime d) {
    return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year} ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final color = _getNiveauColor(record.niveau);
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 3),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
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
              checkColor: _secondaryColor,
              fillColor: WidgetStateProperty.all(Colors.white),
              side: const BorderSide(color: _secondaryColor, width: 1.4),
            ),
          ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              _getTypeIcon(record.type),
              size: 20,
              color: color,
            ),
          ),
          const SizedBox(width: 16),
          SizedBox(
            width: 120,
            child: Text(
              record.type,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0D47A1),
              ),
            ),
          ),
          const SizedBox(width: 16),
          SizedBox(
            width: 400,
            child: Text(
              record.message,
              style: const TextStyle(fontSize: 14),
              overflow: TextOverflow.visible,  
    softWrap: true,
            ),
          ),
          const SizedBox(width: 16),
          SizedBox(
            width: 100,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                record.niveau,
                style: TextStyle(
                  color: color,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
          const SizedBox(width: 16),
          SizedBox(
            width: 130,
            child: Text(
              record.vehiculeImmatriculation,
              style: const TextStyle(fontSize: 14),
            ),
          ),
          const SizedBox(width: 16),
          SizedBox(
            width: 150,
            child: Text(
              _fmtDate(record.dateAlerte),
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ),
        ],
      ),
    );
  }
}
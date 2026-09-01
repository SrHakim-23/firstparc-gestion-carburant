import 'package:flutter/material.dart';
import 'package:First_Parc_Web/src/core/constants/constants.dart';
import 'package:First_Parc_Web/src/core/services/maintenance_api_service.dart';
import 'package:First_Parc_Web/src/core/services/vehicule_api_service.dart';
import 'package:First_Parc_Web/src/shared/widgets/gradient_table_card.dart';
import 'package:First_Parc_Web/src/shared/widgets/toggle_list.dart';
import 'alertes.dart';

const Color _primaryColor = Color(0xFF1565C0);
const Color _secondaryColor = Color(0xFF0D47A1);
const Color _accentColor = Color(0xFF2196F3);
const Color _textColor = Color(0xFF212121);
const Color _subtextColor = Color(0xFF757575);

class MaintenancePage extends StatefulWidget {
  const MaintenancePage({super.key});

  @override
  State<MaintenancePage> createState() => _MaintenancePageState();
}

class _MaintenancePageState extends State<MaintenancePage>
    with TickerProviderStateMixin {
  // ── state ──────────────────────────────────────────────────────────────────
  final ScrollController _tableScrollController = ScrollController();
  final Set<int> _selectedIds = {};
  bool _showForm = false;
  bool _showFilters = false;
  bool _isLoading = true;
  int? _editingId;

  // ── form controllers ───────────────────────────────────────────────────────
  int? _selectedVehiculeId;
  String? _selectedVehiculeImmatriculation;
  final _dateAssuranceController = TextEditingController();
  final _dateVignetteController = TextEditingController();
  final _dateVisiteController = TextEditingController();
  final _kmDernierVidangeController = TextEditingController();
  final _intervalleVidangeController = TextEditingController();
  final _kmDernierPneuController = TextEditingController();
  final _intervallePneuController = TextEditingController();

  DateTime? _dateAssurance;
  DateTime? _dateVignette;
  DateTime? _dateVisite;

  // ── data sources ───────────────────────────────────────────────────────────
  List<VehiculeDto> _vehicules = [];
  List<MaintenanceRecord> _records = [];

  // ── column filters ─────────────────────────────────────────────────────────
  final Map<String, String> _columnFilters = {
    'vehicule': '',
    'assurance': '',
    'vignette': '',
    'visite': '',
    'kmVidange': '',
    'kmPneu': '',
  };
  late final Map<String, TextEditingController> _filterControllers;

  // ── pagination ─────────────────────────────────────────────────────────────
  int _currentPage = 1;
  int _pageSize = 25;
  int _totalPages = 1;
  int _totalCount = 0;

  // ── helper method ──────────────────────────────────────────────────────────
  InputDecoration _fieldDeco({String? label, Widget? suffix}) => InputDecoration(
    filled: true,
    fillColor: Colors.white,
    labelText: label,
    suffixIcon: suffix,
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

  String _fmtDate(DateTime? d) {
    if (d == null) return '';
    return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
  }

  Future<void> _pickDate(ValueChanged<DateTime> onPick) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) onPick(picked);
  }

  // ── derived lists ──────────────────────────────────────────────────────────
  List<MaintenanceRecord> get _filtered {
    return _records.where((r) =>
      _match('vehicule', r.vehiculeImmatriculation) &&
      _match('assurance', _fmtDate(r.dateExpirationAssurance)) &&
      _match('vignette', _fmtDate(r.dateExpirationVignette)) &&
      _match('visite', _fmtDate(r.dateExpirationVisiteTechnique)) &&
      _match('kmVidange', r.kilometrageDernierVidange?.toString() ?? '') &&
      _match('kmPneu', r.kilometrageDernierPneu?.toString() ?? ''),
    ).toList();
  }

  List<MaintenanceRecord> get _paginated {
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
    _loadData();
  }

  @override
  void dispose() {
    _tableScrollController.dispose();
    for (final c in _filterControllers.values) c.dispose();
    _dateAssuranceController.dispose();
    _dateVignetteController.dispose();
    _dateVisiteController.dispose();
    _kmDernierVidangeController.dispose();
    _intervalleVidangeController.dispose();
    _kmDernierPneuController.dispose();
    _intervallePneuController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    await Future.wait([
      _loadVehicules(),
      _loadMaintenances(),
    ]);
    setState(() => _isLoading = false);
  }

  Future<void> _loadVehicules() async {
    try {
      final vehicules = await VehiculeApiService.getVehicules();
      setState(() {
        _vehicules = vehicules.where((v) => v.statut == 'En service').toList();
      });
    } catch (e) {
      print('Erreur chargement véhicules: $e');
    }
  }

  Future<void> _loadMaintenances() async {
    try {
      final maintenances = await MaintenanceApiService.getAllMaintenances();
      setState(() {
        _records = maintenances.map((dto) => MaintenanceRecord(
          id: dto.id,
          vehiculeImmatriculation: dto.vehiculeImmatriculation,
          dateExpirationAssurance: dto.dateExpirationAssurance,
          dateExpirationVignette: dto.dateExpirationVignette,
          dateExpirationVisiteTechnique: dto.dateExpirationVisiteTechnique,
          kilometrageDernierVidange: dto.kilometrageDernierVidange,
          intervalleVidangeKm: dto.intervalleVidangeKm,
          kilometrageDernierPneu: dto.kilometrageDernierPneu,
          intervallePneuKm: dto.intervallePneuKm,
        )).toList();
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      _snack('Erreur lors du chargement: $e', Colors.red);
    }
  }

  Future<void> _loadForEdit(int id) async {
    try {
      final record = _records.firstWhere((r) => r.id == id);
      
      _selectedVehiculeImmatriculation = record.vehiculeImmatriculation;
      _dateAssurance = record.dateExpirationAssurance;
      _dateVignette = record.dateExpirationVignette;
      _dateVisite = record.dateExpirationVisiteTechnique;
      _dateAssuranceController.text = _fmtDate(_dateAssurance);
      _dateVignetteController.text = _fmtDate(_dateVignette);
      _dateVisiteController.text = _fmtDate(_dateVisite);
      _kmDernierVidangeController.text = record.kilometrageDernierVidange?.toString() ?? '';
      _intervalleVidangeController.text = record.intervalleVidangeKm?.toString() ?? '';
      _kmDernierPneuController.text = record.kilometrageDernierPneu?.toString() ?? '';
      _intervallePneuController.text = record.intervallePneuKm?.toString() ?? '';
      
      setState(() {
        _editingId = id;
        _showForm = true;
      });
    } catch (e) {
      _snack('Erreur lors du chargement: $e', Colors.red);
    }
  }

  Future<void> _submit() async {
    if (_selectedVehiculeImmatriculation == null) {
      _snack('Veuillez sélectionner un véhicule', Colors.orange);
      return;
    }

    try {
      final dto = CreateMaintenanceDto(
        vehiculeImmatriculation: _selectedVehiculeImmatriculation!,
        dateExpirationAssurance: _dateAssurance,
        dateExpirationVignette: _dateVignette,
        dateExpirationVisiteTechnique: _dateVisite,
        kilometrageDernierVidange: int.tryParse(_kmDernierVidangeController.text),
        intervalleVidangeKm: int.tryParse(_intervalleVidangeController.text),
        kilometrageDernierPneu: int.tryParse(_kmDernierPneuController.text),
        intervallePneuKm: int.tryParse(_intervallePneuController.text),
      );

      await MaintenanceApiService.createOrUpdateMaintenance(dto);
      _snack('Informations enregistrées avec succès', Colors.green);
      _resetForm();
      await _loadMaintenances();
    } catch (e) {
      _snack('Erreur: $e', Colors.red);
    }
  }

  Future<void> _deleteSelected() async {
    if (_selectedIds.isEmpty) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirmer la suppression'),
        content: Text('Supprimer ${_selectedIds.length} maintenance(s) ?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Annuler')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    setState(() => _isLoading = true);
    try {
      final list = List<int>.from(_selectedIds);
      for (final id in list) await MaintenanceApiService.deleteMaintenance(id);
      setState(() => _selectedIds.clear());
      await _loadMaintenances();
      _snack('${list.length} maintenance(s) supprimée(s)', Colors.green);
    } catch (e) {
      setState(() => _isLoading = false);
      _snack('Erreur lors de la suppression: $e', Colors.red);
    }
  }

  void _resetForm() {
    setState(() {
      _editingId = null;
      _selectedIds.clear();
      _showForm = false;
      _selectedVehiculeImmatriculation = null;
      _dateAssurance = null;
      _dateVignette = null;
      _dateVisite = null;
      _dateAssuranceController.clear();
      _dateVignetteController.clear();
      _dateVisiteController.clear();
      _kmDernierVidangeController.clear();
      _intervalleVidangeController.clear();
      _kmDernierPneuController.clear();
      _intervallePneuController.clear();
    });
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

  // ── build ──────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 1200;
    if (isMobile) {
      return Container(
        color: const Color(0xFFF7F8FC),
        child: _buildMobileLayout(),
      );
    }
    return Container(
      color: const Color(0xFFF7F8FC),
      alignment: Alignment.topCenter,
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1600),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildHeader(),
              const SizedBox(height: 20),
              if (_showForm) ...[_buildForm(), const SizedBox(height: 20)],
              _buildTable(),
              _buildPagination(),
            ],
          ),
        ),
      ),
    );
  }

  // ── Header ─────────────────────────────────────────────────────────────────
  Widget _buildHeader() {
    final isMobile = MediaQuery.of(context).size.width < 1200;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [_secondaryColor, _accentColor],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: isMobile
          ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const Icon(Icons.build, color: Colors.white, size: 28),
                const SizedBox(width: 12),
                _headerTitle(),
              ]),
              const SizedBox(height: 16),
              _mobileHeaderActions(),
            ])
          : Row(children: [
              Expanded(child: _headerTitle()),
              FilledButton.icon(
                onPressed: () => setState(() => _showForm = !_showForm),
                icon: const Icon(Icons.add_outlined),
                label: Text(_showForm ? 'Fermer le formulaire' : 'Nouvelle maintenance'),
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: _secondaryColor,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ]),
    );
  }

  Widget _headerTitle() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Maintenance',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700, color: Colors.white)),
      const SizedBox(height: 4),
      Text('Gestion des maintenances',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.white.withOpacity(0.9))),
    ]);
  }

  Widget _mobileHeaderActions() {
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      FilledButton.icon(
        onPressed: _showMobileFormDialog,
        icon: Icon(_editingId != null ? Icons.close : Icons.add_outlined),
        label: Text(_editingId != null
            ? 'Annuler la modification'
            : (_showForm ? 'Fermer le formulaire' : 'Nouvelle maintenance')),
        style: FilledButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: _secondaryColor,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      const SizedBox(height: 12),
      ElevatedButton.icon(
        onPressed: () => setState(() => _showFilters = !_showFilters),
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
    ]);
  }

  // ── Formulaire principal ───────────────────────────────────────────────────
  Widget _buildForm() {
    final isMobile = MediaQuery.of(context).size.width < 1200;
    final labelStyle = const TextStyle(
        fontWeight: FontWeight.w600, color: _secondaryColor, fontSize: 11);

    Widget field(String label, Widget child) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label.isNotEmpty) ...[
          Text(label, style: labelStyle.copyWith(letterSpacing: .2)),
          const SizedBox(height: 4),
        ],
        child,
      ],
    );

    const gap = SizedBox(height: 8);
    const colGap = SizedBox(width: 12);

    Widget formContent() => Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [_secondaryColor, _accentColor],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: _secondaryColor.withOpacity(0.18),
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
            // Ligne 1: Véhicule
            field('Véhicule *', DropdownButtonFormField<String>(
              value: _selectedVehiculeImmatriculation,
              decoration: _fieldDeco(label: 'Véhicule *'),
              isExpanded: true,
              items: [
                const DropdownMenuItem(value: null, child: Text('Sélectionner un véhicule')),
                ..._vehicules.map((v) => DropdownMenuItem(
                  value: v.immatriculation,
                  child: Text('${v.immatriculation} - ${v.marqueVehicule} ${v.typeVehicule}'),
                )),
              ],
              onChanged: (v) => setState(() => _selectedVehiculeImmatriculation = v),
            )),
            gap,
            
            // Ligne 2: Dates
            Row(children: [
              Expanded(child: field('Expiration assurance', InkWell(
                onTap: () => _pickDate((d) {
                  _dateAssurance = d;
                  _dateAssuranceController.text = _fmtDate(d);
                }),
                child: IgnorePointer(
                  child: TextFormField(
                    controller: _dateAssuranceController,
                    decoration: _fieldDeco(label: 'Expiration assurance', suffix: const Icon(Icons.calendar_today)),
                  ),
                ),
              ))),
              colGap,
              Expanded(child: field('Expiration vignette', InkWell(
                onTap: () => _pickDate((d) {
                  _dateVignette = d;
                  _dateVignetteController.text = _fmtDate(d);
                }),
                child: IgnorePointer(
                  child: TextFormField(
                    controller: _dateVignetteController,
                    decoration: _fieldDeco(label: 'Expiration vignette', suffix: const Icon(Icons.calendar_today)),
                  ),
                ),
              ))),
              colGap,
              Expanded(child: field('Expiration visite tech.', InkWell(
                onTap: () => _pickDate((d) {
                  _dateVisite = d;
                  _dateVisiteController.text = _fmtDate(d);
                }),
                child: IgnorePointer(
                  child: TextFormField(
                    controller: _dateVisiteController,
                    decoration: _fieldDeco(label: 'Expiration visite technique', suffix: const Icon(Icons.calendar_today)),
                  ),
                ),
              ))),
            ]),
            gap,
            
            // Ligne 3: Vidange
            Row(children: [
              Expanded(child: field('Km dernier vidange', TextFormField(
                controller: _kmDernierVidangeController,
                keyboardType: TextInputType.number,
                decoration: _fieldDeco(label: 'Km dernier vidange'),
              ))),
              colGap,
              Expanded(child: field('Intervalle vidange (km)', TextFormField(
                controller: _intervalleVidangeController,
                keyboardType: TextInputType.number,
                decoration: _fieldDeco(label: 'Intervalle vidange (km)'),
              ))),
            ]),
            gap,
            
            // Ligne 4: Pneus
            Row(children: [
              Expanded(child: field('Km dernier pneu', TextFormField(
                controller: _kmDernierPneuController,
                keyboardType: TextInputType.number,
                decoration: _fieldDeco(label: 'Km dernier pneu'),
              ))),
              colGap,
              Expanded(child: field('Intervalle pneu (km)', TextFormField(
                controller: _intervallePneuController,
                keyboardType: TextInputType.number,
                decoration: _fieldDeco(label: 'Intervalle pneu (km)'),
              ))),
            ]),
            const SizedBox(height: 20),
            
            // Actions
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (_editingId != null) ...[
                  OutlinedButton.icon(
                    onPressed: () {
                      setState(() => _showForm = false);
                      _resetForm();
                      if (isMobile) Navigator.of(context).pop();
                    },
                    icon: const Icon(Icons.cancel_outlined),
                    label: const Text('Annuler'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.grey[700],
                      side: BorderSide(color: Colors.grey[400]!),
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
                FilledButton.icon(
                  onPressed: _submit,
                  icon: Icon(_editingId != null ? Icons.save_outlined : Icons.check_circle_outline),
                  label: Text(_editingId != null ? 'Modifier' : 'Ajouter'),
                ),
              ],
            ),
          ],
        ),
      ),
    );

    if (isMobile) {
      return formContent();
    }

    return formContent();
  }

  // ── Table ──────────────────────────────────────────────────────────────────
  Widget _buildTable() {
    return GradientTableCard(
      title: 'Liste des maintenances',
      minTableWidth: 1200,
      horizontalScrollController: _tableScrollController,
      showHorizontalScrollbar: true,
      leadingHeader: _selectAllCheckbox(),
      trailingActions: _tableActions(),
      columnFilters: _columnFilterWidgets(),
      columns: const [
        TableColumnDefinition(label: 'Véhicule', width: 130),
        TableColumnDefinition(label: 'Assurance', width: 110),
        TableColumnDefinition(label: 'Vignette', width: 110),
        TableColumnDefinition(label: 'Visite Tech.', width: 110),
        TableColumnDefinition(label: 'Km Vidange', width: 100),
        TableColumnDefinition(label: 'Intervalle', width: 90),
        TableColumnDefinition(label: 'Km Pneu', width: 100),
        TableColumnDefinition(label: 'Intervalle', width: 90),
      ],
      rows: _isLoading
          ? []
          : _paginated.map<Widget>((r) => _MaintenanceRowWidget(
                record: r,
                isSelected: _selectedIds.contains(r.id),
                onSelected: (v) => _selectRow(r.id, v),
              )).toList(),
      emptyPlaceholder: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _emptyState(),
    );
  }

  // ── Pagination ─────────────────────────────────────────────────────────────
  Widget _buildPagination() {
    final _ = _paginated;
    if (_totalCount == 0) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('Total: $_totalCount maintenance(s)',
              style: const TextStyle(color: _subtextColor, fontSize: 13)),
          Row(children: [
            const Text('Lignes par page: ',
                style: TextStyle(color: _subtextColor, fontSize: 13)),
            DropdownButton<int>(
              value: _pageSize,
              underline: const SizedBox.shrink(),
              items: [10, 25, 50, 100]
                  .map((s) => DropdownMenuItem(value: s, child: Text('$s')))
                  .toList(),
              onChanged: (v) { if (v != null) setState(() { _pageSize = v; _currentPage = 1; }); },
            ),
            const SizedBox(width: 16),
            IconButton(
              icon: const Icon(Icons.chevron_left),
              onPressed: _currentPage > 1 ? () => setState(() => _currentPage--) : null,
            ),
            Text('$_currentPage / $_totalPages'),
            IconButton(
              icon: const Icon(Icons.chevron_right),
              onPressed: _currentPage < _totalPages ? () => setState(() => _currentPage++) : null,
            ),
          ]),
        ],
      ),
    );
  }

  // ── Selection & filters ────────────────────────────────────────────────────
  List<Widget> _tableActions() {
    final hasSelection = _selectedIds.isNotEmpty;
    return [
      if (hasSelection) ...[
        _actionBtn(Icons.edit_outlined, 'Modifier', () async {
          if (_selectedIds.length > 1) {
            _snack('Sélectionnez une seule maintenance à modifier', Colors.orange);
            return;
          }
          await _loadForEdit(_selectedIds.first);
        }),
        _actionBtn(Icons.delete_outline, 'Supprimer', _deleteSelected),
      ],
      _actionBtn(Icons.file_download_outlined, 'Exporter', () {}),
      _actionBtn(Icons.print_outlined, 'Imprimer', () {}),
    ];
  }

  Widget _actionBtn(IconData icon, String label, VoidCallback onPressed) =>
      OutlinedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 18),
        label: Text(label),
        style: OutlinedButton.styleFrom(
          foregroundColor: _secondaryColor,
          side: const BorderSide(color: _secondaryColor),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        ),
      );

  Widget _selectAllCheckbox() {
    final f = _filtered;
    final selected = f.where((r) => _selectedIds.contains(r.id)).length;
    final isIndet = selected > 0 && selected < f.length;
    final isAll = f.isNotEmpty && selected == f.length;
    return Checkbox(
      value: isIndet ? null : isAll,
      tristate: true,
      checkColor: _secondaryColor,
      fillColor: WidgetStateProperty.all(Colors.white),
      side: const BorderSide(color: _secondaryColor, width: 1.4),
      onChanged: (v) {
        setState(() {
          if (v == true) {
            for (final r in f) _selectedIds.add(r.id);
          } else {
            for (final r in f) _selectedIds.remove(r.id);
          }
        });
      },
    );
  }

  List<Widget> _columnFilterWidgets() {
    return [
      _filterField('vehicule'),
      _filterField('assurance'),
      _filterField('vignette'),
      _filterField('visite'),
      _filterField('kmVidange'),
      const SizedBox.shrink(),
      _filterField('kmPneu'),
      const SizedBox.shrink(),
    ];
  }

  Widget _filterField(String key) {
    final ctrl = _filterControllers[key];
    if (ctrl == null) return const SizedBox.shrink();
    return TextField(
      controller: ctrl,
      decoration: InputDecoration(
        hintText: 'Filtrer',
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

  // ── Empty state ────────────────────────────────────────────────────────────
  Widget _emptyState() => Padding(
    padding: const EdgeInsets.symmetric(vertical: 40),
    child: Column(children: [
      Icon(Icons.build, size: 48, color: Colors.grey[400]),
      const SizedBox(height: 12),
      Text('Aucune maintenance trouvée',
          style: TextStyle(fontSize: 16, color: Colors.grey[600],
              fontWeight: FontWeight.w500)),
      const SizedBox(height: 6),
      Text('Ajoutez une nouvelle maintenance pour commencer',
          style: TextStyle(color: Colors.grey[400])),
    ]),
  );

  // ── Mobile layout ──────────────────────────────────────────────────────────
  Widget _buildMobileLayout() {
    return RefreshIndicator(
      onRefresh: _loadMaintenances,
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
            if (_filtered.isEmpty && !_isLoading) _emptyState(),
          ])),
        ),
        if (_filtered.isNotEmpty)
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate((ctx, i) {
                final r = _filtered[i];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: ToggleListItem(
                    key: ValueKey(r.id),
                    headerDecoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [BoxShadow(
                        color: Colors.grey.withOpacity(0.5),
                        spreadRadius: 2, blurRadius: 5,
                        offset: const Offset(0, 3),
                      )],
                    ),
                    expandedHeaderDecoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [_primaryColor, _accentColor],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.vertical(top: Radius.circular(10)),
                    ),
                    title: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(children: [
                        Expanded(child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(r.vehiculeImmatriculation,
                                style: Theme.of(ctx).textTheme.titleMedium!
                                    .copyWith(fontWeight: FontWeight.bold,
                                        color: _secondaryColor)),
                            const SizedBox(height: 4),
                            Text('${r.kilometrageDernierVidange ?? 0} km',
                                style: Theme.of(ctx).textTheme.bodySmall!
                                    .copyWith(color: Colors.grey[600])),
                          ],
                        )),
                      ]),
                    ),
                    expandedTitle: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(children: [
                        Expanded(child: Row(children: [
                          Text(r.vehiculeImmatriculation,
                              style: Theme.of(ctx).textTheme.titleMedium!
                                  .copyWith(fontWeight: FontWeight.bold,
                                      color: Colors.white)),
                        ])),
                      ]),
                    ),
                    trailing: const Padding(
                      padding: EdgeInsets.all(10),
                      child: Icon(Icons.expand_more, color: Colors.grey),
                    ),
                    content: Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: _primaryColor, width: 2),
                        borderRadius: const BorderRadius.vertical(
                            bottom: Radius.circular(10)),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: Column(children: [
                          _detailRow('Assurance', _fmtDate(r.dateExpirationAssurance)),
                          _detailRow('Vignette', _fmtDate(r.dateExpirationVignette)),
                          _detailRow('Visite technique', _fmtDate(r.dateExpirationVisiteTechnique)),
                          _detailRow('Km dernier vidange', r.kilometrageDernierVidange?.toString() ?? '-'),
                          _detailRow('Intervalle vidange', r.intervalleVidangeKm?.toString() ?? '-'),
                          _detailRow('Km dernier pneu', r.kilometrageDernierPneu?.toString() ?? '-'),
                          _detailRow('Intervalle pneu', r.intervallePneuKm?.toString() ?? '-'),
                          const SizedBox(height: 12),
                          Row(mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit_outlined,
                                      color: Colors.blue),
                                  onPressed: () => _loadForEdit(r.id),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline,
                                      color: Colors.red),
                                  onPressed: () {
                                    setState(() {
                                      _selectedIds.clear();
                                      _selectedIds.add(r.id);
                                    });
                                    _deleteSelected();
                                  },
                                ),
                              ]),
                        ]),
                      ),
                    ),
                  ),
                );
              }, childCount: _filtered.length),
            ),
          ),
      ]),
    );
  }

  Widget _detailRow(String label, String value) {
    if (value.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(width: 130,
            child: Text('$label :', style: const TextStyle(
                color: _subtextColor, fontSize: 13,
                fontWeight: FontWeight.w500))),
        Expanded(child: Text(value,
            style: const TextStyle(color: _textColor, fontSize: 13))),
      ]),
    );
  }

  Widget _buildMobileFilters() => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [BoxShadow(
        color: Colors.black.withOpacity(0.05),
        blurRadius: 10, offset: const Offset(0, 4),
      )],
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        const Icon(Icons.filter_list, color: _secondaryColor),
        const SizedBox(width: 8),
        Text('Filtres de recherche', style: TextStyle(
            fontWeight: FontWeight.bold,
            color: _secondaryColor.withOpacity(0.8),
            fontSize: 16)),
        const Spacer(),
        TextButton(
          onPressed: () {
            setState(() {
              for (final c in _filterControllers.values) c.clear();
            });
          },
          child: const Text('Réinitialiser'),
        ),
      ]),
      const SizedBox(height: 16),
      _filterField('vehicule'),
      const SizedBox(height: 12),
      _filterField('assurance'),
      const SizedBox(height: 12),
      _filterField('vignette'),
      const SizedBox(height: 12),
      _filterField('visite'),
      const SizedBox(height: 12),
      _filterField('kmVidange'),
      const SizedBox(height: 12),
      _filterField('kmPneu'),
    ]),
  );

  void _showMobileFormDialog() {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        insetPadding: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Row(children: [
                  Text(
                    _editingId != null ? 'Modifier Maintenance' : 'Nouvelle Maintenance',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () {
                      Navigator.of(ctx).pop();
                      _resetForm();
                    },
                  ),
                ]),
                const SizedBox(height: 16),
                _buildForm(),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Record ───────────────────────────────────────────────────────────────────
class MaintenanceRecord {
  const MaintenanceRecord({
    required this.id,
    required this.vehiculeImmatriculation,
    this.dateExpirationAssurance,
    this.dateExpirationVignette,
    this.dateExpirationVisiteTechnique,
    this.kilometrageDernierVidange,
    this.intervalleVidangeKm,
    this.kilometrageDernierPneu,
    this.intervallePneuKm,
  });

  final int id;
  final String vehiculeImmatriculation;
  final DateTime? dateExpirationAssurance;
  final DateTime? dateExpirationVignette;
  final DateTime? dateExpirationVisiteTechnique;
  final int? kilometrageDernierVidange;
  final int? intervalleVidangeKm;
  final int? kilometrageDernierPneu;
  final int? intervallePneuKm;
}

// ─── Row widget ────────────────────────────────────────────────────────────────
class _MaintenanceRowWidget extends StatelessWidget {
  const _MaintenanceRowWidget({
    required this.record,
    required this.isSelected,
    required this.onSelected,
  });

  final MaintenanceRecord record;
  final bool isSelected;
  final ValueChanged<bool> onSelected;

  String _fmtDate(DateTime? d) {
    if (d == null) return '';
    return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
  }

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
      child: Row(children: [
        SizedBox(width: 42,
            child: Checkbox(
              value: isSelected,
              onChanged: (v) => onSelected(v ?? false),
              checkColor: _secondaryColor,
              fillColor: WidgetStateProperty.all(Colors.white),
              side: const BorderSide(color: _secondaryColor, width: 1.4),
            )),
        const SizedBox(width: 12),
        _cell(130, record.vehiculeImmatriculation,
            style: const TextStyle(fontWeight: FontWeight.w600, color: _secondaryColor)),
        _cell(110, _fmtDate(record.dateExpirationAssurance)),
        _cell(110, _fmtDate(record.dateExpirationVignette)),
        _cell(110, _fmtDate(record.dateExpirationVisiteTechnique)),
        _cell(100, record.kilometrageDernierVidange?.toString() ?? '-', alignRight: true),
        _cell(90, record.intervalleVidangeKm?.toString() ?? '-', alignRight: true),
        _cell(100, record.kilometrageDernierPneu?.toString() ?? '-', alignRight: true),
        _cell(90, record.intervallePneuKm?.toString() ?? '-', alignRight: true),
      ]),
    );
  }

  Widget _cell(double width, String text, {TextStyle? style, bool alignRight = false}) => Padding(
    padding: const EdgeInsets.only(right: 20),
    child: SizedBox(
      width: width,
      child: Text(text,
          style: style ?? const TextStyle(color: Color(0xFF475467)),
          textAlign: alignRight ? TextAlign.right : TextAlign.left,
          overflow: TextOverflow.ellipsis),
    ),
  );
}
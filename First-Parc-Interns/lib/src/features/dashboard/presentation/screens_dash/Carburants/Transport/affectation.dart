import 'package:flutter/material.dart';
import 'package:First_Parc_Web/src/core/constants/constants.dart';
import 'package:First_Parc_Web/src/core/services/affectation_api_service.dart';
import 'package:First_Parc_Web/src/core/services/vehicule_api_service.dart';
import 'package:First_Parc_Web/src/core/services/chauffeur_api_service.dart';
import 'package:First_Parc_Web/src/core/services/carte_carburant_api_service.dart';
import 'package:First_Parc_Web/src/shared/widgets/gradient_table_card.dart';
import 'package:First_Parc_Web/src/shared/widgets/toggle_list.dart';

const Color _primaryColor = Color(0xFF1565C0);
const Color _secondaryColor = Color(0xFF0D47A1);
const Color _accentColor = Color(0xFF2196F3);
const Color _textColor = Color(0xFF212121);
const Color _subtextColor = Color(0xFF757575);

class AffectationCompletePage extends StatefulWidget {
  const AffectationCompletePage({super.key});

  @override
  State<AffectationCompletePage> createState() => _AffectationCompletePageState();
}

class _AffectationCompletePageState extends State<AffectationCompletePage>
    with TickerProviderStateMixin {
  // ── state 
  final ScrollController _tableScrollController = ScrollController();
  final Set<int> _selectedIds = {};
  bool _showForm = false;
  bool _showFilters = false;
  bool _isLoading = true;
  int? _editingId;

  // ── form controllers ───────────────────────────────────────────────────────
  String? _selectedChauffeurMatricule;
  String? _selectedVehiculeImmatriculation;
  String? _selectedCarteNumero;
  final _kilometrageDepartController = TextEditingController();
  final _dateDebutController = TextEditingController();
  final _dateFinController = TextEditingController();
  final _observationsController = TextEditingController();

  DateTime? _dateDebut;
  DateTime? _dateFin;

  // ── data sources ───────────────────────────────────────────────────────────
  List<VehiculeDto> _vehicules = [];
  List<ChauffeurDto> _chauffeurs = [];
  List<CarteCarburantDto> _cartes = [];
  List<AffectationCompleteDto> _records = [];

  // ── column filters ─────────────────────────────────────────────────────────
  final Map<String, String> _columnFilters = {
    'chauffeur': '',
    'vehicule': '',
    'carte': '',
    'dateDebut': '',
  };
  late final Map<String, TextEditingController> _filterControllers;

  // ── pagination ─────────────────────────────────────────────────────────────
  int _currentPage = 1;
  int _pageSize = 25;
  int _totalPages = 1;
  int _totalCount = 0;

  // ── derived lists ──────────────────────────────────────────────────────────
  List<AffectationCompleteDto> get _filtered {
    return _records.where((r) =>
      _match('chauffeur', '${r.chauffeurPrenom} ${r.chauffeurNom}') &&
      _match('vehicule', r.vehiculeImmatriculation) &&
      _match('carte', r.carteNumero ?? '') &&
      _match('dateDebut', _formatDate(r.dateDebut)),
    ).toList();
  }

  List<AffectationCompleteDto> get _paginated {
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

  // ── helpers ────────────────────────────────────────────────────────────────
  String _formatDate(DateTime d) {
    return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
  }

  String _formatDateOptional(DateTime? d) {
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

  InputDecoration _fieldDeco({String? label, Widget? suffix}) => InputDecoration(
    filled: true,
    fillColor: Colors.white,
    labelText: label,
    suffixIcon: suffix,
    isDense: true,
    contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: primaryColor, width: 1.4),
    ),
  );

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
    _kilometrageDepartController.dispose();
    _dateDebutController.dispose();
    _dateFinController.dispose();
    _observationsController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    await Future.wait([
      _loadVehicules(),
      _loadChauffeurs(),
      _loadCartes(),
      _loadAffectations(),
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

  Future<void> _loadChauffeurs() async {
    try {
      final chauffeurs = await ChauffeurApiService.getAllChauffeurs();
      setState(() {
        _chauffeurs = chauffeurs.where((c) => c.statut == 'Actif').toList();
      });
    } catch (e) {
      print('Erreur chargement chauffeurs: $e');
    }
  }

  Future<void> _loadCartes() async {
    try {
      final cartes = await CarteCarburantApiService.getAllCartes();
      setState(() {
        _cartes = cartes.where((c) => c.soldeCarte > 0).toList();
      });
    } catch (e) {
      print('Erreur chargement cartes: $e');
    }
  }

  Future<void> _loadAffectations() async {
    try {
      final affectations = await AffectationCompleteApiService.getAllAffectations();
      setState(() {
        _records = affectations;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      _snack('Erreur lors du chargement: $e', Colors.red);
    }
  }

  Future<void> _submit() async {
    if (_selectedChauffeurMatricule == null) {
      _snack('Veuillez sélectionner un chauffeur', Colors.orange);
      return;
    }
    if (_selectedVehiculeImmatriculation == null) {
      _snack('Veuillez sélectionner un véhicule', Colors.orange);
      return;
    }
    if (_dateDebut == null) {
      _snack('Veuillez sélectionner une date de début', Colors.orange);
      return;
    }
    if (_kilometrageDepartController.text.trim().isEmpty) {
      _snack('Veuillez saisir le kilométrage de départ', Colors.orange);
      return;
    }

    try {
      final dto = CreateAffectationCompleteDto(
        chauffeurMatricule: _selectedChauffeurMatricule!,
        vehiculeImmatriculation: _selectedVehiculeImmatriculation!,
        carteNumero: _selectedCarteNumero,
        dateDebut: _dateDebut!,
        dateFin: _dateFin,
        kilometrageDepart: int.parse(_kilometrageDepartController.text.trim()),
        observations: _observationsController.text.trim().isEmpty ? null : _observationsController.text.trim(),
      );

      if (_editingId != null) {
        final updateDto = UpdateAffectationCompleteDto(
          dateFin: _dateFin,
          observations: _observationsController.text.trim(),
        );
        await AffectationCompleteApiService.updateAffectation(_editingId!, updateDto);
        _snack('Affectation modifiée avec succès', Colors.green);
      } else {
        await AffectationCompleteApiService.createAffectation(dto);
        _snack('Affectation créée avec succès', Colors.green);
      }
      _resetForm();
      await _loadAffectations();
    } catch (e) {
      _snack('Erreur: $e', Colors.red);
    }
  }

  Future<void> _terminerAffectation(AffectationCompleteDto affectation) async {
    final dateFin = DateTime.now();
    
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Terminer l\'affectation'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('Date de fin'),
              subtitle: Text(_formatDate(dateFin)),
              trailing: IconButton(
                icon: const Icon(Icons.calendar_today),
                onPressed: () => _pickDate((d) {}),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Annuler')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Terminer')),
        ],
      ),
    );

    if (result == true) {
      try {
        final dto = TerminerAffectationCompleteDto(
          dateFin: dateFin,
        );
        await AffectationCompleteApiService.terminerAffectation(affectation.id, dto);
        _snack('Affectation terminée avec succès', Colors.green);
        await _loadAffectations();
      } catch (e) {
        _snack('Erreur: $e', Colors.red);
      }
    }
  }

  Future<void> _deleteSelected() async {
    if (_selectedIds.isEmpty) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirmer la suppression'),
        content: Text('Supprimer ${_selectedIds.length} affectation(s) ?'),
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
      for (final id in _selectedIds) {
        await AffectationCompleteApiService.deleteAffectation(id);
      }
      setState(() => _selectedIds.clear());
      await _loadAffectations();
      _snack('${_selectedIds.length} affectation(s) supprimée(s)', Colors.green);
    } catch (e) {
      setState(() => _isLoading = false);
      _snack('Erreur: $e', Colors.red);
    }
  }

  void _resetForm() {
    setState(() {
      _editingId = null;
      _selectedIds.clear();
      _showForm = false;
      _selectedChauffeurMatricule = null;
      _selectedVehiculeImmatriculation = null;
      _selectedCarteNumero = null;
      _dateDebut = null;
      _dateFin = null;
      _kilometrageDepartController.clear();
      _dateDebutController.clear();
      _dateFinController.clear();
      _observationsController.clear();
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
          constraints: const BoxConstraints(maxWidth: 1400),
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
                const Icon(Icons.swap_horiz, color: Colors.white, size: 28),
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
                label: Text(_showForm ? 'Fermer le formulaire' : 'Nouvelle affectation'),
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
      Text('Affectations',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700, color: Colors.white)),
      const SizedBox(height: 4),
      Text('Gestion des affectations (Chauffeur - Véhicule - Carte carburant)',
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
            : (_showForm ? 'Fermer le formulaire' : 'Nouvelle affectation')),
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

    const gap = SizedBox(height: 12);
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
            Row(
              children: [
                Expanded(
                  child: field('Chauffeur *', DropdownButtonFormField<String>(
                    value: _selectedChauffeurMatricule,
                    decoration: _fieldDeco(),
                    isExpanded: true,
                    items: [
                      const DropdownMenuItem(value: null, child: Text('Sélectionner un chauffeur')),
                      ..._chauffeurs.map((c) => DropdownMenuItem(
                        value: c.matricule,
                        child: Text('${c.prenom} ${c.nom} (${c.matricule})'),
                      )),
                    ],
                    onChanged: (v) => setState(() => _selectedChauffeurMatricule = v),
                  )),
                ),
                colGap,
                Expanded(
                  child: field('Véhicule *', DropdownButtonFormField<String>(
                    value: _selectedVehiculeImmatriculation,
                    decoration: _fieldDeco(),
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
                ),
              ],
            ),
            gap,
            Row(
              children: [
                Expanded(
                  child: field('Carte carburant', DropdownButtonFormField<String>(
                    value: _selectedCarteNumero,
                    decoration: _fieldDeco(),
                    isExpanded: true,
                    items: [
                      const DropdownMenuItem(value: null, child: Text('Aucune carte')),
                      ..._cartes.map((c) => DropdownMenuItem(
                        value: c.numeroCarte,
                        child: Text('${c.numeroCarte} - ${c.intitule} (${c.soldeCarte.toStringAsFixed(0)} TND)'),
                      )),
                    ],
                    onChanged: (v) => setState(() => _selectedCarteNumero = v),
                  )),
                ),
                colGap,
                Expanded(
                  child: field('Kilométrage départ *', TextFormField(
                    controller: _kilometrageDepartController,
                    keyboardType: TextInputType.number,
                    decoration: _fieldDeco(),
                  )),
                ),
              ],
            ),
            gap,
            Row(
              children: [
                Expanded(
                  child: field('Date début *', InkWell(
                    onTap: () => _pickDate((d) {
                      _dateDebut = d;
                      _dateDebutController.text = _formatDate(d);
                    }),
                    child: IgnorePointer(
                      child: TextFormField(
                        controller: _dateDebutController,
                        decoration: _fieldDeco(suffix: const Icon(Icons.calendar_today)),
                      ),
                    ),
                  )),
                ),
                colGap,
                Expanded(
                  child: field('Date fin', InkWell(
                    onTap: () => _pickDate((d) {
                      _dateFin = d;
                      _dateFinController.text = _formatDate(d);
                    }),
                    child: IgnorePointer(
                      child: TextFormField(
                        controller: _dateFinController,
                        decoration: _fieldDeco(suffix: const Icon(Icons.calendar_today)),
                      ),
                    ),
                  )),
                ),
              ],
            ),
            gap,
            field('Observations', TextFormField(
              controller: _observationsController,
              maxLines: 3,
              decoration: _fieldDeco(),
            )),
            const SizedBox(height: 20),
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
                  ),
                  const SizedBox(width: 12),
                ],
                FilledButton.icon(
                  onPressed: _submit,
                  icon: Icon(_editingId != null ? Icons.save_outlined : Icons.check_circle_outline),
                  label: Text(_editingId != null ? 'Modifier' : 'Créer'),
                ),
              ],
            ),
          ],
        ),
      ),
    );

    return formContent();
  }

  Widget _buildTable() {
    return GradientTableCard(
      title: 'Liste des affectations',
      minTableWidth: 900,
      horizontalScrollController: _tableScrollController,
      showHorizontalScrollbar: true,
      leadingHeader: _selectAllCheckbox(),
      trailingActions: _tableActions(),
      columnFilters: _columnFilterWidgets(),
      columns: const [
        TableColumnDefinition(label: 'Chauffeur', width: 160),
        TableColumnDefinition(label: 'Véhicule', width: 140),
        TableColumnDefinition(label: 'Carte carburant', width: 140),
        TableColumnDefinition(label: 'Date début', width: 110),
        TableColumnDefinition(label: 'Date fin', width: 110),
        TableColumnDefinition(label: 'Km départ', width: 90),
      ],
      rows: _isLoading
          ? []
          : _paginated.map<Widget>((r) => _RowWidget(
                record: r,
                isSelected: _selectedIds.contains(r.id),
                onSelected: (v) => _selectRow(r.id, v),
                onTerminer: () => _terminerAffectation(r),
              )).toList(),
      emptyPlaceholder: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _emptyState(),
    );
  }

  Widget _buildPagination() {
    final _ = _paginated;
    if (_totalCount == 0) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('Total: $_totalCount affectation(s)',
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

  List<Widget> _tableActions() {
    final hasSelection = _selectedIds.isNotEmpty;
    return [
      if (hasSelection) ...[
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
      _filterField('chauffeur'),
      _filterField('vehicule'),
      _filterField('carte'),
      _filterField('dateDebut'),
      const SizedBox.shrink(),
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

  Widget _emptyState() => Padding(
    padding: const EdgeInsets.symmetric(vertical: 40),
    child: Column(children: [
      Icon(Icons.swap_horiz, size: 48, color: Colors.grey[400]),
      const SizedBox(height: 12),
      Text('Aucune affectation trouvée',
          style: TextStyle(fontSize: 16, color: Colors.grey[600],
              fontWeight: FontWeight.w500)),
      const SizedBox(height: 6),
      Text('Créez une nouvelle affectation pour commencer',
          style: TextStyle(color: Colors.grey[400])),
    ]),
  );

  Widget _buildMobileLayout() {
    return RefreshIndicator(
      onRefresh: _loadAffectations,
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
                            Text('${r.chauffeurPrenom} ${r.chauffeurNom}',
                                style: Theme.of(ctx).textTheme.titleMedium!
                                    .copyWith(fontWeight: FontWeight.bold,
                                        color: _secondaryColor)),
                            const SizedBox(height: 4),
                            Text(r.vehiculeImmatriculation,
                                style: Theme.of(ctx).textTheme.bodySmall!
                                    .copyWith(color: Colors.grey[600])),
                          ],
                        )),
                      ]),
                    ),
                    expandedTitle: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(children: [
                        Expanded(child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${r.chauffeurPrenom} ${r.chauffeurNom}',
                                style: Theme.of(ctx).textTheme.titleMedium!
                                    .copyWith(fontWeight: FontWeight.bold,
                                        color: Colors.white)),
                            const SizedBox(height: 4),
                            Text(r.vehiculeImmatriculation,
                                style: Theme.of(ctx).textTheme.bodySmall!
                                    .copyWith(color: Colors.white70)),
                          ],
                        )),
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
                          _detailRow('Chauffeur', '${r.chauffeurPrenom} ${r.chauffeurNom} (${r.chauffeurMatricule})'),
                          _detailRow('Véhicule', '${r.vehiculeImmatriculation} - ${r.vehiculeLibelle}'),
                          _detailRow('Carte carburant', r.carteNumero ?? 'Aucune'),
                          _detailRow('Date début', _formatDate(r.dateDebut)),
                          _detailRow('Date fin', _formatDateOptional(r.dateFin)),
                          _detailRow('Kilométrage départ', r.kilometrageDepart.toString()),
                          const SizedBox(height: 12),
                          Row(mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.check_circle_outline,
                                      color: Colors.green),
                                  onPressed: () => _terminerAffectation(r),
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
        SizedBox(width: 120,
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
      _filterField('chauffeur'),
      const SizedBox(height: 12),
      _filterField('vehicule'),
      const SizedBox(height: 12),
      _filterField('carte'),
      const SizedBox(height: 12),
      _filterField('dateDebut'),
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
                    _editingId != null ? 'Modifier Affectation' : 'Nouvelle Affectation',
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

// ─── Row widget ────────────────────────────────────────────────────────────────
class _RowWidget extends StatelessWidget {
  const _RowWidget({
    required this.record,
    required this.isSelected,
    required this.onSelected,
    required this.onTerminer,
  });

  final AffectationCompleteDto record;
  final bool isSelected;
  final ValueChanged<bool> onSelected;
  final VoidCallback onTerminer;

  String _formatDate(DateTime d) {
    return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
  }

  String _formatDateOptional(DateTime? d) {
    if (d == null) return 'En cours';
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
        _cell(160, '${record.chauffeurPrenom} ${record.chauffeurNom}',
            style: const TextStyle(fontWeight: FontWeight.w600, color: _secondaryColor)),
        _cell(140, record.vehiculeImmatriculation),
        _cell(140, record.carteNumero ?? 'Aucune'),
        _cell(110, _formatDate(record.dateDebut)),
        _cell(110, _formatDateOptional(record.dateFin)),
        _cell(90, record.kilometrageDepart.toString(), alignRight: true),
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
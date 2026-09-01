import 'package:flutter/material.dart';
import 'package:First_Parc_Web/src/core/constants/constants.dart';
import 'package:First_Parc_Web/src/core/services/mission_api_service.dart';
import 'package:First_Parc_Web/src/core/services/chauffeur_api_service.dart';
import 'package:First_Parc_Web/src/core/services/affectation_api_service.dart';
import 'package:First_Parc_Web/src/shared/widgets/gradient_table_card.dart';

const Color _primaryColor = Color(0xFF1565C0);
const Color _secondaryColor = Color(0xFF0D47A1);
const Color _accentColor = Color(0xFF2196F3);
const Color _textColor = Color(0xFF212121);
const Color _subtextColor = Color(0xFF757575);

// Classe pour combiner chauffeur et son affectation active
class ChauffeurWithAffectation {
  final ChauffeurDto chauffeur;
  final AffectationCompleteDto? affectationActive;

  ChauffeurWithAffectation({
    required this.chauffeur,
    this.affectationActive,
  });

  String get displayName {
    if (affectationActive != null) {
      return '${chauffeur.prenom} ${chauffeur.nom} (${affectationActive!.vehiculeImmatriculation})';
    }
    return '${chauffeur.prenom} ${chauffeur.nom} (Sans véhicule)';
  }

  bool get hasVehicule => affectationActive != null;
  
  String get matricule => chauffeur.matricule;
}

class MissionPage extends StatefulWidget {
  const MissionPage({super.key});

  @override
  State<MissionPage> createState() => _MissionPageState();
}

class _MissionPageState extends State<MissionPage> {
  // ── state ──────────────────────────────────────────────────────────────────
  final ScrollController _tableScrollController = ScrollController();
  final Set<int> _selectedIds = {};
  bool _showForm = false;
  bool _showFilters = false;
  bool _isLoading = true;
  int? _editingId;

  // ── form controllers ───────────────────────────────────────────────────────
  final _pointDepartController = TextEditingController();
  final _pointArriveeController = TextEditingController();
  final _dateMissionController = TextEditingController();
  final _kilometrageDepartController = TextEditingController();
  final _observationsController = TextEditingController();

  // ── dropdown values ────────────────────────────────────────────────────────
  String? _selectedChauffeurMatricule;
  DateTime? _dateMission;

  // ── column filters ─────────────────────────────────────────────────────────
  final Map<String, String> _columnFilters = {
    'numero': '',
    'chauffeur': '',
    'vehicule': '',
    'depart': '',
    'arrivee': '',
    'statut': '',
  };
  late final Map<String, TextEditingController> _filterControllers;

  // ── data ───────────────────────────────────────────────────────────────────
  List<MissionDto> _missions = [];
  List<ChauffeurWithAffectation> _chauffeursDisponibles = [];
  bool _isLoadingChauffeurs = false;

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
  List<MissionDto> get _filtered {
    return _missions.where((r) =>
      _match('numero', r.numeroMission) &&
      _match('chauffeur', '${r.chauffeurPrenom} ${r.chauffeurNom}') &&
      _match('vehicule', r.vehiculeImmatriculation) &&
      _match('depart', r.pointDepart) &&
      _match('arrivee', r.pointArrivee) 
    ).toList();
  }

  List<MissionDto> get _paginated {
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
    _pointDepartController.dispose();
    _pointArriveeController.dispose();
    _dateMissionController.dispose();
    _kilometrageDepartController.dispose();
    _observationsController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    await Future.wait([
      _loadChauffeursWithAffectation(),
      _loadMissions(),
    ]);
    setState(() => _isLoading = false);
  }

  Future<void> _loadChauffeursWithAffectation() async {
    try {
      setState(() => _isLoadingChauffeurs = true);
      
      final chauffeurs = await ChauffeurApiService.getAllChauffeurs();
      final chauffeursActifs = chauffeurs.where((c) => c.statut == 'Actif').toList();
      
      final affectations = await AffectationCompleteApiService.getAllAffectations();
      final affectationsActives = affectations.where((a) => 
        a.dateFin == null || a.dateFin!.isAfter(DateTime.now())
      ).toList();
      
      final affectationByChauffeur = <String, AffectationCompleteDto>{};
      for (var a in affectationsActives) {
        affectationByChauffeur[a.chauffeurMatricule] = a;
      }
      
      final allChauffeurs = chauffeursActifs.map((c) => ChauffeurWithAffectation(
        chauffeur: c,
        affectationActive: affectationByChauffeur[c.matricule],
      )).toList();
      
      setState(() {
        _chauffeursDisponibles = allChauffeurs.where((c) => c.hasVehicule).toList();
        _isLoadingChauffeurs = false;
      });
    } catch (e) {
      print('Erreur chargement chauffeurs: $e');
      setState(() => _isLoadingChauffeurs = false);
      _snack('Erreur chargement chauffeurs: $e', Colors.red);
    }
  }

  Future<void> _loadMissions() async {
    try {
      final missions = await MissionApiService.getAllMissions();
      setState(() {
        _missions = missions;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      _snack('Erreur lors du chargement: $e', Colors.red);
    }
  }

  Future<void> _loadForEdit(int id) async {
    try {
      final mission = _missions.firstWhere((m) => m.id == id);
      
      _pointDepartController.text = mission.pointDepart;
      _pointArriveeController.text = mission.pointArrivee;
      _dateMissionController.text = _fmtDate(mission.dateMission);
      _kilometrageDepartController.text = mission.kilometrageDepart.toString();
      _observationsController.text = mission.observations ?? '';
      
      setState(() {
        _selectedChauffeurMatricule = mission.chauffeurMatricule;
        _dateMission = mission.dateMission;
        _editingId = id;
        _showForm = true;
      });
    } catch (e) {
      _snack('Erreur lors du chargement: $e', Colors.red);
    }
  }

  Future<void> _submit() async {
    if (_selectedChauffeurMatricule == null) {
      _snack('Veuillez sélectionner un chauffeur', Colors.orange);
      return;
    }
    
    if (_pointDepartController.text.trim().isEmpty) {
      _snack('Le point de départ est obligatoire', Colors.orange);
      return;
    }
    
    if (_pointArriveeController.text.trim().isEmpty) {
      _snack("Le point d'arrivée est obligatoire", Colors.orange);
      return;
    }
    
    if (_dateMission == null) {
      _snack('La date de mission est obligatoire', Colors.orange);
      return;
    }
    
    if (_kilometrageDepartController.text.trim().isEmpty) {
      _snack('Le kilométrage de départ est obligatoire', Colors.orange);
      return;
    }
    
    try {
      final dto = CreateMissionDto(
        chauffeurMatricule: _selectedChauffeurMatricule!,
        pointDepart: _pointDepartController.text.trim(),
        pointDepartLat: 0,
        pointDepartLng: 0,
        pointArrivee: _pointArriveeController.text.trim(),
        pointArriveeLat: 0,
        pointArriveeLng: 0,
        distanceKm: 0,
        dureeMinutes: 0,
        dateMission: _dateMission!,
        kilometrageDepart: int.parse(_kilometrageDepartController.text.trim()),
        observations: _observationsController.text.trim().isEmpty ? null : _observationsController.text.trim(),
      );

      if (_editingId != null) {
        await MissionApiService.updateStatut(_editingId!, 'Planifiée');
        _snack('Mission modifiée avec succès', Colors.green);
      } else {
        await MissionApiService.createMission(dto);
        _snack('Mission créée avec succès', Colors.green);
      }
      _resetForm();
      await _loadMissions();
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
        content: Text('Supprimer ${_selectedIds.length} mission(s) ?'),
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
      final idsToDelete = List<int>.from(_selectedIds);
      for (final id in idsToDelete) {
        await MissionApiService.deleteMission(id);
      }
      setState(() => _selectedIds.clear());
      await _loadMissions();
      _snack('${idsToDelete.length} mission(s) supprimée(s)', Colors.green);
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
      _selectedChauffeurMatricule = null;
      _dateMission = null;
      _pointDepartController.clear();
      _pointArriveeController.clear();
      _dateMissionController.clear();
      _kilometrageDepartController.clear();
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
                const Icon(Icons.directions_car, color: Colors.white, size: 28),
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
                label: Text(_showForm ? 'Fermer le formulaire' : 'Nouvelle mission'),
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
      Text('Missions',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700, color: Colors.white)),
      const SizedBox(height: 4),
      Text('Gestion des missions',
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
            : (_showForm ? 'Fermer le formulaire' : 'Nouvelle mission')),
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

  // ── Formulaire principal ────────────────────────────────────────────────────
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

    Widget formContent() {
      return Container(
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
              // Ligne 1: Chauffeur
              field('Chauffeur *', _isLoadingChauffeurs
                  ? const Center(child: CircularProgressIndicator())
                  : DropdownButtonFormField<String>(
                      value: _selectedChauffeurMatricule,
                      decoration: _fieldDeco(),
                      isExpanded: true,
                      items: [
                        const DropdownMenuItem(value: null, child: Text('Sélectionner un chauffeur')),
                        ..._chauffeursDisponibles.map((c) => DropdownMenuItem(
                          value: c.matricule,
                          child: Text(c.displayName),
                        )),
                      ],
                      onChanged: (v) => setState(() => _selectedChauffeurMatricule = v),
                    )),
              gap,
              
              // Ligne 2: Point départ et Point arrivée
              Row(children: [
                Expanded(child: field('Point de départ *', TextFormField(
                  controller: _pointDepartController,
                  decoration: _fieldDeco(),
                ))),
                colGap,
                Expanded(child: field("Point d'arrivée *", TextFormField(
                  controller: _pointArriveeController,
                  decoration: _fieldDeco(),
                ))),
              ]),
              gap,
              
              // Ligne 3: Date mission et Km départ
              Row(children: [
                Expanded(child: field('Date mission *', InkWell(
                  onTap: () => _pickDate((d) {
                    _dateMission = d;
                    _dateMissionController.text = _fmtDate(d);
                  }),
                  child: IgnorePointer(
                    child: TextFormField(
                      controller: _dateMissionController,
                      decoration: _fieldDeco(suffix: const Icon(Icons.calendar_today)),
                    ),
                  ),
                ))),
                colGap,
                Expanded(child: field('Km départ *', TextFormField(
                  controller: _kilometrageDepartController,
                  keyboardType: TextInputType.number,
                  decoration: _fieldDeco(),
                ))),
              ]),
              gap,
              
              // Ligne 4: Observations
              field('Observations', TextFormField(
                controller: _observationsController,
                maxLines: 3,
                decoration: _fieldDeco(),
              )),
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
                    label: Text(_editingId != null ? 'Modifier' : 'Créer'),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    }

    return formContent();
  }

  // ── Table ──────────────────────────────────────────────────────────────────
  Widget _buildTable() {
    return GradientTableCard(
      title: 'Liste des missions',
      minTableWidth: 1000,
      horizontalScrollController: _tableScrollController,
      showHorizontalScrollbar: true,
      leadingHeader: _selectAllCheckbox(),
      trailingActions: _tableActions(),
      columnFilters: _buildColumnFilters(),
      columns: const [
        TableColumnDefinition(label: 'N° Mission', width: 120),
        TableColumnDefinition(label: 'Chauffeur', width: 180),
        TableColumnDefinition(label: 'Véhicule', width: 120),
        TableColumnDefinition(label: 'Départ', width: 200),
        TableColumnDefinition(label: 'Arrivée', width: 200),
        TableColumnDefinition(label: 'Km Départ', width: 100),
        TableColumnDefinition(label: 'Statut', width: 120),
      ],
      rows: _isLoading
          ? []
          : _paginated.map<Widget>((mission) => _RowWidget(
                mission: mission,
                isSelected: _selectedIds.contains(mission.id),
                onSelected: (v) => _selectRow(mission.id, v),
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
          Text('Total: $_totalCount mission(s)',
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
            _snack('Sélectionnez une seule mission à modifier', Colors.orange);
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

  List<Widget> _buildColumnFilters() {
    return [
      _filterField('numero'),
      _filterField('chauffeur'),
      _filterField('vehicule'),
      _filterField('depart'),
      _filterField('arrivee'),
      _filterField('statut'),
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
      Icon(Icons.directions_car, size: 48, color: Colors.grey[400]),
      const SizedBox(height: 12),
      Text('Aucune mission trouvée',
          style: TextStyle(fontSize: 16, color: Colors.grey[600],
              fontWeight: FontWeight.w500)),
      const SizedBox(height: 6),
      Text('Créez une nouvelle mission pour commencer',
          style: TextStyle(color: Colors.grey[400])),
    ]),
  );

  // ── Mobile layout ──────────────────────────────────────────────────────────
  Widget _buildMobileLayout() {
    return RefreshIndicator(
      onRefresh: _loadMissions,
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
                final mission = _filtered[i];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  elevation: 2,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                mission.numeroMission,
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                            ),
                          ],
                        ),
                        const Divider(),
                        _buildDetailRow('Chauffeur', '${mission.chauffeurPrenom} ${mission.chauffeurNom}'),
                        _buildDetailRow('Véhicule', mission.vehiculeImmatriculation),
                        _buildDetailRow('Départ', mission.pointDepart),
                        _buildDetailRow('Arrivée', mission.pointArrivee),
                        _buildDetailRow('Km départ', mission.kilometrageDepart.toString()),
                        _buildDetailRow('Date', _fmtDate(mission.dateMission)),
                        if (mission.observations != null && mission.observations!.isNotEmpty)
                          _buildDetailRow('Observations', mission.observations!),
                      ],
                    ),
                  ),
                );
              }, childCount: _filtered.length),
            ),
          ),
      ]),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text('$label :', style: const TextStyle(fontWeight: FontWeight.w500, color: _subtextColor)),
          ),
          Expanded(child: Text(value)),
        ],
      ),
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
      _filterField('numero'),
      const SizedBox(height: 12),
      _filterField('chauffeur'),
      const SizedBox(height: 12),
      _filterField('vehicule'),
      const SizedBox(height: 12),
      _filterField('depart'),
      const SizedBox(height: 12),
      _filterField('arrivee'),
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
                    _editingId != null ? 'Modifier Mission' : 'Nouvelle Mission',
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

// ─── Row widget ──────────────────────────────────────────────────────────────
class _RowWidget extends StatelessWidget {
  const _RowWidget({
    required this.mission,
    required this.isSelected,
    required this.onSelected,
  });

  final MissionDto mission;
  final bool isSelected;
  final ValueChanged<bool> onSelected;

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
  Color _getStatutColor(String statut) {
    switch (statut) {
      case 'Planifiée': return Colors.green;
      case 'En cours': return Colors.orange;
      case 'Terminée': return Colors.red;
      default: return Colors.grey;
    }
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
        _cell(120, mission.numeroMission,
            style: const TextStyle(fontWeight: FontWeight.w600, color: _secondaryColor)),
        _cell(180, '${mission.chauffeurPrenom} ${mission.chauffeurNom}'),
        _cell(120, mission.vehiculeImmatriculation,
            style: const TextStyle(fontWeight: FontWeight.w500)),
        _cell(200, mission.pointDepart),
        _cell(200, mission.pointArrivee),
        _cell(100, mission.kilometrageDepart.toString(), alignRight: true),
        Padding(
          padding: const EdgeInsets.only(right: 20),
          child: SizedBox(
            width: 120,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: _getStatutColor(mission.statut ?? 'Planifiée').withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                mission.statut ?? 'Planifiée',
                style: TextStyle(
                  color: _getStatutColor(mission.statut ?? 'Planifiée'),
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      ]),
    );
  }
}
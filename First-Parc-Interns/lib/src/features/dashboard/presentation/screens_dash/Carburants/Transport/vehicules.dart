import 'package:flutter/material.dart';
import 'package:First_Parc_Web/src/core/constants/constants.dart';
import 'package:First_Parc_Web/src/core/services/vehicule_api_service.dart';
import 'package:First_Parc_Web/src/core/services/type_vehicule_api_service.dart';
import 'package:First_Parc_Web/src/core/services/type_carburant_api_service.dart';
import 'package:First_Parc_Web/src/shared/widgets/gradient_table_card.dart';
import 'package:First_Parc_Web/src/shared/widgets/toggle_list.dart';

const Color _primaryColor = Color(0xFF1565C0);
const Color _secondaryColor = Color(0xFF0D47A1);
const Color _accentColor = Color(0xFF2196F3);
const Color _textColor = Color(0xFF212121);
const Color _subtextColor = Color(0xFF757575);

const List<String> _statuts = [
  'En service',
  'En réparation',
  'En panne',
  'En attente',
  'Hors service',
];

class VehiculesPage extends StatefulWidget {
  const VehiculesPage({super.key});

  @override
  State<VehiculesPage> createState() => _VehiculesPageState();
}

class _VehiculesPageState extends State<VehiculesPage>
    with TickerProviderStateMixin {
  // ── state ──────────────────────────────────────────────────────────────────
  final ScrollController _tableScrollController = ScrollController();
  final Set<String> _selectedImmatriculations = {};
  bool _showForm = false;
  bool _showFilters = false;
  bool _isLoading = true;
  String? _editingImmatriculation;

  // ── form controllers ───────────────────────────────────────────────────────
  final _immatriculationController = TextEditingController();
  final _numeroCarteGriseController = TextEditingController();
  final _modeleController = TextEditingController();  // Marque → Modèle
  final _typeVehiculeController = TextEditingController();
  final _typeCarburantController = TextEditingController();
  final _dateAchatController = TextEditingController();
  final _kilometrageActuelController = TextEditingController();
  final _consommationMoyenneController = TextEditingController();
  final _assuranceController = TextEditingController();
  final _observationsController = TextEditingController();

  // ── dropdown values ────────────────────────────────────────────────────────
  String? _selectedStatut;
  String? _selectedTypeVehicule;
  String? _selectedTypeCarburant;
  List<String> _typesVehiculeList = [];
  List<String> _typesCarburantList = [];
  DateTime? _dateAchat;

  // ── column filters ─────────────────────────────────────────────────────────
  final Map<String, String> _columnFilters = {
    'immatriculation': '',
    'modele': '',
    'type': '',
    'carburant': '',
    'statut': '',
  };
  late final Map<String, TextEditingController> _filterControllers;

  // ── data ───────────────────────────────────────────────────────────────────
  List<_VehiculeRecord> _records = [];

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
    floatingLabelBehavior: FloatingLabelBehavior.auto,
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
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null) onPick(picked);
  }

  // ── load types ─────────────────────────────────────────────────────────────
  Future<void> _loadTypesVehicule() async {
    try {
      final types = await TypeVehiculeApiService.getTypesVehicule();
      setState(() {
        _typesVehiculeList = types.map((t) => t.designation).toList();
      });
    } catch (e) {
      print('Erreur chargement types véhicule: $e');
      _typesVehiculeList = [];
    }
  }

  Future<void> _loadTypesCarburant() async {
    try {
      final types = await TypeCarburantApiService.getTypesCarburant();
      setState(() {
        _typesCarburantList = types.map((t) => t.type).toList();
      });
    } catch (e) {
      print('Erreur chargement types carburant: $e');
      _typesCarburantList = [];
    }
  }

  // ── derived lists ──────────────────────────────────────────────────────────
  List<_VehiculeRecord> get _filtered {
    return _records.where((r) =>
      _match('immatriculation', r.immatriculation) &&
      _match('modele', r.modele) &&
      _match('type', r.type) &&
      _match('carburant', r.carburant) &&
      _match('statut', r.statut),
    ).toList();
  }

  List<_VehiculeRecord> get _paginated {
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
    _loadTypesVehicule();
    _loadTypesCarburant();
    _loadVehicules();
  }

  @override
  void dispose() {
    _tableScrollController.dispose();
    for (final c in _filterControllers.values) c.dispose();
    _immatriculationController.dispose();
    _numeroCarteGriseController.dispose();
    _modeleController.dispose();
    _typeVehiculeController.dispose();
    _typeCarburantController.dispose();
    _dateAchatController.dispose();
    _kilometrageActuelController.dispose();
    _consommationMoyenneController.dispose();
    _assuranceController.dispose();
    _observationsController.dispose();
    super.dispose();
  }

  // ── API calls ──────────────────────────────────────────────────────────────
  Future<void> _loadVehicules() async {
    setState(() => _isLoading = true);
    try {
      final list = await VehiculeApiService.getVehicules();
      setState(() {
        _records = list.map((dto) => _VehiculeRecord(
          immatriculation: dto.immatriculation,
          modele: dto.marqueVehicule ?? '',
          type: dto.typeVehicule ?? '',
          carburant: dto.typeCarburant ?? '',
          statut: dto.statut ?? '',
          dateAchat: dto.dateAchat,
          kilometrageActuel: dto.kilometrageActuel,
          consommationMoyenne: dto.consommationMoyenne,
        )).toList();
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      _snack('Erreur lors du chargement des véhicules: $e', Colors.red);
    }
  }

  Future<void> _loadForEdit(String immatriculation) async {
    try {
      final dto = await VehiculeApiService.getVehiculeByImmatriculation(immatriculation);
      if (dto == null) throw Exception('Véhicule non trouvé');
      
      _immatriculationController.text = dto.immatriculation;
      _numeroCarteGriseController.text = dto.numeroCarteGrise ?? '';
      _modeleController.text = dto.marqueVehicule ?? '';
      _typeVehiculeController.text = dto.typeVehicule ?? '';
      _typeCarburantController.text = dto.typeCarburant ?? '';
      _dateAchatController.text = _fmtDate(dto.dateAchat);
      _kilometrageActuelController.text = dto.kilometrageActuel.toString();
      _consommationMoyenneController.text = dto.consommationMoyenne?.toString() ?? '';
      _assuranceController.text = dto.assurance ?? '';
      _observationsController.text = dto.observations ?? '';
      
      setState(() {
        _selectedStatut = dto.statut;
        _selectedTypeVehicule = dto.typeVehicule;
        _selectedTypeCarburant = dto.typeCarburant;
        _dateAchat = dto.dateAchat;
        _editingImmatriculation = immatriculation;
        _showForm = true;
      });
    } catch (e) {
      _snack('Erreur lors du chargement du véhicule: $e', Colors.red);
    }
  }

  Future<void> _submit() async {
    if (_immatriculationController.text.trim().isEmpty) {
      _snack('L\'immatriculation est obligatoire', Colors.orange);
      return;
    }
    
    if (_modeleController.text.trim().isEmpty) {
      _snack('Le modèle du véhicule est obligatoire', Colors.orange);
      return;
    }
    
    if (_typeVehiculeController.text.trim().isEmpty) {
      _snack('Le type du véhicule est obligatoire', Colors.orange);
      return;
    }
    
    if (_typeCarburantController.text.trim().isEmpty) {
      _snack('Le type de carburant est obligatoire', Colors.orange);
      return;
    }
    
    try {
      final dto = VehiculeDto(
        immatriculation: _immatriculationController.text.trim().toUpperCase(),
        numeroCarteGrise: _numeroCarteGriseController.text.trim().isEmpty 
            ? null 
            : _numeroCarteGriseController.text.trim(),
        marqueVehicule: _modeleController.text.trim().isEmpty 
            ? null 
            : _modeleController.text.trim(),
        typeVehicule: _typeVehiculeController.text.trim().isEmpty 
            ? null 
            : _typeVehiculeController.text.trim(),
        typeCarburant: _typeCarburantController.text.trim().isEmpty 
            ? null 
            : _typeCarburantController.text.trim(),
        dateAchat: _dateAchat ?? DateTime.now(),
        indexInitial: 0, // Supprimé
        kilometrageActuel: int.tryParse(_kilometrageActuelController.text.trim()) ?? 0,
        consommationMoyenne: double.tryParse(_consommationMoyenneController.text.trim()),
        assurance: _assuranceController.text.trim().isEmpty 
            ? null 
            : _assuranceController.text.trim(),
        statut: _selectedStatut,
        observations: _observationsController.text.trim().isEmpty 
            ? null 
            : _observationsController.text.trim(),
      );

      if (_editingImmatriculation != null) {
        await VehiculeApiService.updateVehicule(_editingImmatriculation!, dto);
        _snack('Véhicule modifié avec succès', Colors.green);
      } else {
        await VehiculeApiService.createVehicule(dto);
        _snack('Véhicule ajouté avec succès', Colors.green);
      }
      _resetForm();
      await _loadVehicules();
    } catch (e) {
      _snack(
        _editingImmatriculation != null
            ? 'Erreur lors de la modification: $e'
            : 'Erreur lors de la création: $e',
        Colors.red,
      );
    }
  }

  Future<void> _deleteSelected() async {
    if (_selectedImmatriculations.isEmpty) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirmer la suppression'),
        content: Text('Supprimer ${_selectedImmatriculations.length} véhicule(s) ?'),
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
      final list = List<String>.from(_selectedImmatriculations);
      for (final immat in list) await VehiculeApiService.deleteVehicule(immat);
      setState(() => _selectedImmatriculations.clear());
      await _loadVehicules();
      _snack('${list.length} véhicule(s) supprimé(s) avec succès', Colors.green);
    } catch (e) {
      setState(() => _isLoading = false);
      _snack('Erreur lors de la suppression: $e', Colors.red);
    }
  }

  void _resetForm() {
    setState(() {
      _editingImmatriculation = null;
      _selectedImmatriculations.clear();
      _showForm = false;
      _immatriculationController.clear();
      _numeroCarteGriseController.clear();
      _modeleController.clear();
      _typeVehiculeController.clear();
      _typeCarburantController.clear();
      _dateAchatController.clear();
      _kilometrageActuelController.clear();
      _consommationMoyenneController.clear();
      _assuranceController.clear();
      _observationsController.clear();
      _selectedStatut = null;
      _selectedTypeVehicule = null;
      _selectedTypeCarburant = null;
      _dateAchat = null;
    });
  }

  void _snack(String msg, Color color) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: color),
    );
  }

  void _selectRow(String immatriculation, bool selected) {
    setState(() {
      if (selected) _selectedImmatriculations.add(immatriculation);
      else _selectedImmatriculations.remove(immatriculation);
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
                label: Text(_showForm ? 'Fermer le formulaire' : 'Nouveau véhicule'),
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
      Text('Véhicules',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700, color: Colors.white)),
      const SizedBox(height: 4),
      Text('Gestion des véhicules',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.white.withOpacity(0.9))),
    ]);
  }

  Widget _mobileHeaderActions() {
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      FilledButton.icon(
        onPressed: _showMobileFormDialog,
        icon: Icon(_editingImmatriculation != null ? Icons.close : Icons.add_outlined),
        label: Text(_editingImmatriculation != null
            ? 'Annuler la modification'
            : (_showForm ? 'Fermer le formulaire' : 'Nouveau véhicule')),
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

  // ── Formulaire principal (style chauffeur - 4 colonnes) ─────────────────────
  Widget _buildForm() {
    final isMobile = MediaQuery.of(context).size.width < 1200;
    final sectionTitle = TextStyle(
        fontWeight: FontWeight.w600, color: _secondaryColor, fontSize: 13);

    Widget field(String label, Widget child) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label.isNotEmpty) ...[
          Text(label, style: sectionTitle.copyWith(letterSpacing: .2)),
          const SizedBox(height: 4),
        ],
        child,
      ],
    );

    const gap = SizedBox(height: 8);
    const colGap = SizedBox(width: 12);

    // Section Identification
    Widget identification() => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        field('', TextFormField(
          controller: _immatriculationController,
          readOnly: _editingImmatriculation != null,
          decoration: _fieldDeco(label: 'Immatriculation *').copyWith(
            filled: true,
            fillColor: _editingImmatriculation != null ? Colors.grey[100] : Colors.white,
          ),
        )),
        gap,
        field('', TextFormField(
          controller: _numeroCarteGriseController,
          decoration: _fieldDeco(label: 'Numéro carte grise'),
        )),
        gap,
        field('', TextFormField(
          controller: _modeleController,
          decoration: _fieldDeco(label: 'Modèle *'),
        )),
      ],
    );

    // Section Caractéristiques
    Widget caracteristiques() => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        field('', _typesVehiculeList.isEmpty
            ? TextFormField(
                controller: _typeVehiculeController,
                decoration: _fieldDeco(label: 'Type véhicule *'),
              )
            : DropdownButtonFormField<String>(
                value: _selectedTypeVehicule,
                decoration: _fieldDeco(label: 'Type véhicule *'),
                isExpanded: true,
                items: [
                  const DropdownMenuItem(value: null, child: Text('Sélectionner un type')),
                  ..._typesVehiculeList.map((t) => DropdownMenuItem(value: t, child: Text(t))),
                ],
                onChanged: (v) {
                  setState(() {
                    _selectedTypeVehicule = v;
                    _typeVehiculeController.text = v ?? '';
                  });
                },
              )),
        gap,
        field('', _typesCarburantList.isEmpty
            ? TextFormField(
                controller: _typeCarburantController,
                decoration: _fieldDeco(label: 'Type carburant *'),
              )
            : DropdownButtonFormField<String>(
                value: _selectedTypeCarburant,
                decoration: _fieldDeco(label: 'Type carburant *'),
                isExpanded: true,
                items: [
                  const DropdownMenuItem(value: null, child: Text('Sélectionner un carburant')),
                  ..._typesCarburantList.map((t) => DropdownMenuItem(value: t, child: Text(t))),
                ],
                onChanged: (v) {
                  setState(() {
                    _selectedTypeCarburant = v;
                    _typeCarburantController.text = v ?? '';
                  });
                },
              )),
      ],
    );

    // Section Kilométrage & Consommation
    Widget conso() => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        field('', InkWell(
          onTap: () => _pickDate((d) {
            _dateAchat = d;
            _dateAchatController.text = _fmtDate(d);
          }),
          child: IgnorePointer(
            child: TextFormField(
              controller: _dateAchatController,
              decoration: _fieldDeco(label: 'Date achat', suffix: const Icon(Icons.calendar_today)),
            ),
          ),
        )),
        gap,
        field('', TextFormField(
          controller: _kilometrageActuelController,
          keyboardType: TextInputType.number,
          decoration: _fieldDeco(label: 'Kilométrage actuel'),
        )),
        gap,
        field('', TextFormField(
          controller: _consommationMoyenneController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: _fieldDeco(label: 'Consommation moyenne (L/100km)', suffix: const Text(' L/100km')),
        )),
      ],
    );

    // Section Autres
    Widget autres() => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        field('', TextFormField(
          controller: _assuranceController,
          decoration: _fieldDeco(label: 'Assurance'),
        )),
        gap,
        field('', DropdownButtonFormField<String>(
          value: _selectedStatut,
          decoration: _fieldDeco(label: 'Statut'),
          items: [
            const DropdownMenuItem(value: null, child: Text('Sélectionner un statut')),
            ..._statuts.map((o) => DropdownMenuItem(value: o, child: Text(o))),
          ],
          onChanged: (v) => setState(() => _selectedStatut = v),
        )),
        gap,
        field('', TextFormField(
          controller: _observationsController,
          maxLines: 3,
          decoration: _fieldDeco(label: 'Observations'),
        )),
      ],
    );

    // ── Mobile (ExpansionTile) ────────────────────────────────────────────────
    if (isMobile) {
      final ls = TextStyle(fontWeight: FontWeight.w600,
          color: _secondaryColor, fontSize: 13);
      return Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: Column(children: [
          ExpansionTile(tilePadding: EdgeInsets.zero,
              title: Text('Identification', style: ls),
              initiallyExpanded: true,
              children: [identification()]),
          const SizedBox(height: 12),
          ExpansionTile(tilePadding: EdgeInsets.zero,
              title: Text('Caractéristiques', style: ls),
              children: [caracteristiques()]),
          const SizedBox(height: 12),
          ExpansionTile(tilePadding: EdgeInsets.zero,
              title: Text('Kilométrage & Consommation', style: ls),
              children: [conso()]),
          const SizedBox(height: 12),
          ExpansionTile(tilePadding: EdgeInsets.zero,
              title: Text('Autres', style: ls),
              children: [autres()]),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (_editingImmatriculation != null) ...[
                OutlinedButton.icon(
                  onPressed: () {
                    setState(() => _showForm = false);
                    _resetForm();
                    Navigator.of(context).pop();
                  },
                  icon: const Icon(Icons.cancel_outlined),
                  label: const Text('Annuler'),
                ),
                const SizedBox(width: 12),
              ],
              FilledButton.icon(
                onPressed: _submit,
                icon: Icon(_editingImmatriculation != null ? Icons.save_outlined : Icons.check_circle_outline),
                label: Text(_editingImmatriculation != null ? 'Modifier' : 'Valider'),
              ),
            ],
          ),
        ]),
      );
    }

    // ── Desktop (4 colonnes) ──────────────────────────────────────────────────
    return Container(
      padding: const EdgeInsets.all(10),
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
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Col 1 : Identification
                Expanded(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Identification', style: sectionTitle),
                    const SizedBox(height: 6),
                    identification(),
                  ],
                )),
                const SizedBox(width: 24),
                // Col 2 : Caractéristiques
                Expanded(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Caractéristiques', style: sectionTitle),
                    const SizedBox(height: 6),
                    caracteristiques(),
                  ],
                )),
                const SizedBox(width: 24),
                // Col 3 : Kilométrage & Consommation
                Expanded(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Kilométrage & Consommation', style: sectionTitle),
                    const SizedBox(height: 6),
                    conso(),
                  ],
                )),
                const SizedBox(width: 24),
                // Col 4 : Autres
                Expanded(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Autres', style: sectionTitle),
                    const SizedBox(height: 6),
                    autres(),
                  ],
                )),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (_editingImmatriculation != null) ...[
                  OutlinedButton.icon(
                    onPressed: () {
                      setState(() => _showForm = false);
                      _resetForm();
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
                  icon: Icon(_editingImmatriculation != null ? Icons.save_outlined : Icons.check_circle_outline),
                  label: Text(_editingImmatriculation != null ? 'Modifier' : 'Valider'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ── Table ──────────────────────────────────────────────────────────────────
  Widget _buildTable() {
    return GradientTableCard(
      title: 'Liste des véhicules',
      minTableWidth: 1000,
      horizontalScrollController: _tableScrollController,
      showHorizontalScrollbar: true,
      leadingHeader: _selectAllCheckbox(),
      trailingActions: _tableActions(),
      columnFilters: _columnFilterWidgets(),
      columns: const [
        TableColumnDefinition(label: 'Immatriculation', width: 130),
        TableColumnDefinition(label: 'Modèle', width: 150),
        TableColumnDefinition(label: 'Type', width: 120),
        TableColumnDefinition(label: 'Carburant', width: 100),
        TableColumnDefinition(label: 'Conso (L/100km)', width: 120),
        TableColumnDefinition(label: 'Statut', width: 120),
        TableColumnDefinition(label: 'Kilométrage', width: 110),
      ],
      rows: _isLoading
          ? []
          : _paginated.map<Widget>((r) => _RowWidget(
                record: r,
                isSelected: _selectedImmatriculations.contains(r.immatriculation),
                onSelected: (v) => _selectRow(r.immatriculation, v),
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
          Text('Total: $_totalCount véhicule(s)',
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
    final hasSelection = _selectedImmatriculations.isNotEmpty;
    return [
      if (hasSelection) ...[
        _actionBtn(Icons.edit_outlined, 'Modifier', () async {
          if (_selectedImmatriculations.length > 1) {
            _snack('Sélectionnez un seul véhicule à modifier', Colors.orange);
            return;
          }
          await _loadForEdit(_selectedImmatriculations.first);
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
    final selected = f.where((r) => _selectedImmatriculations.contains(r.immatriculation)).length;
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
            for (final r in f) _selectedImmatriculations.add(r.immatriculation);
          } else {
            for (final r in f) _selectedImmatriculations.remove(r.immatriculation);
          }
        });
      },
    );
  }

  List<Widget> _columnFilterWidgets() {
    return [
      _filterField('immatriculation'),
      _filterField('modele'),
      _filterField('type'),
      _filterField('carburant'),
      const SizedBox.shrink(),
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
      Text('Aucun véhicule trouvé',
          style: TextStyle(fontSize: 16, color: Colors.grey[600],
              fontWeight: FontWeight.w500)),
      const SizedBox(height: 6),
      Text('Ajoutez un nouveau véhicule pour commencer',
          style: TextStyle(color: Colors.grey[400])),
    ]),
  );

  // ── Mobile layout ──────────────────────────────────────────────────────────
  Widget _buildMobileLayout() {
    return RefreshIndicator(
      onRefresh: _loadVehicules,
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
                    key: ValueKey(r.immatriculation),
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
                            Text(r.immatriculation,
                                style: Theme.of(ctx).textTheme.titleMedium!
                                    .copyWith(fontWeight: FontWeight.bold,
                                        color: _secondaryColor)),
                            const SizedBox(height: 4),
                            Text('${r.modele} ${r.type}',
                                style: Theme.of(ctx).textTheme.bodySmall!
                                    .copyWith(color: Colors.grey[600])),
                          ],
                        )),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: _getStatutColor(r.statut).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(r.statut.isEmpty ? 'Non défini' : r.statut,
                              style: TextStyle(
                                  color: _getStatutColor(r.statut),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600)),
                        ),
                      ]),
                    ),
                    expandedTitle: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(children: [
                        Expanded(child: Row(children: [
                          Text(r.immatriculation,
                              style: Theme.of(ctx).textTheme.titleMedium!
                                  .copyWith(fontWeight: FontWeight.bold,
                                      color: Colors.white)),
                        ])),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: _getStatutColor(r.statut).withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(r.statut.isEmpty ? 'Non défini' : r.statut,
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600)),
                        ),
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
                          _detailRow('Modèle', r.modele),
                          _detailRow('Type', r.type),
                          _detailRow('Carburant', r.carburant),
                          _detailRow('Consommation', r.consommationMoyenne != null 
                              ? '${r.consommationMoyenne!.toStringAsFixed(1)} L/100km' 
                              : 'Non définie'),
                          _detailRow('Statut', r.statut),
                          _detailRow('Kilométrage actuel', r.kilometrageActuel.toString()),
                          const SizedBox(height: 12),
                          Row(mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit_outlined,
                                      color: Colors.blue),
                                  onPressed: () => _loadForEdit(r.immatriculation),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline,
                                      color: Colors.red),
                                  onPressed: () {
                                    setState(() {
                                      _selectedImmatriculations.clear();
                                      _selectedImmatriculations.add(r.immatriculation);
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

  Color _getStatutColor(String statut) {
    switch (statut) {
      case 'En service':
        return Colors.green;
      case 'En réparation':
        return Colors.orange;
      case 'En panne':
        return Colors.red;
      case 'En attente':
        return Colors.blue;
      case 'Hors service':
        return Colors.grey;
      default:
        return Colors.grey;
    }
  }

  Widget _detailRow(String label, String value) {
    if (value.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(width: 110,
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
      _filterField('immatriculation'),
      const SizedBox(height: 12),
      _filterField('modele'),
      const SizedBox(height: 12),
      _filterField('type'),
      const SizedBox(height: 12),
      _filterField('carburant'),
      const SizedBox(height: 12),
      _filterField('statut'),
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
                    _editingImmatriculation != null
                        ? 'Modifier Véhicule'
                        : 'Nouveau Véhicule',
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold),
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

// ─── Record ────────────────────────────────────────────────────────────────
class _VehiculeRecord {
  const _VehiculeRecord({
    required this.immatriculation,
    required this.modele,
    required this.type,
    required this.carburant,
    required this.statut,
    required this.dateAchat,
    required this.kilometrageActuel,
    required this.consommationMoyenne,
  });

  final String immatriculation;
  final String modele;
  final String type;
  final String carburant;
  final String statut;
  final DateTime dateAchat;
  final int kilometrageActuel;
  final double? consommationMoyenne;
}

// ─── Row widget ────────────────────────────────────────────────────────────
class _RowWidget extends StatelessWidget {
  const _RowWidget({
    required this.record,
    required this.isSelected,
    required this.onSelected,
  });

  final _VehiculeRecord record;
  final bool isSelected;
  final ValueChanged<bool> onSelected;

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
        _cell(130, record.immatriculation,
            style: const TextStyle(fontWeight: FontWeight.w600, color: _secondaryColor)),
        _cell(150, record.modele),
        _cell(120, record.type),
        _cell(100, record.carburant),
        _cell(120, record.consommationMoyenne != null 
            ? '${record.consommationMoyenne!.toStringAsFixed(1)}' 
            : '-',
            style: const TextStyle(color: Color(0xFF475467))),
        _cell(120, record.statut,
            style: TextStyle(color: _getStatutColor(record.statut), fontWeight: FontWeight.w500)),
        _cell(110, record.kilometrageActuel.toString(), alignRight: true),
      ]),
    );
  }

  Color _getStatutColor(String statut) {
    switch (statut) {
      case 'En service': return Colors.green;
      case 'En réparation': return Colors.orange;
      case 'En panne': return Colors.red;
      case 'En attente': return Colors.blue;
      case 'Hors service': return Colors.grey;
      default: return Colors.grey;
    }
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
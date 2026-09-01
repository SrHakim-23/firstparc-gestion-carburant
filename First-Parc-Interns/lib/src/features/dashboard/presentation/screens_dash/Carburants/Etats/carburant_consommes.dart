import 'package:flutter/material.dart';
import 'package:First_Parc_Web/src/core/constants/constants.dart';
import 'package:First_Parc_Web/src/core/services/consommation_api_service.dart';
import 'package:First_Parc_Web/src/core/services/vehicule_api_service.dart';
import 'package:First_Parc_Web/src/core/services/chauffeur_api_service.dart';
import 'package:First_Parc_Web/src/core/services/affectation_api_service.dart';
import 'package:First_Parc_Web/src/core/services/type_carburant_api_service.dart';
import 'package:First_Parc_Web/src/shared/widgets/gradient_table_card.dart';
import 'package:First_Parc_Web/src/shared/widgets/toggle_list.dart';

const Color _primaryColor = Color(0xFF1565C0);
const Color _secondaryColor = Color(0xFF0D47A1);
const Color _accentColor = Color(0xFF2196F3);
const Color _textColor = Color(0xFF212121);
const Color _subtextColor = Color(0xFF757575);

class CarburantConsommesPage extends StatefulWidget {
  const CarburantConsommesPage({super.key});

  @override
  State<CarburantConsommesPage> createState() => _CarburantConsommesPageState();
}

class _CarburantConsommesPageState extends State<CarburantConsommesPage>
    with TickerProviderStateMixin {
  // ── state ──────────────────────────────────────────────────────────────────
  final ScrollController _tableScrollController = ScrollController();
  final Set<int> _selectedIds = {};
  bool _showForm = false;
  bool _showFilters = false;
  bool _isLoading = true;
  int? _editingId;

  // ── form controllers ───────────────────────────────────────────────────────
  final _prixController = TextEditingController();
  final _kilometrageController = TextEditingController();
  final _observationsController = TextEditingController();

  String? _selectedChauffeurMatricule;
  String? _selectedChauffeurNom;
  DateTime? _dateOperation;
  String? _vehiculeImmatriculation;
  int? _kilometrageActuelVehicule;

  // Données pour calcul
  List<VehiculeDto> _vehicules = [];
  List<ChauffeurDto> _chauffeurs = [];
  List<AffectationCompleteDto> _affectations = [];
  List<TypeCarburantDto> _typesCarburant = [];
  String? _vehiculeTypeCarburant;
  double? _prixLitreCarburant;
  double? _quantiteCalculee;
  double? _montantTotal;

  // ── data sources ───────────────────────────────────────────────────────────
  List<ConsommationDto> _records = [];

  // ── column filters ─────────────────────────────────────────────────────────
  String _filterDate = '';
  String _filterChauffeur = '';
  String _filterVehicule = '';
  final _filterDateCtrl = TextEditingController();
  final _filterChauffeurCtrl = TextEditingController();
  final _filterVehiculeCtrl = TextEditingController();
  // ── pagination ─────────────────────────────────────────────────────────────
  int _currentPage = 1;
  int _pageSize = 25;
  int _totalPages = 1;
  int _totalCount = 0;

  // ── derived lists ──────────────────────────────────────────────────────────
  List<ConsommationDto> get _filtered {
    return _records.where((r) {
      final dateOk = _filterDate.trim().isEmpty ||
          _formatDate(r.dateOperation)
              .toLowerCase()
              .contains(_filterDate.trim().toLowerCase());
      final chauffeurOk = _filterChauffeur.trim().isEmpty ||
          '${r.chauffeurPrenom} ${r.chauffeurNom}'
              .toLowerCase()
              .contains(_filterChauffeur.trim().toLowerCase());
      final vehiculeOk = _filterVehicule.trim().isEmpty ||
          r.vehiculeImmatriculation
              .toLowerCase()
              .contains(_filterVehicule.trim().toLowerCase());
      return chauffeurOk && vehiculeOk && dateOk;
      
    }).toList();
  }

  List<ConsommationDto> get _paginated {
    final f = _filtered;
    _totalCount = f.length;
    _totalPages = (_totalCount / _pageSize).ceil();
    if (_totalPages < 1) _totalPages = 1;
    _currentPage = _currentPage.clamp(1, _totalPages);
    final start = ((_currentPage - 1) * _pageSize).clamp(0, _totalCount);
    final end = (start + _pageSize).clamp(0, _totalCount);
    return f.sublist(start, end);
  }

  // ── helpers ────────────────────────────────────────────────────────────────
  String _formatDate(DateTime d) {
    return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
  }

  Future<void> _pickDate(ValueChanged<DateTime> onPick) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) onPick(picked);
  }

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

  // ── lifecycle ──────────────────────────────────────────────────────────────
  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _tableScrollController.dispose();
    _filterDateCtrl.dispose();
    _filterChauffeurCtrl.dispose();
    _filterVehiculeCtrl.dispose();
    _prixController.dispose();
    _kilometrageController.dispose();
    _observationsController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    await Future.wait([
      _loadVehicules(),
      _loadChauffeurs(),
      _loadAffectations(),
      _loadTypesCarburant(),
      _loadConsommations(),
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

  Future<void> _loadAffectations() async {
    try {
      final affectations = await AffectationCompleteApiService.getAllAffectations();
      setState(() {
        _affectations = affectations;
      });
    } catch (e) {
      print('Erreur chargement affectations: $e');
    }
  }

  Future<void> _loadTypesCarburant() async {
    try {
      final types = await TypeCarburantApiService.getTypesCarburant();
      setState(() {
        _typesCarburant = types;
      });
    } catch (e) {
      print('Erreur chargement types carburant: $e');
    }
  }

  Future<void> _loadConsommations() async {
    setState(() => _isLoading = true);
    try {
      final list = await ConsommationApiService.getAllConsommations();
      setState(() {
        _records = list;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      _snack('Erreur lors du chargement: $e', Colors.red);
    }
  }

  AffectationCompleteDto? _getAffectationActive() {
    if (_selectedChauffeurMatricule == null) return null;
    return _affectations.firstWhere(
      (a) => a.chauffeurMatricule == _selectedChauffeurMatricule &&
             (a.dateFin == null || a.dateFin!.isAfter(DateTime.now())),
      orElse: () => AffectationCompleteDto(
        id: -1,
        chauffeurMatricule: '',
        vehiculeImmatriculation: '',
        dateDebut: DateTime.now(),
        kilometrageDepart: 0,
      ),
    );
  }

  String? _getTypeCarburantVehicule() {
    if (_vehiculeImmatriculation == null) return null;
    final vehicule = _vehicules.firstWhere(
      (v) => v.immatriculation == _vehiculeImmatriculation,
      orElse: () => VehiculeDto(
        immatriculation: '',
        dateAchat: DateTime.now(),
        indexInitial: 0,
        kilometrageActuel: 0,
      ),
    );
    return vehicule.typeCarburant;
  }

  int? _getKilometrageActuelVehicule() {
    if (_vehiculeImmatriculation == null) return null;
    final vehicule = _vehicules.firstWhere(
      (v) => v.immatriculation == _vehiculeImmatriculation,
      orElse: () => VehiculeDto(
        immatriculation: '',
        dateAchat: DateTime.now(),
        indexInitial: 0,
        kilometrageActuel: 0,
      ),
    );
    return vehicule.kilometrageActuel;
  }

  double? _getPrixLitreCarburant(String? typeCarburant) {
    if (typeCarburant == null) return null;
    final type = _typesCarburant.firstWhere(
      (t) => t.type.toLowerCase() == typeCarburant.toLowerCase(),
      orElse: () => TypeCarburantDto(type: ''),
    );
    return type.prixLitre;
  }

  void _calculerQuantite() {
    final prixTotal = double.tryParse(_prixController.text);
    if (prixTotal != null && _prixLitreCarburant != null && _prixLitreCarburant! > 0) {
      setState(() {
        _montantTotal = prixTotal;
        _quantiteCalculee = prixTotal / _prixLitreCarburant!;
      });
    } else {
      setState(() {
        _montantTotal = null;
        _quantiteCalculee = null;
      });
    }
  }

  void _onPrixChanged(String value) {
    _calculerQuantite();
  }

  void _onChauffeurChanged(String? matricule) {
    setState(() {
      _selectedChauffeurMatricule = matricule;
      final affectationActive = _getAffectationActive();
      if (affectationActive != null && affectationActive.id != -1) {
        _vehiculeImmatriculation = affectationActive.vehiculeImmatriculation;
        _vehiculeTypeCarburant = _getTypeCarburantVehicule();
        _prixLitreCarburant = _getPrixLitreCarburant(_vehiculeTypeCarburant);
        _kilometrageActuelVehicule = _getKilometrageActuelVehicule();
        _prixController.clear();
        _quantiteCalculee = null;
        _montantTotal = null;
      } else {
        _vehiculeImmatriculation = null;
        _vehiculeTypeCarburant = null;
        _prixLitreCarburant = null;
        _kilometrageActuelVehicule = null;
      }
    });
  }

  Future<void> _submit() async {
    if (_selectedChauffeurMatricule == null) {
      _snack('Sélectionnez un chauffeur', Colors.orange);
      return;
    }
    if (_vehiculeImmatriculation == null) {
      _snack('Ce chauffeur n\'a pas de véhicule affecté', Colors.orange);
      return;
    }
    if (_dateOperation == null) {
      _snack('Sélectionnez une date', Colors.orange);
      return;
    }
    if (_quantiteCalculee == null || _quantiteCalculee! <= 0) {
      _snack('Veuillez saisir un montant valide', Colors.orange);
      return;
    }

    final kilometrageSaisi = int.tryParse(_kilometrageController.text);
    if (kilometrageSaisi == null || kilometrageSaisi <= 0) {
      _snack('Veuillez saisir un kilométrage valide', Colors.orange);
      return;
    }

    if (_kilometrageActuelVehicule != null && kilometrageSaisi <= _kilometrageActuelVehicule!) {
      _snack(
        'Le kilométrage saisi ($kilometrageSaisi km) doit être supérieur au kilométrage actuel (${_kilometrageActuelVehicule} km)',
        Colors.orange,
      );
      return;
    }

    try {
      final dto = CreateConsommationDto(
        chauffeurMatricule: _selectedChauffeurMatricule!,
        vehiculeImmatriculation: _vehiculeImmatriculation!,
        dateOperation: _dateOperation!,
        kilometrage: kilometrageSaisi,
        quantite: _quantiteCalculee!,
        prixUnitaire: _prixLitreCarburant,
        typeCarburant: _vehiculeTypeCarburant,
        observations: _observationsController.text.trim().isEmpty ? null : _observationsController.text.trim(),
      );

      if (_editingId != null) {
        final updateDto = UpdateConsommationDto(
          dateOperation: _dateOperation!,
          kilometrage: kilometrageSaisi,
          quantite: _quantiteCalculee!,
          prixUnitaire: _prixLitreCarburant,
          typeCarburant: _vehiculeTypeCarburant,
          pompe: null,
          observations: _observationsController.text.trim().isEmpty ? null : _observationsController.text.trim(),
        );
        await ConsommationApiService.updateConsommation(_editingId!, updateDto);
        _snack('Consommation modifiée avec succès', Colors.green);
      } else {
        await ConsommationApiService.createConsommation(dto);
        _snack('Consommation ajoutée avec succès', Colors.green);
      }
      _resetForm();
      await _loadConsommations();
    } catch (e) {
      _snack(
        _editingId != null
            ? 'Erreur lors de la modification: $e'
            : 'Erreur lors de la création: $e',
        Colors.red,
      );
    }
  }

  Future<void> _deleteSelected() async {
    if (_selectedIds.isEmpty) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirmer la suppression'),
        content: Text('Supprimer ${_selectedIds.length} consommation(s) ?'),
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
      for (final id in list) await ConsommationApiService.deleteConsommation(id);
      setState(() => _selectedIds.clear());
      await _loadConsommations();
      _snack('${list.length} consommation(s) supprimée(s) avec succès', Colors.green);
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
      _selectedChauffeurNom = null;
      _dateOperation = null;
      _vehiculeImmatriculation = null;
      _vehiculeTypeCarburant = null;
      _prixLitreCarburant = null;
      _kilometrageActuelVehicule = null;
      _prixController.clear();
      _kilometrageController.clear();
      _observationsController.clear();
      _quantiteCalculee = null;
      _montantTotal = null;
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
    final isMobile = MediaQuery.of(context).size.width < 1000;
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
      child: Row(
        children: [
          const Icon(Icons.local_gas_station, color: Colors.white, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Consommation Carburant',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700, color: Colors.white)),
                const SizedBox(height: 4),
                Text('Gestion des consommations déclarées',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withOpacity(0.9))),
              ],
            ),
          ),
          FilledButton.icon(
            onPressed: () => setState(() => _showForm = !_showForm),
            icon: const Icon(Icons.add),
            label: Text(_showForm ? 'Fermer le formulaire' : 'Nouvelle consommation'),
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

  // ── Formulaire ─────────────────────────────────────────────────────────────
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
            // Ligne 1: Chauffeur
            field('Chauffeur *', DropdownButtonFormField<String>(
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
              onChanged: _onChauffeurChanged,
            )),
            gap,

            // Véhicule affecté (lecture seule)
            if (_vehiculeImmatriculation != null)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue.shade200),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.directions_car, color: Colors.blue),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Véhicule affecté',
                              style: TextStyle(fontWeight: FontWeight.bold)),
                          Text(_vehiculeImmatriculation ?? 'Chargement...',
                              style: const TextStyle(fontSize: 14)),
                          if (_vehiculeTypeCarburant != null)
                            Text('Carburant: $_vehiculeTypeCarburant',
                                style: const TextStyle(fontSize: 12, color: Colors.grey)),
                          if (_kilometrageActuelVehicule != null)
                            Text('Kilométrage actuel: ${_kilometrageActuelVehicule} km',
                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            gap,

            // Ligne 2: Date, Kilométrage
            Row(
              children: [
                Expanded(
                  child: field('Date *', InkWell(
                    onTap: () => _pickDate((d) {
                      setState(() => _dateOperation = d);
                    }),
                    child: IgnorePointer(
                      child: TextFormField(
                        controller: TextEditingController(
                            text: _dateOperation != null ? _formatDate(_dateOperation!) : ''),
                        decoration: _fieldDeco(
                            suffix: const Icon(Icons.calendar_today, size: 18)),
                      ),
                    ),
                  )),
                ),
                colGap,
                Expanded(
                  child: field('Kilométrage *', TextFormField(
                    controller: _kilometrageController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Kilométrage actuel',
                      helperText: _kilometrageActuelVehicule != null
                          ? 'Doit être > ${_kilometrageActuelVehicule} km'
                          : null,
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                      ),
                    ),
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Champ obligatoire';
                      final km = int.tryParse(v);
                      if (km == null || km <= 0) return 'Kilométrage invalide';
                      if (_kilometrageActuelVehicule != null && km <= _kilometrageActuelVehicule!) {
                        return 'Doit être > ${_kilometrageActuelVehicule} km';
                      }
                      return null;
                    },
                  )),
                ),
              ],
            ),
            gap,

            // Ligne 3: Montant
            field('Montant (TND) *', TextFormField(
              controller: _prixController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: 'Montant (TND)',
                prefixIcon: const Icon(Icons.attach_money),
                suffixText: 'TND',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                ),
              ),
              onChanged: _onPrixChanged,
              validator: (v) {
                if (v == null || v.isEmpty) return 'Champ obligatoire';
                final prix = double.tryParse(v);
                if (prix == null || prix <= 0) return 'Montant invalide';
                return null;
              },
            )),
            gap,

            // Quantité calculée (lecture seule)
            if (_quantiteCalculee != null)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.green.shade200),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calculate, color: Colors.green),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Quantité calculée',
                              style: TextStyle(fontSize: 12, color: Colors.grey)),
                          Text(
                            '${_quantiteCalculee!.toStringAsFixed(2)} litres',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.green,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            gap,

            // Ligne 4: Observations
            field('Observations', TextFormField(
              controller: _observationsController,
              minLines: 3,
              maxLines: 5,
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
                  icon: Icon(_editingId != null
                      ? Icons.save_outlined
                      : Icons.check_circle_outline),
                  label: Text(_editingId != null ? 'Modifier' : 'Valider'),
                ),
              ],
            ),
          ],
        ),
      ),
    );

    return formContent();
  }

  // ── Table ──────────────────────────────────────────────────────────────────
  Widget _buildTable() {
    return GradientTableCard(
      title: 'Liste des consommations',
      minTableWidth: 1100,
      horizontalScrollController: _tableScrollController,
      showHorizontalScrollbar: true,
      leadingHeader: _selectAllCheckbox(),
      trailingActions: _tableActions(),
      columnFilters: _columnFilterWidgets(),
      columns: const [
        TableColumnDefinition(label: 'Date',      width: 120),
        TableColumnDefinition(label: 'Chauffeur', width: 220),
        TableColumnDefinition(label: 'Véhicule',  width: 160),
        TableColumnDefinition(label: 'Km',        width: 100),
        TableColumnDefinition(label: 'Quantité',  width: 110),
        TableColumnDefinition(label: 'Montant',   width: 120),
      ],
      rows: _isLoading
          ? []
          : _paginated.map<Widget>((r) => _RowWidget(
                record: r,
                isSelected: _selectedIds.contains(r.id),
                onSelected: (v) => _selectRow(r.id, v),
                onDelete: () {
                  setState(() {
                    _selectedIds.clear();
                    _selectedIds.add(r.id);
                  });
                  _deleteSelected();
                },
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
          Text('Total: $_totalCount consommation(s)',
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
              onChanged: (v) {
                if (v != null) setState(() { _pageSize = v; _currentPage = 1; });
              },
            ),
            const SizedBox(width: 16),
            IconButton(
              icon: const Icon(Icons.chevron_left),
              onPressed: _currentPage > 1
                  ? () => setState(() => _currentPage--)
                  : null,
            ),
            Text('$_currentPage / $_totalPages'),
            IconButton(
              icon: const Icon(Icons.chevron_right),
              onPressed: _currentPage < _totalPages
                  ? () => setState(() => _currentPage++)
                  : null,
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
      if (hasSelection)
        _actionBtn(Icons.delete_outline, 'Supprimer', _deleteSelected),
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
      _filterField(_filterDateCtrl,      160, (v) => setState(() { _filterDate      = v; _currentPage = 1; })),
      _filterField(_filterChauffeurCtrl, 120, (v) => setState(() { _filterChauffeur = v; _currentPage = 1; })),
      _filterField(_filterVehiculeCtrl,  220, (v) => setState(() { _filterVehicule  = v; _currentPage = 1; })),
      const SizedBox.shrink(),
      const SizedBox.shrink(),
      const SizedBox.shrink(),
    ];
  }

  Widget _filterField(TextEditingController ctrl, double width, ValueChanged<String> onChanged) {
    return SizedBox(
      width: width,
      child: TextField(
        controller: ctrl,
        onChanged: onChanged,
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
      ),
    );
  }

  // ── Empty state ────────────────────────────────────────────────────────────
  Widget _emptyState() => Padding(
    padding: const EdgeInsets.symmetric(vertical: 40),
    child: Column(children: [
      Icon(Icons.local_gas_station, size: 48, color: Colors.grey[400]),
      const SizedBox(height: 12),
      Text('Aucune consommation trouvée',
          style: TextStyle(fontSize: 16, color: Colors.grey[600],
              fontWeight: FontWeight.w500)),
      const SizedBox(height: 6),
      Text('Ajoutez une nouvelle consommation pour commencer',
          style: TextStyle(color: Colors.grey[400])),
    ]),
  );

  // ── Mobile layout ──────────────────────────────────────────────────────────
  Widget _buildMobileLayout() {
    return RefreshIndicator(
      onRefresh: _loadConsommations,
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
                          _detailRow('Date', _formatDate(r.dateOperation)),
                          _detailRow('Kilométrage', r.kilometrage.toString()),
                          _detailRow('Quantité', '${r.quantite.toStringAsFixed(2)} L'),
                          _detailRow('Prix unitaire', r.prixUnitaire?.toStringAsFixed(3) ?? '-'),
                          _detailRow('Montant total', r.montantTotal?.toStringAsFixed(3) ?? '-'),
                          _detailRow('Type carburant', r.typeCarburant ?? '-'),
                          _detailRow('Observations', r.observations ?? '-'),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.delete_outline, color: Colors.red),
                                onPressed: () {
                                  setState(() {
                                    _selectedIds.clear();
                                    _selectedIds.add(r.id);
                                  });
                                  _deleteSelected();
                                },
                              ),
                            ],
                          ),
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
        SizedBox(
            width: 120,
            child: Text('$label :',
                style: const TextStyle(
                    color: _subtextColor,
                    fontSize: 13,
                    fontWeight: FontWeight.w500))),
        Expanded(
            child: Text(value,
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
        Text('Filtres de recherche',
            style: TextStyle(
                fontWeight: FontWeight.bold,
                color: _secondaryColor.withOpacity(0.8),
                fontSize: 16)),
        const Spacer(),
        TextButton(
          onPressed: () {
            setState(() {
              _filterDateCtrl.clear();
              _filterChauffeurCtrl.clear();
              _filterVehiculeCtrl.clear();
              _filterDate = '';
              _filterChauffeur = '';
              _filterVehicule = '';
              _currentPage = 1;
            });
          },
          child: const Text('Réinitialiser'),
        ),
      ]),
      const SizedBox(height: 12),
      SizedBox(width: double.maxFinite, child: _filterField(_filterDateCtrl,      9999, (v) => setState(() { _filterDate      = v; _currentPage = 1; }))),
      const SizedBox(height: 16),
      SizedBox(width: double.maxFinite, child: _filterField(_filterChauffeurCtrl, 9999, (v) => setState(() { _filterChauffeur = v; _currentPage = 1; }))),
      const SizedBox(height: 12),
      SizedBox(width: double.maxFinite, child: _filterField(_filterVehiculeCtrl,  9999, (v) => setState(() { _filterVehicule  = v; _currentPage = 1; }))),
      
    ]),
  );
}

// ─── Row widget ────────────────────────────────────────────────────────────────
class _RowWidget extends StatelessWidget {
  const _RowWidget({
    required this.record,
    required this.isSelected,
    required this.onSelected,
    this.onDelete,
  });

  final ConsommationDto record;
  final bool isSelected;
  final ValueChanged<bool> onSelected;
  final VoidCallback? onDelete;

  String _formatDate(DateTime d) {
    return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
  }

  Widget _cell(double width, Widget child) => SizedBox(width: width, child: child);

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
        SizedBox(
            width: 42,
            child: Checkbox(
              value: isSelected,
              onChanged: (v) => onSelected(v ?? false),
              checkColor: _secondaryColor,
              fillColor: WidgetStateProperty.all(Colors.white),
              side: const BorderSide(color: _secondaryColor, width: 1.4),
            )),
        const SizedBox(width: 12),
        _cell(120, Text(_formatDate(record.dateOperation))),
        _cell(220,
            Text('${record.chauffeurPrenom} ${record.chauffeurNom}',
                style: const TextStyle(
                    fontWeight: FontWeight.w600, color: _secondaryColor))),
        _cell(160, Text(record.vehiculeImmatriculation)),
        _cell(100,
            Text(record.kilometrage.toString(), textAlign: TextAlign.right)),
        _cell(110,
            Text('${record.quantite.toStringAsFixed(1)} L',
                textAlign: TextAlign.right)),
        _cell(120,
            Text(record.montantTotal?.toStringAsFixed(3) ?? '-',
                textAlign: TextAlign.right)),
      ]),
    );
  }
}

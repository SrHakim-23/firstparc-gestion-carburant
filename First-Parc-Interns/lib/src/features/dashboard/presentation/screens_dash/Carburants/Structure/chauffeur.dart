import 'dart:math';
import 'package:flutter/material.dart';
import 'package:First_Parc_Web/src/core/constants/constants.dart';
import 'package:First_Parc_Web/src/core/services/chauffeur_api_service.dart';
import 'package:First_Parc_Web/src/shared/widgets/gradient_table_card.dart';
import 'package:First_Parc_Web/src/shared/widgets/toggle_list.dart';

const Color _primaryColor = Color(0xFF1565C0);
const Color _secondaryColor = Color(0xFF0D47A1);
const Color _accentColor = Color(0xFF2196F3);
const Color _backdropColor = Color(0xFFE3F2FD);
const Color _textColor = Color(0xFF212121);
const Color _subtextColor = Color(0xFF757575);

const List<String> _niveauxScolaires = [
  'Sans niveau', 'Primaire', 'Collège', 'Lycée',
  'Bac', 'Bac+2', 'Bac+3', 'Bac+4', 'Bac+5', 'Doctorat',
];

const List<String> _categoriesPermis = [
  'A', 'A1', 'A2',
  'B', 'B1', 'B+E',
  'C', 'C1', 'C+E',
  'D', 'D1', 'D+E',
  'F', 'G', 'H',
];

const List<String> _statuts = [
  'Actif',
  'Inactif',
  'Suspendu',
];

// ─────────────────────────────────────────────────────────────────────────────
class ChauffeursPage extends StatefulWidget {
  const ChauffeursPage({super.key});

  @override
  State<ChauffeursPage> createState() => _ChauffeursPageState();
}

class _ChauffeursPageState extends State<ChauffeursPage>
    with TickerProviderStateMixin {
  // ── state ──────────────────────────────────────────────────────────────────
  final ScrollController _tableScrollController = ScrollController();
  final Set<String> _selectedMatricules = {};
  bool _showForm = false;
  bool _showFilters = false;
  bool _isLoading = true;
  String? _editingMatricule;

  // ── form controllers ───────────────────────────────────────────────────────
  final _matriculeController = TextEditingController();
  final _prenomController = TextEditingController();
  final _nomController = TextEditingController();
  final _emailController = TextEditingController();
  final _motDePasseController = TextEditingController();
  final _confirmerMotDePasseController = TextEditingController();
  final _nCINController = TextEditingController();
  final _ancienneteController = TextEditingController();
  final _telephoneController = TextEditingController();
  final _telUrgenceController = TextEditingController();
  final _adresseController = TextEditingController();
  final _villeController = TextEditingController();
  final _codePostalController = TextEditingController();
  final _numeroPermisController = TextEditingController();

  // ── dropdown values ────────────────────────────────────────────────────────
  String? _selectedNiveauScolaire;
  String? _selectedCategoriePermis;
  String _statut = 'Actif';
  DateTime? _dateNaissance;
  DateTime? _dateEmbauche;
  DateTime? _dateExpirationPermis;

  // ── column filters ─────────────────────────────────────────────────────────
  final Map<String, String> _columnFilters = {
    'matricule': '', 'nom': '', 'prenom': '',
    'nCIN': '', 'telephone': '', 'ville': '',
    'numeroPermis': '', 'statut': '',
  };
  late final Map<String, TextEditingController> _filterControllers;

  // ── data ───────────────────────────────────────────────────────────────────
  List<_ChauffeurRecord> _records = [];

  // ── pagination ─────────────────────────────────────────────────────────────
  int _currentPage = 1;
  int _pageSize = 25;
  int _totalPages = 1;
  int _totalCount = 0;

  // ── derived lists ──────────────────────────────────────────────────────────
  List<_ChauffeurRecord> get _filtered {
    return _records.where((r) =>
      _match('matricule', r.matricule) &&
      _match('nom', r.nom) &&
      _match('prenom', r.prenom) &&
      _match('nCIN', r.nCIN) &&
      _match('telephone', r.telephone) &&
      _match('ville', r.ville) &&
      _match('numeroPermis', r.numeroPermis) &&
      _match('statut', r.statut),
    ).toList();
  }

  List<_ChauffeurRecord> get _paginated {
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
    _loadChauffeurs();
  }

  @override
  void dispose() {
    _tableScrollController.dispose();
    for (final c in _filterControllers.values) c.dispose();
    _matriculeController.dispose();
    _prenomController.dispose();
    _nomController.dispose();
    _emailController.dispose();
    _motDePasseController.dispose();
    _confirmerMotDePasseController.dispose();
    _nCINController.dispose();
    _ancienneteController.dispose();
    _telephoneController.dispose();
    _telUrgenceController.dispose();
    _adresseController.dispose();
    _villeController.dispose();
    _codePostalController.dispose();
    _numeroPermisController.dispose();
    super.dispose();
  }

  // ── helpers ────────────────────────────────────────────────────────────────
  String _fmt(DateTime? d) {
    if (d == null) return '';
    return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
  }

  Future<void> _pickDate(DateTime? initial, ValueChanged<DateTime> onPick) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: initial ?? DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
    );
    if (picked != null) onPick(picked);
  }

  String _generateRandomPassword() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789!@#%&';
    final random = Random();
    return String.fromCharCodes(
      Iterable.generate(8, (_) => chars.codeUnitAt(random.nextInt(chars.length))),
    );
  }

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

  Widget _statutBadgeWidget(String statut) {
    Color color;
    switch (statut.toLowerCase()) {
      case 'actif':
        color = Colors.green;
        break;
      case 'inactif':
        color = Colors.red;
        break;
      case 'suspendu':
        color = Colors.orange;
        break;
      default:
        color = Colors.grey;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color),
      ),
      child: Text(statut,
          style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w600)),
    );
  }

  // ── API calls ──────────────────────────────────────────────────────────────
  Future<void> _loadChauffeurs() async {
    setState(() => _isLoading = true);
    try {
      final list = await ChauffeurApiService.getAllChauffeurs();
      setState(() {
        _records = list.map((dto) => _ChauffeurRecord(
          matricule: dto.matricule,
          prenom: dto.prenom,
          nom: dto.nom,
          email: dto.email,
          nCIN: dto.nCIN ?? '',
          telephone: dto.telephone ?? '',
          ville: dto.ville ?? '',
          statut: dto.statut,
          dateEmbauche: dto.dateEmbauche,
          numeroPermis: dto.numeroPermis ?? '',
          categoriePermis: dto.categoriePermis ?? '',
        )).toList();
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      _snack('Erreur lors du chargement des chauffeurs: $e', Colors.red);
    }
  }

  Future<void> _loadForEdit(String matricule) async {
    try {
      final dto = await ChauffeurApiService.getChauffeurByMatricule(matricule);
      if (dto == null) throw Exception('Chauffeur non trouvé');
      
      _matriculeController.text = dto.matricule;
      _prenomController.text = dto.prenom;
      _nomController.text = dto.nom;
      _emailController.text = dto.email;
      _nCINController.text = dto.nCIN ?? '';
      _ancienneteController.text = dto.anciennete?.toString() ?? '';
      _telephoneController.text = dto.telephone ?? '';
      _telUrgenceController.text = dto.telUrgence ?? '';
      _adresseController.text = dto.adresse ?? '';
      _villeController.text = dto.ville ?? '';
      _codePostalController.text = dto.codePostal ?? '';
      _numeroPermisController.text = dto.numeroPermis ?? '';
      
      setState(() {
        _selectedNiveauScolaire = dto.niveauScolaire;
        _selectedCategoriePermis = dto.categoriePermis;
        _dateNaissance = dto.dateNaissance;
        _dateEmbauche = dto.dateEmbauche;
        _dateExpirationPermis = dto.dateExpirationPermis;
        _statut = dto.statut;
        _editingMatricule = matricule;
        _showForm = true;
      });
    } catch (e) {
      _snack('Erreur lors du chargement du chauffeur: $e', Colors.red);
    }
  }

  Future<void> _submit() async {
    if (_matriculeController.text.trim().isEmpty ||
        _prenomController.text.trim().isEmpty ||
        _nomController.text.trim().isEmpty) {
      _snack('Le matricule, le prénom et le nom sont obligatoires', Colors.orange);
      return;
    }

    // Validation email et mot de passe pour un nouveau chauffeur
    if (_editingMatricule == null) {
      if (_emailController.text.trim().isEmpty) {
        _snack('L\'email est obligatoire pour la connexion ', Colors.orange);
        return;
      }
      if (!_emailController.text.contains('@')) {
        _snack('Email invalide', Colors.orange);
        return;
      }
      if (_motDePasseController.text.trim().isEmpty) {
        _snack('Le mot de passe est obligatoire', Colors.orange);
        return;
      }
      if (_motDePasseController.text.length < 6) {
        _snack('Le mot de passe doit contenir au moins 6 caractères', Colors.orange);
        return;
      }
      if (_motDePasseController.text != _confirmerMotDePasseController.text) {
        _snack('Les mots de passe ne correspondent pas', Colors.orange);
        return;
      }
    }

    try {
      final dto = ChauffeurDto(
        matricule: _matriculeController.text.trim(),
        prenom: _prenomController.text.trim(),
        nom: _nomController.text.trim(),
        email: _emailController.text.trim(),
        motDePasse: _editingMatricule == null ? _motDePasseController.text.trim() : null,
        nCIN: _nCINController.text.trim().isEmpty ? null : _nCINController.text.trim(),
        niveauScolaire: _selectedNiveauScolaire,
        dateNaissance: _dateNaissance,
        dateEmbauche: _dateEmbauche,
        anciennete: _ancienneteController.text.trim().isEmpty ? null : int.tryParse(_ancienneteController.text.trim()),
        telephone: _telephoneController.text.trim().isEmpty ? null : _telephoneController.text.trim(),
        telUrgence: _telUrgenceController.text.trim().isEmpty ? null : _telUrgenceController.text.trim(),
        adresse: _adresseController.text.trim().isEmpty ? null : _adresseController.text.trim(),
        ville: _villeController.text.trim().isEmpty ? null : _villeController.text.trim(),
        codePostal: _codePostalController.text.trim().isEmpty ? null : _codePostalController.text.trim(),
        numeroPermis: _numeroPermisController.text.trim().isEmpty ? null : _numeroPermisController.text.trim(),
        categoriePermis: _selectedCategoriePermis,
        dateExpirationPermis: _dateExpirationPermis,
        statut: _statut,
      );

      if (_editingMatricule != null) {
        await ChauffeurApiService.updateChauffeur(_editingMatricule!, dto);
        _snack('Chauffeur modifié avec succès', Colors.green);
      } else {
        await ChauffeurApiService.createChauffeur(dto);
        _snack('Chauffeur ajouté avec succès', Colors.green);
      }
      _resetForm();
      await _loadChauffeurs();
    } catch (e) {
      _snack(
        _editingMatricule != null
            ? 'Erreur lors de la modification: $e'
            : 'Erreur lors de la création: $e',
        Colors.red,
      );
    }
  }

  Future<void> _deleteSelected() async {
    if (_selectedMatricules.isEmpty) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirmer la suppression'),
        content: Text('Supprimer ${_selectedMatricules.length} chauffeur(s) ?'),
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
      final list = List<String>.from(_selectedMatricules);
      for (final m in list) await ChauffeurApiService.deleteChauffeur(m);
      setState(() => _selectedMatricules.clear());
      await _loadChauffeurs();
      _snack('${list.length} chauffeur(s) supprimé(s) avec succès', Colors.green);
    } catch (e) {
      setState(() => _isLoading = false);
      _snack('Erreur lors de la suppression: $e', Colors.red);
    }
  }

  void _resetForm() {
    setState(() {
      _editingMatricule = null;
      _selectedMatricules.clear();
      _showForm = false;
      _matriculeController.clear();
      _prenomController.clear();
      _nomController.clear();
      _emailController.clear();
      _motDePasseController.clear();
      _confirmerMotDePasseController.clear();
      _nCINController.clear();
      _ancienneteController.clear();
      _telephoneController.clear();
      _telUrgenceController.clear();
      _adresseController.clear();
      _villeController.clear();
      _codePostalController.clear();
      _numeroPermisController.clear();

      _selectedNiveauScolaire = null;
      _selectedCategoriePermis = null;
      _dateNaissance = null;
      _dateEmbauche = null;
      _dateExpirationPermis = null;
      _statut = 'Actif';
    });
  }

  void _snack(String msg, Color color) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: color),
    );
  }

  void _toggleStatut(String matricule, String newStatut) {
    final i = _records.indexWhere((r) => r.matricule == matricule);
    if (i == -1) return;
    setState(() {
      final r = _records[i];
      _records[i] = _ChauffeurRecord(
        matricule: r.matricule,
        prenom: r.prenom,
        nom: r.nom,
        email: r.email,
        nCIN: r.nCIN,
        telephone: r.telephone,
        ville: r.ville,
        statut: newStatut,
        dateEmbauche: r.dateEmbauche,
        numeroPermis: r.numeroPermis,
        categoriePermis: r.categoriePermis,
      );
    });
  }

  void _selectRow(String matricule, bool selected) {
    setState(() {
      if (selected) _selectedMatricules.add(matricule);
      else _selectedMatricules.remove(matricule);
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

  // ── Header ─────────────────────────────────────────────────────────────────
  Widget _buildHeader() {
    final isMobile = MediaQuery.of(context).size.width < 1000;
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
                const Icon(Icons.drive_eta_outlined, color: Colors.white, size: 28),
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
                icon: const Icon(Icons.person_add_outlined),
                label: Text(_showForm ? 'Fermer le formulaire' : 'Nouveau chauffeur'),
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
      Text('Chauffeurs',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700, color: Colors.white)),
      const SizedBox(height: 4),
      Text('Gestion des chauffeurs',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.white.withOpacity(0.9))),
    ]);
  }

  Widget _mobileHeaderActions() {
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      FilledButton.icon(
        onPressed: _showMobileFormDialog,
        icon: Icon(_editingMatricule != null ? Icons.close : Icons.person_add_outlined),
        label: Text(_editingMatricule != null
            ? 'Annuler la modification'
            : (_showForm ? 'Fermer le formulaire' : 'Nouveau chauffeur')),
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

  // ── Form ───────────────────────────────────────────────────────────────────
  Widget _buildForm() {
    final isMobile = MediaQuery.of(context).size.width < 1000;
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

    Widget dateField(String label, DateTime? val, VoidCallback onTap) =>
        field('', GestureDetector(
          onTap: onTap,
          child: AbsorbPointer(
            child: TextFormField(
              controller: TextEditingController(text: _fmt(val)),
              decoration: _fieldDeco(
                label: label,
                suffix: const Icon(Icons.calendar_today, size: 16),
              ),
            ),
          ),
        ));

    Widget dropField(String label, String? val, List<String> opts,
        ValueChanged<String?> onChange) =>
        field('', DropdownButtonFormField<String>(
          value: val,
          decoration: _fieldDeco(label: label),
          items: [
            const DropdownMenuItem(value: null, child: Text('')),
            ...opts.map((o) => DropdownMenuItem(value: o, child: Text(o))),
          ],
          onChanged: onChange,
        ));

    const gap = SizedBox(height: 8);
    const colGap = SizedBox(width: 12);

    // Section Identité
    Widget identite() => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        field('', TextFormField(
          controller: _matriculeController,
          readOnly: _editingMatricule != null,
          decoration: _fieldDeco(label: 'Matricule *').copyWith(
            filled: true,
            fillColor: _editingMatricule != null ? Colors.grey[100] : Colors.white,
          ),
        )),
        gap,
        Row(children: [
          Expanded(child: field('', TextFormField(
            controller: _prenomController,
            decoration: _fieldDeco(label: 'Prénom *'),
          ))),
          colGap,
          Expanded(child: field('', TextFormField(
            controller: _nomController,
            decoration: _fieldDeco(label: 'Nom *'),
          ))),
        ]),
        gap,
        field('', TextFormField(
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          decoration: _fieldDeco(label: 'E-mail *'),
        )),
        gap,
        if (_editingMatricule == null) ...[
          field('', TextFormField(
            controller: _motDePasseController,
            obscureText: false,
            decoration: _fieldDeco(label: 'Mot de passe *'),
          )),
          gap,
          field('', TextFormField(
            controller: _confirmerMotDePasseController,
            obscureText: true,
            decoration: _fieldDeco(label: 'Confirmer le mot de passe *'),
          )),
          gap,
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () {
                final generatedPassword = _generateRandomPassword();
                _motDePasseController.text = generatedPassword;
                _confirmerMotDePasseController.text = generatedPassword;
                _snack('Mot de passe généré', Colors.green);
              },
              icon: const Icon(Icons.password, size: 16),
              label: const Text('Générer un mot de passe'),
            ),
          ),
        ],
        gap,
        isMobile
    ? Column(
        children: [
          field('', TextFormField(
            controller: _nCINController,
            decoration: _fieldDeco(label: 'N° CIN'),
          )),
          gap,
          dropField(
            'Niveau Scolaire',
            _selectedNiveauScolaire,
            _niveauxScolaires,
            (v) => setState(() => _selectedNiveauScolaire = v),
          ),
        ],
      )
    : LayoutBuilder(
  builder: (context, constraints) {
    if (constraints.maxWidth < 420) {
      return Column(
        children: [
          field('', TextFormField(
            controller: _nCINController,
            decoration: _fieldDeco(label: 'N° CIN'),
          )),
          gap,
          dropField(
            'Niveau Scolaire',
            _selectedNiveauScolaire,
            _niveauxScolaires,
            (v) => setState(() => _selectedNiveauScolaire = v),
          ),
        ],
      );
    }

    return Row(
      children: [
        Expanded(
          child: field('', TextFormField(
            controller: _nCINController,
            decoration: _fieldDeco(label: 'N° CIN'),
          )),
        ),
        colGap,
        Expanded(
          child: dropField(
            'Niveau Scolaire',
            _selectedNiveauScolaire,
            _niveauxScolaires,
            (v) => setState(() => _selectedNiveauScolaire = v),
          ),
        ),
      ],
    );
  },
),
      ],
    );

    // Section Dates
    Widget dates() => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        dateField('Date de Naissance', _dateNaissance,
            () => _pickDate(_dateNaissance, (d) => setState(() => _dateNaissance = d))),
        gap,
        dateField("Date d'Embauche", _dateEmbauche,
            () => _pickDate(_dateEmbauche, (d) => setState(() => _dateEmbauche = d))),
        gap,
        field('', TextFormField(
          controller: _ancienneteController,
          keyboardType: TextInputType.number,
          decoration: _fieldDeco(label: 'Ancienneté (années)'),
        )),
      ],
    );

    // Section Contact
    Widget contact() => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        field('', TextFormField(
          controller: _telephoneController,
          decoration: _fieldDeco(label: 'Téléphone'),
        )),
        gap,
        field('', TextFormField(
          controller: _telUrgenceController,
          decoration: _fieldDeco(label: 'Tél. Urgence'),
        )),
      ],
    );

    // Section Localisation
    Widget localisation() => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        field('', TextFormField(
          controller: _adresseController,
          decoration: _fieldDeco(label: 'Adresse'),
        )),
        gap,
        field('', TextFormField(
          controller: _villeController,
          decoration: _fieldDeco(label: 'Ville'),
        )),
        gap,
        field('', TextFormField(
          controller: _codePostalController,
          decoration: _fieldDeco(label: 'Code Postal'),
        )),
      ],
    );

    // Section Permis & Statut
    Widget permisEtStatut() => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        field('', TextFormField(
          controller: _numeroPermisController,
          decoration: _fieldDeco(label: 'N° Permis de Conduire'),
        )),
        gap,
        dropField('Catégorie Permis', _selectedCategoriePermis,
            _categoriesPermis, (v) => setState(() => _selectedCategoriePermis = v)),
        gap,
        dateField("Date d'Expiration Permis", _dateExpirationPermis,
            () => _pickDate(_dateExpirationPermis, (d) => setState(() => _dateExpirationPermis = d))),
        gap,
        dropField('Statut', _statut, _statuts, (v) => setState(() => _statut = v ?? 'Actif')),
      ],
    );

    Widget actionButtons() => Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        if (_editingMatricule != null) ...[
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
          onPressed: () async {
            await _submit();
            if (mounted && isMobile && !_showForm) Navigator.of(context).pop();
          },
          icon: Icon(_editingMatricule != null
              ? Icons.save_outlined
              : Icons.check_circle_outline),
          label: Text(_editingMatricule != null ? 'Enregistrer' : 'Valider'),
        ),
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
              title: Text('Identité & Authentification', style: ls),
              initiallyExpanded: true,
              children: [identite()]),
          const SizedBox(height: 12),
          ExpansionTile(tilePadding: EdgeInsets.zero,
              title: Text('Dates & Ancienneté', style: ls),
              children: [dates()]),
          const SizedBox(height: 12),
          ExpansionTile(tilePadding: EdgeInsets.zero,
              title: Text('Contact', style: ls),
              children: [contact()]),
          const SizedBox(height: 12),
          ExpansionTile(tilePadding: EdgeInsets.zero,
              title: Text('Localisation', style: ls),
              children: [localisation()]),
          const SizedBox(height: 12),
          ExpansionTile(tilePadding: EdgeInsets.zero,
              title: Text('Permis & Statut', style: ls),
              children: [permisEtStatut()]),
          const SizedBox(height: 12),
          actionButtons(),
        ]),
      );
    }

    // ── Desktop (4 colonnes) ──────────────────────────────────────────────────
    final sectionTitle = TextStyle(
        fontWeight: FontWeight.w600, color: _secondaryColor, fontSize: 13);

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
                // Col 1 : Identité & Authentification
                Expanded(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Identité & Authentification', style: sectionTitle),
                    const SizedBox(height: 6),
                    identite(),
                  ],
                )),
                const SizedBox(width: 24),
                // Col 2 : Dates & Ancienneté + Contact
                Expanded(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Dates & Ancienneté', style: sectionTitle),
                    const SizedBox(height: 6),
                    dates(),
                    const SizedBox(height: 16),
                    Text('Contact', style: sectionTitle),
                    const SizedBox(height: 6),
                    contact(),
                  ],
                )),
                const SizedBox(width: 24),
                // Col 3 : Localisation
                Expanded(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Localisation', style: sectionTitle),
                    const SizedBox(height: 6),
                    localisation(),
                  ],
                )),
                const SizedBox(width: 24),
                // Col 4 : Permis & Statut
                Expanded(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Permis & Statut', style: sectionTitle),
                    const SizedBox(height: 6),
                    permisEtStatut(),
                  ],
                )),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                FilledButton.icon(
                  onPressed: _submit,
                  icon: Icon(_editingMatricule != null
                      ? Icons.save_outlined
                      : Icons.check_circle_outline),
                  label: Text(_editingMatricule != null ? 'Modifier' : 'Valider'),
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
      title: 'Liste des chauffeurs',
      minTableWidth: 1380,
      horizontalScrollController: _tableScrollController,
      showHorizontalScrollbar: true,
      leadingHeader: _selectAllCheckbox(),
      trailingActions: _tableActions(),
      columnFilters: _columnFilterWidgets(),
      columns: const [
        TableColumnDefinition(label: 'Matricule', width: 110),
        TableColumnDefinition(label: 'Nom', width: 140),
        TableColumnDefinition(label: 'Prénom', width: 140),
        TableColumnDefinition(label: 'Email', width: 180),
        TableColumnDefinition(label: 'N° CIN', width: 130),
        TableColumnDefinition(label: 'Téléphone', width: 130),
        TableColumnDefinition(label: 'Ville', width: 120),
        TableColumnDefinition(label: 'Date Embauche', width: 130),
        TableColumnDefinition(label: 'N° Permis', width: 130),
        TableColumnDefinition(label: 'Catégorie', width: 100),
        TableColumnDefinition(label: 'Statut', width: 100),
      ],
      rows: _isLoading
          ? []
          : _paginated.map<Widget>((r) => _RowWidget(
                record: r,
                isSelected: _selectedMatricules.contains(r.matricule),
                onSelected: (v) => _selectRow(r.matricule, v),
                onStatutChanged: (v) => _toggleStatut(r.matricule, v),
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
          Text('Total: $_totalCount chauffeur(s)',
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
                if (v != null) setState(() {
                  _pageSize = v;
                  _currentPage = 1;
                });
              },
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
    final hasSelection = _selectedMatricules.isNotEmpty;
    return [
      if (hasSelection) ...[
        _actionBtn(Icons.edit_outlined, 'Modifier', () async {
          if (_selectedMatricules.length > 1) {
            _snack('Sélectionnez un seul chauffeur à modifier', Colors.orange);
            return;
          }
          await _loadForEdit(_selectedMatricules.first);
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
    final selected = f.where((r) => _selectedMatricules.contains(r.matricule)).length;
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
            for (final r in f) _selectedMatricules.add(r.matricule);
          } else {
            for (final r in f) _selectedMatricules.remove(r.matricule);
          }
        });
      },
    );
  }

  List<Widget> _columnFilterWidgets() {
    return [
      _filterField('matricule'),
      _filterField('nom'),
      _filterField('prenom'),
      const SizedBox.shrink(),
      _filterField('nCIN'),
      _filterField('telephone'),
      _filterField('ville'),
      const SizedBox.shrink(),
      _filterField('numeroPermis'),
      const SizedBox.shrink(),
      _filterField('statut'),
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
      Icon(Icons.drive_eta_outlined, size: 48, color: Colors.grey[400]),
      const SizedBox(height: 12),
      Text('Aucun chauffeur trouvé',
          style: TextStyle(fontSize: 16, color: Colors.grey[600],
              fontWeight: FontWeight.w500)),
      const SizedBox(height: 6),
      Text('Ajoutez un nouveau chauffeur pour commencer',
          style: TextStyle(color: Colors.grey[400])),
    ]),
  );

  // ── Mobile layout ──────────────────────────────────────────────────────────
  Widget _buildMobileLayout() {
    return RefreshIndicator(
      onRefresh: _loadChauffeurs,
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
                    key: ValueKey(r.matricule),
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
                            Row(children: [
                              Text('Mat: ${r.matricule}',
                                  style: Theme.of(ctx).textTheme.titleMedium!
                                      .copyWith(fontWeight: FontWeight.bold,
                                          color: _secondaryColor)),
                              const SizedBox(width: 8),
                              Expanded(child: Text('${r.prenom} ${r.nom}',
                                  style: Theme.of(ctx).textTheme.titleMedium!
                                      .copyWith(fontWeight: FontWeight.bold,
                                          color: Colors.black87),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis)),
                            ]),
                            const SizedBox(height: 4),
                            Text('Email: ${r.email}',
                                style: Theme.of(ctx).textTheme.bodySmall!
                                    .copyWith(color: Colors.grey[600])),
                          ],
                        )),
                        _statutBadgeWidget(r.statut),
                      ]),
                    ),
                    expandedTitle: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(children: [
                        Expanded(child: Row(children: [
                          Text('Mat: ${r.matricule}',
                              style: Theme.of(ctx).textTheme.titleMedium!
                                  .copyWith(fontWeight: FontWeight.bold,
                                      color: Colors.white)),
                          const SizedBox(width: 8),
                          Expanded(child: Text('${r.prenom} ${r.nom}',
                              style: Theme.of(ctx).textTheme.titleMedium!
                                  .copyWith(fontWeight: FontWeight.bold,
                                      color: Colors.white),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis)),
                        ])),
                        _statutBadgeWidget(r.statut),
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
                          _detailRow('N° CIN', r.nCIN),
                          _detailRow('Téléphone', r.telephone),
                          _detailRow('Ville', r.ville),
                          _detailRow('Date Embauche', _fmt(r.dateEmbauche)),
                          _detailRow('N° Permis', r.numeroPermis),
                          _detailRow('Catégorie Permis', r.categoriePermis),
                          _dropdownRow('Statut', r.statut, _statuts,
                              (v) => _toggleStatut(r.matricule, v)),
                          const SizedBox(height: 12),
                          Row(mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit_outlined,
                                      color: Colors.blue),
                                  onPressed: () => _loadForEdit(r.matricule),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline,
                                      color: Colors.red),
                                  onPressed: () {
                                    setState(() {
                                      _selectedMatricules.clear();
                                      _selectedMatricules.add(r.matricule);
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

  Widget _dropdownRow(String label, String value, List<String> options,
      ValueChanged<String> onChange) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('$label :', style: const TextStyle(
                  color: _subtextColor, fontSize: 13,
                  fontWeight: FontWeight.w500)),
              DropdownButton<String>(
                value: value,
                underline: const SizedBox.shrink(),
                items: options.map((opt) => DropdownMenuItem(
                  value: opt, child: Text(opt))).toList(),
                onChanged: (v) { if (v != null) onChange(v); },
              ),
            ]),
      );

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
      Row(children: [
        Expanded(child: _filterField('matricule')),
        const SizedBox(width: 12),
        Expanded(child: _filterField('nom')),
      ]),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(child: _filterField('prenom')),
        const SizedBox(width: 12),
        Expanded(child: _filterField('ville')),
      ]),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(child: _filterField('telephone')),
        const SizedBox(width: 12),
        Expanded(child: _filterField('nCIN')),
      ]),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(child: _filterField('numeroPermis')),
        const SizedBox(width: 12),
        Expanded(child: _filterField('statut')),
      ]),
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
                    _editingMatricule != null
                        ? 'Modifier Chauffeur'
                        : 'Nouveau Chauffeur',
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

// ─── Record ───────────────────────────────────────────────────────────────────
class _ChauffeurRecord {
  const _ChauffeurRecord({
    required this.matricule,
    required this.prenom,
    required this.nom,
    required this.email,
    required this.nCIN,
    required this.telephone,
    required this.ville,
    required this.statut,
    this.dateEmbauche,
    this.numeroPermis = '',
    this.categoriePermis = '',
  });

  final String matricule;
  final String prenom;
  final String nom;
  final String email;
  final String nCIN;
  final String telephone;
  final String ville;
  final String statut;
  final DateTime? dateEmbauche;
  final String numeroPermis;
  final String categoriePermis;
}

// ─── Row widget ────────────────────────────────────────────────────────────────
class _RowWidget extends StatelessWidget {
  const _RowWidget({
    required this.record,
    required this.isSelected,
    required this.onSelected,
    required this.onStatutChanged,
  });

  final _ChauffeurRecord record;
  final bool isSelected;
  final ValueChanged<bool> onSelected;
  final ValueChanged<String> onStatutChanged;

  String _fmt(DateTime? d) {
    if (d == null) return '';
    return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
  }

  Color _getStatutColor(String statut) {
    switch (statut.toLowerCase()) {
      case 'actif': return Colors.green;
      case 'inactif': return Colors.red;
      case 'suspendu': return Colors.orange;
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
        _cell(110, record.matricule,
            style: const TextStyle(fontWeight: FontWeight.w600, color: _secondaryColor)),
        _cell(140, record.nom,
            style: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF111827))),
        _cell(140, record.prenom),
        _cell(180, record.email,
            style: const TextStyle(color: Color(0xFF1565C0))),
        _cell(130, record.nCIN),
        _cell(130, record.telephone),
        _cell(120, record.ville),
        _cell(130, _fmt(record.dateEmbauche)),
        _cell(130, record.numeroPermis),
        _cell(100, record.categoriePermis),
        SizedBox(width: 100,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: _getStatutColor(record.statut).withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: _getStatutColor(record.statut)),
              ),
              child: Center(
                child: Text(record.statut,
                    style: TextStyle(
                      color: _getStatutColor(record.statut),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    )),
              ),
            )),
      ]),
    );
  }

  Widget _cell(double width, String text, {TextStyle? style}) => Padding(
    padding: const EdgeInsets.only(right: 20),
    child: SizedBox(
      width: width,
      child: Text(text,
          style: style ?? const TextStyle(color: Color(0xFF475467)),
          overflow: TextOverflow.ellipsis),
    ),
  );
}
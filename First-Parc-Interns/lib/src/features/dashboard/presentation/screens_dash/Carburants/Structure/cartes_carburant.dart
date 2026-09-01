import 'package:flutter/material.dart';
import 'package:First_Parc_Web/src/core/constants/constants.dart';
import 'package:First_Parc_Web/src/core/services/carte_carburant_api_service.dart';
import 'package:First_Parc_Web/src/shared/widgets/gradient_table_card.dart';
import 'package:First_Parc_Web/src/shared/widgets/toggle_list.dart';

const Color _primaryColor = Color(0xFF1565C0);
const Color _secondaryColor = Color(0xFF0D47A1);
const Color _accentColor = Color(0xFF2196F3);
const Color _textColor = Color(0xFF212121);
const Color _subtextColor = Color(0xFF757575);

const List<String> _typesCarte = [
  'Pré-payée',
  'Post-payée',
  'Hors parc',
  'Maître',
  'Lavage',
];

const List<String> _operateurs = [
  'Shell',
  'Agil',
  'Oilibya',
  'Total',
  'Staroil',
];

class CartesCarburantPage extends StatefulWidget {
  const CartesCarburantPage({super.key});

  @override
  State<CartesCarburantPage> createState() => _CartesCarburantPageState();
}

class _CartesCarburantPageState extends State<CartesCarburantPage>
    with TickerProviderStateMixin {
  // ── state ──────────────────────────────────────────────────────────────────
  final ScrollController _tableScrollController = ScrollController();
  final Set<String> _selectedNumeros = {};
  bool _showForm = false;
  bool _showFilters = false;
  bool _isLoading = true;
  String? _editingNumero;

  // ── form controllers ───────────────────────────────────────────────────────
  final _numeroCarteController = TextEditingController();
  final _intituleController = TextEditingController();
  final _typeCarteController = TextEditingController();
  final _soldeCarteController = TextEditingController();
  final _operateurController = TextEditingController();
  final _departementController = TextEditingController();
  final _directionController = TextEditingController();
  final _codeCarteController = TextEditingController();

  DateTime? _dateExpiration;

  // ── column filters ─────────────────────────────────────────────────────────
  final Map<String, String> _columnFilters = {
    'numeroCarte': '', 'intitule': '', 'typeCarte': '',
    'operateur': '', 'departement': '',
  };
  late final Map<String, TextEditingController> _filterControllers;

  // ── data ───────────────────────────────────────────────────────────────────
  List<_CarteCarburantRecord> _records = [];

  // ── pagination ─────────────────────────────────────────────────────────────
  int _currentPage = 1;
  int _pageSize = 25;
  int _totalPages = 1;
  int _totalCount = 0;

  // ── derived lists ──────────────────────────────────────────────────────────
  List<_CarteCarburantRecord> get _filtered {
    return _records.where((r) =>
      _match('numeroCarte', r.numeroCarte) &&
      _match('intitule', r.intitule) &&
      _match('typeCarte', r.typeCarte) &&
      _match('operateur', r.operateur) &&
      _match('departement', r.departement),
    ).toList();
  }

  List<_CarteCarburantRecord> get _paginated {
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
    _loadCartes();
  }

  @override
  void dispose() {
    _tableScrollController.dispose();
    for (final c in _filterControllers.values) c.dispose();
    _numeroCarteController.dispose();
    _intituleController.dispose();
    _typeCarteController.dispose();
    _soldeCarteController.dispose();
    _operateurController.dispose();
    _departementController.dispose();
    _directionController.dispose();
    _codeCarteController.dispose();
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
      firstDate: DateTime.now(),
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

  // ── API calls ──────────────────────────────────────────────────────────────
  Future<void> _loadCartes() async {
    setState(() => _isLoading = true);
    try {
      final list = await CarteCarburantApiService.getAllCartes();
      setState(() {
        _records = list.map((dto) => _CarteCarburantRecord(
          numeroCarte: dto.numeroCarte,
          intitule: dto.intitule,
          typeCarte: dto.typeCarte,
          soldeCarte: dto.soldeCarte,
          operateur: dto.operateur,
          departement: dto.departement,
          direction: dto.direction,
          codeCarte: dto.codeCarte,
          dateExpiration: dto.dateExpiration,
        )).toList();
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      _snack('Erreur lors du chargement des cartes: $e', Colors.red);
    }
  }

  Future<void> _loadForEdit(String numeroCarte) async {
    try {
      final dto = await CarteCarburantApiService.getCarteByNumero(numeroCarte);
      if (dto == null) throw Exception('Carte non trouvée');
      
      _numeroCarteController.text = dto.numeroCarte;
      _intituleController.text = dto.intitule;
      _typeCarteController.text = dto.typeCarte;
      _soldeCarteController.text = dto.soldeCarte.toString();
      _operateurController.text = dto.operateur;
      _departementController.text = dto.departement;
      _directionController.text = dto.direction;
      _codeCarteController.text = dto.codeCarte;
      _dateExpiration = dto.dateExpiration;
      
      setState(() {
        _editingNumero = numeroCarte;
        _showForm = true;
      });
    } catch (e) {
      _snack('Erreur lors du chargement de la carte: $e', Colors.red);
    }
  }

  Future<void> _submit() async {
    if (_numeroCarteController.text.trim().isEmpty ||
        _intituleController.text.trim().isEmpty ||
        _typeCarteController.text.trim().isEmpty ||
        _operateurController.text.trim().isEmpty) {
      _snack('Les champs N° carte, Intitulé, Type et Opérateur sont obligatoires', Colors.orange);
      return;
    }
    
    try {
      final dto = CarteCarburantDto(
        numeroCarte: _numeroCarteController.text.trim(),
        intitule: _intituleController.text.trim(),
        typeCarte: _typeCarteController.text.trim(),
        soldeCarte: double.tryParse(_soldeCarteController.text.trim()) ?? 0,
        operateur: _operateurController.text.trim(),
        departement: _departementController.text.trim(),
        direction: _directionController.text.trim(),
        codeCarte: _codeCarteController.text.trim(),
        dateExpiration: _dateExpiration,
      );

      if (_editingNumero != null) {
        await CarteCarburantApiService.updateCarte(_editingNumero!, dto);
        _snack('Carte modifiée avec succès', Colors.green);
      } else {
        await CarteCarburantApiService.createCarte(dto);
        _snack('Carte ajoutée avec succès', Colors.green);
      }
      _resetForm();
      await _loadCartes();
    } catch (e) {
      _snack(
        _editingNumero != null
            ? 'Erreur lors de la modification: $e'
            : 'Erreur lors de la création: $e',
        Colors.red,
      );
    }
  }

  Future<void> _deleteSelected() async {
    if (_selectedNumeros.isEmpty) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirmer la suppression'),
        content: Text('Supprimer ${_selectedNumeros.length} carte(s) ?'),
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
      final list = List<String>.from(_selectedNumeros);
      for (final m in list) await CarteCarburantApiService.deleteCarte(m);
      setState(() => _selectedNumeros.clear());
      await _loadCartes();
      _snack('${list.length} carte(s) supprimée(s) avec succès', Colors.green);
    } catch (e) {
      setState(() => _isLoading = false);
      _snack('Erreur lors de la suppression: $e', Colors.red);
    }
  }

  void _resetForm() {
    setState(() {
      _editingNumero = null;
      _selectedNumeros.clear();
      _numeroCarteController.clear();
      _intituleController.clear();
      _typeCarteController.clear();
      _soldeCarteController.clear();
      _operateurController.clear();
      _departementController.clear();
      _directionController.clear();
      _codeCarteController.clear();
      _dateExpiration = null;
    });
  }

  void _snack(String msg, Color color) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: color),
    );
  }

  void _selectRow(String numero, bool selected) {
    setState(() {
      if (selected) _selectedNumeros.add(numero);
      else _selectedNumeros.remove(numero);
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
                const Icon(Icons.credit_card, color: Colors.white, size: 28),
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
                label: Text(_showForm ? 'Fermer le formulaire' : 'Nouvelle carte'),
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
      Text('Cartes Carburant',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700, color: Colors.white)),
      const SizedBox(height: 4),
      Text('Gestion des cartes carburant',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.white.withOpacity(0.9))),
    ]);
  }

  Widget _mobileHeaderActions() {
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      FilledButton.icon(
        onPressed: _showMobileFormDialog,
        icon: Icon(_editingNumero != null ? Icons.close : Icons.add_outlined),
        label: Text(_editingNumero != null
            ? 'Annuler la modification'
            : (_showForm ? 'Fermer le formulaire' : 'Nouvelle carte')),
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

    // ── Section 1 : Informations générales ───────────────────────────────────
    Widget generalInfo() => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        field('', TextFormField(
          controller: _numeroCarteController,
          readOnly: _editingNumero != null,
          decoration: _fieldDeco(label: 'N° Carte *').copyWith(
            filled: true,
            fillColor: _editingNumero != null ? Colors.grey[100] : Colors.white,
          ),
        )),
        gap,
        Row(children: [
          Expanded(child: field('', TextFormField(controller: _intituleController,
              decoration: _fieldDeco(label: 'Intitulé *')))),
          colGap,
          Expanded(child: dropField('Type carte *', _typeCarteController.text.isNotEmpty ? _typeCarteController.text : null,
              _typesCarte, (v) => setState(() => _typeCarteController.text = v ?? ''))),
        ]),
        gap,
        Row(children: [
          Expanded(child: field('', TextFormField(controller: _soldeCarteController,
              decoration: _fieldDeco(label: 'Solde carte'),
              keyboardType: TextInputType.number))),
          colGap,
          Expanded(child: dropField('Opérateur *', _operateurController.text.isNotEmpty ? _operateurController.text : null,
              _operateurs, (v) => setState(() => _operateurController.text = v ?? ''))),
        ]),
        gap,
        field('', TextFormField(controller: _codeCarteController,
            decoration: _fieldDeco(label: 'Code carte'))),
        gap,
        dateField('Date expiration', _dateExpiration,
            () => _pickDate(_dateExpiration, (d) => setState(() => _dateExpiration = d))),
      ],
    );

    // ── Section 2 : Organisation ─────────────────────────────────────────────
    Widget organisation() => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        field('', TextFormField(controller: _departementController,
            decoration: _fieldDeco(label: 'Département'))),
        gap,
        field('', TextFormField(controller: _directionController,
            decoration: _fieldDeco(label: 'Direction'))),
      ],
    );

    Widget actionButtons() => Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        if (_editingNumero != null) ...[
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
          icon: Icon(_editingNumero != null
              ? Icons.save_outlined
              : Icons.check_circle_outline),
          label: Text(_editingNumero != null ? 'Enregistrer' : 'Valider'),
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
              title: Text('Informations générales', style: ls),
              initiallyExpanded: true,
              children: [generalInfo()]),
          const SizedBox(height: 12),
          ExpansionTile(tilePadding: EdgeInsets.zero,
              title: Text('Organisation', style: ls),
              children: [organisation()]),
          const SizedBox(height: 12),
          actionButtons(),
        ]),
      );
    }

    // ── Desktop (2 colonnes) ──────────────────────────────────────────────────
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
                // Col 1 : Informations générales
                Expanded(flex: 2, child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Informations générales', style: sectionTitle),
                    const SizedBox(height: 6),
                    generalInfo(),
                  ],
                )),
                const SizedBox(width: 24),
                // Col 2 : Organisation
                Expanded(flex: 1, child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Organisation', style: sectionTitle),
                    const SizedBox(height: 6),
                    organisation(),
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
                  icon: Icon(_editingNumero != null
                      ? Icons.save_outlined
                      : Icons.check_circle_outline),
                  label: Text(_editingNumero != null ? 'Modifier' : 'Valider'),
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
      title: 'Liste des cartes carburant',
      minTableWidth: 900,
      horizontalScrollController: _tableScrollController,
      showHorizontalScrollbar: true,
      leadingHeader: _selectAllCheckbox(),
      trailingActions: _tableActions(),
      columnFilters: _columnFilterWidgets(),
      columns: const [
        TableColumnDefinition(label: 'N° Carte', width: 120),
        TableColumnDefinition(label: 'Intitulé', width: 180),
        TableColumnDefinition(label: 'Type', width: 120),
        TableColumnDefinition(label: 'Solde', width: 100),
        TableColumnDefinition(label: 'Opérateur', width: 100),
        TableColumnDefinition(label: 'Département', width: 120),
        TableColumnDefinition(label: 'Date exp.', width: 100),
      ],
      rows: _isLoading
          ? []
          : _paginated.map<Widget>((r) => _RowWidget(
                record: r,
                isSelected: _selectedNumeros.contains(r.numeroCarte),
                onSelected: (v) => _selectRow(r.numeroCarte, v),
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
          Text('Total: $_totalCount carte(s)',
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
    final hasSelection = _selectedNumeros.isNotEmpty;
    return [
      if (hasSelection) ...[
        _actionBtn(Icons.edit_outlined, 'Modifier', () async {
          if (_selectedNumeros.length > 1) {
            _snack('Sélectionnez une seule carte à modifier', Colors.orange);
            return;
          }
          await _loadForEdit(_selectedNumeros.first);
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
    final selected = f.where((r) => _selectedNumeros.contains(r.numeroCarte)).length;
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
            for (final r in f) _selectedNumeros.add(r.numeroCarte);
          } else {
            for (final r in f) _selectedNumeros.remove(r.numeroCarte);
          }
        });
      },
    );
  }

  List<Widget> _columnFilterWidgets() {
    return [
      _filterField('numeroCarte'),
      _filterField('intitule'),
      _filterField('typeCarte'),
      const SizedBox.shrink(),
      _filterField('operateur'),
      _filterField('departement'),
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
      Icon(Icons.credit_card_outlined, size: 48, color: Colors.grey[400]),
      const SizedBox(height: 12),
      Text('Aucune carte trouvée',
          style: TextStyle(fontSize: 16, color: Colors.grey[600],
              fontWeight: FontWeight.w500)),
      const SizedBox(height: 6),
      Text('Ajoutez une nouvelle carte pour commencer',
          style: TextStyle(color: Colors.grey[400])),
    ]),
  );

  // ── Mobile layout ──────────────────────────────────────────────────────────
  Widget _buildMobileLayout() {
    return RefreshIndicator(
      onRefresh: _loadCartes,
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
                    key: ValueKey(r.numeroCarte),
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
                              Text('N°: ${r.numeroCarte}',
                                  style: Theme.of(ctx).textTheme.titleMedium!
                                      .copyWith(fontWeight: FontWeight.bold,
                                          color: _secondaryColor)),
                              const SizedBox(width: 8),
                              Expanded(child: Text(r.intitule,
                                  style: Theme.of(ctx).textTheme.titleMedium!
                                      .copyWith(fontWeight: FontWeight.bold,
                                          color: Colors.black87),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis)),
                            ]),
                            const SizedBox(height: 4),
                            Text('Solde: ${r.soldeCarte.toStringAsFixed(0)} TND',
                                style: Theme.of(ctx).textTheme.bodySmall!
                                    .copyWith(color: Colors.grey[600])),
                          ],
                        )),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: r.soldeCarte > 0 ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(r.soldeCarte > 0 ? 'Actif' : 'Épuisé',
                              style: TextStyle(
                                  color: r.soldeCarte > 0 ? Colors.green : Colors.red,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600)),
                        ),
                      ]),
                    ),
                    expandedTitle: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(children: [
                        Expanded(child: Row(children: [
                          Text('N°: ${r.numeroCarte}',
                              style: Theme.of(ctx).textTheme.titleMedium!
                                  .copyWith(fontWeight: FontWeight.bold,
                                      color: Colors.white)),
                          const SizedBox(width: 8),
                          Expanded(child: Text(r.intitule,
                              style: Theme.of(ctx).textTheme.titleMedium!
                                  .copyWith(fontWeight: FontWeight.bold,
                                      color: Colors.white),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis)),
                        ])),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: r.soldeCarte > 0 ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(r.soldeCarte > 0 ? 'Actif' : 'Épuisé',
                              style: TextStyle(
                                  color: r.soldeCarte > 0 ? Colors.green : Colors.red,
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
                          _detailRow('Type carte', r.typeCarte),
                          _detailRow('Solde', '${r.soldeCarte.toStringAsFixed(0)} TND'),
                          _detailRow('Opérateur', r.operateur),
                          _detailRow('Code carte', r.codeCarte),
                          _detailRow('Département', r.departement),
                          _detailRow('Direction', r.direction),
                          _detailRow('Date expiration', _fmt(r.dateExpiration)),
                          const SizedBox(height: 12),
                          Row(mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit_outlined,
                                      color: Colors.blue),
                                  onPressed: () => _loadForEdit(r.numeroCarte),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline,
                                      color: Colors.red),
                                  onPressed: () {
                                    setState(() {
                                      _selectedNumeros.clear();
                                      _selectedNumeros.add(r.numeroCarte);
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
      Row(children: [
        Expanded(child: _filterField('numeroCarte')),
        const SizedBox(width: 12),
        Expanded(child: _filterField('intitule')),
      ]),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(child: _filterField('typeCarte')),
        const SizedBox(width: 12),
        Expanded(child: _filterField('operateur')),
      ]),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(child: _filterField('departement')),
        const SizedBox(width: 12),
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
                    _editingNumero != null
                        ? 'Modifier Carte'
                        : 'Nouvelle Carte',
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
class _CarteCarburantRecord {
  const _CarteCarburantRecord({
    required this.numeroCarte,
    required this.intitule,
    required this.typeCarte,
    required this.soldeCarte,
    required this.operateur,
    required this.departement,
    required this.direction,
    required this.codeCarte,
    required this.dateExpiration,
  });

  final String numeroCarte;
  final String intitule;
  final String typeCarte;
  final double soldeCarte;
  final String operateur;
  final String departement;
  final String direction;
  final String codeCarte;
  final DateTime? dateExpiration;
}

// ─── Row widget ────────────────────────────────────────────────────────────────
class _RowWidget extends StatelessWidget {
  const _RowWidget({
    required this.record,
    required this.isSelected,
    required this.onSelected,
  });

  final _CarteCarburantRecord record;
  final bool isSelected;
  final ValueChanged<bool> onSelected;

  String _fmt(DateTime? d) {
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
        _cell(120, record.numeroCarte,
            style: const TextStyle(fontWeight: FontWeight.w600, color: _secondaryColor)),
        _cell(180, record.intitule,
            style: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF111827))),
        _cell(120, record.typeCarte),
        _cell(100, '${record.soldeCarte.toStringAsFixed(0)} TND', alignRight: true),
        _cell(100, record.operateur),
        _cell(120, record.departement),
        _cell(100, _fmt(record.dateExpiration)),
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
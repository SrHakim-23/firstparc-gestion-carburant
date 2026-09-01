import 'package:flutter/material.dart';
import 'package:First_Parc_Web/src/core/constants/constants.dart';
import 'package:First_Parc_Web/src/core/services/piece_rechange_api_service.dart';
import 'package:First_Parc_Web/src/shared/widgets/gradient_table_card.dart';
import 'package:First_Parc_Web/src/shared/widgets/toggle_list.dart';

const Color _primaryColor = Color(0xFF1565C0);
const Color _secondaryColor = Color(0xFF0D47A1);
const Color _accentColor = Color(0xFF2196F3);
const Color _textColor = Color(0xFF212121);
const Color _subtextColor = Color(0xFF757575);

const List<String> _unites = [
  'Pièce',
  'Lot',
  'Kit',
  'Mètre',
  'Kg',
  'Litre',
];

const List<String> _fournisseurs = [
  'Fournisseur A',
  'Fournisseur B',
  'Fournisseur C',
  'Fournisseur D',
];

class PiecesRechangePage extends StatefulWidget {
  const PiecesRechangePage({super.key});

  @override
  State<PiecesRechangePage> createState() => _PiecesRechangePageState();
}

class _PiecesRechangePageState extends State<PiecesRechangePage>
    with TickerProviderStateMixin {
  // ── state ──────────────────────────────────────────────────────────────────
  final ScrollController _tableScrollController = ScrollController();
  final Set<String> _selectedCodes = {};
  bool _showForm = false;
  bool _showFilters = false;
  bool _isLoading = true;
  String? _editingCode;

  // ── form controllers ───────────────────────────────────────────────────────
  final _codeController = TextEditingController();
  final _designationController = TextEditingController();
  final _prixUnitaireController = TextEditingController();
  final _stockMinController = TextEditingController();
  final _stockActuelController = TextEditingController();

  // ── dropdown values ────────────────────────────────────────────────────────
  String? _selectedTypePiece;
  String? _selectedUnite;
  String? _selectedFournisseur;

  // ── column filters ─────────────────────────────────────────────────────────
  final Map<String, String> _columnFilters = {
    'code': '',
    'designation': '',
    'typePiece': '',
  };
  late final Map<String, TextEditingController> _filterControllers;

  // ── data ───────────────────────────────────────────────────────────────────
  List<_PieceRechangeRecord> _records = [];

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

  // ── derived lists ──────────────────────────────────────────────────────────
  List<_PieceRechangeRecord> get _filtered {
    return _records.where((r) =>
      _match('code', r.code) &&
      _match('designation', r.designation) &&
      _match('typePiece', r.typePiece),
    ).toList();
  }

  List<_PieceRechangeRecord> get _paginated {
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
    _loadPiecesRechange();
  }

  @override
  void dispose() {
    _tableScrollController.dispose();
    for (final c in _filterControllers.values) c.dispose();
    _codeController.dispose();
    _designationController.dispose();
    _prixUnitaireController.dispose();
    _stockMinController.dispose();
    _stockActuelController.dispose();
    super.dispose();
  }

  Future<void> _loadPiecesRechange() async {
    setState(() => _isLoading = true);
    try {
      final list = await PieceRechangeApiService.getPiecesRechange();
      setState(() {
        _records = list.map((dto) => _PieceRechangeRecord(
          code: dto.code,
          designation: dto.designation,
          typePiece: dto.typePiece ?? '',
          prixUnitaire: dto.prixUnitaire ?? 0,
          stockActuel: dto.stockActuel ?? 0,
          stockMin: dto.stockMin ?? 0,
        )).toList();
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      _snack('Erreur lors du chargement des pièces: $e', Colors.red);
    }
  }

  Future<void> _loadForEdit(String code) async {
    try {
      final dto = await PieceRechangeApiService.getPieceRechangeByCode(code);
      if (dto == null) throw Exception('Pièce non trouvée');
      
      _codeController.text = dto.code;
      _designationController.text = dto.designation;
      _prixUnitaireController.text = dto.prixUnitaire?.toString() ?? '';
      _stockMinController.text = dto.stockMin?.toString() ?? '';
      _stockActuelController.text = dto.stockActuel?.toString() ?? '';
      
      setState(() {
        _selectedTypePiece = dto.typePiece;
        _selectedUnite = dto.unite;
        _selectedFournisseur = dto.fournisseur;
        _editingCode = code;
        _showForm = true;
      });
    } catch (e) {
      _snack('Erreur lors du chargement de la pièce: $e', Colors.red);
    }
  }

  Future<void> _submit() async {
    if (_codeController.text.trim().isEmpty ||
        _designationController.text.trim().isEmpty) {
      _snack('Le code et la désignation sont obligatoires', Colors.orange);
      return;
    }
    
    try {
      final dto = PieceRechangeDto(
        code: _codeController.text.trim().toUpperCase(),
        designation: _designationController.text.trim(),
        typePiece: _selectedTypePiece,
        prixUnitaire: double.tryParse(_prixUnitaireController.text.trim()),
        stockMin: int.tryParse(_stockMinController.text.trim()),
        stockActuel: int.tryParse(_stockActuelController.text.trim()),
        unite: _selectedUnite,
        fournisseur: _selectedFournisseur,
      );

      if (_editingCode != null) {
        await PieceRechangeApiService.updatePieceRechange(_editingCode!, dto);
        _snack('Pièce modifiée avec succès', Colors.green);
      } else {
        await PieceRechangeApiService.createPieceRechange(dto);
        _snack('Pièce ajoutée avec succès', Colors.green);
      }
      _resetForm();
      await _loadPiecesRechange();
    } catch (e) {
      _snack(
        _editingCode != null
            ? 'Erreur lors de la modification: $e'
            : 'Erreur lors de la création: $e',
        Colors.red,
      );
    }
  }

  Future<void> _deleteSelected() async {
    if (_selectedCodes.isEmpty) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirmer la suppression'),
        content: Text('Supprimer ${_selectedCodes.length} pièce(s) ?'),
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
      final list = List<String>.from(_selectedCodes);
      for (final code in list) await PieceRechangeApiService.deletePieceRechange(code);
      setState(() => _selectedCodes.clear());
      await _loadPiecesRechange();
      _snack('${list.length} pièce(s) supprimée(s) avec succès', Colors.green);
    } catch (e) {
      setState(() => _isLoading = false);
      _snack('Erreur lors de la suppression: $e', Colors.red);
    }
  }

  void _resetForm() {
    setState(() {
      _editingCode = null;
      _selectedCodes.clear();
      _codeController.clear();
      _designationController.clear();
      _prixUnitaireController.clear();
      _stockMinController.clear();
      _stockActuelController.clear();
      _selectedTypePiece = null;
      _selectedUnite = null;
      _selectedFournisseur = null;
      _showForm = false;
    });
  }

  void _snack(String msg, Color color) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: color),
    );
  }

  void _selectRow(String code, bool selected) {
    setState(() {
      if (selected) _selectedCodes.add(code);
      else _selectedCodes.remove(code);
    });
  }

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
                label: Text(_showForm ? 'Fermer le formulaire' : 'Nouvelle pièce'),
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
      Text('Pièces de rechange',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700, color: Colors.white)),
      const SizedBox(height: 4),
      Text('Gestion des pièces de rechange',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.white.withOpacity(0.9))),
    ]);
  }

  Widget _mobileHeaderActions() {
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      FilledButton.icon(
        onPressed: () => setState(() => _showForm = !_showForm),
        icon: const Icon(Icons.add_outlined),
        label: Text(_showForm ? 'Fermer le formulaire' : 'Nouvelle pièce'),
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

    Widget formContent() => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        field('', TextFormField(
          controller: _codeController,
          readOnly: _editingCode != null,
          decoration: _fieldDeco(label: 'Code *').copyWith(
            filled: true,
            fillColor: _editingCode != null ? Colors.grey[100] : Colors.white,
          ),
        )),
        gap,
        field('', TextFormField(
          controller: _designationController,
          decoration: _fieldDeco(label: 'Désignation *'),
        )),
        gap,
        field('', TextFormField(
          controller: _typePieceController,
          decoration: _fieldDeco(label: 'Type pièce'),
        )),
        gap,
        Row(children: [
          Expanded(child: field('', TextFormField(
            controller: _prixUnitaireController,
            decoration: _fieldDeco(label: 'Prix unitaire'),
            keyboardType: TextInputType.number,
          ))),
          colGap,
          Expanded(child: dropField('Unité', _selectedUnite, _unites,
              (v) => setState(() => _selectedUnite = v))),
        ]),
        gap,
        Row(children: [
          Expanded(child: field('', TextFormField(
            controller: _stockMinController,
            decoration: _fieldDeco(label: 'Stock minimum'),
            keyboardType: TextInputType.number,
          ))),
          colGap,
          Expanded(child: field('', TextFormField(
            controller: _stockActuelController,
            decoration: _fieldDeco(label: 'Stock actuel'),
            keyboardType: TextInputType.number,
          ))),
        ]),
        gap,
        dropField('Fournisseur', _selectedFournisseur, _fournisseurs,
            (v) => setState(() => _selectedFournisseur = v)),
      ],
    );

    Widget actionButtons() => Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        if (_editingCode != null) ...[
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
          icon: Icon(_editingCode != null
              ? Icons.save_outlined
              : Icons.check_circle_outline),
          label: Text(_editingCode != null ? 'Enregistrer' : 'Valider'),
        ),
      ],
    );

    if (isMobile) {
      return Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: Column(children: [
          formContent(),
          const SizedBox(height: 12),
          actionButtons(),
        ]),
      );
    }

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
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.build, color: _secondaryColor, size: 24),
                const SizedBox(width: 12),
                Text(
                  _editingCode != null ? 'Modifier la pièce' : 'Ajouter une pièce',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: _secondaryColor,
                    fontSize: 18,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            formContent(),
            const SizedBox(height: 24),
            actionButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildTable() {
    return GradientTableCard(
      title: 'Liste des pièces de rechange',
      minTableWidth: 800,
      horizontalScrollController: _tableScrollController,
      showHorizontalScrollbar: true,
      leadingHeader: _selectAllCheckbox(),
      trailingActions: _tableActions(),
      columnFilters: _columnFilterWidgets(),
      columns: const [
        TableColumnDefinition(label: 'Code', width: 100),
        TableColumnDefinition(label: 'Désignation', width: 200),
        TableColumnDefinition(label: 'Type pièce', width: 120),
        TableColumnDefinition(label: 'Prix unitaire', width: 100),
        TableColumnDefinition(label: 'Stock min', width: 80),
        TableColumnDefinition(label: 'Stock actuel', width: 100),
      ],
      rows: _isLoading
          ? []
          : _paginated.map<Widget>((r) => _RowWidget(
                record: r,
                isSelected: _selectedCodes.contains(r.code),
                onSelected: (v) => _selectRow(r.code, v),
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
          Text('Total: $_totalCount pièce(s)',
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

  List<Widget> _tableActions() {
    final hasSelection = _selectedCodes.isNotEmpty;
    return [
      if (hasSelection) ...[
        _actionBtn(Icons.edit_outlined, 'Modifier', () async {
          if (_selectedCodes.length > 1) {
            _snack('Sélectionnez une seule pièce à modifier', Colors.orange);
            return;
          }
          await _loadForEdit(_selectedCodes.first);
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
    final selected = f.where((r) => _selectedCodes.contains(r.code)).length;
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
            for (final r in f) _selectedCodes.add(r.code);
          } else {
            for (final r in f) _selectedCodes.remove(r.code);
          }
        });
      },
    );
  }

  List<Widget> _columnFilterWidgets() {
    return [
      _filterField('code'),
      _filterField('designation'),
      _filterField('typePiece'),
      const SizedBox.shrink(),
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
      Icon(Icons.build, size: 48, color: Colors.grey[400]),
      const SizedBox(height: 12),
      Text('Aucune pièce trouvée',
          style: TextStyle(fontSize: 16, color: Colors.grey[600],
              fontWeight: FontWeight.w500)),
      const SizedBox(height: 6),
      Text('Ajoutez une nouvelle pièce pour commencer',
          style: TextStyle(color: Colors.grey[400])),
    ]),
  );

  Widget _buildMobileLayout() {
    return RefreshIndicator(
      onRefresh: _loadPiecesRechange,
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
                    key: ValueKey(r.code),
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
                            Text(r.code,
                                style: Theme.of(ctx).textTheme.titleMedium!
                                    .copyWith(fontWeight: FontWeight.bold,
                                        color: _secondaryColor)),
                            const SizedBox(height: 4),
                            Text(r.designation,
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
                          Text(r.code,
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
                          _detailRow('Désignation', r.designation),
                          _detailRow('Type pièce', r.typePiece),
                          _detailRow('Prix unitaire', '${r.prixUnitaire.toStringAsFixed(0)} FCFA'),
                          _detailRow('Stock minimum', r.stockMin.toString()),
                          _detailRow('Stock actuel', r.stockActuel.toString()),
                          const SizedBox(height: 12),
                          Row(mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit_outlined,
                                      color: Colors.blue),
                                  onPressed: () => _loadForEdit(r.code),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline,
                                      color: Colors.red),
                                  onPressed: () {
                                    setState(() {
                                      _selectedCodes.clear();
                                      _selectedCodes.add(r.code);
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
        SizedBox(width: 100,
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
      _filterField('code'),
      const SizedBox(height: 12),
      _filterField('designation'),
      const SizedBox(height: 12),
      _filterField('typePiece'),
    ]),
  );
}

// ─── Record ───────────────────────────────────────────────────────────────────
class _PieceRechangeRecord {
  const _PieceRechangeRecord({
    required this.code,
    required this.designation,
    required this.typePiece,
    required this.prixUnitaire,
    required this.stockActuel,
    required this.stockMin,
  });

  final String code;
  final String designation;
  final String typePiece;
  final double prixUnitaire;
  final int stockActuel;
  final int stockMin;
}

// ─── Row widget ────────────────────────────────────────────────────────────────
class _RowWidget extends StatelessWidget {
  const _RowWidget({
    required this.record,
    required this.isSelected,
    required this.onSelected,
  });

  final _PieceRechangeRecord record;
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
        _cell(100, record.code,
            style: const TextStyle(fontWeight: FontWeight.w600, color: _secondaryColor)),
        _cell(200, record.designation),
        _cell(120, record.typePiece),
        _cell(100, '${record.prixUnitaire.toStringAsFixed(0)} FCFA', alignRight: true),
        _cell(80, record.stockMin.toString(), alignRight: true),
        _cell(100, record.stockActuel.toString(), alignRight: true),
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
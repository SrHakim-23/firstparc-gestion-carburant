import 'package:flutter/material.dart';

import 'package:First_Parc_Web/src/core/constants/constants.dart';
import 'package:First_Parc_Web/src/shared/widgets/gradient_table_card.dart';

class BonsDesCommandesPage extends StatefulWidget {
  const BonsDesCommandesPage({super.key});

  @override
  State<BonsDesCommandesPage> createState() => _BonsDesCommandesPageState();
}

class _BonsDesCommandesPageState extends State<BonsDesCommandesPage> {
  final Set<String> _selectedBonIds = {};
  final ScrollController _tableScrollController = ScrollController();
  final List<String> _etatOptions = const [
    'Non Livrée',
    'Partielle',
    'Totale',
    'Annulée',
  ];
  final List<BonCommandeRecord> _records = [
    BonCommandeRecord(
      numero: 'BC-2025-183',
      dateEmission: DateTime(2025, 11, 20),
      fournisseur: 'Michelin Tunisie',
      filiale: 'BEN AROUS',
      montantHt: 7420,
      montantTtc: 8839.8,
      statut: 'Validé',
      livraison: 'Totale',
      livraisonPrevue: DateTime(2025, 11, 25),
      modePaiement: 'Virement',
      responsable: 'Sami K.',
    ),
    BonCommandeRecord(
      numero: 'BC-2025-178',
      dateEmission: DateTime(2025, 11, 14),
      fournisseur: 'Total Energie',
      filiale: 'SOUSSE',
      montantHt: 3150,
      montantTtc: 3748.5,
      statut: 'En attente',
      livraison: 'Partielle',
      livraisonPrevue: DateTime(2025, 11, 22),
      modePaiement: 'Chèque',
      responsable: 'Meriem B.',
    ),
    BonCommandeRecord(
      numero: 'BC-2025-165',
      dateEmission: DateTime(2025, 11, 02),
      fournisseur: 'Bosch Service',
      filiale: 'BEN AROUS',
      montantHt: 9820,
      montantTtc: 11685.8,
      statut: 'Validé',
      livraison: 'Non Livrée',
      livraisonPrevue: DateTime(2025, 11, 30),
      modePaiement: 'Espèces',
      responsable: 'Hichem L.',
    ),
    BonCommandeRecord(
      numero: 'BC-2025-160',
      dateEmission: DateTime(2025, 10, 27),
      fournisseur: 'SKF Tunisia',
      filiale: 'SOUSSE',
      montantHt: 2650,
      montantTtc: 3153.5,
      statut: 'Annulé',
      livraison: 'Annulée',
      livraisonPrevue: null,
      modePaiement: 'Virement',
      responsable: 'Nadia R.',
    ),
    BonCommandeRecord(
      numero: 'BC-2025-158',
      dateEmission: DateTime(2025, 10, 20),
      fournisseur: 'Shell Lubricants',
      filiale: 'SOUSSE',
      montantHt: 5120,
      montantTtc: 6082.8,
      statut: 'Validé',
      livraison: 'Totale',
      livraisonPrevue: DateTime(2025, 10, 28),
      modePaiement: 'Virement',
      responsable: 'Rami S.',
    ),
    BonCommandeRecord(
      numero: 'BC-2025-149',
      dateEmission: DateTime(2025, 10, 08),
      fournisseur: 'Goodyear Depot',
      filiale: 'BEN AROUS',
      montantHt: 8450,
      montantTtc: 10055.5,
      statut: 'En attente',
      livraison: 'Partielle',
      livraisonPrevue: DateTime(2025, 10, 18),
      modePaiement: 'Chèque',
      responsable: 'Ines T.',
    ),
    BonCommandeRecord(
      numero: 'BC-2025-142',
      dateEmission: DateTime(2025, 09, 28),
      fournisseur: 'Valeo Maghreb',
      filiale: 'SOUSSE',
      montantHt: 2980,
      montantTtc: 3546.2,
      statut: 'Annulé',
      livraison: 'Annulée',
      livraisonPrevue: null,
      modePaiement: 'Virement',
      responsable: 'Nadia R.',
    ),
    BonCommandeRecord(
      numero: 'BC-2025-135',
      dateEmission: DateTime(2025, 09, 12),
      fournisseur: 'Scania Services',
      filiale: 'BEN AROUS',
      montantHt: 11230,
      montantTtc: 13363.7,
      statut: 'Validé',
      livraison: 'Totale',
      livraisonPrevue: DateTime(2025, 09, 20),
      modePaiement: 'Espèces',
      responsable: 'Hichem L.',
    ),
    BonCommandeRecord(
      numero: 'BC-2025-129',
      dateEmission: DateTime(2025, 08, 30),
      fournisseur: 'Bosch Service',
      filiale: 'SOUSSE',
      montantHt: 4560,
      montantTtc: 5426.4,
      statut: 'En attente',
      livraison: 'Non Livrée',
      livraisonPrevue: DateTime(2025, 09, 10),
      modePaiement: 'Virement',
      responsable: 'Sami K.',
    ),
    BonCommandeRecord(
      numero: 'BC-2025-118',
      dateEmission: DateTime(2025, 08, 12),
      fournisseur: 'SKF Tunisia',
      filiale: 'BEN AROUS',
      montantHt: 3710,
      montantTtc: 4414.9,
      statut: 'Validé',
      livraison: 'Totale',
      livraisonPrevue: DateTime(2025, 08, 22),
      modePaiement: 'Chèque',
      responsable: 'Meriem B.',
    ),
    BonCommandeRecord(
      numero: 'BC-2025-110',
      dateEmission: DateTime(2025, 07, 29),
      fournisseur: 'Total Energie',
      filiale: 'SOUSSE',
      montantHt: 2640,
      montantTtc: 3141.6,
      statut: 'Annulé',
      livraison: 'Annulée',
      livraisonPrevue: null,
      modePaiement: 'Virement',
      responsable: 'Rami S.',
    ),
    BonCommandeRecord(
      numero: 'BC-2025-101',
      dateEmission: DateTime(2025, 07, 10),
      fournisseur: 'Michelin Tunisie',
      filiale: 'BEN AROUS',
      montantHt: 12480,
      montantTtc: 14851.2,
      statut: 'Validé',
      livraison: 'Totale',
      livraisonPrevue: DateTime(2025, 07, 18),
      modePaiement: 'Virement',
      responsable: 'Ines T.',
    ),
  ];

  final Set<String> _selectedEtats = {};
  DateTime? _startDate;
  DateTime? _endDate;
  late final Map<String, TextEditingController> _columnFilterControllers;
  final Map<String, String> _columnFilters = {
    'statut': '',
    'livraison': '',
    'numero': '',
    'filiale': '',
    'date': '',
    'fournisseur': '',
    'montantHt': '',
    'montantTtc': '',
    'livraisonPrevue': '',
    'modePaiement': '',
    'responsable': '',
  };

  List<BonCommandeRecord> get _filteredRecords {
    return _records.where((record) {
      final matchesEtat =
          _selectedEtats.isEmpty || _selectedEtats.contains(record.livraison);
      final matchesDate = () {
        final bool afterStart = _startDate == null ||
            record.dateEmission.isAfter(_startDate!) ||
            _isSameDay(record.dateEmission, _startDate!);
        final bool beforeEnd = _endDate == null ||
            record.dateEmission.isBefore(_endDate!) ||
            _isSameDay(record.dateEmission, _endDate!);
        return afterStart && beforeEnd;
      }();
      return matchesEtat &&
          matchesDate &&
          _matchesFilter('statut', record.statut) &&
          _matchesFilter('numero', record.numero) &&
          _matchesFilter('filiale', record.filiale) &&
          _matchesFilter(
            'date',
            _formatDate(record.dateEmission),
          ) &&
          _matchesFilter('fournisseur', record.fournisseur) &&
          _matchesFilter('montantHt', record.montantHt.toStringAsFixed(2)) &&
          _matchesFilter('montantTtc', record.montantTtc.toStringAsFixed(2)) &&
          _matchesFilter(
            'livraisonPrevue',
            _formatDate(record.livraisonPrevue),
          ) &&
          _matchesFilter('livraison', record.livraison) &&
          _matchesFilter('modePaiement', record.modePaiement) &&
          _matchesFilter('responsable', record.responsable);
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    _columnFilterControllers = {
      for (final entry in _columnFilters.entries)
        entry.key: TextEditingController(text: entry.value)
          ..addListener(() {
            setState(() {
              _columnFilters[entry.key] =
                  _columnFilterControllers[entry.key]!.text;
            });
          }),
    };
  }

  @override
  Widget build(BuildContext context) {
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
              _buildHeader(context),
              const SizedBox(height: 20),
              _buildFilters(context),
              const SizedBox(height: 16),
              _buildTable(context),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _tableScrollController.dispose();
    for (final controller in _columnFilterControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF0D47A1),
            Color(0xFF42A5F5),
          ],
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
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Historique des bons de commande',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                ),
              ],
            ),
          ),
          FilledButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.file_download_outlined),
            label: const Text('Exporter'),
            style: FilledButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: const Color(0xFF0D47A1),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilters(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 20,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Filtrer les bons',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF0D47A1),
                ),
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _buildDateField(
                  'Date début',
                  _startDate,
                  (picked) => setState(() => _startDate = picked),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildDateField(
                  'Date fin',
                  _endDate,
                  (picked) => setState(() => _endDate = picked),
                ),
              ),
              const SizedBox(width: 16),
              SizedBox(
                width: 240,
                child: _buildEtatSelector(),
              ),
            ],
          ),
        ],
      ),
    );
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  bool _matchesFilter(String key, String value) {
    final filter = _columnFilters[key];
    if (filter == null || filter.trim().isEmpty) return true;
    return value.toLowerCase().contains(filter.trim().toLowerCase());
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '--';
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  Widget _buildDateField(
    String label,
    DateTime? value,
    ValueChanged<DateTime?> onChanged,
  ) {
    return GestureDetector(
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: value ?? DateTime.now(),
          firstDate: DateTime(2020),
          lastDate: DateTime(2100),
        );
        onChanged(picked);
      },
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: const Icon(Icons.calendar_today_outlined, size: 18),
          filled: true,
          fillColor: const Color(0xFFF8FAFF),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: primaryColor, width: 1.4),
          ),
        ),
        child: Text(
          value != null
              ? '${value.day.toString().padLeft(2, '0')}/'
                  '${value.month.toString().padLeft(2, '0')}/'
                  '${value.year}'
              : 'Sélectionner une date',
          style: TextStyle(
            fontWeight: value != null ? FontWeight.w600 : FontWeight.w500,
            color:
                value != null ? const Color(0xFF1F2937) : Colors.grey[500],
          ),
        ),
      ),
    );
  }

  Widget _buildEtatSelector() {
    final bool hasSelection = _selectedEtats.isNotEmpty;
    final String displayText =
        hasSelection ? _selectedEtats.join(', ') : 'Tous les états';

    return GestureDetector(
      onTap: _openEtatSelectorDialog,
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: 'État',
          filled: true,
          fillColor: Colors.white,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: primaryColor, width: 1.4),
          ),
          suffixIcon: const Icon(Icons.keyboard_arrow_down_rounded),
        ),
        child: Text(
          displayText,
          style: TextStyle(
            fontWeight: hasSelection ? FontWeight.w600 : FontWeight.w500,
            color: hasSelection
                ? const Color(0xFF1F2937)
                : Colors.grey[500],
          ),
        ),
      ),
    );
  }

  Future<void> _openEtatSelectorDialog() async {
    final Set<String> tempSelection = Set<String>.from(_selectedEtats);

    final result = await showDialog<Set<String>>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: const Text('Sélectionner les états'),
              content: SizedBox(
                width: 320,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: _etatOptions
                      .map(
                        (etat) => CheckboxListTile(
                          value: tempSelection.contains(etat),
                          onChanged: (checked) {
                            setStateDialog(() {
                              if (checked == true) {
                                tempSelection.add(etat);
                              } else {
                                tempSelection.remove(etat);
                              }
                            });
                          },
                          controlAffinity: ListTileControlAffinity.leading,
                          title: Text(
                            etat,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          dense: true,
                        ),
                      )
                      .toList(),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    tempSelection.clear();
                    setStateDialog(() {});
                  },
                  child: const Text('Réinitialiser'),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Annuler'),
                ),
                ElevatedButton(
                  onPressed: () =>
                      Navigator.of(context).pop(Set<String>.from(tempSelection)),
                  child: const Text('Appliquer'),
                ),
              ],
            );
          },
        );
      },
    );

    if (result != null) {
      setState(() {
        _selectedEtats
          ..clear()
          ..addAll(result);
      });
    }
  }

  Widget _buildTable(BuildContext context) {
    const double tableMinWidth = 1700;
    final bool hasSelection = _selectedBonIds.isNotEmpty;
    return GradientTableCard(
      title: 'Bons enregistrés',
      minTableWidth: tableMinWidth,
      horizontalScrollController: _tableScrollController,
      showHorizontalScrollbar: true,
      leadingHeader: _buildSelectAllCheckbox(),
      trailingActions: _buildSelectionActions(),
      columnFilters: _buildColumnFilters(),
      columns: const [
        TableColumnDefinition(label: 'Statut', width: 120),
        TableColumnDefinition(label: 'N° Bon', width: 120),
        TableColumnDefinition(label: 'Filiale', width: 120),
        TableColumnDefinition(label: 'Date', width: 110),
        TableColumnDefinition(label: 'Fournisseur', width: 210),
        TableColumnDefinition(label: 'Montant H.T', width: 140),
        TableColumnDefinition(label: 'Montant T.T.C', width: 150),
        TableColumnDefinition(label: 'Livraison prévue', width: 150),
        TableColumnDefinition(label: 'Livraison', width: 140),
        TableColumnDefinition(label: 'Mode paiement', width: 140),
        TableColumnDefinition(label: 'Responsable', width: 150),
        TableColumnDefinition(label: 'Actions', width: 110),
      ],
      rows: _filteredRecords
          .map(
            (record) => _BonCommandeRow(
              record: record,
              onView: () {},
              isSelected: _selectedBonIds.contains(record.numero),
              onSelected: (value) => _handleRowSelection(record.numero, value),
            ),
          )
          .toList(),
      emptyPlaceholder: _buildEmptyState(),
    );
  }

  List<Widget> _buildSelectionActions() {
    final bool hasSelection = _selectedBonIds.isNotEmpty;
    final List<Widget> actions = [];

    // Add selection-specific actions only when there's a selection
    if (hasSelection) {
      actions.add(_buildActionButton(Icons.edit_outlined, 'Modifier', () {}));
      actions.add(_buildActionButton(Icons.swap_horiz_outlined, 'Transformer', () {}));
      actions.add(_buildActionButton(Icons.delete_outline, 'Supprimer', () {}));
    }

    // Always add Exporter and Imprimer buttons
    actions.add(_buildActionButton(Icons.file_download_outlined, 'Exporter', () {}));
    actions.add(_buildActionButton(Icons.print_outlined, 'Imprimer', () {}));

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
        foregroundColor: const Color(0xFF0D47A1),
        side: const BorderSide(color: Color(0xFF0D47A1)),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      ),
    );
  }

  Widget _buildSelectAllCheckbox() {
    final int visibleCount = _filteredRecords.length;
    final bool isIndeterminate =
        _selectedBonIds.isNotEmpty && _selectedBonIds.length != visibleCount;
    final bool showChecked =
        visibleCount > 0 && _selectedBonIds.length == visibleCount;

    return Checkbox(
      value: isIndeterminate ? null : showChecked,
      tristate: true,
      checkColor: const Color(0xFF0D47A1),
      fillColor: WidgetStateProperty.all(Colors.white),
      side: const BorderSide(color: Color(0xFF0D47A1), width: 1.4),
      onChanged: (value) {
        setState(() {
          if (value == true) {
            _selectedBonIds
              ..removeWhere(
                  (numero) => !_filteredRecords.any((r) => r.numero == numero))
              ..addAll(_filteredRecords.map((r) => r.numero));
          } else {
            for (final record in _filteredRecords) {
              _selectedBonIds.remove(record.numero);
            }
          }
        });
      },
    );
  }

  void _handleRowSelection(String numero, bool isSelected) {
    setState(() {
      if (isSelected) {
        _selectedBonIds.add(numero);
      } else {
        _selectedBonIds.remove(numero);
      }
    });
  }

  List<Widget> _buildColumnFilters() {
    return [
      _buildColumnFilterField('statut', 'Filtrer'),
      _buildColumnFilterField('numero', 'Filtrer'),
      _buildColumnFilterField('filiale', 'Filtrer'),
      _buildColumnFilterField('date', 'JJ/MM/AAAA'),
      _buildColumnFilterField('fournisseur', 'Filtrer'),
      _buildColumnFilterField('montantHt', 'Filtrer'),
      _buildColumnFilterField('montantTtc', 'Filtrer'),
      _buildColumnFilterField('livraisonPrevue', 'JJ/MM/AAAA'),
      _buildColumnFilterField('livraison', 'Filtrer'),
      _buildColumnFilterField('modePaiement', 'Filtrer'),
      _buildColumnFilterField('responsable', 'Filtrer'),
      const SizedBox.shrink(),
    ];
  }

  Widget _buildColumnFilterField(String key, String hint) {
    final controller = _columnFilterControllers[key];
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

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        children: [
          Icon(Icons.receipt_long_outlined, color: Colors.grey[400], size: 60),
          const SizedBox(height: 12),
          Text(
            'Aucun bon ne correspond aux critères sélectionnés.',
            style: TextStyle(color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }
}

class BonCommandeRecord {
  BonCommandeRecord({
    required this.numero,
    required this.dateEmission,
    required this.fournisseur,
    required this.filiale,
    required this.montantHt,
    required this.montantTtc,
    required this.statut,
    required this.livraison,
    required this.livraisonPrevue,
    required this.modePaiement,
    required this.responsable,
  });

  final String numero;
  final DateTime dateEmission;
  final String fournisseur;
  final String filiale;
  final double montantHt;
  final double montantTtc;
  final String statut;
  final String livraison;
  final DateTime? livraisonPrevue;
  final String modePaiement;
  final String responsable;
}

class _BonCommandeRow extends StatelessWidget {
  const _BonCommandeRow({
    required this.record,
    required this.onView,
    required this.isSelected,
    required this.onSelected,
  });

  final BonCommandeRecord record;
  final VoidCallback onView;
  final bool isSelected;
  final ValueChanged<bool> onSelected;

  Color _statusColor(String statut) {
    switch (statut) {
      case 'Validé':
        return const Color(0xFF2E7D32);
      case 'Annulé':
        return const Color(0xFFC62828);
      case 'En attente':
      default:
        return const Color(0xFFF57C00);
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
          SizedBox(
            width: 120,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: _statusColor(record.statut).withOpacity(0.12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _statusColor(record.statut),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    record.statut,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: _statusColor(record.statut),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 20),
          SizedBox(
            width: 120,
            child: Text(
              record.numero,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Color(0xFF0D47A1),
              ),
            ),
          ),
          const SizedBox(width: 20),
          SizedBox(
            width: 120,
            child: Text(
              record.filiale,
              style: const TextStyle(color: Color(0xFF475467)),
            ),
          ),
          const SizedBox(width: 20),
          SizedBox(
            width: 110,
            child: Text(
              '${record.dateEmission.day.toString().padLeft(2, '0')}/'
              '${record.dateEmission.month.toString().padLeft(2, '0')}/'
              '${record.dateEmission.year}',
              style: const TextStyle(color: Color(0xFF475467)),
            ),
          ),
          const SizedBox(width: 20),
          SizedBox(
            width: 210,
            child: Text(
              record.fournisseur,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Color(0xFF111827),
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 20),
          SizedBox(
            width: 140,
            child: Text(
              '${record.montantHt.toStringAsFixed(2)} TND',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(width: 20),
          SizedBox(
            width: 150,
            child: Text(
              '${record.montantTtc.toStringAsFixed(2)} TND',
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: primaryColor,
              ),
            ),
          ),
          const SizedBox(width: 20),
          SizedBox(
            width: 150,
            child: Text(
              record.livraisonPrevue != null
                  ? '${record.livraisonPrevue!.day.toString().padLeft(2, '0')}/'
                      '${record.livraisonPrevue!.month.toString().padLeft(2, '0')}/'
                      '${record.livraisonPrevue!.year}'
                  : '--',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Color(0xFF475467),
              ),
            ),
          ),
          const SizedBox(width: 20),
          SizedBox(
            width: 140,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFF42A5F5).withOpacity(0.08),
                borderRadius: BorderRadius.circular(20),
                border:
                    Border.all(color: const Color(0xFF42A5F5).withOpacity(0.3)),
              ),
              child: Text(
                record.livraison,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF0D47A1),
                ),
              ),
            ),
          ),
          const SizedBox(width: 20),
          SizedBox(
            width: 140,
            child: Text(
              record.modePaiement,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Color(0xFF111827),
              ),
            ),
          ),
          const SizedBox(width: 20),
          SizedBox(
            width: 150,
            child: Text(
              record.responsable,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Color(0xFF0D47A1),
              ),
            ),
          ),
          const SizedBox(width: 20),
          SizedBox(
            width: 110,
            child: Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: onView,
                icon: const Icon(Icons.visibility_outlined, size: 18),
                label: const Text('Voir'),
                style: TextButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  foregroundColor: const Color(0xFF0D47A1),
                  textStyle: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}


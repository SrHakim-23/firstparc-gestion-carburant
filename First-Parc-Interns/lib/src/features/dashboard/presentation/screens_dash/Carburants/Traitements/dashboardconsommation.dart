import 'package:flutter/material.dart';
import 'package:First_Parc_Web/src/core/constants/constants.dart';
import 'package:First_Parc_Web/src/core/services/dashboard_api_service.dart';
import 'package:First_Parc_Web/src/shared/widgets/gradient_table_card.dart';

const Color _primaryColor = Color(0xFF1565C0);
const Color _secondaryColor = Color(0xFF0D47A1);
const Color _accentColor = Color(0xFF2196F3);
const Color _textColor = Color(0xFF212121);
const Color _subtextColor = Color(0xFF757575);

class DashboardConsommationPage extends StatefulWidget {
  const DashboardConsommationPage({super.key});

  @override
  State<DashboardConsommationPage> createState() => _DashboardConsommationPageState();
}

class _DashboardConsommationPageState extends State<DashboardConsommationPage> {
  // ── state ──────────────────────────────────────────────────────────────────
  bool _isLoading = true;
  String? _loadError;
  ConsommationDashboardDto? _dashboard;

  // ── filtres ────────────────────────────────────────────────────────────────
  int _selectedAnnee = DateTime.now().year;
  int? _selectedMois;
  final List<int> _availableYears = [2023, 2024, 2025, 2026];
  final List<String> _months = [
    'Janvier', 'Février', 'Mars', 'Avril', 'Mai', 'Juin',
    'Juillet', 'Août', 'Septembre', 'Octobre', 'Novembre', 'Décembre'
  ];

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  Future<void> _loadDashboard() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });

    try {
      print('🟢 Chargement du dashboard...');
      
      final dashboard = await DashboardApiService.getConsommationDashboard(
        annee: _selectedAnnee,
        mois: _selectedMois,
      );
      
      setState(() {
        _dashboard = dashboard;
        _isLoading = false;
      });
    } catch (e) {
      print('❌ Erreur: $e');
      setState(() {
        _isLoading = false;
        _loadError = e.toString();
      });
      _snack('Erreur lors du chargement: $e', Colors.red);
    }
  }

  void _snack(String msg, Color color) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: color),
    );
  }

  String _getMonthName(int month) {
    return _months[month - 1];
  }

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
              _buildFilters(),
              const SizedBox(height: 20),
              if (_isLoading) ...[
                const LinearProgressIndicator(minHeight: 4),
                const SizedBox(height: 20),
              ],
              if (_loadError != null) ...[
                Text(_loadError!, style: const TextStyle(color: Colors.red)),
                const SizedBox(height: 20),
              ],
              if (_dashboard != null) ...[
                _buildKPICards(),
                const SizedBox(height: 20),
                _buildMonthlyChart(),
                const SizedBox(height: 20),
                _buildTopVehicules(),
                const SizedBox(height: 20),
                _buildTopChauffeurs(),
              ],
            ],
          ),
        ),
      ),
    );
  }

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
          const Icon(Icons.dashboard, color: Colors.white, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Dashboard Consommation',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700, color: Colors.white)),
                const SizedBox(height: 4),
                Text('Analyse des consommations de carburant',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withOpacity(0.9))),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    return Container(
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
      child: Row(
        children: [
          const Text('Filtrer par :', style: TextStyle(fontWeight: FontWeight.w500)),
          const SizedBox(width: 16),
          DropdownButton<int>(
            value: _selectedAnnee,
            items: _availableYears.map((year) {
              return DropdownMenuItem(value: year, child: Text(year.toString()));
            }).toList(),
            onChanged: (value) {
              if (value != null) {
                setState(() => _selectedAnnee = value);
                _loadDashboard();
              }
            },
          ),
          const SizedBox(width: 16),
          DropdownButton<int>(
            value: _selectedMois,
            hint: const Text('Tous les mois'),
            items: [
              const DropdownMenuItem(value: null, child: Text('Tous les mois')),
              for (int i = 1; i <= 12; i++)
                DropdownMenuItem(value: i, child: Text(_getMonthName(i))),
            ],
            onChanged: (value) {
              setState(() => _selectedMois = value);
              _loadDashboard();
            },
          ),
          const Spacer(),
          if (_selectedMois != null)
            Chip(
              label: Text(_getMonthName(_selectedMois!)),
              onDeleted: () {
                setState(() => _selectedMois = null);
                _loadDashboard();
              },
            ),
        ],
      ),
    );
  }

  Widget _buildKPICards() {
    final d = _dashboard!;
    return Row(
      children: [
        _buildKPICard(
          'Total Litres',
          '${d.totalLitres.toStringAsFixed(2)} L',
          Icons.local_gas_station,
          Colors.blue,
        ),
        _buildKPICard(
          'Total Montant',
          '${d.totalMontant.toStringAsFixed(2)} TND',
          Icons.attach_money,
          Colors.green,
        ),
        _buildKPICard(
          'Nb Opérations',
          d.nombreOperations.toString(),
          Icons.receipt_long,
          Colors.purple,
        ),
      ],
    );
  }

  Widget _buildKPICard(String title, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8),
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
          children: [
            Icon(icon, size: 32, color: color),
            const SizedBox(height: 8),
            Text(title, style: const TextStyle(color: Colors.grey, fontSize: 12)),
            const SizedBox(height: 4),
            Text(value,
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
          ],
        ),
      ),
    );
  }

  Widget _buildMonthlyChart() {
    final data = _dashboard!.monthlyConsommation;
    if (data.isEmpty) {
      return const Center(child: Text('Aucune donnée mensuelle'));
    }
    
    final maxLitres = data.map((e) => e.litres).reduce((a, b) => a > b ? a : b);

    return Container(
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
          const Text('Consommation mensuelle (Litres)',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          SizedBox(
            height: 300,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                width: 800,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: data.map((item) {
                    final height = maxLitres > 0 ? (item.litres / maxLitres) * 250 : 0.0;
                    return Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text('${item.litres.toStringAsFixed(1)} L',
                              style: const TextStyle(fontSize: 10)),
                          const SizedBox(height: 4),
                          Container(
                            height: height,
                            width: 40,
                            decoration: BoxDecoration(
                              color: Colors.blue,
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(item.nomMois.substring(0, 3),
                              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500)),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopVehicules() {
    final vehicules = _dashboard!.topVehicules;
    if (vehicules.isEmpty) {
      return const SizedBox.shrink();
    }
    final maxLitres = vehicules.first.litres;

    return GradientTableCard(
      title: 'Top 5 véhicules consommateurs',
      minTableWidth: 600,
      columns: const [
        TableColumnDefinition(label: 'Véhicule', width: 250),
        TableColumnDefinition(label: 'Litres', width: 120),
        TableColumnDefinition(label: 'Montant (TND)', width: 120),
      ],
      rows: vehicules.map((v) => Container(
        margin: const EdgeInsets.symmetric(vertical: 3),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey[200]!),
        ),
        child: Row(
          children: [
            _cell(250, v.libelle, style: const TextStyle(fontWeight: FontWeight.w500)),
            _cell(120, '${v.litres.toStringAsFixed(2)} L',
                style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
            _cell(120, '${v.montant.toStringAsFixed(2)} TND'),
          ],
        ),
      )).toList(),
    );
  }

  Widget _buildTopChauffeurs() {
  final chauffeurs = _dashboard!.topChauffeurs;
  if (chauffeurs.isEmpty) {
    return const SizedBox.shrink();
  }

  return GradientTableCard(
    title: 'Top 5 chauffeurs consommateurs',
    minTableWidth: 500,
    columns: const [
      TableColumnDefinition(label: 'Chauffeur', width: 280),
      TableColumnDefinition(label: 'Litres', width: 120),
      TableColumnDefinition(label: 'Montant (TND)', width: 140),
    ],
    rows: chauffeurs.map((c) => Container(
      margin: const EdgeInsets.symmetric(vertical: 3),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        children: [
          _cell(280, c.nomComplet, style: const TextStyle(fontWeight: FontWeight.w500)),
          _cell(120, '${c.litres.toStringAsFixed(2)} L',
              style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
          _cell(140, '${c.montant.toStringAsFixed(2)} TND'),
        ],
      ),
    )).toList(),
  );
}


  Widget _cell(double width, dynamic child, {TextStyle? style}) {
    return Padding(
      padding: const EdgeInsets.only(right: 20),
      child: SizedBox(
        width: width,
        child: child is String
            ? Text(child,
                style: style ?? const TextStyle(color: Color(0xFF475467)),
                overflow: TextOverflow.ellipsis)
            : child,
      ),
    );
  }

  Widget _buildMobileLayout() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_loadError != null) {
      return Center(child: Text(_loadError!));
    }
    if (_dashboard == null) {
      return const Center(child: Text('Aucune donnée'));
    }
    
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildHeader(),
          const SizedBox(height: 16),
          _buildFilters(),
          const SizedBox(height: 16),
          _buildKPICards(),
          const SizedBox(height: 16),
          const Text('Consommation mensuelle', style: TextStyle(fontWeight: FontWeight.bold)),
          _buildMonthlyChart(),
          const SizedBox(height: 16),
          const Text('Top véhicules', style: TextStyle(fontWeight: FontWeight.bold)),
          ..._dashboard!.topVehicules.map((v) => Card(
            child: ListTile(
              title: Text(v.libelle),
              trailing: Text('${v.litres.toStringAsFixed(2)} L'),
            ),
          )),
          const SizedBox(height: 16),
          const Text('Top chauffeurs', style: TextStyle(fontWeight: FontWeight.bold)),
          ..._dashboard!.topChauffeurs.map((c) => Card(
            child: ListTile(
              title: Text(c.nomComplet),
              trailing: Text('${c.litres.toStringAsFixed(2)} L'),
            ),
          )),
        ],
      ),
    );
  }
} 
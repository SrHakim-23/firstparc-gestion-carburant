import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class TableauDeBordGrid extends StatelessWidget {
  final Function(String) onCarreauSelected;
  final Function() onBackPressed;

  const TableauDeBordGrid({
    Key? key,
    required this.onCarreauSelected,
    required this.onBackPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 600;
    final crossAxisCount = isSmallScreen ? 2 : 3;

    // Define the carreaux for Tableau de Bord
    final List<Map<String, dynamic>> carreaux = [
      {
        'title': 'Gestion de Maintenance',
        'icon': Icons.build,
        'color': Colors.blue.shade700,
        'description': 'Suivi et analyse de la maintenance véhicule',
        'route': '/maintenance-dashboard',
      },
      {
        'title': 'Gestion de Carburant',
        'icon': Icons.local_gas_station,
        'color': Colors.green.shade700,
        'description': 'Consommation et optimisation carburant',
        'route': '/carburant-dashboard',
      },
      {
        'title': 'Gestion Administrative',
        'icon': Icons.admin_panel_settings,
        'color': Colors.orange.shade700,
        'description': 'Documents, assurances et administration',
        'route': '/admin-dashboard',
      },
      {
        'title': 'Tableau Achats',
        'icon': Icons.shopping_cart,
        'color': Colors.purple.shade700,
        'description': 'Analytique des achats et fournisseurs',
        'route': '/achats-dashboard',
      },
      {
        'title': 'Tableau Réparations',
        'icon': Icons.handyman,
        'color': Colors.red.shade700,
        'description': 'Suivi des réparations et interventions',
        'route': '/reparations-dashboard',
      },
      {
        'title': 'Tableau Exploitation',
        'icon': Icons.work,
        'color': Colors.teal.shade700,
        'description': 'Performance et exploitation des missions',
        'route': '/exploitation-dashboard',
      },
      {
        'title': 'Tableau Facturation',
        'icon': Icons.receipt_long,
        'color': Colors.indigo.shade700,
        'description': 'Chiffre d\'affaires et facturation',
        'route': '/facturation-dashboard',
      },
      {
        'title': 'Tableau Trésorerie',
        'icon': Icons.monetization_on,
        'color': Colors.amber.shade700,
        'description': 'Flux financiers et trésorerie',
        'route': '/tresorerie-dashboard',
      },
      {
        'title': 'Tableau Budgétaire',
        'icon': Icons.account_balance_wallet,
        'color': Colors.deepOrange.shade700,
        'description': 'Suivi budgétaire et analyse',
        'route': '/budget-dashboard',
      },
    ];

    return Column(
      children: [
        // Header with back button
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.blue.shade50,
            border: Border(bottom: BorderSide(color: Colors.grey.shade300)),
          ),
          child: Row(
            children: [
              IconButton(
                icon: Icon(Icons.arrow_back, color: Colors.blue.shade700),
                onPressed: onBackPressed,
                tooltip: 'Retour au menu principal',
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tableau de Bord',
                      style: GoogleFonts.poppins(
                        fontSize: isSmallScreen ? 18 : 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue.shade700,
                      ),
                    ),
                    Text(
                      'Vue d\'ensemble des performances',
                      style: GoogleFonts.poppins(
                        fontSize: isSmallScreen ? 12 : 14,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              _buildStatsIndicator(),
            ],
          ),
        ),

        // Grid of carreaux
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.grey.shade50, Colors.grey.shade100],
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  // Quick stats row
                  if (!isSmallScreen) _buildQuickStats(),
                  const SizedBox(height: 16),

                  

                  Expanded(
                    child: GridView.builder(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                        childAspectRatio: isSmallScreen ? 0.9 : 1.1,
                      ),
                      itemCount: carreaux.length,
                      itemBuilder: (context, index) {
                        final carreau = carreaux[index];
                        return _buildCarreauCard(
                          title: carreau['title'],
                          icon: carreau['icon'],
                          color: carreau['color'],
                          description: carreau['description'],
                          onTap: () => onCarreauSelected(carreau['route']),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatsIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.green.shade200),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: Colors.green,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            'En ligne',
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Colors.green.shade800,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStats() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 2)),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem('Véhicules', '24', Icons.directions_car, Colors.blue),
          _buildStatItem('Missions', '156', Icons.assignment, Colors.green),
          _buildStatItem('Alertes', '3', Icons.warning, Colors.orange),
          _buildStatItem('Efficacité', '92%', Icons.trending_up, Colors.purple),
        ],
      ),
    );
  }

  Widget _buildStatItem(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 20, color: color),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey.shade600),
        ),
      ],
    );
  } 

  Widget _buildCarreauCard({
    required String title,
    required IconData icon,
    required Color color,
    required String description,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [color.withOpacity(0.05), color.withOpacity(0.15)],
            ),
            border: Border.all(color: color.withOpacity(0.2), width: 1),
          ),
          child: Stack(
            children: [
              Positioned(
                top: -10,
                right: -10,
                child: Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(icon, size: 28, color: color),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      title,
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade800,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      description,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                        height: 1.4,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Accéder',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: color,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(Icons.arrow_forward_ios, size: 12, color: color),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

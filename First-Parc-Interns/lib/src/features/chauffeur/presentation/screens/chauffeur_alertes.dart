import 'package:flutter/material.dart';

class ChauffeurAlertesPage extends StatelessWidget {
  const ChauffeurAlertesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes alertes'),
        backgroundColor: const Color(0xFF0D47A1),
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildAlerteCard(
            context,
            titre: 'Vidange dans 500 km',
            message: 'Votre véhicule Renault Clio nécessite une vidange dans 500 km.',
            date: '12/05/2026',
            type: 'entretien',
            action: () => _showDetails(context, 'Vidange', 'Programmez une vidange dès que possible.'),
          ),
          _buildAlerteCard(
            context,
            titre: 'Carte carburant arrive à expiration',
            message: 'Votre carte carburant expire dans 15 jours.',
            date: '10/05/2026',
            type: 'carte',
            action: () => _showDetails(context, 'Carte carburant', 'Contactez l\'administrateur pour renouveler votre carte.'),
          ),
          _buildAlerteCard(
            context,
            titre: 'Consommation anormale détectée',
            message: 'Consommation 30% supérieure à la moyenne.',
            date: '08/05/2026',
            type: 'consommation',
            action: () => _showDetails(context, 'Consommation anormale', 'Vérifiez votre conduite ou faites contrôler le véhicule.'),
          ),
        ],
      ),
    );
  }

  Widget _buildAlerteCard(
    BuildContext context, {
    required String titre,
    required String message,
    required String date,
    required String type,
    required VoidCallback action,
  }) {
    Color color;
    IconData icon;
    
    switch (type) {
      case 'entretien':
        color = Colors.orange;
        icon = Icons.build;
        break;
      case 'carte':
        color = Colors.blue;
        icon = Icons.credit_card;
        break;
      case 'consommation':
        color = Colors.red;
        icon = Icons.local_gas_station;
        break;
      default:
        color = Colors.grey;
        icon = Icons.notifications;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: action,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      titre,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      message,
                      style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      date,
                      style: const TextStyle(color: Colors.grey, fontSize: 11),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: Colors.grey.shade400),
            ],
          ),
        ),
      ),
    );
  }

  void _showDetails(BuildContext context, String titre, String details) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(titre),
        content: Text(details),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              // TODO: Marquer comme traité
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Alerte prise en compte'), backgroundColor: Colors.green),
              );
            },
            child: const Text('Traité'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }
}
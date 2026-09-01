import 'package:flutter/material.dart';
import 'package:First_Parc_Web/src/core/constants/constants.dart';
import 'package:First_Parc_Web/src/core/services/mission_api_service.dart';
import 'package:First_Parc_Web/src/core/services/chauffeur_api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
class ChauffeurMissionsPage extends StatefulWidget {
  const ChauffeurMissionsPage({super.key});

  @override
  State<ChauffeurMissionsPage> createState() => _ChauffeurMissionsPageState();
}

class _ChauffeurMissionsPageState extends State<ChauffeurMissionsPage> {
  List<MissionDto> _missions = [];
  bool _isLoading = true;
  String? _chauffeurMatricule;

  @override
  void initState() {
    super.initState();
    _loadChauffeurInfo();
  }

Future<void> _loadChauffeurInfo() async {
  try {
    // ✅ Lire le chauffeur connecté depuis SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    final matricule = prefs.getString('chauffeur_matricule');
    
    if (matricule != null && matricule.isNotEmpty) {
      setState(() {
        _chauffeurMatricule = matricule;
      });
      await _loadMissions();
    } else {
      // Fallback: prendre le premier chauffeur (optionnel)
      final chauffeurs = await ChauffeurApiService.getAllChauffeurs();
      if (chauffeurs.isNotEmpty) {
        setState(() {
          _chauffeurMatricule = chauffeurs.first.matricule;
        });
        await _loadMissions();
      } else {
        setState(() => _isLoading = false);
      }
    }
  } catch (e) {
    print('Erreur: $e');
    setState(() => _isLoading = false);
  }
}

  Future<void> _loadMissions() async {
    try {
      final allMissions = await MissionApiService.getAllMissions();
      setState(() {
        _missions = allMissions.where((m) => m.chauffeurMatricule == _chauffeurMatricule).toList();
        _isLoading = false;
      });
    } catch (e) {
      print('Erreur chargement missions: $e');
      setState(() => _isLoading = false);
    }
  }

Future<void> _demarrerMission(MissionDto mission) async {
  showDialog(
    context: context,
    builder: (BuildContext ctx) {
      return AlertDialog(
        title: const Text('Démarrer la mission'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Mission: ${mission.numeroMission}'),
            const SizedBox(height: 8),
            Text('De ${mission.pointDepart} à ${mission.pointArrivee}'),
            const SizedBox(height: 16),
            const Text(
              'Voulez-vous vraiment démarrer cette mission ?',
              style: TextStyle(fontSize: 14),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                await MissionApiService.updateStatut(mission.id, 'En cours');
                await _loadMissions();
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Mission démarrée avec succès')),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Erreur: $e'), backgroundColor: Colors.red),
                  );
                }
              }
            },
            child: const Text('Démarrer'),
          ),
        ],
      );
    },
  );
}

Future<void> _terminerMission(MissionDto mission) async {
  showDialog(
    context: context,
    builder: (BuildContext ctx) {
      return AlertDialog(
        title: const Text('Terminer la mission'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Mission: ${mission.numeroMission}'),
            const SizedBox(height: 8),
            Text('De ${mission.pointDepart} à ${mission.pointArrivee}'),
            const SizedBox(height: 16),
            const Text(
              'Voulez-vous vraiment terminer cette mission ?',
              style: TextStyle(fontSize: 14),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                await MissionApiService.updateStatut(mission.id, 'Terminée');
                await _loadMissions();
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Mission terminée avec succès')),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Erreur: $e'), backgroundColor: Colors.red),
                  );
                }
              }
            },
            child: const Text('Terminer'),
          ),
        ],
      );
    },
  );
}

  String _fmtDate(DateTime d) {
    return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
  }

  Color _getStatutColor(String statut) {
    switch (statut) {
      case 'Planifiée': return Colors.blue;
      case 'En cours': return Colors.orange;
      case 'Terminée': return Colors.green;
      case 'Annulée': return Colors.red;
      default: return Colors.grey;
    }
  }

  IconData _getStatutIcon(String statut) {
    switch (statut) {
      case 'Planifiée': return Icons.schedule;
      case 'En cours': return Icons.play_arrow;
      case 'Terminée': return Icons.check;
      case 'Annulée': return Icons.cancel;
      default: return Icons.help;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes missions'),
        backgroundColor: const Color(0xFF0D47A1),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadMissions,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _missions.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.directions_car, size: 64, color: Colors.grey),
                      SizedBox(height: 16),
                      Text('Aucune mission assignée'),
                      SizedBox(height: 8),
                      Text(
                        'Les missions qui vous seront assignées apparaîtront ici',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadMissions,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _missions.length,
                    itemBuilder: (context, index) {
                      final mission = _missions[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ExpansionTile(
                          leading: CircleAvatar(
                            backgroundColor: _getStatutColor(mission.statut ?? 'Planifiée'),
                            child: Icon(
                              _getStatutIcon(mission.statut ?? 'Planifiée'),
                              color: Colors.white,
                            ),
                          ),
                          title: Text(
                            mission.numeroMission,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            '${_fmtDate(mission.dateMission)} - ${mission.pointDepart} → ${mission.pointArrivee}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: _getStatutColor(mission.statut ?? 'Planifiée').withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              mission.statut ?? 'Planifiée',
                              style: TextStyle(
                                color: _getStatutColor(mission.statut ?? 'Planifiée'),
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _detailRow('Point de départ', mission.pointDepart),
                                  const SizedBox(height: 8),
                                  _detailRow("Point d'arrivée", mission.pointArrivee),
                                  const SizedBox(height: 8),
                                  _detailRow('Date mission', _fmtDate(mission.dateMission)),
                                  const SizedBox(height: 8),
                                  _detailRow('Kilométrage départ', mission.kilometrageDepart.toString()),
                                  if (mission.kilometrageArrivee != null) ...[
                                    const SizedBox(height: 8),
                                    _detailRow('Kilométrage arrivée', mission.kilometrageArrivee.toString()),
                                    const SizedBox(height: 8),
                                    _detailRow('Distance parcourue', 
                                      '${mission.kilometrageArrivee! - mission.kilometrageDepart} km'),
                                  ],
                                  if (mission.observations != null && mission.observations!.isNotEmpty) ...[
                                    const SizedBox(height: 8),
                                    _detailRow('Observations', mission.observations!),
                                  ],
                                  const SizedBox(height: 16),
                                  if (mission.statut == 'Planifiée')
                                    SizedBox(
                                      width: double.infinity,
                                      child: ElevatedButton.icon(
                                        onPressed: () => _demarrerMission(mission),
                                        icon: const Icon(Icons.play_arrow),
                                        label: const Text('Démarrer la mission'),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.orange,
                                          foregroundColor: Colors.white,
                                          padding: const EdgeInsets.symmetric(vertical: 12),
                                        ),
                                      ),
                                    ),
                                  if (mission.statut == 'En cours')
                                    SizedBox(
                                      width: double.infinity,
                                      child: ElevatedButton.icon(
                                        onPressed: () => _terminerMission(mission),
                                        icon: const Icon(Icons.check),
                                        label: const Text('Terminer la mission'),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.green,
                                          foregroundColor: Colors.white,
                                          padding: const EdgeInsets.symmetric(vertical: 12),
                                        ),
                                      ),
                                    ),
                                  if (mission.statut == 'Terminée')
                                    Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.symmetric(vertical: 12),
                                      decoration: BoxDecoration(
                                        color: Colors.green.withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: const Center(
                                        child: Text(
                                          'Mission terminée',
                                          style: TextStyle(color: Colors.green, fontWeight: FontWeight.w600),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 130,
          child: Text(
            '$label :',
            style: const TextStyle(color: Colors.grey, fontSize: 13),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13),
          ),
        ),
      ],
    );
  }
}
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:First_Parc_Web/src/core/services/mission_api_service.dart';

class ChauffeurDashboard extends StatefulWidget {
  const ChauffeurDashboard({super.key});

  @override
  State<ChauffeurDashboard> createState() => _ChauffeurDashboardState();
}

class _ChauffeurDashboardState extends State<ChauffeurDashboard> {
  String _chauffeurNom = '';
  String _chauffeurPrenom = '';
  String _chauffeurMatricule = '';
  
  // Variables pour les missions
  int _missionsEnCours = 0;
  int _missionsTerminees = 0;
  bool _isLoadingMissions = true;
  List<MissionDto> _mesMissions = [];

  @override
  void initState() {
    super.initState();
    _loadChauffeurInfo();
  }

  Future<void> _loadChauffeurInfo() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _chauffeurNom = prefs.getString('chauffeur_nom') ?? '';
      _chauffeurPrenom = prefs.getString('chauffeur_prenom') ?? '';
      _chauffeurMatricule = prefs.getString('chauffeur_matricule') ?? '';
    });
    
    // Charger les missions après avoir le matricule
    if (_chauffeurMatricule.isNotEmpty) {
      await _loadMissions();
    }
  }

  Future<void> _loadMissions() async {
    setState(() => _isLoadingMissions = true);
    try {
      final allMissions = await MissionApiService.getAllMissions();
      
      // Filtrer les missions du chauffeur connecté
      final missionsChauffeur = allMissions.where((m) => 
        m.chauffeurMatricule == _chauffeurMatricule
      ).toList();
      
      // Compter selon le statut
      final enCours = missionsChauffeur.where((m) => m.statut == 'En cours').length;
      final terminees = missionsChauffeur.where((m) => m.statut == 'Terminée').length;
      
      setState(() {
        _mesMissions = missionsChauffeur;
        _missionsEnCours = enCours;
        _missionsTerminees = terminees;
        _isLoadingMissions = false;
      });
    } catch (e) {
      print('Erreur chargement missions: $e');
      setState(() => _isLoadingMissions = false);
    }
  }

  Future<void> _deconnexion() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    Navigator.pushReplacementNamed(context, '/login');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FC),
      appBar: AppBar(
        title: const Text('Espace Chauffeur'),
        backgroundColor: const Color(0xFF0D47A1),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadMissions,
            tooltip: 'Rafraîchir',
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _deconnexion,
            tooltip: 'Déconnexion',
          ),
        ],
      ),
      drawer: _buildDrawer(context),
      body: RefreshIndicator(
        onRefresh: _loadMissions,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildWelcomeCard(),
              const SizedBox(height: 24),
              _buildStatsCards(),
              const SizedBox(height: 24),
              _buildQuickActions(),
              const SizedBox(height: 24),
              _buildRecentMissions(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF0D47A1), Color(0xFF2196F3)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                CircleAvatar(
                  backgroundColor: Colors.white,
                  radius: 30,
                  child: Icon(
                    Icons.person,
                    size: 40,
                    color: const Color(0xFF0D47A1),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '$_chauffeurPrenom $_chauffeurNom',
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                ),
                Text(
                  'Matricule: $_chauffeurMatricule',
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.dashboard),
            title: const Text('Accueil'),
            tileColor: Colors.blue.shade50,
            onTap: () {
              Navigator.pop(context);
              Navigator.pushReplacementNamed(context, '/chauffeur-dashboard');
            },
          ),
          ListTile(
            leading: const Icon(Icons.map),
            title: const Text('Mes missions'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/chauffeur-missions');
            },
          ),
          ListTile(
            leading: const Icon(Icons.local_gas_station),
            title: const Text('Carburant'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/chauffeur-consommation');
            },
          ),
          ListTile(
            leading: const Icon(Icons.notifications),
            title: const Text('Mes alertes'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/chauffeur-alertes');
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text('Déconnexion', style: TextStyle(color: Colors.red)),
            onTap: _deconnexion,
          ),
        ],
      ),
    );
  }

  Widget _buildWelcomeCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0D47A1), Color(0xFF2196F3)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 35,
            backgroundColor: Colors.white,
            child: Icon(
              Icons.person,
              size: 45,
              color: const Color(0xFF0D47A1),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Bonjour,',
                  style: TextStyle(color: Colors.white.withOpacity(0.9)),
                ),
                Text(
                  '$_chauffeurPrenom $_chauffeurNom',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                Text(
                  'Matricule: $_chauffeurMatricule',
                  style: TextStyle(color: Colors.white.withOpacity(0.8)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsCards() {
    if (_isLoadingMissions) {
      return Row(
        children: [
          Expanded(
            child: _buildStatCard(
              title: 'Missions en cours',
              value: '...',
              icon: Icons.play_circle_outline,
              color: Colors.orange,
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: _buildStatCard(
              title: 'Missions terminées',
              value: '...',
              icon: Icons.check_circle_outline,
              color: Colors.green,
            ),
          ),
        ],
      );
    }

    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            title: 'Missions en cours',
            value: _missionsEnCours.toString(),
            icon: Icons.play_circle_outline,
            color: Colors.orange,
          ),
        ),
        const SizedBox(width: 18),
        Expanded(
          child: _buildStatCard(
            title: 'Missions terminées',
            value: _missionsTerminees.toString(),
            icon: Icons.check_circle_outline,
            color: Colors.green,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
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
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Actions rapides',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildActionButton(
                  icon: Icons.map,
                  label: 'Voir missions',
                  color: Colors.blue,
                  onTap: () => Navigator.pushNamed(context, '/chauffeur-missions'),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildActionButton(
                  icon: Icons.local_gas_station,
                  label: 'Carburant',
                  color: Colors.green,
                  onTap: () => Navigator.pushNamed(context, '/chauffeur-consommation'),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildActionButton(
                  icon: Icons.notifications,
                  label: 'Alertes',
                  color: Colors.orange,
                  onTap: () => Navigator.pushNamed(context, '/chauffeur-alertes'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(color: color, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentMissions() {
    if (_isLoadingMissions) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Center(child: CircularProgressIndicator()),
      );
    }

    // Prendre les 3 missions les plus récentes (en cours ou terminées)
    final recentMissions = _mesMissions
        .where((m) => m.statut == 'En cours' || m.statut == 'Terminée')
        .toList()
        .reversed
        .take(3)
        .toList();

    if (recentMissions.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Column(
          children: [
            Icon(Icons.directions_car, size: 48, color: Colors.grey),
            SizedBox(height: 8),
            Text('Aucune mission récente', style: TextStyle(color: Colors.grey)),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Missions récentes',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          ...recentMissions.map((mission) => _buildMissionItem(mission)),
        ],
      ),
    );
  }

  Widget _buildMissionItem(MissionDto mission) {
    final isEnCours = mission.statut == 'En cours';
    final date = mission.dateMission;
    final formattedDate = '${date.day}/${date.month}/${date.year}';
    
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: isEnCours ? Colors.orange : Colors.green,
        child: Icon(
          isEnCours ? Icons.play_arrow : Icons.check,
          color: Colors.white,
          size: 20,
        ),
      ),
      title: Text('${mission.numeroMission} - $formattedDate'),
      subtitle: Text('${mission.pointDepart} → ${mission.pointArrivee}'),
      trailing: Text(
        mission.statut ?? 'Planifiée',
        style: TextStyle(
          color: isEnCours ? Colors.orange : Colors.green,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
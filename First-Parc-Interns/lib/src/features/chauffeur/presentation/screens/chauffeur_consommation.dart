import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';  // ⬅️ AJOUTEZ CET IMPORT
import 'package:First_Parc_Web/src/core/constants/constants.dart';
import 'package:First_Parc_Web/src/core/services/consommation_api_service.dart';
import 'package:First_Parc_Web/src/core/services/vehicule_api_service.dart';
import 'package:First_Parc_Web/src/core/services/affectation_api_service.dart';
import 'package:First_Parc_Web/src/core/services/type_carburant_api_service.dart';

class ChauffeurConsommationPage extends StatefulWidget {
  const ChauffeurConsommationPage({super.key});

  @override
  State<ChauffeurConsommationPage> createState() => _ChauffeurConsommationPageState();
}

class _ChauffeurConsommationPageState extends State<ChauffeurConsommationPage> {
  final _formKey = GlobalKey<FormState>();
  final _prixController = TextEditingController();
  final _kilometrageController = TextEditingController();
  final _observationsController = TextEditingController();
  
  String? _selectedVehiculeImmatriculation;
  String? _chauffeurMatricule;
  String? _chauffeurNom;
  DateTime _dateOperation = DateTime.now();
  bool _isLoading = false;
  
  // Données
  List<VehiculeDto> _vehicules = [];
  List<AffectationCompleteDto> _affectations = [];
  List<TypeCarburantDto> _typesCarburant = [];
  String? _vehiculeTypeCarburant;
  double? _prixLitreCarburant;
  double? _quantiteCalculee;
  double? _montantTotal;
  
  // Variables pour l'affichage
  String? _vehiculeAffecteImmatriculation;
  int? _kilometrageActuelVehicule;

  @override
  void initState() {
    super.initState();
    _loadChauffeurInfo();  // Charge depuis SharedPreferences
    _loadData();
  }

  // ⬅️ MODIFIEZ CETTE MÉTHODE
  Future<void> _loadChauffeurInfo() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _chauffeurMatricule = prefs.getString('chauffeur_matricule') ?? '';
      _chauffeurNom = prefs.getString('chauffeur_prenom') ?? '' + ' ' + (prefs.getString('chauffeur_nom') ?? '');
    });
    print('Chauffeur connecté: $_chauffeurMatricule - $_chauffeurNom');
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final vehicules = await VehiculeApiService.getVehicules();
      final affectations = await AffectationCompleteApiService.getAllAffectations();
      final typesCarburant = await TypeCarburantApiService.getTypesCarburant();
      
      setState(() {
        _vehicules = vehicules;
        _affectations = affectations;
        _typesCarburant = typesCarburant;
      });
      
      // ⬅️ APRÈS CHARGEMENT, TROUVER LE VÉHICULE AFFECTÉ
      _findVehiculeAffecte();
      
      setState(() => _isLoading = false);
    } catch (e) {
      setState(() => _isLoading = false);
      _showSnackBar('Erreur chargement données: $e', Colors.red);
    }
  }

  // ⬅️ NOUVELLE MÉTHODE : Trouver le véhicule affecté au chauffeur connecté
  void _findVehiculeAffecte() {
    if (_chauffeurMatricule == null || _chauffeurMatricule!.isEmpty) return;
    
    // Chercher l'affectation active du chauffeur connecté
    final affectationActive = _affectations.firstWhere(
      (a) => a.chauffeurMatricule == _chauffeurMatricule && 
             (a.dateFin == null || a.dateFin!.isAfter(DateTime.now())),
      orElse: () => AffectationCompleteDto(
        id: -1,
        chauffeurMatricule: '',
        vehiculeImmatriculation: '',
        dateDebut: DateTime.now(),
        kilometrageDepart: 0,
      ),
    );
    
    if (affectationActive.id != -1) {
      setState(() {
        _vehiculeAffecteImmatriculation = affectationActive.vehiculeImmatriculation;
        _selectedVehiculeImmatriculation = _vehiculeAffecteImmatriculation;
        
        // Récupérer les infos du véhicule
        final vehicule = _vehicules.firstWhere(
          (v) => v.immatriculation == _vehiculeAffecteImmatriculation,
          orElse: () => VehiculeDto(
            immatriculation: '',
            dateAchat: DateTime.now(),
            indexInitial: 0,
            kilometrageActuel: 0,
          ),
        );
        
        _kilometrageActuelVehicule = vehicule.kilometrageActuel;
        _vehiculeTypeCarburant = vehicule.typeCarburant;
        _prixLitreCarburant = _getPrixLitreCarburant(_vehiculeTypeCarburant);
      });
      
      print('Véhicule affecté trouvé: $_vehiculeAffecteImmatriculation');
      print('Kilométrage actuel: $_kilometrageActuelVehicule');
    } else {
      print('Aucune affectation active trouvée pour le chauffeur $_chauffeurMatricule');
    }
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

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    
    if (_selectedVehiculeImmatriculation == null) {
      _showSnackBar('Veuillez sélectionner un véhicule', Colors.orange);
      return;
    }
    
    if (_quantiteCalculee == null || _quantiteCalculee! <= 0) {
      _showSnackBar('Veuillez saisir un montant valide', Colors.orange);
      return;
    }
    
    final kilometrageSaisi = int.tryParse(_kilometrageController.text);
    if (kilometrageSaisi == null || kilometrageSaisi <= 0) {
      _showSnackBar('Veuillez saisir un kilométrage valide', Colors.orange);
      return;
    }
    
    // Vérification kilométrage
    if (_kilometrageActuelVehicule != null && kilometrageSaisi <= _kilometrageActuelVehicule!) {
      _showSnackBar(
        'Le kilométrage saisi ($kilometrageSaisi km) doit être supérieur au kilométrage actuel (${_kilometrageActuelVehicule} km)',
        Colors.orange,
      );
      return;
    }

    setState(() => _isLoading = true);
    
    try {
      final dto = CreateConsommationDto(
        chauffeurMatricule: _chauffeurMatricule!,
        vehiculeImmatriculation: _selectedVehiculeImmatriculation!,
        dateOperation: _dateOperation.toUtc(),
        kilometrage: kilometrageSaisi,
        quantite: _quantiteCalculee!,
        prixUnitaire: _prixLitreCarburant,
        typeCarburant: _vehiculeTypeCarburant,
        observations: _observationsController.text.trim().isEmpty ? null : _observationsController.text.trim(),
      );
      
      await ConsommationApiService.createConsommation(dto);
      
      // Mettre à jour le kilométrage du véhicule
      await _updateVehiculeKilometrage(kilometrageSaisi);
      
      if (mounted) {
        _showSnackBar('Consommation déclarée avec succès', Colors.green);
        _resetForm();
        Navigator.pop(context);
      }
    } catch (e) {
      _showSnackBar('Erreur: $e', Colors.red);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _updateVehiculeKilometrage(int nouveauKilometrage) async {
    try {
      final vehicule = await VehiculeApiService.getVehiculeByImmatriculation(_selectedVehiculeImmatriculation!);
      if (vehicule != null) {
        final updatedVehicule = VehiculeDto(
          immatriculation: vehicule.immatriculation,
          numeroCarteGrise: vehicule.numeroCarteGrise,
          marqueVehicule: vehicule.marqueVehicule,
          typeVehicule: vehicule.typeVehicule,
          typeCarburant: vehicule.typeCarburant,
          dateAchat: vehicule.dateAchat,
          indexInitial: vehicule.indexInitial,
          kilometrageActuel: nouveauKilometrage,
          consommationMoyenne: vehicule.consommationMoyenne,
          assurance: vehicule.assurance,
          statut: vehicule.statut,
          observations: vehicule.observations,
        );
        await VehiculeApiService.updateVehicule(_selectedVehiculeImmatriculation!, updatedVehicule);
      }
    } catch (e) {
      print('Erreur mise à jour kilométrage: $e');
    }
  }

  void _resetForm() {
    _prixController.clear();
    _kilometrageController.clear();
    _observationsController.clear();
    setState(() {
      _dateOperation = DateTime.now();
      _quantiteCalculee = null;
      _montantTotal = null;
    });
  }

  void _showSnackBar(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: color),
    );
  }

  @override
  void dispose() {
    _prixController.dispose();
    _kilometrageController.dispose();
    _observationsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Déclarer consommation'),
        backgroundColor: const Color(0xFF0D47A1),
        foregroundColor: Colors.white,
        actions: [
          if (_chauffeurNom != null)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: Text(
                  _chauffeurNom!,
                  style: const TextStyle(fontSize: 14),
                ),
              ),
            ),
        ],
      ),
      body: _isLoading && _vehicules.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    // Carte du véhicule affecté
                    if (_vehiculeAffecteImmatriculation != null)
                      Card(
                        color: Colors.blue.shade50,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            children: [
                              const Icon(Icons.directions_car, color: Colors.blue),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Véhicule affecté',
                                      style: TextStyle(fontWeight: FontWeight.bold),
                                    ),
                                    Text(
                                      _vehiculeAffecteImmatriculation!,
                                      style: const TextStyle(fontSize: 16),
                                    ),
                                    if (_vehiculeTypeCarburant != null)
                                      Text(
                                        'Carburant: $_vehiculeTypeCarburant',
                                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                                      ),
                                    if (_kilometrageActuelVehicule != null)
                                      Text(
                                        'Kilométrage actuel: ${_kilometrageActuelVehicule} km',
                                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    
                    const SizedBox(height: 16),
                    
                    Card(
                      elevation: 4,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          children: [
                            // Montant
                            TextFormField(
                              controller: _prixController,
                              keyboardType: TextInputType.numberWithOptions(decimal: true),
                              decoration: const InputDecoration(
                                labelText: 'Montant (TND) *',
                                border: OutlineInputBorder(),
                                prefixIcon: Icon(Icons.attach_money),
                                suffixText: 'TND',
                              ),
                              onChanged: _onPrixChanged,
                              validator: (v) {
                                if (v == null || v.isEmpty) return 'Champ obligatoire';
                                final prix = double.tryParse(v);
                                if (prix == null || prix <= 0) return 'Montant invalide';
                                return null;
                              },
                            ),
                            
                            // Quantité calculée
                            if (_quantiteCalculee != null) ...[
                              const SizedBox(height: 16),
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
                                          const Text(
                                            'Quantité calculée',
                                            style: TextStyle(fontSize: 12, color: Colors.grey),
                                          ),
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
                            ],
                            
                            const SizedBox(height: 16),
                            
                            // Kilométrage
                            TextFormField(
                              controller: _kilometrageController,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                labelText: 'Kilométrage actuel *',
                                border: const OutlineInputBorder(),
                                prefixIcon: const Icon(Icons.speed),
                                helperText: _kilometrageActuelVehicule != null 
                                    ? 'Doit être supérieur à ${_kilometrageActuelVehicule} km'
                                    : null,
                              ),
                              validator: (v) {
                                if (v == null || v.isEmpty) return 'Champ obligatoire';
                                final km = int.tryParse(v);
                                if (km == null || km <= 0) return 'Kilométrage invalide';
                                if (_kilometrageActuelVehicule != null && km <= _kilometrageActuelVehicule!) {
                                  return 'Doit être supérieur à ${_kilometrageActuelVehicule} km';
                                }
                                return null;
                              },
                            ),
                            
                            const SizedBox(height: 16),
                            
                            // Date
                            ListTile(
                              title: const Text('Date de l\'opération'),
                              subtitle: Text(
                                '${_dateOperation.day}/${_dateOperation.month}/${_dateOperation.year}',
                                style: const TextStyle(fontSize: 16),
                              ),
                              trailing: IconButton(
                                icon: const Icon(Icons.calendar_today),
                                onPressed: () async {
                                  final date = await showDatePicker(
                                    context: context,
                                    initialDate: DateTime.now(),
                                    firstDate: DateTime(2022),
                                    lastDate: DateTime.now(),
                                  );
                                  if (date != null) setState(() => _dateOperation = date);
                                },
                              ),
                            ),
                            
                            const SizedBox(height: 16),
                            
                            // Observations
                            TextFormField(
                              controller: _observationsController,
                              maxLines: 3,
                              decoration: const InputDecoration(
                                labelText: 'Observations',
                                border: OutlineInputBorder(),
                                alignLabelWithHint: true,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 20),
                    
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.pop(context),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                            ),
                            child: const Text('Annuler'),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _submit,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                            ),
                            child: _isLoading
                                ? const CircularProgressIndicator(color: Colors.white)
                                : const Text('Valider'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
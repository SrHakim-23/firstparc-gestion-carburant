import 'package:flutter/material.dart';

import 'package:First_Parc_Web/src/core/constants/constants.dart';
import 'package:First_Parc_Web/src/core/services/filiale_api_service.dart';
import 'package:First_Parc_Web/src/core/services/activite_filiale_api_service.dart';
import 'package:First_Parc_Web/src/core/services/client_api_service.dart';
import 'package:First_Parc_Web/src/core/services/fournisseur_api_service.dart';
import 'package:First_Parc_Web/src/core/services/vehicule_api_service.dart';
import 'package:First_Parc_Web/src/core/services/utilisateur_api_service.dart';
import 'package:First_Parc_Web/src/core/services/purchase_order_api_service.dart';
import 'package:First_Parc_Web/src/core/services/article_api_service.dart';
import 'package:First_Parc_Web/src/shared/widgets/gradient_table_card.dart';
import 'package:First_Parc_Web/src/shared/widgets/searchable_dropdown.dart';

const Color _purchaseAccentStart = Color(0xFF0D47A1);
const Color _purchaseAccentEnd = Color(0xFF42A5F5);
const Color _purchaseAccentDeep = Color(0xFF0D47A1);
const double _tableColumnSpacing = 20.0;
class PurchaseOrderFormPage extends StatefulWidget {
  const PurchaseOrderFormPage({super.key});

  @override
  State<PurchaseOrderFormPage> createState() => _PurchaseOrderFormPageState();
}

class _PurchaseOrderFormPageState extends State<PurchaseOrderFormPage> {
  String _articleReference = 'interne';
  final List<PurchaseOrderLine> _orderLines = [];

  // Form controllers
  final TextEditingController _numBonController = TextEditingController();
  final TextEditingController _dateBonController = TextEditingController();
  final TextEditingController _dateEcheanceController =
      TextEditingController();
  final TextEditingController _adresseLivraisonController =
      TextEditingController();
  final TextEditingController _nDevisController = TextEditingController();
  final TextEditingController _remarquesController = TextEditingController();

  // Filiale dropdown
  List<FilialeDto> _filiales = [];
  String? _selectedFilialeCode = '6'; // Default to Akouda
  String? _selectedLieuStockageCode = '6';
  // Activité dropdown
  List<ActiviteFilialeDto> _activites = [];
  String? _selectedActiviteCode = '1'; // Default to code 1
  
  // Entité (Client) dropdown
  List<ClientDto> _clients = [];
  String? _selectedEntiteCode = '1'; // Default to code 1
  
  // Fournisseur dropdown
  List<FournisseurDto> _fournisseurs = [];
  String? _selectedFournisseurCode;
  
  // Demandeur dropdown (using clients)
  List<UtilisateurDto> _utilisateurs = [];
  String? _selectedDemandeurCode;
  
  // Véhicule dropdown
 List<VehiculeDto> _vehicules = [];
 String? _selectedVehiculeCode;
 // Catalogue d'articles chargé dynamiquement depuis l'API
 List<ArticleChoice> _articleCatalog = [];

  // Statut & condition de règlement
  String? _selectedStatutBon; // Saisi, Confirmé, Envoyé
  String? _selectedConditionReglement; // à terme, au comptant, marché

  @override
  void initState() {
    super.initState();

    final now = DateTime.now();
    String _formatDate(DateTime d) =>
        '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
    _dateBonController.text = _formatDate(now);
    _dateEcheanceController.text = _formatDate(now);

    // Start with one empty line in the articles table
    _orderLines.add(
      PurchaseOrderLine(
        reference: '',
        designation: '',
        quantity: 0,
        quantityToDeliver: 0,
        unitPrice: 0,
        discount: 0,
        tva: 0,
      ),
    );
    // Preload next order number so it's ready when form is visible
    _loadNextOrderNumber();
    _loadFiliales();
    _loadActivites();
    _loadClients();
    _loadFournisseurs();
    _loadVehicules();
    _loadUtilisateurs();
    _loadArticlesCatalog();
  }

  Future<void> _loadArticlesCatalog() async {
    try {
      final articles = await ArticleApiService.getArticles();
      if (!mounted) return;

      setState(() {
        _articleCatalog = articles
            .map(
              (a) => ArticleChoice(
                reference: a.refArtic,
                designation: a.designationArt,
                unitPrice: a.prixHtArt ?? 0,
                discount: 0,
                tva: a.tvaArt ?? 0,
              ),
            )
            .toList();
      });
     } catch (e) {
       if (mounted) {
         ScaffoldMessenger.of(context).showSnackBar(
           SnackBar(
             content: Text('Erreur lors du chargement du catalogue articles: $e'),
             backgroundColor: Colors.red,
           ),
         );
       }
     }
  }

  Future<void> _loadFiliales() async {
    try {
      final filiales = await FilialeApiService.getFiliales();
      setState(() {
        _filiales = filiales;
        // Ensure Akouda (code 6) is selected by default if not already set
        if (_selectedFilialeCode == null || _selectedFilialeCode!.isEmpty) {
          _selectedFilialeCode = '6';
        }
        // Keep lieu de stockage aligned with selected filiale by default
        _selectedLieuStockageCode = _selectedFilialeCode;
      });
      // Reload activités when filiales are loaded to filter by selected filiale
      _loadActivites();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors du chargement des filiales: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _loadActivites() async {
    try {
      final allActivites = await ActiviteFilialeApiService.getActivitesFiliale();
      setState(() {
        // Filter activités by selected filiale
        if (_selectedFilialeCode != null && _selectedFilialeCode!.isNotEmpty) {
          _activites = allActivites
              .where((activite) => activite.codeFilial == _selectedFilialeCode)
              .toList();
        } else {
          _activites = allActivites;
        }
        // Ensure code 1 is selected by default if not already set or if current selection is not in filtered list
        if (_selectedActiviteCode == null || 
            _selectedActiviteCode!.isEmpty ||
            !_activites.any((a) => a.code == _selectedActiviteCode)) {
          // Check if code 1 exists in the filtered list
          if (_activites.any((a) => a.code == '1')) {
            _selectedActiviteCode = '1';
          } else if (_activites.isNotEmpty) {
            // If code 1 doesn't exist, select the first available
            _selectedActiviteCode = _activites.first.code;
          } else {
            _selectedActiviteCode = null;
          }
        }
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors du chargement des activités: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _loadClients() async {
    try {
      final clients = await ClientApiService.getClients();
      setState(() {
        _clients = clients;
        // Ensure code 1 is selected by default if not already set or if current selection is not in list
        if (_selectedEntiteCode == null || 
            _selectedEntiteCode!.isEmpty ||
            !_clients.any((c) => c.code == _selectedEntiteCode)) {
          // Check if code 1 exists in the list
          if (_clients.any((c) => c.code == '1')) {
            _selectedEntiteCode = '1';
          } else if (_clients.isNotEmpty) {
            // If code 1 doesn't exist, select the first available
            _selectedEntiteCode = _clients.first.code;
          } else {
            _selectedEntiteCode = null;
          }
        }
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors du chargement des clients: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _loadFournisseurs() async {
    try {
      final fournisseurs = await FournisseurApiService.getAllFournisseurs();
      setState(() {
        _fournisseurs = fournisseurs;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors du chargement des fournisseurs: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _loadVehicules() async {
    try {
      final vehicules = await VehiculeApiService.getVehiculesActifs();
      setState(() {
        _vehicules = vehicules;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors du chargement des véhicules: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _loadUtilisateurs() async {
    try {
      final users = await UtilisateurApiService.getUtilisateurs();
      setState(() {
        _utilisateurs = users;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors du chargement des utilisateurs: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _numBonController.dispose();
    _dateBonController.dispose();
    _dateEcheanceController.dispose();
    _adresseLivraisonController.dispose();
    _nDevisController.dispose();
    _remarquesController.dispose();
    super.dispose();
  }

  // Search-related fields kept for future use (search UI removed from this version)

  void _removeLine(PurchaseOrderLine line) {
    setState(() => _orderLines.remove(line));
  }

  void _updateLine(PurchaseOrderLine line) {
    setState(() {
      // Trigger rebuild
    });
  }

  DateTime _parseFrenchDate(String value) {
    try {
      final parts = value.split('/');
      if (parts.length == 3) {
        final day = int.tryParse(parts[0]) ?? 1;
        final month = int.tryParse(parts[1]) ?? 1;
        final year = int.tryParse(parts[2]) ?? DateTime.now().year;
        return DateTime(year, month, day);
      }
    } catch (_) {}
    return DateTime.now();
  }

  Future<void> _loadNextOrderNumber() async {
    try {
      final codeFilial = _selectedFilialeCode ?? '6';
      final nextNumber =
          await PurchaseOrderApiService.getNextNumber(codeFilial);
      if (!mounted) return;
      setState(() {
        _numBonController.text = nextNumber.toString();
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:
              Text('Erreur lors de la récupération du numéro du bon: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _savePurchaseOrder() async {
    if (_orderLines.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ajoutez au moins une ligne au bon.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    if (_selectedFilialeCode == null || _selectedFilialeCode!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez sélectionner une filiale.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_selectedFournisseurCode == null ||
        _selectedFournisseurCode!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez sélectionner un fournisseur.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    try {
      final nBon = int.tryParse(_numBonController.text);
      final dateBon = _parseFrenchDate(_dateBonController.text);
      final dateEcheance = _parseFrenchDate(_dateEcheanceController.text);

      final lignes = _orderLines
          .map(
            (line) => PurchaseOrderLineDto(
              refArtic: line.reference,
              qteCommand: line.quantity,
              prix: line.unitPrice,
              qteAlivrer: line.quantityToDeliver,
              qteLivre: 0,
              remise: line.discount,
              tva: line.tva,
              tht: line.netHt,
              tttc: line.totalTtc,
              refArtExterne:
                  _articleReference == 'fournisseur' ? (line.externalReference ?? line.reference) : null,
            ),
          )
          .toList();

      final dto = PurchaseOrderDto(
        nBonCde: nBon,
        codeFilial: _selectedFilialeCode ?? '6',
        dateBon: dateBon,
        codeFr: _selectedFournisseurCode!,
        dateBonEcheance: dateEcheance,
        vehicule: _selectedVehiculeCode,
        observation: _remarquesController.text.trim().isEmpty
            ? null
            : _remarquesController.text.trim(),
        demandeur: _selectedDemandeurCode,
        entite: _selectedEntiteCode,
        lieuStockage: _selectedLieuStockageCode,
        adressLivr: _adresseLivraisonController.text.trim().isEmpty
            ? null
            : _adresseLivraisonController.text.trim(),
        utilisateur: 'Admin FirstParc',
        nDevis: _nDevisController.text.trim().isEmpty
            ? null
            : _nDevisController.text.trim(),
        codeAct: _selectedActiviteCode,
        statutBC: 'EN_COURS',
        typeBC: 'ACHAT',
        lignes: lignes,
      );

      await PurchaseOrderApiService.createPurchaseOrder(dto);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Bon de commande enregistré avec succès.'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur lors de l\'enregistrement du bon: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  InputDecoration _formFieldDecoration({Widget? suffixIcon}) {
    return InputDecoration(
      filled: true,
      fillColor: Colors.white,
      suffixIcon: suffixIcon,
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
  }

  // NOTE: kept for potential future reuse of simple dropdowns.

  @override
  Widget build(BuildContext context) {
    final bool isMobile = MediaQuery.of(context).size.width < 1000;
    return Container(
      color: const Color(0xFFF7F8FC),
      alignment: Alignment.topCenter,
        child: SingleChildScrollView(
        padding: EdgeInsets.only(
          left: isMobile ? 16 : 28,
          right: isMobile ? 16 : 28,
          top: isMobile ? 16 : 24,
          bottom: isMobile ? 120 : 160,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: isMobile ? double.infinity : 1400,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildHeader(context, isMobile: isMobile),
              const SizedBox(height: 20),
              if (!isMobile) ...[
                _buildEnteteCard(context, isMobile: isMobile),
                const SizedBox(height: 20),
              ],
              _buildArticlesCard(context),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showMobileOrderFormDialog() async {
    await showDialog(
      context: context,
      builder: (context) => Dialog(
        insetPadding: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: _buildEnteteCardMobile(context),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, {required bool isMobile}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 22),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [_purchaseAccentDeep, _purchaseAccentEnd],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: _purchaseAccentDeep.withOpacity(0.18),
            blurRadius: 28,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: isMobile
          ? Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Bons de commande',
                            style: Theme.of(
                              context,
                            ).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Gestion des bons de commande',
                            style: Theme.of(
                              context,
                            ).textTheme.bodyMedium?.copyWith(
                              color: Colors.white.withOpacity(0.9),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: _showMobileOrderFormDialog,
                  icon: const Icon(Icons.receipt_long),
                  label: const Text('Nouveau bon de commande'),
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFF0D47A1),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ],
            )
          : Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Bons de commande',
                        style: Theme.of(
                          context,
                        ).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Nouveau bon de commande',
                        style: Theme.of(context).textTheme.bodyMedium
                            ?.copyWith(color: Colors.white.withOpacity(0.9)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildEnteteCard(BuildContext context, {required bool isMobile}) {
    if (isMobile) {
      return _buildEnteteCardMobile(context);
    }

    final labelStyle = TextStyle(
      fontWeight: FontWeight.w600,
      color: _purchaseAccentDeep,
    );

    Widget buildField(String label, Widget child, {bool isBlueUnderlined = false}) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (label.isNotEmpty)
            Text(
              label,
              style: isBlueUnderlined
                  ? labelStyle.copyWith(
                      fontSize: 11,
                      letterSpacing: .2,
                      color: _purchaseAccentDeep,
                      decoration: TextDecoration.underline,
                    )
                  : labelStyle.copyWith(fontSize: 11, letterSpacing: .2),
            ),
          if (label.isNotEmpty) const SizedBox(height: 4),
          child,
        ],
      );
    }

    const double columnGap = 12;
    const double rowGap = 8;

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            _purchaseAccentStart,
            _purchaseAccentEnd,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: _purchaseAccentDeep.withOpacity(0.18),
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
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Left Panel - Two Columns
            Expanded(
              flex: 2,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Column 1 (Leftmost)
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        buildField(
                          'N° Bon',
                          Row(
                            children: [
                              Expanded(
                                child: TextFormField(
                                  controller: _numBonController,
                                  readOnly: true,
                                  decoration: _formFieldDecoration().copyWith(
                                    isDense: true,
                                    filled: true,
                                    fillColor: Colors.grey[200],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              SizedBox(
                                width: 130,
                                child: SearchableDropdown<String?>(
                                  value: _selectedStatutBon,
                                  options: const [
                                    DropdownOption(value: null, label: ''),
                                    DropdownOption(value: 'SAISI', label: 'Saisi'),
                                    DropdownOption(
                                        value: 'CONFIRME', label: 'Confirmé'),
                                    DropdownOption(
                                        value: 'ENVOYE', label: 'Envoyé'),
                                  ],
                                  decoration:
                                      _formFieldDecoration().copyWith(isDense: true),
                                  searchHint: 'Sélectionner un statut...',
                                  onChanged: (value) {
                                    setState(() {
                                      _selectedStatutBon = value;
                                    });
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: rowGap),
                        buildField(
                          'Filiale',
                          Row(
                            children: [
                              Expanded(
                                child: IgnorePointer(
                                  ignoring: true,
                                  child: SearchableDropdown<String?>(
                                    value: _selectedFilialeCode,
                                    options: [
                                      const DropdownOption(value: null, label: ''),
                                      ..._filiales.map(
                                        (filiale) => DropdownOption(
                                          value: filiale.code,
                                          label: filiale.designation,
                                        ),
                                      ),
                                    ],
                                    decoration: _formFieldDecoration(),
                                    searchHint: 'Rechercher une filiale...',
                                    onChanged: (_) {},
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              SizedBox(
                                width: 160,
                                child: StyledDropdown<String?>(
                                  value: _selectedConditionReglement,
                                  options: const [
                                    DropdownOption(value: null, label: ''),
                                    DropdownOption(
                                        value: 'A_TERME', label: 'À terme'),
                                    DropdownOption(
                                        value: 'AU_COMPTANT', label: 'Au comptant'),
                                    DropdownOption(
                                        value: 'MARCHE', label: 'Marché'),
                                  ],
                                  decoration: _formFieldDecoration(),
                                  onChanged: (value) {
                                    setState(() {
                                      _selectedConditionReglement = value;
                                    });
                                  },
                                ),
                              ),
                            ],
                          ),
                          isBlueUnderlined: true,
                        ),
                        const SizedBox(height: rowGap),
                        buildField(
                          'Activité',
                          SearchableDropdown<String?>(
                            value: _selectedActiviteCode,
                            options: [
                              const DropdownOption(value: null, label: ''),
                              ..._activites.map(
                                (activite) => DropdownOption(
                                  value: activite.code,
                                  label: activite.designation,
                                ),
                              ),
                            ],
                            decoration: _formFieldDecoration(),
                            searchHint: 'Rechercher une activité...',
                            onChanged: (value) {
                              setState(() {
                                _selectedActiviteCode = value;
                              });
                            },
                          ),
                          isBlueUnderlined: true,
                        ),
                        const SizedBox(height: rowGap),
                        buildField(
                          'Entité',
                          SearchableDropdown<String?>(
                            value: _selectedEntiteCode,
                            options: [
                              const DropdownOption(value: null, label: ''),
                              ..._clients.map(
                                (client) => DropdownOption(
                                  value: client.code,
                                  label: client.intitule,
                                ),
                              ),
                            ],
                            decoration: _formFieldDecoration(),
                            searchHint: 'Rechercher un client...',
                            onChanged: (value) {
                              setState(() {
                                _selectedEntiteCode = value;
                              });
                            },
                          ),
                        ),
                        const SizedBox(height: rowGap),
                        buildField(
                          'N° Devis',
                          TextFormField(
                            controller: _nDevisController,
                            decoration: _formFieldDecoration(),
                          ),
                        ),
                        const SizedBox(height: rowGap),
                        buildField(
                          'Fiche Article',
                          Row(
                            children: [
                              Flexible(
                                child: _buildReferenceOption('Réf article interne', 'interne'),
                              ),
                              const SizedBox(width: 12),
                              Flexible(
                                child: _buildReferenceOption('Réf article fournisseur', 'fournisseur'),
                              ),
                            ],
                          ),
                          isBlueUnderlined: true,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: columnGap * 2),
                  // Column 2 (Middle)
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        buildField(
                          'Date Bon C',
                          TextFormField(
                            controller: _dateBonController,
                            decoration: _formFieldDecoration(
                              suffixIcon:
                                  const Icon(Icons.calendar_today_outlined, size: 16),
                            ),
                          ),
                        ),
                        const SizedBox(height: rowGap),
                        buildField(
                          'Echéance',
                          TextFormField(
                            controller: _dateEcheanceController,
                            decoration: _formFieldDecoration(
                              suffixIcon:
                                  const Icon(Icons.calendar_today_outlined, size: 16),
                            ),
                          ),
                        ),
                        const SizedBox(height: rowGap),
                        buildField(
                          'Fournisseurs',
                          SearchableDropdown<String?>(
                            value: _selectedFournisseurCode,
                            options: [
                              const DropdownOption(value: null, label: ''),
                              ..._fournisseurs.map(
                                (fournisseur) => DropdownOption(
                                  value: fournisseur.code,
                                  label: fournisseur.intitule,
                                ),
                              ),
                            ],
                            decoration: _formFieldDecoration(
                              suffixIcon: const Icon(Icons.store_mall_directory_outlined),
                            ),
                            searchHint: 'Rechercher un fournisseur...',
                            onChanged: (value) {
                              setState(() {
                                _selectedFournisseurCode = value;
                              });
                            },
                          ),
                          isBlueUnderlined: true,
                        ),
                        const SizedBox(height: rowGap),
                        buildField(
                          'Véhicule',
                          SearchableDropdown<String?>(
                            value: _selectedVehiculeCode,
                            options: [
                              const DropdownOption(value: null, label: ''),
                              ..._vehicules.map(
                                (vehicule) => DropdownOption(
                                  value: vehicule.immatriculationVeh,
                                  label: vehicule.immatriculationVeh,
                                ),
                              ),
                            ],
                            decoration: _formFieldDecoration(
                              suffixIcon:
                                  const Icon(Icons.directions_car_outlined),
                            ),
                            searchHint: 'Rechercher un véhicule...',
                            onChanged: (value) {
                              setState(() {
                                _selectedVehiculeCode = value;
                              });
                            },
                          ),
                          isBlueUnderlined: true,
                        ),
                        const SizedBox(height: rowGap),
                        buildField(
                          'Demandeur',
                          SearchableDropdown<String?>(
                            value: _selectedDemandeurCode,
                            options: [
                              const DropdownOption(value: null, label: ''),
                              ..._utilisateurs.map(
                                (user) => DropdownOption(
                                  value: user.codeUser,
                                  label: user.fullName,
                                ),
                              ),
                            ],
                            decoration: _formFieldDecoration(
                              suffixIcon: const Icon(Icons.person_outline),
                            ),
                            searchHint: 'Rechercher un demandeur...',
                            onChanged: (value) {
                              setState(() {
                                _selectedDemandeurCode = value;
                              });
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: columnGap * 2),
            // Right Panel - Single Column
            Expanded(
              flex: 1,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  buildField(
                    'Utilisateur',
                    TextFormField(
                      initialValue: 'Admin FirstParc',
                      decoration: _formFieldDecoration().copyWith(
                        filled: true,
                        fillColor: Colors.grey[200],
                      ),
                      readOnly: true,
                    ),
                  ),
                  const SizedBox(height: rowGap),
                  buildField(
                    'Adresse de livraison',
                    TextFormField(
                      controller: _adresseLivraisonController,
                      decoration: _formFieldDecoration(),
                    ),
                  ),
                  const SizedBox(height: rowGap),
                  buildField(
                    'Lieu de stockage',
                    SearchableDropdown<String?>(
                      value: _selectedLieuStockageCode,
                      options: [
                        const DropdownOption(value: null, label: ''),
                        ..._filiales.map(
                          (filiale) => DropdownOption(
                            value: filiale.code,
                            label: filiale.designation,
                          ),
                        ),
                      ],
                      decoration: _formFieldDecoration(),
                      searchHint: 'Rechercher une filiale...',
                      onChanged: (value) {
                        setState(() {
                          _selectedLieuStockageCode = value;
                        });
                      },
                    ),
                  ),
                  const SizedBox(height: rowGap),
                  buildField(
                    'Remarques',
                    TextFormField(
                      controller: _remarquesController,
                      minLines: 4,
                      maxLines: 6,
                      decoration: _formFieldDecoration(),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEnteteCardMobile(BuildContext context) {
    final labelStyle = TextStyle(
      fontWeight: FontWeight.w600,
      color: _purchaseAccentDeep,
    );

    Widget buildField(String label, Widget child, {bool isBlueUnderlined = false}) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (label.isNotEmpty)
            Text(
              label,
              style: isBlueUnderlined
                  ? labelStyle.copyWith(
                      fontSize: 11,
                      letterSpacing: .2,
                      color: _purchaseAccentDeep,
                      decoration: TextDecoration.underline,
                    )
                  : labelStyle.copyWith(fontSize: 11, letterSpacing: .2),
            ),
          if (label.isNotEmpty) const SizedBox(height: 4),
          child,
        ],
      );
    }

    const double rowGap = 8;

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            _purchaseAccentStart,
            _purchaseAccentEnd,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: _purchaseAccentDeep.withOpacity(0.18),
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            buildField(
              'N° Bon',
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _numBonController,
                      readOnly: true,
                      decoration: _formFieldDecoration().copyWith(
                        isDense: true,
                        filled: true,
                        fillColor: Colors.grey[200],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 130,
                    child: SearchableDropdown<String?>(
                      value: _selectedStatutBon,
                      options: const [
                        DropdownOption(value: null, label: ''),
                        DropdownOption(value: 'SAISI', label: 'Saisi'),
                        DropdownOption(value: 'CONFIRME', label: 'Confirmé'),
                        DropdownOption(value: 'ENVOYE', label: 'Envoyé'),
                      ],
                      decoration:
                          _formFieldDecoration().copyWith(isDense: true),
                      searchHint: 'Sélectionner un statut...',
                      onChanged: (value) {
                        setState(() {
                          _selectedStatutBon = value;
                        });
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: rowGap),
            Row(
              children: [
                Expanded(
                  child: buildField(
                    'Date Bon C',
                    TextFormField(
                      controller: _dateBonController,
                      decoration: _formFieldDecoration(
                        suffixIcon: const Icon(
                          Icons.calendar_today_outlined,
                          size: 16,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: buildField(
                    'Echéance',
                    TextFormField(
                      controller: _dateEcheanceController,
                      decoration: _formFieldDecoration(
                        suffixIcon: const Icon(
                          Icons.calendar_today_outlined,
                          size: 16,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: rowGap),
            buildField(
              'Adresse de livraison',
              TextFormField(
                controller: _adresseLivraisonController,
                decoration: _formFieldDecoration(),
              ),
            ),
            const SizedBox(height: rowGap),
            buildField(
              'Filiale',
              Row(
                children: [
                  Expanded(
                    child: IgnorePointer(
                      ignoring: true,
                      child: SearchableDropdown<String?>(
                        value: _selectedFilialeCode,
                        options: [
                          const DropdownOption(value: null, label: ''),
                          ..._filiales.map(
                            (filiale) => DropdownOption(
                              value: filiale.code,
                              label: filiale.designation,
                            ),
                          ),
                        ],
                        decoration: _formFieldDecoration(),
                        searchHint: 'Rechercher une filiale...',
                        onChanged: (_) {},
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 160,
                    child: StyledDropdown<String?>(
                      value: _selectedConditionReglement,
                      options: const [
                        DropdownOption(value: null, label: ''),
                        DropdownOption(value: 'A_TERME', label: 'à terme'),
                        DropdownOption(
                            value: 'AU_COMPTANT', label: 'au comptant'),
                        DropdownOption(value: 'MARCHE', label: 'marché'),
                      ],
                      decoration: _formFieldDecoration(),
                      onChanged: (value) {
                        setState(() {
                          _selectedConditionReglement = value;
                        });
                      },
                    ),
                  ),
                ],
              ),
              isBlueUnderlined: true,
            ),
            const SizedBox(height: rowGap),
            buildField(
              'Fournisseurs',
              SearchableDropdown<String?>(
                value: _selectedFournisseurCode,
                options: [
                  const DropdownOption(value: null, label: ''),
                  ..._fournisseurs.map(
                    (fournisseur) => DropdownOption(
                      value: fournisseur.code,
                      label: fournisseur.intitule,
                    ),
                  ),
                ],
                decoration: _formFieldDecoration(
                  suffixIcon: const Icon(Icons.store_mall_directory_outlined),
                ),
                searchHint: 'Rechercher un fournisseur...',
                onChanged: (value) {
                  setState(() {
                    _selectedFournisseurCode = value;
                  });
                },
              ),
              isBlueUnderlined: true,
            ),
            const SizedBox(height: rowGap),
            Row(
              children: [
                Expanded(
                  child: buildField(
                    'Activité',
                    SearchableDropdown<String?>(
                      value: _selectedActiviteCode,
                      options: [
                        const DropdownOption(value: null, label: ''),
                        ..._activites.map(
                          (activite) => DropdownOption(
                            value: activite.code,
                            label: activite.designation,
                          ),
                        ),
                      ],
                      decoration: _formFieldDecoration(),
                      searchHint: 'Rechercher une activité...',
                      onChanged: (value) {
                        setState(() {
                          _selectedActiviteCode = value;
                        });
                      },
                    ),
                    isBlueUnderlined: true,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: buildField(
                    'Lieu de stockage',
                    SearchableDropdown<String?>(
                      value: _selectedLieuStockageCode,
                      options: [
                        const DropdownOption(value: null, label: ''),
                        ..._filiales.map(
                          (filiale) => DropdownOption(
                            value: filiale.code,
                            label: filiale.designation,
                          ),
                        ),
                      ],
                      decoration: _formFieldDecoration(),
                      searchHint: 'Rechercher une filiale...',
                      onChanged: (value) {
                        setState(() {
                          _selectedLieuStockageCode = value;
                        });
                      },
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: rowGap),
            buildField(
              'Entité',
              SearchableDropdown<String?>(
                value: _selectedEntiteCode,
                options: [
                  const DropdownOption(value: null, label: ''),
                  ..._clients.map(
                    (client) => DropdownOption(
                      value: client.code,
                      label: client.intitule,
                    ),
                  ),
                ],
                decoration: _formFieldDecoration(),
                searchHint: 'Rechercher un client...',
                onChanged: (value) {
                  setState(() {
                    _selectedEntiteCode = value;
                  });
                },
              ),
            ),
            const SizedBox(height: rowGap),
            Row(
              children: [
                Expanded(
                  child: buildField(
                    'N° Devis',
                    TextFormField(
                      controller: _nDevisController,
                      decoration: _formFieldDecoration(),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: buildField(
                    'Véhicule',
                    SearchableDropdown<String?>(
                      value: _selectedVehiculeCode,
                      options: [
                        const DropdownOption(value: null, label: ''),
                        ..._vehicules.map(
                          (vehicule) => DropdownOption(
                            value: vehicule.immatriculationVeh,
                            label: vehicule.immatriculationVeh,
                          ),
                        ),
                      ],
                      decoration: _formFieldDecoration(
                        suffixIcon: const Icon(Icons.directions_car_outlined),
                      ),
                      searchHint: 'Rechercher un véhicule...',
                      onChanged: (value) {
                        setState(() {
                          _selectedVehiculeCode = value;
                        });
                      },
                    ),
                    isBlueUnderlined: true,
                  ),
                ),
              ],
            ),
            const SizedBox(height: rowGap),
            buildField(
              'Utilisateur',
              TextFormField(
                initialValue: 'Admin FirstParc',
                decoration: _formFieldDecoration().copyWith(
                  filled: true,
                  fillColor: Colors.grey[200],
                ),
                readOnly: true,
              ),
            ),
            const SizedBox(height: rowGap),
            buildField(
              'Demandeur',
              SearchableDropdown<String?>(
                value: _selectedDemandeurCode,
                options: [
                  const DropdownOption(value: null, label: ''),
                  ..._utilisateurs.map(
                    (user) => DropdownOption(
                      value: user.codeUser,
                      label: user.fullName,
                    ),
                  ),
                ],
                decoration: _formFieldDecoration(
                  suffixIcon: const Icon(Icons.person_outline),
                ),
                searchHint: 'Rechercher un demandeur...',
                onChanged: (value) {
                  setState(() {
                    _selectedDemandeurCode = value;
                  });
                },
              ),
            ),
            const SizedBox(height: rowGap),
            buildField(
              'Remarques',
              TextFormField(
                controller: _remarquesController,
                minLines: 3,
                maxLines: 5,
                decoration: _formFieldDecoration(),
              ),
            ),
            const SizedBox(height: rowGap),
            buildField(
              'Fiche Article',
              Row(
                children: [
                  Flexible(
                    child: _buildReferenceOption('Référence article interne', 'interne'),
                  ),
                  const SizedBox(width: 12),
                  Flexible(
                    child: _buildReferenceOption(
                      'Référence article fournisseur',
                      'fournisseur',
                    ),
                  ),
                ],
              ),
              isBlueUnderlined: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildArticlesCard(BuildContext context) {
    return GradientTableCard(
      title: 'Articles du bon',
      addButtonLabel: 'Valider le bon',
      addButtonIcon: Icons.check_circle_outline,
      columnSpacing: _tableColumnSpacing,
      trailingActions: [
        OutlinedButton.icon(
          onPressed: () {
            setState(() {
              _orderLines.insert(
                0,
                PurchaseOrderLine(
                  reference: 'NOUV',
                  designation: 'Nouvel article',
                  quantity: 0,
                  quantityToDeliver: 0,
                  unitPrice: 0,
                  discount: 0,
                  tva: 0,
                ),
              );
            });
          },
          icon: const Icon(Icons.add),
          label: const Text('Ajouter une ligne'),
          style: OutlinedButton.styleFrom(
            foregroundColor: _purchaseAccentDeep,
            side: BorderSide(color: _purchaseAccentDeep.withOpacity(0.6)),
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
      ],
      onAddPressed: () async {
        if (_orderLines.isEmpty) return;
        await _savePurchaseOrder();
      },
      columns: [
        // Colonne vide pour l'icône de suppression
        const TableColumnDefinition(label: '', width: 40),
        if (_articleReference == 'fournisseur')
          const TableColumnDefinition(label: 'Réf externe', width: 120),
        const TableColumnDefinition(label: 'Réf article', width: 120),
        const TableColumnDefinition(label: 'Désignation', width: 220),
        const TableColumnDefinition(label: 'Quantité', width: 100),
        const TableColumnDefinition(label: 'Qte à livrer', width: 100),
        const TableColumnDefinition(label: 'Prix U. (TND)', width: 110),
        const TableColumnDefinition(label: 'Remise %', width: 90),
        const TableColumnDefinition(label: 'T.NET H.T', width: 110),
        const TableColumnDefinition(label: 'TVA %', width: 70),
        const TableColumnDefinition(label: 'T.T.T.C', width: 70),
      ],
      rows: _orderLines
          .map(
            (line) => _OrderLineRow(
              line: line,
              articleCatalog: _articleCatalog,
              articleReference: _articleReference,
              selectedFournisseurCode: _selectedFournisseurCode,
              onChanged: () => _updateLine(line),
              onDelete: () => _removeLine(line),
            ),
          )
          .toList(),
      emptyPlaceholder: _buildEmptyLinesPlaceholder(),
    );
  }

  Widget _buildEmptyLinesPlaceholder() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 32),
      alignment: Alignment.center,
      child: Column(
        children: [
          Icon(Icons.inventory_2_outlined, color: Colors.grey[400], size: 60),
          const SizedBox(height: 12),
          Text(
            'Ajoutez votre premier article avec le bouton "Ajouter une ligne".',
            style: TextStyle(color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  Widget _buildReferenceOption(String label, String value) {
    final bool isSelected = _articleReference == value;
    return InkWell(
      onTap: () => setState(() => _articleReference = value),
      child: Container(
        constraints: const BoxConstraints(maxWidth: double.infinity),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(40),
          color: isSelected ? primaryColor.withOpacity(0.08) : Colors.grey[100],
          border: Border.all(
            color: isSelected ? primaryColor : Colors.grey[300]!,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Radio<String>(
              value: value,
              groupValue: _articleReference,
              onChanged: (newValue) {
                if (newValue != null) {
                  setState(() => _articleReference = newValue);
                }
              },
            ),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[700],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PurchaseOrderLine {
  PurchaseOrderLine({
    required this.reference,
    required this.designation,
    required this.quantity,
    required this.quantityToDeliver,
    required this.unitPrice,
    required this.discount,
    required this.tva,
    this.externalReference,
  });

  String reference;
  String designation;
  double quantity;
  double quantityToDeliver;
  double unitPrice;
  double discount;
  double tva;
  String? externalReference;

  double get netHt =>
      (quantity * unitPrice) * (1 - (discount.clamp(0, 100) / 100));

  double get totalTtc => netHt * (1 + (tva.clamp(0, 100) / 100));
}

class ArticleChoice {
  const ArticleChoice({
    required this.reference,
    required this.designation,
    required this.unitPrice,
    required this.discount,
    required this.tva,
  });

  final String reference;
  final String designation;
  final double unitPrice;
  final double discount;
  final double tva;
}

class _OrderLineRow extends StatelessWidget {
  const _OrderLineRow({
    required this.line,
    required this.articleCatalog,
    required this.articleReference,
    required this.selectedFournisseurCode,
    required this.onChanged,
    required this.onDelete,
  });

  final PurchaseOrderLine line;
  final List<ArticleChoice> articleCatalog;
  final String articleReference;
  final String? selectedFournisseurCode;
  final VoidCallback onChanged;
  final VoidCallback onDelete;

  static const double _lineFieldHeight = 40.0;

  InputDecoration _cellDecoration() {
    return InputDecoration(
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: primaryColor, width: 1.4),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool hasFournisseur =
        selectedFournisseurCode != null && selectedFournisseurCode!.isNotEmpty;

    return Opacity(
      opacity: hasFournisseur ? 1.0 : 0.5,
      child: IgnorePointer(
        ignoring: !hasFournisseur,
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 3),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey[200]!),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 40,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    tooltip: 'Supprimer',
                    padding: EdgeInsets.zero,
                    visualDensity: VisualDensity.compact,
                    constraints: const BoxConstraints(),
                    icon: const Icon(Icons.delete_outline, size: 20),
                    onPressed: onDelete,
                  ),
                ),
              ),
              const SizedBox(width: _tableColumnSpacing),
              if (articleReference == 'fournisseur') ...[
            SizedBox(
              width: 120,
              child: Builder(
                builder: (context) {
                  // Need a selected fournisseur (CT_Num) to load AF_RefFourniss list
                  final hasKeys = selectedFournisseurCode != null && selectedFournisseurCode!.isNotEmpty;
                  if (!hasKeys) {
                    return TextFormField(
                      enabled: false,
                      decoration: _cellDecoration().copyWith(
                        hintText: 'Sélectionner fournisseur',
                      ),
                    );
                  }

                  return FutureBuilder<List<ArticleFournisseurDto>>(
                    future: ArticleApiService.getArticleFournisseursByCtNum(selectedFournisseurCode!),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return Center(
                          child: SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        );
                      }
                      if (snapshot.hasError) {
                        return TextFormField(
                          enabled: false,
                          decoration: _cellDecoration().copyWith(
                            hintText: 'Erreur chargement',
                          ),
                        );
                      }

                      final itemsForFournisseur =
                          snapshot.data ?? const <ArticleFournisseurDto>[];

                      if (itemsForFournisseur.isEmpty) {
                        return TextFormField(
                          enabled: false,
                          decoration: _cellDecoration().copyWith(
                            hintText: 'Aucune réf. externe',
                          ),
                        );
                      }

                      return SearchableDropdown<String?>(
                        value: line.externalReference,
                        options: [
                          const DropdownOption(value: null, label: ''),
                          ...itemsForFournisseur
                              .where(
                                  (af) => (af.afRefFourniss ?? '').isNotEmpty)
                              .map(
                                (af) => DropdownOption(
                                  value: af.afRefFourniss!,
                                  label: af.afRefFourniss!,
                                ),
                              ),
                        ],
                        decoration: _cellDecoration(),
                        searchHint: 'Rechercher une réf externe...',
                        onChanged: (value) {
                          if (value == null || value.isEmpty) return;
                          final selected = itemsForFournisseur.firstWhere(
                            (af) => af.afRefFourniss == value,
                            orElse: () => itemsForFournisseur.first,
                          );

                          line.externalReference = selected.afRefFourniss;
                          // Fill internal reference + pricing from selected row
                          line.reference = selected.arRef;
                          line.designation = selected.designationArt ??
                              selected.designationFrs ??
                              line.designation;
                          if (selected.afPrixAch != null) {
                            line.unitPrice = selected.afPrixAch!;
                          }
                          if (selected.afRemise != null) {
                            line.discount = selected.afRemise!;
                          }
                          if (selected.tva != null) {
                            line.tva = selected.tva!;
                          }
                          onChanged();
                        },
                      );
                    },
                  );
                },
              ),
            ),
            const SizedBox(width: _tableColumnSpacing),
          ],
          SizedBox(
            width: 120,
            child: SizedBox(
              height: _lineFieldHeight,
              child: SearchableDropdown<String?>(
                value: line.reference.isEmpty ? null : line.reference,
                options: [
                  const DropdownOption(value: null, label: ''),
                  ...articleCatalog.map(
                    (choice) => DropdownOption(
                      value: choice.reference,
                      label: choice.reference,
                    ),
                  ),
                ],
                decoration: _cellDecoration(),
                searchHint: 'Rechercher un article...',
                onChanged: (value) {
                  if (value == null || value.isEmpty) return;
                  final selected = articleCatalog
                      .firstWhere((choice) => choice.reference == value);
                  line.reference = selected.reference;
                  line.designation = selected.designation;
                  line.unitPrice = selected.unitPrice;
                  line.discount = selected.discount;
                  line.tva = selected.tva;
                  onChanged();
                },
              ),
            ),
          ),
          const SizedBox(width: _tableColumnSpacing),
          SizedBox(
            width: 220,
            child: SizedBox(
              height: _lineFieldHeight,
              child: SearchableDropdown<String?>(
                // Use reference as the value to avoid duplicates in designation.
                value: line.reference.isEmpty ? null : line.reference,
                options: [
                  const DropdownOption(value: null, label: ''),
                  ...articleCatalog.map(
                    (choice) => DropdownOption(
                      value: choice.reference,
                      label: choice.designation,
                    ),
                  ),
                ],
                decoration: _cellDecoration(),
                searchHint: 'Rechercher une désignation...',
                onChanged: (value) {
                  if (value == null || value.isEmpty) return;
                  final selected = articleCatalog
                      .firstWhere((choice) => choice.reference == value);
                  line.reference = selected.reference;
                  line.designation = selected.designation;
                  line.unitPrice = selected.unitPrice;
                  line.discount = selected.discount;
                  line.tva = selected.tva;
                  onChanged();
                },
              ),
            ),
          ),
          const SizedBox(width: _tableColumnSpacing),
          SizedBox(
            width: 100,
            child: SizedBox(
              height: _lineFieldHeight,
              child: TextFormField(
                initialValue:
                    line.quantity == 0 ? '' : line.quantity.toStringAsFixed(0),
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: _cellDecoration(),
                onChanged: (value) {
                  final parsed = double.tryParse(value);
                  if (parsed != null) {
                    line.quantity = parsed;
                    // Keep quantity to deliver in sync with entered quantity
                    line.quantityToDeliver = parsed;
                  }
                  onChanged();
                },
              ),
            ),
          ),
          const SizedBox(width: _tableColumnSpacing),
          SizedBox(
            width: 100,
            child: SizedBox(
              height: _lineFieldHeight,
              child: TextFormField(
                // Rebuild when quantityToDeliver changes so value stays in sync
                key: ValueKey(
                    'qtyToDeliver_${line.reference}_${line.quantityToDeliver}'),
                initialValue: line.quantityToDeliver == 0
                    ? ''
                    : line.quantityToDeliver.toStringAsFixed(0),
                readOnly: true,
                decoration: _cellDecoration().copyWith(
                  filled: true,
                  fillColor: Colors.grey[100],
                ),
              ),
            ),
          ),
          const SizedBox(width: _tableColumnSpacing),
          SizedBox(
            width: 110,
            child: SizedBox(
              height: _lineFieldHeight,
              child: TextFormField(
                // Use a value-based key so the field rebuilds when price changes
                key: ValueKey('unitPrice_${line.reference}_${line.unitPrice}'),
                initialValue: line.unitPrice.toStringAsFixed(2),
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: _cellDecoration(),
                onChanged: (value) {
                  line.unitPrice = double.tryParse(value) ?? line.unitPrice;
                  onChanged();
                },
              ),
            ),
          ),
          const SizedBox(width: _tableColumnSpacing),
          SizedBox(
            width: 90,
            child: SizedBox(
              height: _lineFieldHeight,
              child: TextFormField(
                // Same here for remise so UI follows data changes
                key: ValueKey('discount_${line.reference}_${line.discount}'),
                initialValue: line.discount.toStringAsFixed(1),
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: _cellDecoration(),
                onChanged: (value) {
                  line.discount = double.tryParse(value) ?? line.discount;
                  onChanged();
                },
              ),
            ),
          ),
          const SizedBox(width: _tableColumnSpacing),
          SizedBox(
            width: 110,
            child: Text(
              line.netHt.toStringAsFixed(2),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: primaryColor,
              ),
            ),
          ),
          const SizedBox(width: _tableColumnSpacing),
          SizedBox(
            width: 70,
            child: Text(
              line.tva.toStringAsFixed(1),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          const SizedBox(width: _tableColumnSpacing),
          SizedBox(
            width: 70,
            child: Text(
              line.totalTtc.toStringAsFixed(2),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: _purchaseAccentDeep,
              ),
            ),
          ),
            ],
          ),
        ),
      ),
    );
  }
}



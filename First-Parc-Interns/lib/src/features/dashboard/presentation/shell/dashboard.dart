
import 'package:First_Parc_Web/src/features/dashboard/presentation/screens_dash/Achats/Historique/bons_des_commandes_page.dart';
import 'package:First_Parc_Web/src/features/dashboard/presentation/screens_dash/Achats/Structure/clients.dart';
import 'package:First_Parc_Web/src/features/dashboard/presentation/screens_dash/Achats/Structure/fournisseur.dart';
import 'package:First_Parc_Web/src/features/dashboard/presentation/screens_dash/Achats/Structure/sous_clients.dart';
import 'package:First_Parc_Web/src/features/dashboard/presentation/screens_dash/Achats/Structure/articles.dart';
import 'package:First_Parc_Web/src/features/dashboard/presentation/screens_dash/Achats/Structure/categories_reparation.dart';
import 'package:First_Parc_Web/src/features/dashboard/presentation/screens_dash/Achats/Structure/organes_vehicules.dart';
import 'package:First_Parc_Web/src/features/dashboard/presentation/screens_dash/Achats/Structure/marques_pneu.dart';
import 'package:First_Parc_Web/src/features/dashboard/presentation/screens_dash/Achats/Structure/banque.dart';
import 'package:First_Parc_Web/src/features/dashboard/presentation/screens_dash/Achats/Structure/compte_bancaire.dart';
import 'package:First_Parc_Web/src/features/dashboard/presentation/screens_dash/Achats/Structure/familles_articles.dart';
import 'package:First_Parc_Web/src/features/dashboard/presentation/screens_dash/Achats/Structure/filiales.dart';
import 'package:First_Parc_Web/src/features/dashboard/presentation/screens_dash/Achats/Structure/emplacement_par_depot.dart';
import 'package:First_Parc_Web/src/features/dashboard/presentation/screens_dash/Achats/Structure/activite_par_filiale.dart';
import 'package:First_Parc_Web/src/features/dashboard/presentation/screens_dash/Achats/Structure/parametres_epaisseur_pneus.dart';
import 'package:First_Parc_Web/src/features/dashboard/presentation/screens_dash/Achats/Traitements/purchase_order_form_page.dart';
import 'package:First_Parc_Web/src/features/dashboard/presentation/screens/groups_page.dart';
import 'package:flutter/material.dart';
import 'package:First_Parc_Web/src/features/dashboard/presentation/shell/header_navigation_bar.dart';
import 'package:First_Parc_Web/src/features/dashboard/presentation/shell/menu_data.dart';
import 'package:First_Parc_Web/src/features/dashboard/presentation/shell/dashboard_drawer.dart';
import 'package:First_Parc_Web/src/features/dashboard/presentation/shell/mobile_custom_app_bar.dart';
import 'package:First_Parc_Web/src/features/dashboard/presentation/shell/category_sidebar.dart';
import 'package:First_Parc_Web/src/features/dashboard/presentation/screens_dash/Fichier/a_propos_de_societe.dart';
import 'package:First_Parc_Web/src/features/dashboard/presentation/screens_dash/dashboard_overview.dart';
import 'package:First_Parc_Web/src/core/constants/constants.dart';
import 'package:First_Parc_Web/src/core/utils/responsive.dart';
import 'package:First_Parc_Web/src/features/dashboard/presentation/screens_dash/Carburants/Structure/chauffeur.dart';
import 'package:First_Parc_Web/src/features/dashboard/presentation/screens_dash/Carburants/Structure/type_carburants.dart';
import 'package:First_Parc_Web/src/features/dashboard/presentation/screens_dash/Carburants/Structure/cartes_carburant.dart';
import 'package:First_Parc_Web/src/features/dashboard/presentation/screens_dash/Carburants/Transport/types_vehicule.dart';
import 'package:First_Parc_Web/src/features/dashboard/presentation/screens_dash/Carburants/Transport/affectation.dart';
import 'package:First_Parc_Web/src/features/dashboard/presentation/screens_dash/Carburants/Transport/vehicules.dart';
import 'package:First_Parc_Web/src/features/dashboard/presentation/screens_dash/Carburants/Etats/mission.dart';
import 'package:First_Parc_Web/src/features/dashboard/presentation/screens_dash/Carburants/Etats/carburant_consommes.dart';
import 'package:First_Parc_Web/src/features/dashboard/presentation/screens_dash/Carburants/Traitements/maintenances.dart';
import 'package:First_Parc_Web/src/features/dashboard/presentation/screens_dash/Carburants/Traitements/alertes.dart';
import 'package:First_Parc_Web/src/features/dashboard/presentation/screens_dash/Carburants/Traitements/dashboardconsommation.dart';
import 'package:First_Parc_Web/src/core/services/auth_service.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  bool _isCollapsed = false;
  bool _isSidebarCollapsed = false;
  // String _selectedMenuItem =
  //     'À propos de votre société'; // Default selected item
  String _selectedMenuItem = 'Dashboard';
  final List<String> _accessibleMenuItems =
      List<String>.from(MenuData.flattenedItems);
  final Set<String> _accessibleMenuSet =
      MenuData.flattenedItems.toSet();
  late final Map<String, Map<String, List<String>>> _filteredMenuStructure =
      MenuData.filteredStructure(_accessibleMenuSet);
  late String _selectedCategory =
      MenuData.itemCategoryLookup[_selectedMenuItem] ??
      (_filteredMenuStructure.keys.isNotEmpty
          ? _filteredMenuStructure.keys.first
          : '');
  String _selectedSection = '';
  final String _loggedInUserName = 'Hakim Srihi';
  final String _loggedInUserRole = 'Gestionnaire';

  @override
  void initState() {
    super.initState();
    final sections = _filteredMenuStructure[_selectedCategory];
    if (sections != null && sections.isNotEmpty) {
      _selectedSection = sections.keys.first;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Sidebar starts collapsed on desktop, but can be toggled with click
    final bool isMobile = Responsive.isMobile(context);
    if (!isMobile && _isSidebarCollapsed == false) {
      // Initialize as collapsed on desktop
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() {
            _isSidebarCollapsed = true;
          });
        }
      });
    }
  }

  @override
  void dispose() {
    super.dispose();
  }

  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: Responsive.isMobile(context)
          ? CustomAppBar(
              title: '',
              onMenuPressed:
                  () => setState(() => _isCollapsed = !_isCollapsed),
            )
          : null,
      body: GestureDetector(
        onHorizontalDragEnd: (DragEndDetails details) {
          if (Responsive.isMobile(context)) {
            if (details.primaryVelocity! > 0) {
              setState(() => _isCollapsed = true);
            } else if (details.primaryVelocity! < 0) {
              setState(() => _isCollapsed = false);
            }
          }
        },
        child: Responsive(
          mobile: _buildMobileLayout(),
          tablet: _buildTabletLayout(),
          desktop: _buildDesktopLayout(),
        ),
      ),
    );
  }
  
  Widget _buildMobileLayout() {
    return Stack(
      children: [
        // On mobile we rely on the app bar + drawer, not the web header/sidebar
        _buildBodyContent(),
        if (_isCollapsed)
          GestureDetector(
            onTap: () => setState(() => _isCollapsed = false),
            child: Container(color: Colors.black54),
          ),
        AnimatedPositioned(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          left: _isCollapsed ? 0 : -MediaQuery.of(context).size.width,
          top: 0,
          bottom: 0,
          width: MediaQuery.of(context).size.width,
          child: Container(
            color: Colors.white,
            child: _buildDrawer(),
          ),
        ),
      ],
    );
  }

  Widget _buildTabletLayout() {
    return Column(
      children: [
        _buildHeaderNavigationBar(isCompact: true),
        Expanded(child: _buildBodyContent()),
      ],
    );
  }

  Widget _buildDesktopLayout() {
    return Column(
      children: [
        _buildHeaderNavigationBar(),
        Expanded(child: _buildBodyContent()),
      ],
    );
  }

  Widget _buildHeaderNavigationBar({bool isCompact = false}) {
    return HeaderNavigationBar(
      isCompact: isCompact,
      selectedCategory: _selectedCategory,
      onCategorySelected: _onCategorySelected,
      accessibleMenuSet: _accessibleMenuSet,
      userName: _loggedInUserName,
      userRole: _loggedInUserRole,
      onUserMenuItemSelected: _updateSelectedItem,
    );
  }

  Widget _buildDrawer() {
    return DashboardDrawer(
      selectedMenuItem: _selectedMenuItem,
      onItemSelected: _handleDrawerSelection,
      accessibleItems: _accessibleMenuItems,
    );
  }

  
  void _updateSelectedItem(
    String itemName, {
    String? categoryHint,
    String? sectionHint,
  }) {
    
    final String? category =
        categoryHint ?? MenuData.itemCategoryLookup[itemName];
    final String section =
        sectionHint ?? _findSectionForItem(category, itemName) ?? '';

    setState(() {
      if (category != null && category.isNotEmpty) {
        _selectedCategory = category;
      }
      _selectedSection = section.isNotEmpty
          ? section
          : (_filteredMenuStructure[_selectedCategory]?.keys.first ?? '');
      _selectedMenuItem = itemName;
      if (Responsive.isMobile(context)) {
        _isCollapsed = false;
      }
    });
  }

  void _handleSidebarSelection(
    String itemName,
    String category,
    String section,
  ) {
    _updateSelectedItem(
      itemName,
      categoryHint: category,
      sectionHint: section,
    );
  }

  void _handleDrawerSelection(
    String itemName,
    String category,
    String section,
  ) {
    _updateSelectedItem(
      itemName,
      categoryHint: category,
      sectionHint: section,
    );
  }

  
  Widget _buildBodyContent() {
    final Widget contentView = _buildSelectedContentView();
    final Map<String, List<String>>? sidebarSections =
        _filteredMenuStructure[_selectedCategory];

    if (sidebarSections == null || sidebarSections.isEmpty) {
      return contentView;
    }

    final bool isMobile = Responsive.isMobile(context);
    if (isMobile) {
      // On mobile we show only the content; navigation is via the drawer
      return contentView;
    }
    Widget sidebar = CategorySidebar(
      category: _selectedCategory,
      sections: sidebarSections,
      selectedItem: _selectedMenuItem,
      selectedSection: _selectedSection,
      onSectionSelected: _onSectionSelected,
      onItemSelected: _handleSidebarSelection,
      isCompact: isMobile,
      isCollapsed: _isSidebarCollapsed,
      onToggleCollapse: _toggleSidebarCollapse,
    );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        sidebar,
        Expanded(
          child: Container(
            color: const Color(0xFFF7F9FF),
            child: SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: MediaQuery.of(context).size.height,
                ),
                child: contentView,
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _onCategorySelected(String category) {
    setState(() {
      _selectedCategory = category;
      _selectedSection = '';
      _selectedMenuItem = '';
    });
  }

  void _onSectionSelected(String section) {
    setState(() {
      _selectedSection = _selectedSection == section ? '' : section;
    });
  }

  void _toggleSidebarCollapse() {
    setState(() {
      _isSidebarCollapsed = !_isSidebarCollapsed;
    });
  }

  String? _findSectionForItem(String? category, String item) {
    if (category == null) return null;
    final subCategories = _filteredMenuStructure[category];
    if (subCategories == null) return null;
    for (final entry in subCategories.entries) {
      if (entry.value.contains(item)) {
        return entry.key;
      }
    }
    return null;
  }

  Widget _buildSelectedContentView() {
    if (_selectedMenuItem == 'À propos de votre société') {
      return const AboutCompanyScreen();
    } else if (_selectedMenuItem == 'Sous clients') {
      return SousClientsPage();
    } else if (_selectedMenuItem == 'Clients') {
      return ClientsPage();
    } else if (_selectedMenuItem == 'Fournisseurs') {
      return FournisseursPage();
    } else if (_selectedMenuItem == 'Articles') {
      return const ArticlesPage();
    } else if (_selectedMenuItem == 'Catégories de réparation') {
      return const CategoriesReparationPage();
    } else if (_selectedMenuItem == 'Organes véhicules') {
      return const OrganesVehiculesPage();
    } else if (_selectedMenuItem == 'Familles articles') {
      return const FamillesArticlesPage();
    } else if (_selectedMenuItem == 'Marque') {
      return const MarquesPneuPage();
    } else if (_selectedMenuItem == 'Banques') {
      return const BanquePage();
    } else if (_selectedMenuItem == 'Comptes bancaires') {
      return const CompteBancairePage();
    } else if (_selectedMenuItem == 'Filiales') {
      return const FilialesPage();
    } else if (_selectedMenuItem == 'Emplacement par dépot') {
      return const EmplacementParDepotPage();
    } else if (_selectedMenuItem == 'Activité par filiale') {
      return const ActiviteParFilialePage();
    } else if (_selectedMenuItem == 'Paramètres épaisseur pneus') {
      return const ParametresEpaisseurPneusPage();
    } else if (_selectedMenuItem == 'Dashboard') {
      return const DashboardOverview();
    } else if (_selectedMenuItem == 'Bons des commandes' &&
        _selectedCategory == 'Achats') {
      return _selectedSection == 'Historique'
          ? const BonsDesCommandesPage()
          : const PurchaseOrderFormPage();
    } else if (_selectedMenuItem == 'Groupe d\'Utilisateurs') {
      return const GroupsPage();
    }
    else if (_selectedMenuItem == 'Chauffeurs') {
      return const ChauffeursPage();
    }
     else if (_selectedMenuItem.trim() == 'Types carburants') {
      return const TypesCarburantPage();
    }
    else if (_selectedMenuItem == 'Cartes de carburant') {
      return const CartesCarburantPage();
    }
    else if (_selectedMenuItem == 'Types véhicules') {
      return const TypesVehiculePage();
    }
    else if (_selectedMenuItem == 'Affectations') {
      return const AffectationCompletePage() ;
    }
    else if (_selectedMenuItem == 'Véhicules') {
      return const VehiculesPage();
    }
    else if (_selectedMenuItem == 'Mission') {
      return const MissionPage() ;
    }
    else if (_selectedMenuItem == 'Carburant consommés') {
      return const CarburantConsommesPage() ;
    }
    else if (_selectedMenuItem == 'Maintenances') {
      return const MaintenancePage() ;
    }
    else if (_selectedMenuItem == 'Alertes') {
      return const AlertesPage() ;
    }
    else if (_selectedMenuItem == 'Dashboard Carburants') {
      return const DashboardConsommationPage() ;
    }


    final String displayLabel = _selectedMenuItem.isNotEmpty
        ? _selectedMenuItem
        : 'Sélectionnez un élément';

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.grey[50]!, Colors.white],
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.dashboard_customize_rounded,
              size: 80,
              color: primaryColor.withValues(alpha: 0.3),
            ),
            SizedBox(height: 20),
            Text(
              displayLabel,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w600,
                color: Colors.grey[700],
              ),
            ),
            SizedBox(height: 10),
            Text(
              'View content',
              style: TextStyle(fontSize: 16, color: Colors.grey[500]),
            ),
          ],
        ),
      ),
    );
  }

}
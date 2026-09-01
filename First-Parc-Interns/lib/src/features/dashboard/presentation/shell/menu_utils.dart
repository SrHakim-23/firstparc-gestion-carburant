// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:First_Parc_Web/src/core/constants/constants.dart';
import 'package:google_fonts/google_fonts.dart';

class MenuUtils {
  // Web sidebar accent color
  static const Color _sidebarBlue = Color(0xFF0D47A1);
  static IconData getIconForItem(String title) {
    switch (title) {
      // Fichier
      case 'Connexion':
        return Icons.login;
      case 'À propos de votre société':
        return Icons.info;
      case 'Calculatrice':
        return Icons.calculate;
      case 'Fermer Toutes les fenêtres':
        return Icons.close;
      case 'Déconnexion':
        return Icons.logout;
      case 'Quitter':
        return Icons.exit_to_app;
      case 'Help':
        return Icons.help;
      // Utilisateurs
      case 'Groupe d\'Utilisateurs':
        return Icons.group_work;
      case 'Profils D\'utilisateurs':
        return Icons.person_outline;
      case 'Utilisateurs':
        return Icons.people;
      // Achats - Structure
      case 'Sous clients':
        return Icons.group;
      case 'Clients':
        return Icons.person;
      case 'Fournisseurs':
        return Icons.store;
      case 'Marque':
        return Icons.branding_watermark;
      case 'Filiales':
        return Icons.account_tree;
      case 'Emplacement par dépot':
        return Icons.location_on;
      case 'Activité par filiale':
        return Icons.work;
      case 'Familles articles':
        return Icons.category;
      case 'Catégories de réparation':
        return Icons.build;
      case 'Paramètres épaisseur pneus':
        return Icons.tire_repair;
      case 'Organes véhicules':
        return Icons.car_repair;
      case 'Articles':
        return Icons.inventory;
      case 'Remplacements des articles':
        return Icons.swap_horiz;
      case 'Equivalences des articles':
        return Icons.compare_arrows;
      case 'Banques':
        return Icons.account_balance;
      case 'Comptes bancaires':
        return Icons.account_balance_wallet;
      case 'Modes des règlements':
        return Icons.payment;
      // Achats - Traitements
      case 'Affaires':
        return Icons.business_center;
      case 'Demande des achats':
        return Icons.shopping_cart;
      case 'Demande des devis':
        return Icons.request_quote;
      case 'Devis':
        return Icons.description;
      case 'Comparateur des devis':
        return Icons.compare;
      case 'Bons des commandes':
        return Icons.note_add;
      case 'Bons des livraisons':
        return Icons.local_shipping;
      case 'Factures des achats':
        return Icons.receipt;
      case 'Mouvement d\'entrée':
        return Icons.arrow_downward;
      case 'Mouvement de sortie':
        return Icons.arrow_upward;
      case 'Mouvement de transfert':
        return Icons.swap_horiz;
      case 'Inventaire':
        return Icons.inventory_2;
      case 'Règlement fournisseur':
        return Icons.payment;
      // Achats - Historique
      case 'Controle des stocks':
        return Icons.checklist;
      case 'Stock des articles':
        return Icons.warehouse;
      case 'Bons des retours':
        return Icons.reply;
      case 'Factures des retours':
        return Icons.receipt_long;
      case 'Etat Inventaire':
        return Icons.analytics;
      case 'Historique des inventaires':
        return Icons.history;
      case 'Articles en sommeil':
        return Icons.bed;
      // Achats - Etats
      case 'Article achetés':
        return Icons.shopping_bag;
      case 'Articles sérialisés en stock : neuf':
        return Icons.new_releases;
      case 'Articles sérialisés en stock: occasion':
        return Icons.recycling;
      case 'Articles sérialisés en stock : morgue':
        return Icons.delete;
      case 'Règlements fournisseurs':
        return Icons.payment;
      case 'Relevé Fournisseur':
        return Icons.summarize;
      // Réparations - Structure
      case 'Catégories permis':
        return Icons.card_membership;
      case 'Chauffeurs':
        return Icons.people;
      case 'Couts main d\'oeuvre':
        return Icons.monetization_on;
      case 'Mécaniciens':
        return Icons.engineering;
      case 'Famille articles':
        return Icons.category;
      case 'Catégories réparation':
        return Icons.build;
      case 'Remplacement des articles':
        return Icons.swap_horiz;
      case 'Equivalence des articles':
        return Icons.compare_arrows;
      // Réparations - Transport
      case 'Types véhicules':
        return Icons.directions_car;
      case 'Marques véhicules':
        return Icons.branding_watermark;
      case 'Types remorques':
        return Icons.local_shipping;
      case 'Types pièces':
        return Icons.build_circle;
      case 'Pièces de rechange':
        return Icons.construction;
      case 'Types huiles moteurs':
        return Icons.oil_barrel;
      case 'Types huiles Boites/Ponts':
        return Icons.oil_barrel;
      case 'Types Essieux':
        return Icons.car_crash;
      case 'Parc':
        return Icons.local_parking;
      case 'Affectation':
        return Icons.assignment_ind;
      case 'Véhicules':
        return Icons.directions_car;
      case 'Remorques Alertes remorques':
        return Icons.warning;
      case 'Visites Préventives par véhicule':
        return Icons.event;
      case 'Visites Préventives par remorque':
        return Icons.event;
      case 'Titre checklist':
        return Icons.title;
      case 'Sous titre checklist':
        return Icons.subtitles;
      case 'Type checklist':
        return Icons.checklist;
      case 'Contenu checklist':
        return Icons.list;
      // Réparations - Traitements
      case 'Demande d\'intervention':
        return Icons.report_problem;
      case 'Réparations':
        return Icons.build;
      case 'Création fiche check list':
        return Icons.add_task;
      case 'Exécution de Check list':
        return Icons.task_alt;
      // Réparations - Historiques
      case 'Demande des interventions':
        return Icons.report;
      case 'Ordre de réparation':
        return Icons.work;
      case 'Index véhicules':
        return Icons.list;
      case 'Remorque véhicules':
        return Icons.local_shipping;
      case 'Chauffeurs véhicules':
        return Icons.person;
      case 'Représentants véhicules':
        return Icons.support_agent;
      case 'Pneumatiques':
        return Icons.tire_repair;
      case 'Batteries':
        return Icons.battery_full;
      case 'Extincteurs':
        return Icons.fire_extinguisher;
      case 'Flexibles':
        return Icons.tune;
      case 'Tachygraphes':
        return Icons.speed;
      case 'Véhicules en sommeil':
        return Icons.no_crash;
      // Réparations - Etats
      case 'Articles consommés':
        return Icons.inventory;
      case 'Articles serialisés consommés':
        return Icons.inventory_2;
      case 'Travaux':
        return Icons.construction;
      case 'Réception non cloturée':
        return Icons.pending_actions;
      case 'Pneumatique':
        return Icons.tire_repair;
      case 'Etat des immobilisations des véhicules':
        return Icons.analytics;
      case 'Rapport général réparation':
        return Icons.summarize;
      case 'Rapport général réparation carburant':
        return Icons.local_gas_station;
      case 'Alertes véhicules':
        return Icons.warning;
      case 'Alertes remorques':
        return Icons.warning;
      case 'Visites véhicules':
        return Icons.event;
      case 'Visites remorques':
        return Icons.event;
      // Carburant - Structure
      case 'Types carburants':
        return Icons.local_gas_station;
      case 'Types pompes':
        return Icons.ev_station;
      case 'Pompes':
        return Icons.local_gas_station;
      case 'Pompistes':
        return Icons.person_pin;
      case 'Types des cartes de carburant':
        return Icons.credit_card;
      case 'Opérateurs des cartes de carburant':
        return Icons.support_agent;
      case 'Cartes de carburant':
        return Icons.credit_card;
      // Carburant - Transport
      case 'Types huile moteurs':
        return Icons.oil_barrel;
      case 'Affectations':
        return Icons.assignment_ind;
      // Carburant - Traitements
      case 'Achat de Carburant':
        return Icons.shopping_cart;
      case 'Carburant externe':
        return Icons.local_gas_station;
      case 'Carburant interne':
        return Icons.local_gas_station;
      case 'Maintenances':
        return Icons.construction;
      case 'Alertes' :
        return Icons.warning;
      // Carburant - Historique
      case 'Magasin carburant':
        return Icons.store;
      case 'Ordre achat carburant':
        return Icons.note_add;
      case 'Ordre carburant':
        return Icons.description;
      case 'Anomalie carburant':
        return Icons.warning;
      // Carburant - Etats
      case 'Carburant achetés':
        return Icons.shopping_bag;
      case 'Carburant consommés':
        return Icons.local_gas_station;
      case 'Consommation carburant mensuelle':
        return Icons.calendar_month;
      case 'Rapport général carburant':
        return Icons.summarize;
      case 'Anomalie des parcours':
        return Icons.warning;
      case 'Mission':
        return Icons.swap_horiz;
      case 'Dashboard Carburants':
        return Icons.analytics;
      // Gestion Administrative - Structure
      case 'Convoyeurs':
        return Icons.person;
      case 'Liste assureurs':
        return Icons.list;
      case 'Options assurance':
        return Icons.security;
      case 'Types Remorques':
        return Icons.local_shipping;
      // Gestion Administrative - Traitements
      case 'Accidents':
        return Icons.car_crash;
      case 'Assurances':
        return Icons.security;
      case 'Documents administratifs':
        return Icons.description;
      case 'Taxes':
        return Icons.monetization_on;
      case 'Contraintes et formations':
        return Icons.school;
      // Gestion Administrative - Historique
      case 'Planning Alertes':
        return Icons.event;
      case 'Alertes Formations':
        return Icons.notification_important;
      case 'Alerte assurances':
        return Icons.warning;
      case 'Alertes documents Administratifs':
        return Icons.warning;
      case 'Alerte taxe':
        return Icons.warning;
      case 'Accident':
        return Icons.car_crash;
      // Exploitation - Structure
      case 'Personnels':
        return Icons.group;
      case 'Types des missions':
        return Icons.work;
      case 'Gouvernorat':
        return Icons.location_city;
      case 'Directions':
        return Icons.directions;
      case 'Services':
        return Icons.miscellaneous_services;
      case 'Régions':
        return Icons.map;
      case 'Gestion des contrats':
        return Icons.handshake;
      // Exploitation - Transport
      case 'Lieux de depart':
        return Icons.departure_board;
      case 'Lieux d\'arrivée':
        return Icons.where_to_vote;
      case 'Distances conventionnelles':
        return Icons.straighten;
      case 'Dépot remplissage carburant':
        return Icons.local_gas_station;
      case 'JDE':
        return Icons.description;
      case 'Visites préventives par véhicule':
        return Icons.event;
      case 'Visites préventives par remorque':
        return Icons.event;
      // Exploitation - Traitements
      case 'Missions':
        return Icons.work;
      case 'Alertes formations':
        return Icons.notification_important;
      case 'Création fiche checklist':
        return Icons.add_task;
      // Exploitation - Historique
      case 'Création de Check list':
        return Icons.add_task;
      // Facturation - Paramétrage
      case 'Categorie Comptable':
        return Icons.account_balance;
      case 'Taux de taxe':
        return Icons.percent;
      case 'Plan Comptable':
        return Icons.account_tree;
      case 'Section':
        return Icons.view_list;
      case 'Analytique':
        return Icons.analytics;
      case 'Journaux':
        return Icons.book;
      // Facturation - Structure
      case 'Famille article':
        return Icons.category;
      case 'Client':
        return Icons.person;
      case 'Unité':
        return Icons.straighten;
      case 'Type de facturation':
        return Icons.receipt;
      case 'Marchandise':
        return Icons.inventory;
      case 'Liste des charges':
        return Icons.list;
      case 'Liste des contrats':
        return Icons.handshake;
      // Facturation - Traitements
      case 'Bon de commande':
        return Icons.note_add;
      case 'Bon de transport':
        return Icons.local_shipping;
      case 'Mission':
        return Icons.work;
      case 'Bon de livraison':
        return Icons.local_shipping;
      case 'Facture':
        return Icons.receipt;
      // Facturation - Historique
      case 'Factures':
        return Icons.receipt_long;
      case 'Règlements':
        return Icons.payment;
      case 'Règlements/Factures:Clients':
        return Icons.payment;
      // Facturation - Etats
      case 'Stat. Factures/Client(HT)':
        return Icons.analytics;
      case 'Stat. Factures-Av/Client(THT)':
        return Icons.analytics;
      case 'Stat. Factures/Client(TTC)':
        return Icons.analytics;
      case 'Stat. Factures-Av/Client(TTC)':
        return Icons.analytics;
      case 'Chiffre d\'affaires':
        return Icons.bar_chart;
      case 'Stat. FC /Client':
        return Icons.analytics;
      case 'Instance des règlements':
        return Icons.payment;
      case 'Etats des retenus':
        return Icons.analytics;
      case 'Etat des Recettes Clients':
        return Icons.analytics;
      case 'Relevé Client':
        return Icons.summarize;
      // Gestion Budgétaire - Structure
      case 'Type carburants':
        return Icons.local_gas_station;
      case 'Type budget':
        return Icons.account_balance_wallet;
      // Gestion Budgétaire - Traitements
      case 'Postes Budgétaires':
        return Icons.calculate;
      case 'Réalisations':
        return Icons.done;
      case 'Analyse Budgétaire':
        return Icons.analytics;
      // Trésorerie - Structure
      case 'Filiale':
        return Icons.account_tree;
      case 'Départements Caisses':
        return Icons.account_balance;
      case 'Caisses':
        return Icons.cast;
      case 'Plan Tiers':
        return Icons.account_tree;
      case 'Comptabilité':
        return Icons.account_balance;
      case 'Natures de Mouvement':
        return Icons.swap_horiz;
      case 'Circuits':
        return Icons.account_tree;
      case 'Jours fériés':
        return Icons.calendar_today;
      case 'Opérations Interbancaires':
        return Icons.swap_horiz;
      case 'Engagement Previsionnel':
        return Icons.event;
      // Trésorerie - Traitement
      case 'Encaissement Bancaire':
        return Icons.account_balance_wallet;
      case 'Décaissement Bancaire':
        return Icons.money_off;
      case 'Saisie Caisses':
        return Icons.cast;
      case 'Historique des remplacements':
        return Icons.history;
      case 'Remplacements Multiples':
        return Icons.swap_horiz;
      case 'Histroique des opérations':
        return Icons.history;
      case 'Intégration GesCom':
        return Icons.integration_instructions;
      case 'Intégration Comptabilité':
        return Icons.account_balance;
      // Trésorerie - Etats
      case 'Etats des Encaissements Bancaires':
        return Icons.analytics;
      case 'Etats des décaissements Bancaires':
        return Icons.analytics;
      case 'Etats des remplacements':
        return Icons.analytics;
      case 'Etats des remplacements multiples':
        return Icons.analytics;
      // Tableau de Bord
      case 'Gestion de Maintenance':
        return Icons.build;
      case 'Gestion de carburant':
        return Icons.local_gas_station;
      case 'Gestion administratif':
        return Icons.account_balance;
      case 'Achat':
        return Icons.shopping_cart;
      case 'Consommation détaillée':
        return Icons.analytics;
      case 'Consommation globale':
        return Icons.analytics;
      case 'Travaux mécaniciens':
        return Icons.engineering;
      case 'Réparation non cloturée':
        return Icons.pending_actions;
      case 'Alertes véhicule':
        return Icons.warning;
      case 'Consommation mensuelle':
        return Icons.calendar_month;
      case 'Anomalie de Consommation':
        return Icons.warning;
      case 'Visites techniques':
        return Icons.event;
      case 'Taxes/Vignettes':
        return Icons.monetization_on;
      case 'Historiques missions':
        return Icons.history;
      case 'Plan chauffeurs':
        return Icons.person;
      case 'Plan véhicules':
        return Icons.directions_car;
      default:
        return Icons.label;
    }
  }

  /// Styling helpers for drawer/web sidebar to keep icon colors consistent.
  static Color iconColor({required bool isSelected}) {
    return isSelected ? _sidebarBlue : _sidebarBlue.withOpacity(0.7);
  }

  static TextStyle itemTextStyle({required bool isSelected}) {
    return GoogleFonts.poppins(
      fontSize: 14,
      fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
      color: isSelected ? _sidebarBlue : Colors.grey[800],
    );
  }

  static Widget buildMenuSection({
    required BuildContext context,
    required String title,
    required IconData icon,
    required Map<String, List<String>> subCategories,
    required String selectedMenuItem,
    required void Function(String item, String category, String section)
        onItemSelected,
    bool isMobile = false,
  }) {
    //   return Theme(
    //     data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
    //     child: ExpansionTile(
    //       leading: Icon(icon, color: primaryColor),
    //       title:
    //           isMobile
    //               ? const SizedBox.shrink()
    //               : Text(
    //                 title,
    //                 style: const TextStyle(
    //                   color: Colors.black87,
    //                   fontWeight: FontWeight.w600,
    //                 ),
    //               ),
    //       children:
    //           subCategories.entries.map((subCategory) {
    //             // For categories like Utilisateurs that have no sub-subcategory
    //             if (subCategory.key.isEmpty) {
    //               return Column(
    //                 children:
    //                     subCategory.value.map((item) {
    //                       return buildMenuItem(
    //                         context: context,
    //                         title: item,
    //                         isSelected: selectedMenuItem == item,
    //                         onTap: () => onItemSelected(item),
    //                         isMobile: isMobile,
    //                       );
    //                     }).toList(),
    //               );
    //             }
    //             // For categories with sub-subcategories
    //             return Theme(
    //               data: Theme.of(
    //                 context,
    //               ).copyWith(dividerColor: Colors.transparent),
    //               child: ExpansionTile(
    //                 leading: Icon(
    //                   getIconForItem(subCategory.key),
    //                   color: primaryColor,
    //                 ),
    //                 title:
    //                     isMobile
    //                         ? const SizedBox.shrink()
    //                         : Text(
    //                           subCategory.key,
    //                           style: const TextStyle(
    //                             color: Colors.black87,
    //                             fontWeight: FontWeight.w500,
    //                           ),
    //                         ),
    //                 children:
    //                     subCategory.value.map((item) {
    //                       return buildMenuItem(
    //                         context: context,
    //                         title: item,
    //                         isSelected: selectedMenuItem == item,
    //                         onTap: () => onItemSelected(item),
    //                         isMobile: isMobile,
    //                       );
    //                     }).toList(),
    //               ),
    //             );
    //           }).toList(),
    //     ),
    //   );
    // }
    return Theme(
      data: Theme.of(context).copyWith(
        dividerColor: Colors.transparent,
        cardColor: Colors.transparent,
      ),
      child: ExpansionTile(
        leading: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                primaryColor.withOpacity(0.1),
                primaryColor.withOpacity(0.05),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(10),
          ),
      child: Icon(icon, color: _sidebarBlue, size: 20),
        ),
        title: Text(
          title,
          style: GoogleFonts.poppins(
            color: Colors.grey[800],
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        trailing: Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: primaryColor.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(Icons.expand_more, color: primaryColor, size: 16),
        ),
        childrenPadding: EdgeInsets.only(left: 8, right: 8, bottom: 8),
        children:
            subCategories.entries.map((subCategory) {
              if (subCategory.key.isEmpty) {
                return Column(
                  children:
                      subCategory.value.map((item) {
                        return buildMenuItem(
                          context: context,
                          title: item,
                          isSelected: selectedMenuItem == item,
                          onTap: () => onItemSelected(item, title, ''),
                          isMobile: isMobile,
                        );
                      }).toList(),
                );
              }
              return Theme(
                data: Theme.of(
                  context,
                ).copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  leading: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      getIconForItem(subCategory.key),
                      color: _sidebarBlue.withOpacity(0.8),
                      size: 16,
                    ),
                  ),
                  title: Text(
                    subCategory.key,
                    style: itemTextStyle(isSelected: false).copyWith(fontSize: 13),
                  ),
                  trailing: Icon(
                    Icons.chevron_right,
                    color: Colors.grey[500],
                    size: 18,
                  ),
                  childrenPadding: EdgeInsets.only(left: 16),
                  children:
                      subCategory.value.map((item) {
                        return buildMenuItem(
                          context: context,
                          title: item,
                          isSelected: selectedMenuItem == item,
                          onTap: () =>
                              onItemSelected(item, title, subCategory.key),
                          isMobile: isMobile,
                        );
                      }).toList(),
                ),
              );
            }).toList(),
      ),
    );
  }

  
  static Widget buildMenuItem({
    required BuildContext context,
    required String title,
    required bool isSelected,
    required Function() onTap,
    bool isMobile = false,
  }) {
    return Container(
      margin: const EdgeInsets.only(left: 8, right: 8, bottom: 4),
      decoration: BoxDecoration(
        color: isSelected ? primaryColor.withOpacity(0.1) : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        border:
            isSelected
                ? Border.all(color: primaryColor.withOpacity(0.3))
                : null,
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.only(left: 16, right: 8),
        leading: Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: isSelected
                ? _sidebarBlue
                : _sidebarBlue.withOpacity(0.06),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Icon(
            getIconForItem(title),
            size: 16,
            color: isSelected
                ? Colors.white
                : _sidebarBlue.withOpacity(0.8),
          ),
        ),
        title: Text(
          title,
          style: itemTextStyle(isSelected: isSelected).copyWith(fontSize: 12),
        ),
        trailing:
            isSelected
                ? Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: _sidebarBlue,
                    shape: BoxShape.circle,
                  ),
                )
                : null,
        onTap: onTap,
        dense: true,
        visualDensity: VisualDensity.compact,
      ),
    );
  }
}

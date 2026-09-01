import 'package:flutter/material.dart';

class MenuData {
  static final Map<String, Map<String, List<String>>> structure = {
    'Fichier': {
      '': [
        'Connexion',
        'À propos de votre société',
        'Calculatrice',
        'Fermer Toutes les fenêtres',
        'Déconnexion',
        'Quitter',
        'Help',
      ],
    },
    'Utilisateurs': {
      '': [
        'Groupe d\'Utilisateurs',
        'Profils D\'utilisateurs',
        'Utilisateurs',
      ],
    },
    'Achats': {
      'Structure': [
        'Sous clients',
        'Clients',
        'Fournisseurs',
        'Marque',
        'Filiales',
        'Emplacement par dépot',
        'Activité par filiale',
        'Familles articles',
        'Catégories de réparation',
        'Paramètres épaisseur pneus',
        'Organes véhicules',
        'Articles',
        'Banques',
        'Comptes bancaires',
        'Modes des règlements',
      ],
      'Traitements': [
        'Affaires',
        'Demande des achats',
        'Demande des devis',
        'Devis',
        'Comparateur des devis',
        'Bons des commandes',
        'Bons des livraisons',
        'Factures des achats',
        'Mouvement d\'entrée',
        'Mouvement de sortie',
        'Mouvement de transfert',
        'Inventaire',
        'Règlement fournisseur',
      ],
      'Historique': [
        'Controle des stocks',
        'Stock des articles',
        'Affaires',
        'Demandes des devis',
        'Devis',
        'Comparateurs des devis',
        'Bons des commandes',
        'Bons des livraisons',
        'Bons des retours',
        'Factures des achats',
        'Factures des retours',
        'Règlement fournisseur',
        'Etat Inventaire',
        'Mouvement d\'entrée',
        'Mouvement de sortie',
        'Mouvement de transfert',
        'Historique des inventaires',
        'Articles en sommeil',
      ],
      'Etats': [
        'Article achetés',
        'Articles sérialisés en stock : neuf',
        'Articles sérialisés en stock: occasion',
        'Articles sérialisés en stock : morgue',
        'Règlements fournisseurs',
        'Relevé Fournisseur',
      ],
    },
    'Réparations': {
      'Structure': [
        'Sous clients',
        'Clients',
        'Catégories permis',
        'Chauffeurs',
        'Couts main d\'oeuvre',
        'Mécaniciens',
        'Filiales',
        'Emplacement par dépot',
        'Famille articles',
        'Paramètres épaisseur pneus',
        'Organes véhicules',
        'Catégories réparation',
        'Articles',
        'Remplacement des articles',
        'Equivalence des articles',
      ],
      'Transport': [
        'Types véhicules',
        'Marques véhicules',
        'Types remorques',
        'Types pièces',
        'Pièces de rechange',
        'Types huiles moteurs',
        'Types huiles Boites/Ponts',
        'Types Essieux',
        'Parc',
        'Affectation',
        'Véhicules',
        'Remorques Alertes remorques',
        'Visites Préventives par véhicule',
        'Visites Préventives par remorque',
        'Titre checklist',
        'Sous titre checklist',
        'Type checklist',
        'Contenu checklist',
      ],
      'Traitements': [
        'Demande des achats',
        'Demande d\'intervention',
        'Réparations',
        'Mouvement d\'entrée',
        'Mouvement de sortie',
        'Mouvement de transfert',
        'Inventaire',
        'Création fiche check list',
        'Exécution de Check list',
      ],
      'Historiques': [
        'Stock des articles',
        'Inventaire',
        'Demande des achats',
        'Controle des stocks',
        'Demandes des interventions',
        'Ordre de réparation',
        'Index véhicules',
        'Remorque véhicules',
        'Chauffeurs véhicules',
        'Représentants véhicules',
        'Pneumatiques',
        'Batteries',
        'Extincteurs',
        'Flexibles',
        'Tachygraphes',
        'Mouvement d\'entrée',
        'Mouvement de sortie',
        'Mouvement de transfert',
        'Historique des inventaires',
        'Véhicules en sommeil',
      ],
      'Etats': [
        'Articles sérialisés en stock : neuf',
        'Articles sérialisés en stock : occassion',
        'Articles sérialisés en stock : morgue',
        'Articles consommés',
        'Articles serialisés consommés',
        'Travaux',
        'Réception non cloturée',
        'Pneumatique',
        'Etat des immobilisations des véhicules',
        'Rapport général réparation',
        'Rapport général réparation carburant',
        'Alertes véhicules',
        'Alertes remorques',
        'Visites véhicules',
        'Visites remorques',
      ],
    },
    'Carburant': {
      'items ': [
        'Chauffeurs',
        'Véhicules',
        'Types véhicules',
        'Cartes de carburant',
        'Types carburants',
        'Affectations',
        'Mission',
        'Maintenances',
        'Carburant consommés',
        'Alertes',
        'Dashboard Carburants',
      ],
    },
    'Gestion Administrative': {
      'Structure': [
        'Filiales',
        'Catégories permis',
        'Chauffeurs',
        'Convoyeurs',
        'Types véhicules',
        'Marques véhicules',
        'Types Remorques',
        'Véhicules',
        'Remorques',
        'Liste assureurs',
        'Options assurance',
      ],
      'Traitements': [
        'Accidents',
        'Assurances',
        'Documents administratifs',
        'Taxes',
        'Contraintes et formations',
      ],
      'Historique': [
        'Accidents',
        'Assurances',
        'Documents administratifs',
        'Taxes',
        'Contraintes et formations',
        'Planning Alertes',
        'Alertes Formations',
        'Alerte assurances',
        'Alertes documents Administratifs',
        'Alerte taxe',
        'Accident',
      ],
    },
    'Exploitation': {
      'Structure': [
        'Sous clients',
        'Clients',
        'Catégories permis',
        'Chauffeurs',
        'Convoyeurs',
        'Personnels',
        'Types des missions',
        'Gouvernorat',
        'Directions',
        'Services',
        'Régions',
        'Gestion des contrats',
      ],
      'Transport': [
        'Types véhicules',
        'Marques véhicules',
        'Types remorques',
        'Véhicules',
        'Remorques',
        'Alertes véhicules',
        'Alertes remorques',
        'Visites préventives par véhicule',
        'Visites préventives par remorque',
        'Filiales',
        'Parc',
        'Lieux de depart',
        'Lieux d\'arrivée',
        'Distances conventionnelles',
        'Dépot remplissage carburant',
        'JDE',
        'Titre checklist',
        'Sous titre checklist',
        'Type checklist',
        'Contenu checklist',
      ],
      'Traitements': [
        'Missions',
        'Planning Alertes',
        'Contraintes et formations',
        'Alertes formations',
        'Création fiche checklist',
        'Exécution de Check list',
      ],
      'Historique': [
        'Missions',
        'Index véhicules',
        'Remorques véhicules',
        'Chauffeurs véhicules',
        'Représentants véhicules',
        'Création de Check list',
        'Exécution de Check list',
      ],
    },
    'Facturation': {
      'Paramétrage': [
        'Categorie Comptable',
        'Taux de taxe',
        'Plan Comptable',
        'Section',
        'Analytique',
        'Journaux',
        'Banques',
        'Comptes bancaires',
        'Modes des règlements',
      ],
      'Structure': [
        'Famille article',
        'Articles',
        'Client',
        'Unité',
        'Lieux de depart',
        'Lieux d\'arrivée',
        'Distances conventionnelles',
        'Type de facturation',
        'Marchandise',
        'Liste des charges',
        'Liste des contrats',
        'Gestion des contrats',
      ],
      'Traitements': [
        'Devis',
        'Bon de commande',
        'Bon de transport',
        'Mission',
        'Bon de livraison',
        'Facture',
      ],
      'Historique': [
        'Devis',
        'Bons des commandes',
        'Missions',
        'Bons des livraisons',
        'Bons des retours',
        'Factures',
        'Factures des retours',
        'Règlements',
        'Règlements/Factures:Clients',
      ],
      'Etats': [
        'Stat. Factures/Client(HT)',
        'Stat. Factures-Av/Client(THT)',
        'Stat. Factures/Client(TTC)',
        'Stat. Factures-Av/Client(TTC)',
        'Chiffre d\'affaires',
        'Stat. FC /Client',
        'Instance des règlements',
        'Etats des retenus',
        'Etat des Recettes Clients',
        'Relevé Client',
        'Relevé Fournisseur',
      ],
    },
    'Gestion Budgétaire': {
      'Structure': [
        'Familles articles',
        'Articles',
        'Type carburants',
        'Type budget',
      ],
      'Traitements': [
        'Postes Budgétaires',
        'Réalisations',
        'Analyse Budgétaire',
      ],
    },
    'Trésorerie': {
      'Structure': [
        'Filiale',
        'Banques',
        'Comptes Bancaires',
        'Départements Caisses',
        'Caisses',
        'Plan Tiers',
        'Comptabilité',
        'Modes des règlements',
        'Natures de Mouvement',
        'Circuits',
        'Jours fériés',
        'Opérations Interbancaires',
        'Engagement Previsionnel',
      ],
      'Traitement': [
        'Encaissement Bancaire',
        'Décaissement Bancaire',
        'Saisie Caisses',
        'Historique des remplacements',
        'Remplacements Multiples',
        'Histroique des opérations',
        'Intégration GesCom',
        'Intégration Comptabilité',
      ],
      'Etats': [
        'Etats des Encaissements Bancaires',
        'Etats des décaissements Bancaires',
        'Etats des remplacements',
        'Etats des remplacements multiples',
      ],
    },
    'Tableau de Bord': {
      'Rapports First Parc': [
        'Dashboard',
      ],
      'Gestion de maintenance': [
        'Achat',
        'Consommation détaillée',
        'Consommation globale',
        'Travaux mécaniciens',
        'Pneumatique',
        'Réparation non cloturée',
        'Alertes véhicule',
      ],
      'Gestion de carburant': [
        'Achat',
        'Consommation détaillée',
        'Consommation globale',
        'Consommation mensuelle',
        'Anomalie de Consommation',
      ],
      'Gestion administratif': [
        'Assurances',
        'Visites techniques',
        'Taxes/Vignettes',
        'Accidents',
        'Historiques missions',
        'Plan chauffeurs',
        'Plan véhicules',
      ],
    },
  };

  static final List<String> flattenedItems =
      structure.entries
          .expand(
            (category) => category.value.entries.expand(
              (subCategory) => subCategory.value,
            ),
          )
          .toList(growable: false);

  static final Map<String, String> itemCategoryLookup = {
    for (final categoryEntry in structure.entries)
      for (final subCategoryEntry in categoryEntry.value.entries)
        for (final item in subCategoryEntry.value) item: categoryEntry.key,
  };

  static Map<String, Map<String, List<String>>> filteredStructure(
    Iterable<String> accessibleItems,
  ) {
    final accessibleSet = accessibleItems is Set<String>
        ? accessibleItems
        : accessibleItems.toSet();

    return structure.map((categoryKey, subCategories) {
      final filteredSubCategories = subCategories.map((subCategoryKey, items) {
        final filteredItems =
            items.where((item) => accessibleSet.contains(item)).toList();
        return MapEntry(subCategoryKey, filteredItems);
      })
        ..removeWhere((key, value) => value.isEmpty);

      return MapEntry(categoryKey, filteredSubCategories);
    })
      ..removeWhere((key, value) => value.isEmpty);
  }

  static IconData iconForCategory(String category) {
    switch (category) {
      case 'Fichier':
        return Icons.folder;
      case 'Utilisateurs':
        return Icons.group;
      case 'Achats':
        return Icons.store;
      case 'Réparations':
        return Icons.build;
      case 'Carburant':
        return Icons.local_gas_station;
      case 'Gestion Administrative':
        return Icons.account_balance;
      case 'Exploitation':
        return Icons.work;
      case 'Facturation':
        return Icons.receipt_long;
      case 'Gestion Budgétaire':
        return Icons.account_balance_wallet;
      case 'Trésorerie':
        return Icons.monetization_on;
      case 'Tableau de Bord':
        return Icons.dashboard;
      default:
        return Icons.category;
    }
  }
}


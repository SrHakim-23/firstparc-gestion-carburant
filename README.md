# FirstPARC - Module Gestion Carburant

Module de gestion du carburant développé dans le cadre de la modernisation de FirstPARC, une application de gestion de parc automobile (GMAO). Ce module a été réalisé en tant que Projet de Fin d'Études (PFE) chez **Simsoft Technologies** (Sousse, Tunisie).

## Contexte

FirstPARC est une application existante de gestion de parc automobile. L'objectif du projet était de moderniser une partie de son architecture en la reconstruisant sous forme d'application web et mobile, avec une prise en charge spécifique du module de **gestion du carburant (GESPARC)**.

## Stack technique

- **Frontend** : Flutter (web)
- **Backend** : .NET Core 8
- **Base de données** : PostgreSQL
- **ORM** : Entity Framework Core (provider Npgsql)
- **Architecture** : Clean Architecture avec CQRS et MediatR
- **Méthodologie** : Scrum, développement réparti sur cinq sprints

## Fonctionnalités principales

Le module couvre les pages et fonctionnalités suivantes :

- **Chauffeurs** — gestion des conducteurs
- **Types Carburant** — gestion des types de carburant
- **Cartes Carburants** — gestion des cartes de carburant
- **Affectations** — affectation des ressources (chauffeurs, cartes, véhicules)
- **Consommation de carburant** — suivi et enregistrement de la consommation

## Architecture

Le backend suit les principes de la Clean Architecture, avec une séparation claire entre les couches domaine, application, infrastructure et présentation. Le pattern CQRS (Command Query Responsibility Segregation), implémenté via MediatR, sépare les opérations de lecture et d'écriture pour une meilleure maintenabilité du code.

PostgreSQL a été choisi comme système de gestion de base de données pour sa portabilité multiplateforme et sa viabilité en contexte commercial, face à des alternatives comme MySQL ou SQL Server.

## Diagrammes

Le projet inclut des diagrammes de conception réalisés avec PlantUML :

- Diagrammes de séquence
- Diagramme de cas d'utilisation UML (acteurs : Gestionnaire de Parc, Chef d'Atelier, Administrateur, Chauffeur)

## Encadrement

Ce projet a été encadré par :

- **Mme Ghrab** — encadrante académique
- **Mme Tormane** — encadrante en entreprise (Simsoft Technologies)

## Auteur

Réalisé par Hakim, étudiant à la Faculté des Sciences de Monastir (FSM), dans le cadre de Projet de Fin d'Études.

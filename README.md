# RH-Management

# Présentation du projet

Rh_management est une application web de gestion des ressources humaines destinée aux PME. Elle vise à centraliser et simplifier les principales opérations administratives liées à la gestion du personnel : recrutement, paie, gestion des contrats, affectations et suivi des activités RH.

Le projet est réalisé dans le cadre d'un travail collaboratif en équipe de trois étudidiants de l'ENSPD à savoir : BENGA PATRICIA; ESIMINGANA FRANCK et NGUEFFACK ANAELLE.

*Modules fonctionnels (V1)*

1. # Gestion des utilisateurs et des accès
Création des comptes employés par le RH.
Génération automatique de mots de passe temporaires.
Modification obligatoire du mot de passe à la première connexion.
Gestion des rôles et des droits d'accès.

2. # Recrutement
Publication des offres d'emploi.
Soumission des candidatures par les candidats.
Consultation et évaluation des candidatures par le RH.
Présélection ou rejet des candidatures.
Planification des entretiens et enregistrement de leurs résultats.

3. # Paie et rémunération
Définition des périodes de paie.
Saisie des composants salariaux : salaire de base, primes, indemnités, retenues et autres éléments.
Calcul des montants nets.
Génération des bulletins de paie individuels.
Validation globale des périodes de paie par le RH.
Publication des bulletins après validation.
Consultation des bulletins par les employés.

4. # Gestion administrative du personnel
Gestion des contrats de travail.
Suivi des contrats arrivant à expiration.
Gestion des affectations des employés.
Gestion des demandes de permission et de leur suivi.

5. # Tableau de bord
Suivi des effectifs.
Suivi des candidatures et des offres d'emploi.
Analyse du taux de présélection.
Suivi de la masse salariale.
Suivi des permissions.
Consultation des indicateurs selon le rôle de l'utilisateur.
Stack technique
Technologie	Utilisation
React.js	Développement de l'interface utilisateur (Frontend).
Python	Langage de programmation du Backend.
Django	Framework de développement Backend.
Django REST Framework	Création des API REST.
PostgreSQL	Système de gestion de base de données relationnelle.
Bootstrap 5	Mise en forme et responsive design.
Chart.js	Visualisation des indicateurs et statistiques.
Git / GitHub	Gestion du code source et collaboration.

# Architecture
L'application repose sur une architecture séparant le Frontend et le Backend :

 Frontend : React.js assure l'affichage, la navigation et les interactions avec les utilisateurs.

Backend : Django gère la logique métier, l'authentification, les autorisations et les traitements.

API : Django REST Framework assure la communication entre le Frontend et le Backend.

Base de données : PostgreSQL assure le stockage et la gestion des données.


État du projet
Le périmètre fonctionnel de la première version est défini. La phase actuelle porte sur la validation du modèle de données, la préparation de l'architecture technique et la mise en place de l'environnement de développement.

Les fonctionnalités présentées dans ce document constituent le périmètre cible de la V1. Leur implémentation sera réalisée progressivement

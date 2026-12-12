-- =====================================================================
-- RH-Management | Vues et requêtes de test (schéma V1)
-- À exécuter APRÈS rh_management_schema_v1.sql et rh_management_seed_v1.sql.
-- Ne modifie aucune table : crée uniquement des vues (CREATE OR REPLACE VIEW)
-- et exécute des SELECT en lecture seule.
-- Les vues peuvent alimenter directement les tableaux de bord de l'API.
-- =====================================================================

-- ---------------------------------------------------------------------
-- VUES
-- ---------------------------------------------------------------------

-- 1. Offres publiées avec le nombre de candidatures reçues
CREATE OR REPLACE VIEW v_offres_ouvertes AS
SELECT o.id_offre, o.titre, o.type_contrat, o.date_publication, o.date_limite,
       COUNT(c.id_candidature) AS nb_candidatures
FROM offres_emploi o
LEFT JOIN candidatures c ON c.id_offre = o.id_offre
WHERE o.statut = 'publiee'
GROUP BY o.id_offre, o.titre, o.type_contrat, o.date_publication, o.date_limite;

-- 2. Effectif et masse salariale (salaires de base) par service, employés actifs
CREATE OR REPLACE VIEW v_masse_salariale_service AS
SELECT s.nom AS service,
       COUNT(e.id_employe)                    AS nb_employes,
       COALESCE(SUM(e.salaire_base), 0)       AS masse_salariale
FROM services s
LEFT JOIN employes e ON e.id_service = s.id_service AND e.statut = 'actif'
GROUP BY s.nom;

-- 3. Bulletins de paie avec employé, service et période
CREATE OR REPLACE VIEW v_bulletins_detail AS
SELECT b.id_bulletin, p.annee, p.mois,
       e.matricule, e.nom || ' ' || e.prenom AS employe,
       s.nom AS service,
       b.salaire_brut, b.total_primes, b.total_heures_sup,
       b.total_retenues, b.total_cotisations, b.salaire_net, b.statut
FROM bulletins_paie b
JOIN employes e      ON e.id_employe = b.id_employe
JOIN periodes_paie p ON p.id_periode = b.id_periode
LEFT JOIN services s ON s.id_service = e.id_service;

-- 4. Permissions en attente de décision (statut « soumise »)
CREATE OR REPLACE VIEW v_permissions_en_attente AS
SELECT pe.id_permission, e.matricule, e.nom || ' ' || e.prenom AS employe,
       s.nom AS service, pe.type_permission, pe.motif, pe.date_debut, pe.date_fin
FROM permissions pe
JOIN employes e      ON e.id_employe = pe.id_employe
LEFT JOIN services s ON s.id_service = e.id_service
WHERE pe.statut = 'soumise';

-- 5. Candidatures avec offre, candidat et dernier entretien
CREATE OR REPLACE VIEW v_candidatures_detail AS
SELECT c.id_candidature, o.titre AS offre,
       ca.nom || ' ' || ca.prenom AS candidat,
       c.date_candidature, c.etape,
       en.date_heure AS date_dernier_entretien, en.statut AS statut_entretien, en.decision
FROM candidatures c
JOIN offres_emploi o ON o.id_offre = c.id_offre
JOIN candidats ca    ON ca.id_candidat = c.id_candidat
LEFT JOIN LATERAL (
    SELECT e.date_heure, e.statut, e.decision
    FROM entretiens e
    WHERE e.id_candidature = c.id_candidature
    ORDER BY e.date_heure DESC LIMIT 1
) en ON TRUE;

-- 6. Chef de chaque service (hypothèse du jeu de test : compte au rôle « Chef de service »)
CREATE OR REPLACE VIEW v_chefs_service AS
SELECT s.nom AS service, e.matricule, e.nom || ' ' || e.prenom AS chef
FROM services s
JOIN employes e ON e.id_service = s.id_service
JOIN comptes c  ON c.id_employe = e.id_employe
JOIN roles r    ON r.id_role = c.id_role AND r.nom = 'Chef de service';

-- 7. Besoins en personnel non clôturés
CREATE OR REPLACE VIEW v_besoins_en_cours AS
SELECT b.id_besoin, s.nom AS service, b.intitule_poste, b.nombre_postes,
       b.statut, b.date_demande
FROM besoins_personnel b
JOIN services s ON s.id_service = b.id_service
WHERE b.statut IN ('soumis', 'en_analyse', 'accepte');

-- 8. Indicateurs du tableau de bord RH
CREATE OR REPLACE VIEW v_indicateurs_dashboard_rh AS
SELECT (SELECT COUNT(*) FROM employes WHERE statut = 'actif')                  AS nb_employes_actifs,
       (SELECT COUNT(*) FROM offres_emploi WHERE statut = 'publiee')           AS nb_offres_publiees,
       (SELECT COUNT(*) FROM candidatures
         WHERE etape IN ('recue', 'preselection', 'entretien'))                AS nb_candidatures_en_cours,
       (SELECT COUNT(*) FROM permissions WHERE statut = 'soumise')             AS nb_permissions_en_attente,
       (SELECT COUNT(*) FROM besoins_personnel
         WHERE statut IN ('soumis', 'en_analyse'))                             AS nb_besoins_a_traiter,
       (SELECT COALESCE(SUM(salaire_base), 0) FROM employes
         WHERE statut = 'actif')                                               AS masse_salariale;

-- ---------------------------------------------------------------------
-- REQUÊTES DE TEST
-- ---------------------------------------------------------------------

-- T1. Offres publiées
SELECT * FROM v_offres_ouvertes ORDER BY date_limite;

-- T2. Masse salariale par service
SELECT * FROM v_masse_salariale_service ORDER BY masse_salariale DESC;

-- T3. Bulletins de la période la plus récente qui en possède
SELECT *
FROM v_bulletins_detail
WHERE (annee, mois) = (SELECT p.annee, p.mois
                       FROM periodes_paie p
                       WHERE EXISTS (SELECT 1 FROM bulletins_paie b WHERE b.id_periode = p.id_periode)
                       ORDER BY p.annee DESC, p.mois DESC LIMIT 1)
ORDER BY employe;

-- T4. Permissions en attente
SELECT * FROM v_permissions_en_attente ORDER BY date_debut;

-- T5. Candidatures par offre et par étape
SELECT o.titre, c.etape, COUNT(*) AS nb
FROM candidatures c JOIN offres_emploi o ON o.id_offre = c.id_offre
GROUP BY o.titre, c.etape
ORDER BY o.titre, c.etape;

-- T6. Chefs de service
SELECT * FROM v_chefs_service ORDER BY service;

-- T7. Droits d'accès par rôle
SELECT r.nom AS role, COUNT(rd.id_droit) AS nb_droits
FROM roles r LEFT JOIN roles_droits rd ON rd.id_role = r.id_role
GROUP BY r.nom ORDER BY nb_droits DESC;

-- T8. Indicateurs du tableau de bord RH
SELECT * FROM v_indicateurs_dashboard_rh;

-- ---------------------------------------------------------------------
-- CONTRÔLES DE COHÉRENCE (chaque requête doit retourner 0 ligne)
-- ---------------------------------------------------------------------

-- C1. Comptes rattachés ni à un employé ni à un candidat, hors compte technique « Administrateur »
SELECT c.email FROM comptes c JOIN roles r ON r.id_role = c.id_role
WHERE c.id_employe IS NULL AND c.id_candidat IS NULL AND r.nom <> 'Administrateur';

-- C2. Employés actifs sans compte de connexion
SELECT e.matricule FROM employes e
WHERE e.statut = 'actif'
  AND NOT EXISTS (SELECT 1 FROM comptes c WHERE c.id_employe = e.id_employe);

-- C3. Services (hors Ressources Humaines) sans chef de service
SELECT s.nom FROM services s
WHERE s.nom <> 'Ressources Humaines'
  AND NOT EXISTS (SELECT 1 FROM v_chefs_service v WHERE v.service = s.nom);

-- C4. Employés ayant plus d'un contrat actif
SELECT id_employe FROM contrats WHERE statut = 'actif'
GROUP BY id_employe HAVING COUNT(*) > 1;

-- C5. Bulletins dont les heures supplémentaires ne correspondent pas aux heures validées
SELECT b.id_bulletin FROM bulletins_paie b
WHERE b.total_heures_sup <> COALESCE((SELECT SUM(h.montant) FROM heures_sup h
                                      WHERE h.id_employe = b.id_employe
                                        AND h.id_periode = b.id_periode
                                        AND h.statut = 'validee'), 0);

-- C6. Entretiens planifiés ou confirmés pour une candidature rejetée ou retirée
SELECT en.id_entretien FROM entretiens en
JOIN candidatures c ON c.id_candidature = en.id_candidature
WHERE en.statut IN ('planifie', 'confirme') AND c.etape IN ('rejetee', 'retiree');

-- C7. Heures supplémentaires validées sans validateur
SELECT id_heure_sup FROM heures_sup WHERE statut = 'validee' AND valide_par IS NULL;

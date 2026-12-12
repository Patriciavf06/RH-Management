-- =====================================================================
-- RH-Management | PostgreSQL 17
-- Jeu de test V1 : INSERTIONS UNIQUEMENT
-- A exécuter APRES rh_management_schema_v1.sql (schéma de 19 tables).
--
-- Garanties :
--   * aucune création ni modification de table ou de colonne ;
--   * aucun DELETE, UPDATE, DROP ni TRUNCATE : les données existantes sont conservées ;
--   * aucun identifiant écrit en dur : les colonnes IDENTITY sont laissées au SGBD
--     et chaque clé étrangère est résolue par clé naturelle (nom, code, email, matricule) ;
--   * rejouable sans doublon (ON CONFLICT DO NOTHING / WHERE NOT EXISTS) ;
--   * une seule transaction : en cas d'erreur, rien n'est enregistré.
--
-- Données fictives : matricules préfixés TEST-, emails en @rhmanagement.test.
--
-- COMPTES DE CONNEXION (24)
--   Mot de passe de test commun à tous les comptes : RhTest@2026
--   (haché au format Django PBKDF2-SHA256, vérifié avec check_password)
--   admin@rhmanagement.test ................ Administrateur (compte technique)
--   christelle.mbarga@rhmanagement.test .... Responsable RH
--   armand.tchoumi@rhmanagement.test ....... Chef de service (Informatique)
--   estelle.nkoulou@rhmanagement.test ...... Chef de service (Finance)
--   brice.essomba@rhmanagement.test ........ Employé (service RH)
--   ... 11 autres employés : voir la section 8 ...
--   thierry.bekolo@rhmanagement.test ....... Candidat
--   ... 7 autres candidats : voir la section 8 ...
--
-- HYPOTHESES DE TEST
--   * Un seul chef par service. La table services n'a pas de colonne « chef » : le chef est
--     l'employé dont le compte a le rôle « Chef de service » et dont id_service est celui
--     du service. Le service Ressources Humaines est piloté par le Responsable RH.
--   * Les heures supplémentaires sont déclarées par l'employé (declare_par) et validées par
--     le chef de son service (valide_par). Montant = salaire_base / 173,33 h x heures x taux.
--   * Retenue (5 %) et cotisation (2,8 %) : taux forfaitaires de test, sans plafond.
--   * Le lien « besoin -> offre » n'existe pas dans le schéma : besoins et offres sont
--     cohérents par leur intitulé uniquement.
-- =====================================================================

BEGIN;

-- ---------------------------------------------------------------------
-- 1. roles (5)
-- ---------------------------------------------------------------------
INSERT INTO roles (nom, description) VALUES
 ('Responsable RH',  'Pilote le recrutement, les contrats et la paie'),
 ('Chef de service', 'Dirige un service et son équipe'),
 ('Employé',         'Membre du personnel'),
 ('Candidat',        'Personne qui postule à une offre'),
 ('Administrateur',  'Compte technique : gère les comptes, les rôles et les droits d''accès')
ON CONFLICT DO NOTHING;

-- ---------------------------------------------------------------------
-- 2. droits_acces (26)
-- ---------------------------------------------------------------------
INSERT INTO droits_acces (code, description) VALUES
 ('comptes.gerer',             'Gérer les comptes utilisateurs'),
 ('roles.gerer',               'Gérer les rôles'),
 ('droits.gerer',              'Gérer les droits d''accès'),
 ('offres.gerer',              'Créer, modifier, publier et clôturer les offres d''emploi'),
 ('candidatures.gerer',        'Consulter les candidatures et changer leur étape de traitement'),
 ('entretiens.gerer',          'Planifier les entretiens et enregistrer les décisions'),
 ('besoins.exprimer',          'Saisir une demande en personnel pour son service'),
 ('besoins.analyser',          'Analyser et traiter les demandes en personnel'),
 ('contrats.gerer',            'Gérer les contrats du personnel'),
 ('affectations.gerer',        'Gérer les affectations aux services'),
 ('permissions.demander',      'Demander une permission et suivre la décision'),
 ('permissions.valider',       'Valider ou refuser les permissions de son équipe'),
 ('heures_sup.declarer',       'Déclarer des heures supplémentaires pour une période de paie'),
 ('heures_sup.valider',        'Valider ou refuser les heures supplémentaires de son équipe'),
 ('paie.periodes.gerer',       'Ouvrir et clôturer les périodes de paie'),
 ('paie.bulletins.gerer',      'Calculer les bulletins de paie et gérer les éléments de paie'),
 ('bulletins.consulter_siens', 'Consulter et imprimer ses propres bulletins de paie'),
 ('contrats.consulter_siens',  'Consulter ses propres contrats'),
 ('espace.employe.consulter',  'Accéder à son espace employé'),
 ('dashboard.rh.consulter',    'Consulter le tableau de bord RH'),
 ('dashboard.chef.consulter',  'Consulter le tableau de bord du chef de service'),
 ('equipe.consulter',          'Consulter l''équipe de son service'),
 ('strategie_rh.consulter',    'Consulter les indicateurs de stratégie RH'),
 ('candidature.postuler',      'Postuler à une offre d''emploi'),
 ('entretien.participer',      'Participer à un entretien en ligne'),
 ('chatbot.utiliser',          'Dialoguer avec le chatbot d''assistance')
ON CONFLICT DO NOTHING;

-- ---------------------------------------------------------------------
-- 3. roles_droits (36 associations)
-- ---------------------------------------------------------------------
INSERT INTO roles_droits (id_role, id_droit)
SELECT r.id_role, d.id_droit
FROM (VALUES
 -- Administrateur
 ('Administrateur','comptes.gerer'), ('Administrateur','roles.gerer'), ('Administrateur','droits.gerer'),
 -- Responsable RH
 ('Responsable RH','offres.gerer'), ('Responsable RH','candidatures.gerer'), ('Responsable RH','entretiens.gerer'),
 ('Responsable RH','besoins.analyser'), ('Responsable RH','contrats.gerer'), ('Responsable RH','affectations.gerer'),
 ('Responsable RH','paie.periodes.gerer'), ('Responsable RH','paie.bulletins.gerer'),
 ('Responsable RH','dashboard.rh.consulter'), ('Responsable RH','strategie_rh.consulter'),
 ('Responsable RH','permissions.valider'), ('Responsable RH','permissions.demander'),
 ('Responsable RH','espace.employe.consulter'), ('Responsable RH','contrats.consulter_siens'),
 ('Responsable RH','bulletins.consulter_siens'),
 -- Chef de service
 ('Chef de service','besoins.exprimer'), ('Chef de service','permissions.valider'),
 ('Chef de service','heures_sup.valider'), ('Chef de service','heures_sup.declarer'),
 ('Chef de service','dashboard.chef.consulter'), ('Chef de service','equipe.consulter'),
 ('Chef de service','espace.employe.consulter'), ('Chef de service','contrats.consulter_siens'),
 ('Chef de service','bulletins.consulter_siens'), ('Chef de service','permissions.demander'),
 -- Employé
 ('Employé','espace.employe.consulter'), ('Employé','contrats.consulter_siens'),
 ('Employé','bulletins.consulter_siens'), ('Employé','permissions.demander'),
 ('Employé','heures_sup.declarer'),
 -- Candidat
 ('Candidat','candidature.postuler'), ('Candidat','entretien.participer'), ('Candidat','chatbot.utiliser')
) AS v(role_nom, droit_code)
JOIN roles r        ON r.nom  = v.role_nom
JOIN droits_acces d ON d.code = v.droit_code
ON CONFLICT DO NOTHING;

-- ---------------------------------------------------------------------
-- 4. services (3)
-- ---------------------------------------------------------------------
INSERT INTO services (nom, description) VALUES
 ('Ressources Humaines', 'Gestion du personnel, du recrutement et de la paie'),
 ('Informatique',        'Systèmes d''information, développement et support'),
 ('Finance',             'Comptabilité, budget et trésorerie')
ON CONFLICT DO NOTHING;

-- ---------------------------------------------------------------------
-- 5. employes (15 fiches : 1 Responsable RH, 2 chefs, 12 employés)
-- ---------------------------------------------------------------------
INSERT INTO employes (matricule, nom, prenom, email, telephone, adresse, date_naissance, date_embauche, salaire_base, statut, id_service)
SELECT v.matricule, v.nom, v.prenom, v.email, v.telephone, v.adresse,
       v.date_naissance::date, v.date_embauche::date, v.salaire_base::numeric, 'actif', s.id_service
FROM (VALUES
 ('TEST-RH-001',  'Mbarga',   'Christelle', 'christelle.mbarga@rhmanagement.test', '+237 600 00 00 01', 'Bonanjo, Douala',       '1985-06-14', '2018-03-05', 850000, 'Ressources Humaines'),
 ('TEST-CS-001',  'Tchoumi',  'Armand',     'armand.tchoumi@rhmanagement.test',    '+237 600 00 00 02', 'Bonapriso, Douala',     '1982-11-23', '2016-09-01', 700000, 'Informatique'),
 ('TEST-CS-002',  'Nkoulou',  'Estelle',    'estelle.nkoulou@rhmanagement.test',   '+237 600 00 00 03', 'Akwa, Douala',          '1984-02-09', '2017-01-16', 700000, 'Finance'),
 ('TEST-EMP-001', 'Essomba',  'Brice',      'brice.essomba@rhmanagement.test',     '+237 600 00 00 04', 'Deido, Douala',         '1993-04-17', '2021-02-01', 380000, 'Ressources Humaines'),
 ('TEST-EMP-002', 'Fotso',    'Nadège',     'nadege.fotso@rhmanagement.test',      '+237 600 00 00 05', 'Makepe, Douala',        '1995-08-30', '2022-06-15', 360000, 'Ressources Humaines'),
 ('TEST-EMP-003', 'Kamga',    'Yannick',    'yannick.kamga@rhmanagement.test',     '+237 600 00 00 06', 'Bonamoussadi, Douala',  '1992-01-12', '2020-10-01', 520000, 'Informatique'),
 ('TEST-EMP-004', 'Onana',    'Sandrine',   'sandrine.onana@rhmanagement.test',    '+237 600 00 00 07', 'Logpom, Douala',        '1994-05-27', '2021-09-13', 480000, 'Informatique'),
 ('TEST-EMP-005', 'Ndongo',   'Hervé',      'herve.ndongo@rhmanagement.test',      '+237 600 00 00 08', 'Kotto, Douala',         '1996-12-03', '2022-03-07', 450000, 'Informatique'),
 ('TEST-EMP-006', 'Biyik',    'Mireille',   'Q
 ',    '+237 600 00 00 09', 'Bonapriso, Douala',     '1997-07-19', '2023-01-09', 400000, 'Informatique'),
 ('TEST-EMP-007', 'Etoundi',  'Patrick',    'patrick.etoundi@rhmanagement.test',   '+237 600 00 00 10', 'Bali, Douala',          '1999-03-08', '2024-05-02', 350000, 'Informatique'),
 ('TEST-EMP-008', 'Tagne',    'Larissa',    'larissa.tagne@rhmanagement.test',     '+237 600 00 00 11', 'Akwa, Douala',          '1991-09-21', '2019-11-04', 500000, 'Finance'),
 ('TEST-EMP-009', 'Mvondo',   'Fabrice',    'fabrice.mvondo@rhmanagement.test',    '+237 600 00 00 12', 'Deido, Douala',         '1993-10-05', '2021-04-19', 460000, 'Finance'),
 ('TEST-EMP-010', 'Njoya',    'Josiane',    'josiane.njoya@rhmanagement.test',     '+237 600 00 00 13', 'Makepe, Douala',        '1995-02-14', '2022-08-22', 420000, 'Finance'),
 ('TEST-EMP-011', 'Atangana', 'Cédric',     'cedric.atangana@rhmanagement.test',   '+237 600 00 00 14', 'Logpom, Douala',        '1998-06-26', '2023-07-03', 380000, 'Finance'),
 ('TEST-EMP-012', 'Mekongo',  'Rosine',     'rosine.mekongo@rhmanagement.test',    '+237 600 00 00 15', 'Bonamoussadi, Douala',  '2000-11-11', '2025-02-03', 340000, 'Finance')
) AS v(matricule, nom, prenom, email, telephone, adresse, date_naissance, date_embauche, salaire_base, service)
JOIN services s ON s.nom = v.service
ON CONFLICT DO NOTHING;

-- ---------------------------------------------------------------------
-- 6. responsables_rh (1) : sous-type de employes
-- ---------------------------------------------------------------------
INSERT INTO responsables_rh (id_employe, fonction)
SELECT e.id_employe, 'Responsable RH'
FROM employes e
WHERE e.matricule = 'TEST-RH-001'
ON CONFLICT DO NOTHING;

-- ---------------------------------------------------------------------
-- 7. candidats (8)
-- ---------------------------------------------------------------------
INSERT INTO candidats (nom, prenom, email, telephone, cv_url, lettre_motivation) VALUES
 ('Bekolo',  'Thierry', 'thierry.bekolo@rhmanagement.test',  '+237 650 00 00 01', 'https://cv.rhmanagement.test/thierry-bekolo.pdf',  'Développeur Python et React avec 4 ans d''expérience, je souhaite rejoindre votre équipe applicative.'),
 ('Moussa',  'Aïcha',   'aicha.moussa@rhmanagement.test',    '+237 650 00 00 02', 'https://cv.rhmanagement.test/aicha-moussa.pdf',    'Titulaire d''un master en informatique de gestion, je candidate pour contribuer à vos projets numériques.'),
 ('Nana',    'Gaëtan',  'gaetan.nana@rhmanagement.test',     '+237 650 00 00 03', 'https://cv.rhmanagement.test/gaetan-nana.pdf',     'Jeune diplômé en génie logiciel, motivé pour évoluer dans un environnement Django et React.'),
 ('Ngassa',  'Flore',   'flore.ngassa@rhmanagement.test',    '+237 650 00 00 04', 'https://cv.rhmanagement.test/flore-ngassa.pdf',    'Développeuse junior passionnée par les applications web, disponible immédiatement.'),
 ('Ekani',   'Olivier', 'olivier.ekani@rhmanagement.test',   '+237 650 00 00 05', 'https://cv.rhmanagement.test/olivier-ekani.pdf',   'Comptable avec 8 ans d''expérience en cabinet, rigoureux et à l''aise avec les clôtures mensuelles.'),
 ('Wamba',   'Prisca',  'prisca.wamba@rhmanagement.test',    '+237 650 00 00 06', 'https://cv.rhmanagement.test/prisca-wamba.pdf',    'Comptable stagiaire en expertise comptable, je souhaite mettre mes compétences au service de votre service Finance.'),
 ('Mbouda',  'Daniel',  'daniel.mbouda@rhmanagement.test',   '+237 650 00 00 07', 'https://cv.rhmanagement.test/daniel-mbouda.pdf',   'Titulaire d''une licence en gestion des ressources humaines, je postule au poste d''assistant RH.'),
 ('Tchamba', 'Sylvie',  'sylvie.tchamba@rhmanagement.test',  '+237 650 00 00 08', 'https://cv.rhmanagement.test/sylvie-tchamba.pdf',  'Assistante administrative expérimentée, intéressée par la gestion du personnel.')
ON CONFLICT DO NOTHING;

-- ---------------------------------------------------------------------
-- 8. comptes (24) : 1 administrateur, 1 Responsable RH, 2 chefs, 12 employés, 8 candidats
--    Le compte porte le même email que l'employé ou le candidat auquel il est rattaché.
--    L'administrateur est un compte technique : ni employé, ni candidat.
-- ---------------------------------------------------------------------
INSERT INTO comptes (email, mot_de_passe_hash, id_role, id_employe, id_candidat)
SELECT v.email, p.h, r.id_role, e.id_employe, c.id_candidat
FROM (VALUES
 ('admin@rhmanagement.test',             'Administrateur', 'technique'),
 ('christelle.mbarga@rhmanagement.test', 'Responsable RH', 'employe'),
 ('armand.tchoumi@rhmanagement.test',    'Chef de service','employe'),
 ('estelle.nkoulou@rhmanagement.test',   'Chef de service','employe'),
 ('brice.essomba@rhmanagement.test',     'Employé',        'employe'),
 ('nadege.fotso@rhmanagement.test',      'Employé',        'employe'),
 ('yannick.kamga@rhmanagement.test',     'Employé',        'employe'),
 ('sandrine.onana@rhmanagement.test',    'Employé',        'employe'),
 ('herve.ndongo@rhmanagement.test',      'Employé',        'employe'),
 ('mireille.biyik@rhmanagement.test',    'Employé',        'employe'),
 ('patrick.etoundi@rhmanagement.test',   'Employé',        'employe'),
 ('larissa.tagne@rhmanagement.test',     'Employé',        'employe'),
 ('fabrice.mvondo@rhmanagement.test',    'Employé',        'employe'),
 ('josiane.njoya@rhmanagement.test',     'Employé',        'employe'),
 ('cedric.atangana@rhmanagement.test',   'Employé',        'employe'),
 ('rosine.mekongo@rhmanagement.test',    'Employé',        'employe'),
 ('thierry.bekolo@rhmanagement.test',    'Candidat',       'candidat'),
 ('aicha.moussa@rhmanagement.test',      'Candidat',       'candidat'),
 ('gaetan.nana@rhmanagement.test',       'Candidat',       'candidat'),
 ('flore.ngassa@rhmanagement.test',      'Candidat',       'candidat'),
 ('olivier.ekani@rhmanagement.test',     'Candidat',       'candidat'),
 ('prisca.wamba@rhmanagement.test',      'Candidat',       'candidat'),
 ('daniel.mbouda@rhmanagement.test',     'Candidat',       'candidat'),
 ('sylvie.tchamba@rhmanagement.test',    'Candidat',       'candidat')
) AS v(email, role_nom, profil)
CROSS JOIN (SELECT 'pbkdf2_sha256$870000$QFe6ZhJVyOrbiWsEVDrjah$oZJwDxy0lcL38gYJq3QQpAPNo5f+ZvSryCS9QMQiPeo='::text AS h) p
JOIN roles r        ON r.nom = v.role_nom
LEFT JOIN employes e ON v.profil = 'employe'  AND e.email = v.email
LEFT JOIN candidats c ON v.profil = 'candidat' AND c.email = v.email
ON CONFLICT DO NOTHING;

-- ---------------------------------------------------------------------
-- 9. offres_emploi (5) : créées par le Responsable RH
-- ---------------------------------------------------------------------
INSERT INTO offres_emploi (titre, description, profil_recherche, type_contrat, date_publication, date_limite, statut, cree_par)
SELECT v.titre, v.description, v.profil, v.type_contrat, v.pub::date, v.lim::date, v.statut, rh.id_employe
FROM (VALUES
 ('Développeur Full Stack (Django/React)',
  'Concevoir et développer les applications web internes (API Django, interfaces React) et assurer leur maintenance.',
  'Bac+5 en génie logiciel ou équivalent, 3 ans d''expérience, maîtrise de Python, Django, React et PostgreSQL.',
  'CDI', '2026-10-12', '2026-12-31', 'publiee'),
 ('Comptable Senior',
  'Tenir la comptabilité générale, produire les clôtures mensuelles et fiabiliser les écritures de paie.',
  'Bac+4 ou Bac+5 en comptabilité, 5 ans d''expérience, bonne connaissance du plan comptable OHADA.',
  'CDI', '2026-11-02', '2026-12-20', 'publiee'),
 ('Assistant(e) RH',
  'Assister le service RH dans la gestion administrative du personnel et le suivi des dossiers de recrutement.',
  'Licence en gestion des ressources humaines ou équivalent, 2 ans d''expérience.',
  'CDD', '2026-09-01', '2026-10-15', 'cloturee'),
 ('Analyste Data',
  'Mettre en place les tableaux de bord et les indicateurs de pilotage RH.',
  'Bac+5 en data ou statistiques, maîtrise de SQL et d''un outil de visualisation.',
  'CDI', NULL, NULL, 'brouillon'),
 ('Stagiaire Support Informatique',
  'Assister les utilisateurs et participer à la maintenance du parc informatique.',
  'Étudiant en génie informatique, disponible pour un stage de six mois.',
  'stage', '2026-08-17', '2026-09-30', 'annulee')
) AS v(titre, description, profil, type_contrat, pub, lim, statut)
CROSS JOIN (SELECT rr.id_employe FROM responsables_rh rr JOIN employes e ON e.id_employe = rr.id_employe WHERE e.matricule = 'TEST-RH-001') rh
WHERE NOT EXISTS (SELECT 1 FROM offres_emploi o WHERE o.titre = v.titre AND o.cree_par = rh.id_employe);

-- ---------------------------------------------------------------------
-- 10. candidatures (10) : uniquement sur des offres publiées ou clôturées
-- ---------------------------------------------------------------------
INSERT INTO candidatures (id_offre, id_candidat, date_candidature, etape, commentaire_rh)
SELECT o.id_offre, c.id_candidat, v.date_candidature::timestamptz, v.etape, v.commentaire
FROM (VALUES
 ('Développeur Full Stack (Django/React)', 'thierry.bekolo@rhmanagement.test', '2026-11-18 09:30:00+01', 'entretien',    'Présélectionné après analyse du CV ; entretien planifié.'),
 ('Développeur Full Stack (Django/React)', 'aicha.moussa@rhmanagement.test',   '2026-11-05 14:10:00+01', 'preselection', 'CV retenu pour la présélection, à comparer avec les autres profils.'),
 ('Développeur Full Stack (Django/React)', 'gaetan.nana@rhmanagement.test',    '2026-12-01 08:45:00+01', 'recue',        NULL),
 ('Développeur Full Stack (Django/React)', 'flore.ngassa@rhmanagement.test',   '2026-10-20 16:20:00+01', 'rejetee',      'Expérience insuffisante pour le niveau attendu.'),
 ('Comptable Senior',                      'olivier.ekani@rhmanagement.test',  '2026-11-10 10:00:00+01', 'entretien',    'Excellent profil comptable ; entretien à distance prévu.'),
 ('Comptable Senior',                      'prisca.wamba@rhmanagement.test',   '2026-11-16 11:35:00+01', 'preselection', NULL),
 ('Comptable Senior',                      'aicha.moussa@rhmanagement.test',   '2026-11-25 15:05:00+01', 'recue',        NULL),
 ('Assistant(e) RH',                       'daniel.mbouda@rhmanagement.test',  '2026-09-10 09:00:00+01', 'retenue',      'Candidat retenu à l''issue de l''entretien.'),
 ('Assistant(e) RH',                       'sylvie.tchamba@rhmanagement.test', '2026-09-12 13:40:00+01', 'rejetee',      'Entretien peu concluant.'),
 ('Assistant(e) RH',                       'flore.ngassa@rhmanagement.test',   '2026-09-20 17:15:00+01', 'retiree',      'Candidate retirée après une autre proposition.')
) AS v(offre, email, date_candidature, etape, commentaire)
JOIN offres_emploi o ON o.titre = v.offre
                    AND o.cree_par = (SELECT id_employe FROM employes WHERE matricule = 'TEST-RH-001')
JOIN candidats c     ON c.email = v.email
ON CONFLICT DO NOTHING;

-- ---------------------------------------------------------------------
-- 11. entretiens (4) : planifiés par le Responsable RH
--     Réalisés = dans le passé ; planifiés ou confirmés = après le 08/12/2026
-- ---------------------------------------------------------------------
INSERT INTO entretiens (id_candidature, date_heure, lieu_ou_lien, type_entretien, statut, decision, commentaire, planifie_par)
SELECT ca.id_candidature, v.date_heure::timestamptz, v.lieu, v.type_entretien, v.statut, v.decision, v.commentaire, rh.id_employe
FROM (VALUES
 ('Développeur Full Stack (Django/React)', 'thierry.bekolo@rhmanagement.test',  '2026-12-15 10:00:00+01', 'Siège, salle de réunion 2, Bonanjo',               'presentiel', 'confirme', NULL,          NULL),
 ('Comptable Senior',                      'olivier.ekani@rhmanagement.test',   '2026-12-11 14:00:00+01', 'https://meet.rhmanagement.test/entretien-ekani',  'distanciel', 'planifie', NULL,          NULL),
 ('Assistant(e) RH',                       'daniel.mbouda@rhmanagement.test',   '2026-10-05 11:00:00+01', 'Siège, salle de réunion 1, Bonanjo',               'presentiel', 'realise',  'favorable',   'Bonne maîtrise des procédures administratives, motivation confirmée.'),
 ('Assistant(e) RH',                       'sylvie.tchamba@rhmanagement.test',  '2026-10-06 15:00:00+01', 'Siège, salle de réunion 1, Bonanjo',               'presentiel', 'realise',  'defavorable', 'Profil trop éloigné du poste.')
) AS v(offre, email, date_heure, lieu, type_entretien, statut, decision, commentaire)
JOIN offres_emploi o  ON o.titre = v.offre
                     AND o.cree_par = (SELECT id_employe FROM employes WHERE matricule = 'TEST-RH-001')
JOIN candidats c      ON c.email = v.email
JOIN candidatures ca  ON ca.id_offre = o.id_offre AND ca.id_candidat = c.id_candidat
CROSS JOIN (SELECT rr.id_employe FROM responsables_rh rr JOIN employes e ON e.id_employe = rr.id_employe WHERE e.matricule = 'TEST-RH-001') rh
WHERE NOT EXISTS (SELECT 1 FROM entretiens x WHERE x.id_candidature = ca.id_candidature AND x.date_heure = v.date_heure::timestamptz);

-- ---------------------------------------------------------------------
-- 12. besoins_personnel (6) : exprimés par le chef du service, traités par le RH
-- ---------------------------------------------------------------------
INSERT INTO besoins_personnel (id_service, exprime_par, intitule_poste, nombre_postes, justification, date_demande, statut, analyse_rh, traite_par, date_decision)
SELECT s.id_service, ch.id_employe, v.intitule, v.nb, v.justification, v.date_demande::date, v.statut, v.analyse_rh, tr.id_employe, v.date_decision::date
FROM (VALUES
 ('Informatique', 'TEST-CS-001', 'Développeur Full Stack (Django/React)', 1, 'Charge de travail accrue sur les projets applicatifs internes.',   '2026-09-21', 'accepte',    'Besoin validé, budget disponible ; offre à publier.',       'TEST-RH-001', '2026-10-05'),
 ('Finance',      'TEST-CS-002', 'Comptable Senior',                      1, 'Renforcement de l''équipe comptable avant la clôture annuelle.',   '2026-10-14', 'accepte',    'Besoin validé ; offre à publier début novembre.',           'TEST-RH-001', '2026-10-26'),
 ('Informatique', 'TEST-CS-001', 'Analyste Data',                         1, 'Besoin d''indicateurs de pilotage fiables pour la direction.',     '2026-11-23', 'en_analyse', 'Étude de la charge et du budget en cours.',                 'TEST-RH-001', NULL),
 ('Finance',      'TEST-CS-002', 'Assistant Financier',                   2, 'Soutien aux équipes sur le suivi des factures.',                   '2026-10-02', 'refuse',     'Effectif jugé suffisant pour l''exercice en cours.',        'TEST-RH-001', '2026-10-19'),
 ('Informatique', 'TEST-CS-001', 'Technicien Support Informatique',       1, 'Assurer le support de premier niveau auprès des utilisateurs.',    '2024-03-18', 'pourvu',     'Besoin accepté et pourvu par recrutement.',                 'TEST-RH-001', '2024-04-12'),
 ('Finance',      'TEST-CS-002', 'Chargé de recouvrement',                1, 'Améliorer le suivi des créances clients.',                         '2026-12-03', 'soumis',     NULL,                                                        NULL,          NULL)
) AS v(service, chef, intitule, nb, justification, date_demande, statut, analyse_rh, traite, date_decision)
JOIN services s      ON s.nom = v.service
JOIN employes ch     ON ch.matricule = v.chef AND ch.id_service = s.id_service
LEFT JOIN employes tr ON tr.matricule = v.traite
WHERE NOT EXISTS (
  SELECT 1 FROM besoins_personnel b
  WHERE b.id_service = s.id_service AND b.exprime_par = ch.id_employe
    AND b.intitule_poste = v.intitule AND b.date_demande = v.date_demande::date
);

-- ---------------------------------------------------------------------
-- 13. contrats (16) : un seul contrat actif par employé
--     salaire_contractuel = salaire_base pour le contrat actif ; date_debut = date_embauche
--     pour le premier contrat. Hervé Ndongo : CDD terminé puis CDI actif.
-- ---------------------------------------------------------------------
INSERT INTO contrats (id_employe, type_contrat, date_debut, date_fin, salaire_contractuel, statut, document_url)
SELECT e.id_employe, v.type_contrat, v.date_debut::date, v.date_fin::date,
       COALESCE(v.salaire, e.salaire_base), v.statut,
       'https://docs.rhmanagement.test/contrats/' || e.matricule || '-' || v.date_debut || '.pdf'
FROM (VALUES
 ('TEST-RH-001',  'CDI', '2018-03-05', NULL,         NULL,   'actif'),
 ('TEST-CS-001',  'CDI', '2016-09-01', NULL,         NULL,   'actif'),
 ('TEST-CS-002',  'CDI', '2017-01-16', NULL,         NULL,   'actif'),
 ('TEST-EMP-001', 'CDI', '2021-02-01', NULL,         NULL,   'actif'),
 ('TEST-EMP-002', 'CDI', '2022-06-15', NULL,         NULL,   'actif'),
 ('TEST-EMP-003', 'CDI', '2020-10-01', NULL,         NULL,   'actif'),
 ('TEST-EMP-004', 'CDI', '2021-09-13', NULL,         NULL,   'actif'),
 ('TEST-EMP-005', 'CDD', '2022-03-07', '2023-03-06', 400000, 'termine'),
 ('TEST-EMP-005', 'CDI', '2023-03-07', NULL,         NULL,   'actif'),
 ('TEST-EMP-006', 'CDI', '2023-01-09', NULL,         NULL,   'actif'),
 ('TEST-EMP-007', 'CDI', '2024-05-02', NULL,         NULL,   'actif'),
 ('TEST-EMP-008', 'CDI', '2019-11-04', NULL,         NULL,   'actif'),
 ('TEST-EMP-009', 'CDI', '2021-04-19', NULL,         NULL,   'actif'),
 ('TEST-EMP-010', 'CDI', '2022-08-22', NULL,         NULL,   'actif'),
 ('TEST-EMP-011', 'CDI', '2023-07-03', NULL,         NULL,   'actif'),
 ('TEST-EMP-012', 'CDD', '2025-02-03', '2027-02-02', NULL,   'actif')
) AS v(matricule, type_contrat, date_debut, date_fin, salaire, statut)
JOIN employes e ON e.matricule = v.matricule
WHERE NOT EXISTS (SELECT 1 FROM contrats c WHERE c.id_employe = e.id_employe AND c.date_debut = v.date_debut::date);

-- ---------------------------------------------------------------------
-- 14. affectations (16)
--     a) affectation en cours = employes.id_service, depuis la date d'embauche
--     b) Brice Essomba : Finance puis mutation vers les Ressources Humaines
-- ---------------------------------------------------------------------
INSERT INTO affectations (id_employe, id_service, date_debut, date_fin, motif)
SELECT e.id_employe, e.id_service, e.date_embauche, NULL, 'Affectation initiale'
FROM employes e
WHERE e.matricule LIKE 'TEST-%'
  AND e.matricule <> 'TEST-EMP-001'
  AND e.id_service IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM affectations a
    WHERE a.id_employe = e.id_employe AND a.id_service = e.id_service AND a.date_debut = e.date_embauche
  );

INSERT INTO affectations (id_employe, id_service, date_debut, date_fin, motif)
SELECT e.id_employe, s.id_service, v.date_debut::date, v.date_fin::date, v.motif
FROM (VALUES
 ('TEST-EMP-001', 'Finance',             '2021-02-01', '2022-08-31', 'Affectation initiale'),
 ('TEST-EMP-001', 'Ressources Humaines', '2022-09-01', NULL,         'Mutation à la demande du service RH')
) AS v(matricule, service, date_debut, date_fin, motif)
JOIN employes e ON e.matricule = v.matricule
JOIN services s ON s.nom = v.service
WHERE NOT EXISTS (
  SELECT 1 FROM affectations a
  WHERE a.id_employe = e.id_employe AND a.id_service = s.id_service AND a.date_debut = v.date_debut::date
);

-- ---------------------------------------------------------------------
-- 15. permissions (8) : traitées par le chef du service (par le RH pour le service RH)
--     date_decision renseignée uniquement quand la demande n'est plus « soumise »
-- ---------------------------------------------------------------------
INSERT INTO permissions (id_employe, type_permission, date_debut, date_fin, motif, statut, traitee_par, date_decision)
SELECT e.id_employe, v.type_permission, v.date_debut::date, v.date_fin::date, v.motif, v.statut, t.id_employe, v.date_decision::timestamptz
FROM (VALUES
 ('TEST-EMP-003', 'Congé annuel',              '2026-12-21', '2027-01-04', 'Congés de fin d''année',        'soumise',  NULL,          NULL),
 ('TEST-EMP-004', 'Permission exceptionnelle', '2026-11-09', '2026-11-10', 'Mariage d''un proche',          'validee',  'TEST-CS-001', '2026-11-04 10:15:00+01'),
 ('TEST-EMP-008', 'Congé annuel',              '2026-08-10', '2026-08-21', 'Vacances annuelles',            'validee',  'TEST-CS-002', '2026-07-20 09:00:00+01'),
 ('TEST-EMP-009', 'Autorisation d''absence',   '2026-12-14', '2026-12-14', 'Démarche administrative',       'refusee',  'TEST-CS-002', '2026-12-05 16:30:00+01'),
 ('TEST-EMP-005', 'Congé annuel',              '2026-09-14', '2026-09-18', 'Congés personnels',             'annulee',  NULL,          NULL),
 ('TEST-EMP-002', 'Permission exceptionnelle', '2026-11-17', '2026-11-18', 'Événement familial',            'validee',  'TEST-RH-001', '2026-11-12 11:00:00+01'),
 ('TEST-EMP-011', 'Congé annuel',              '2027-01-18', '2027-01-29', 'Congés de début d''année',      'soumise',  NULL,          NULL),
 ('TEST-EMP-006', 'Permission exceptionnelle', '2026-10-19', '2026-10-19', 'Déménagement',                  'validee',  'TEST-CS-001', '2026-10-15 08:45:00+01')
) AS v(matricule, type_permission, date_debut, date_fin, motif, statut, traitee, date_decision)
JOIN employes e       ON e.matricule = v.matricule
LEFT JOIN employes t  ON t.matricule = v.traitee
WHERE NOT EXISTS (
  SELECT 1 FROM permissions p
  WHERE p.id_employe = e.id_employe AND p.date_debut = v.date_debut::date AND p.date_fin = v.date_fin::date
);

-- ---------------------------------------------------------------------
-- 16. periodes_paie (2) : octobre 2026 payée, novembre 2026 ouverte
-- ---------------------------------------------------------------------
INSERT INTO periodes_paie (annee, mois, date_debut, date_fin, statut, ouverte_par)
SELECT v.annee, v.mois, v.date_debut::date, v.date_fin::date, v.statut, rh.id_employe
FROM (VALUES
 (2026, 10, '2026-10-01', '2026-10-31', 'payee'),
 (2026, 11, '2026-11-01', '2026-11-30', 'ouverte')
) AS v(annee, mois, date_debut, date_fin, statut)
CROSS JOIN (SELECT rr.id_employe FROM responsables_rh rr JOIN employes e ON e.id_employe = rr.id_employe WHERE e.matricule = 'TEST-RH-001') rh
ON CONFLICT DO NOTHING;

-- ---------------------------------------------------------------------
-- 17. heures_sup (10) : déclarées par l'employé, validées par le chef de son service
--     Seules les heures « validee » alimentent le bulletin ; un refus a un montant nul.
-- ---------------------------------------------------------------------
INSERT INTO heures_sup (id_employe, id_periode, nombre_heures, taux_majoration, montant, statut, declare_par, valide_par)
SELECT e.id_employe, p.id_periode, v.heures::numeric, v.taux::numeric,
       CASE WHEN v.statut = 'refusee' THEN 0
            ELSE ROUND(e.salaire_base / 173.33 * v.heures::numeric * v.taux::numeric, 2) END,
       v.statut, e.id_employe, ch.id_employe
FROM (VALUES
 ('TEST-EMP-003', 2026, 10, 6, 1.25, 'validee', 'TEST-CS-001'),
 ('TEST-EMP-004', 2026, 10, 4, 1.25, 'validee', 'TEST-CS-001'),
 ('TEST-EMP-008', 2026, 10, 8, 1.25, 'validee', 'TEST-CS-002'),
 ('TEST-EMP-009', 2026, 10, 3, 1.25, 'refusee', 'TEST-CS-002'),
 ('TEST-EMP-003', 2026, 11, 5, 1.25, 'validee', 'TEST-CS-001'),
 ('TEST-EMP-005', 2026, 11, 4, 1.25, 'validee', 'TEST-CS-001'),
 ('TEST-EMP-008', 2026, 11, 5, 1.50, 'validee', 'TEST-CS-002'),
 ('TEST-EMP-010', 2026, 11, 6, 1.25, 'validee', 'TEST-CS-002'),
 ('TEST-EMP-007', 2026, 11, 3, 1.50, 'soumise', NULL),
 ('TEST-EMP-011', 2026, 11, 4, 1.25, 'soumise', NULL)
) AS v(matricule, annee, mois, heures, taux, statut, valide)
JOIN employes e       ON e.matricule = v.matricule
JOIN periodes_paie p  ON p.annee = v.annee AND p.mois = v.mois
LEFT JOIN employes ch ON ch.matricule = v.valide
WHERE NOT EXISTS (
  SELECT 1 FROM heures_sup h
  WHERE h.id_employe = e.id_employe AND h.id_periode = p.id_periode
    AND h.nombre_heures = v.heures::numeric AND h.taux_majoration = v.taux::numeric
);

-- ---------------------------------------------------------------------
-- 18. bulletins_paie (30 = 15 employés x 2 périodes)
--     net = brut + primes + heures sup - retenues - cotisations (contrainte ck_bulletin_net)
--     primes = transport 25 000 + responsabilité (chef 50 000, Responsable RH 75 000)
--     heures sup = somme des heures « validee » de la période
-- ---------------------------------------------------------------------
INSERT INTO bulletins_paie (id_employe, id_periode, salaire_brut, total_primes, total_heures_sup, total_retenues, total_cotisations, salaire_net, statut, date_generation, genere_par)
SELECT c.id_employe, c.id_periode, c.brut, c.primes, c.hsup, c.retenue, c.cotisation,
       c.brut + c.primes + c.hsup - c.retenue - c.cotisation,
       CASE WHEN c.mois = 10 THEN 'emis' ELSE 'genere' END,
       CASE WHEN c.mois = 10 THEN TIMESTAMPTZ '2026-10-30 16:00:00+01'
            ELSE TIMESTAMPTZ '2026-12-02 09:00:00+01' END,
       rh.id_employe
FROM (
  SELECT e.id_employe, p.id_periode, p.mois,
         e.salaire_base AS brut,
         25000 + CASE WHEN e.matricule LIKE 'TEST-CS-%' THEN 50000
                      WHEN e.matricule LIKE 'TEST-RH-%' THEN 75000
                      ELSE 0 END AS primes,
         COALESCE((SELECT SUM(h.montant) FROM heures_sup h
                   WHERE h.id_employe = e.id_employe AND h.id_periode = p.id_periode
                     AND h.statut = 'validee'), 0) AS hsup,
         ROUND(e.salaire_base * 0.05, 2)  AS retenue,
         ROUND(e.salaire_base * 0.028, 2) AS cotisation
  FROM employes e
  CROSS JOIN periodes_paie p
  WHERE e.matricule LIKE 'TEST-%' AND p.annee = 2026 AND p.mois IN (10, 11)
) c
CROSS JOIN (SELECT rr.id_employe FROM responsables_rh rr JOIN employes e ON e.id_employe = rr.id_employe WHERE e.matricule = 'TEST-RH-001') rh
ON CONFLICT DO NOTHING;

-- ---------------------------------------------------------------------
-- 19. elements_paie : détail de chaque bulletin, dérivé du bulletin lui-même
--     (chaque total_* du bulletin = somme des éléments de sa catégorie)
-- ---------------------------------------------------------------------
INSERT INTO elements_paie (id_bulletin, categorie, libelle, montant)
SELECT b.id_bulletin, x.categorie, x.libelle, x.montant
FROM bulletins_paie b
JOIN employes e      ON e.id_employe = b.id_employe AND e.matricule LIKE 'TEST-%'
JOIN periodes_paie p ON p.id_periode = b.id_periode AND p.annee = 2026 AND p.mois IN (10, 11)
CROSS JOIN LATERAL (VALUES
 ('prime',      'Prime de transport',                                              25000::numeric),
 ('prime',      'Prime de responsabilité',                                         b.total_primes - 25000),
 ('heure_sup',  'Heures supplémentaires validées',                                 b.total_heures_sup),
 ('retenue',    'Retenue IRPP (taux forfaitaire de test)',                         b.total_retenues),
 ('cotisation', 'Cotisation CNPS, part salariale (taux forfaitaire de test)',      b.total_cotisations)
) AS x(categorie, libelle, montant)
WHERE x.montant > 0
  AND NOT EXISTS (
    SELECT 1 FROM elements_paie ep
    WHERE ep.id_bulletin = b.id_bulletin AND ep.categorie = x.categorie AND ep.libelle = x.libelle
  );

COMMIT;

-- ---------------------------------------------------------------------
-- Contrôles de lecture seule (facultatifs, à lancer après l'exécution) :
--   SELECT r.nom, COUNT(*) AS comptes FROM comptes c JOIN roles r USING (id_role) GROUP BY r.nom;
--   SELECT COUNT(*) FROM bulletins_paie b
--    WHERE b.salaire_net <> b.salaire_brut + b.total_primes + b.total_heures_sup - b.total_retenues - b.total_cotisations;   -- attendu : 0
--   SELECT b.id_bulletin FROM bulletins_paie b
--    WHERE b.total_primes <> COALESCE((SELECT SUM(montant) FROM elements_paie WHERE id_bulletin = b.id_bulletin AND categorie = 'prime'), 0);   -- attendu : aucune ligne
-- ---------------------------------------------------------------------

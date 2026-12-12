# API RH-Management – V1

## Démarrage
1. Créer `Backend/.env` à partir de `.env.example` et renseigner les accès PostgreSQL.
2. Installer `pip install -r requirements.txt`.
3. Démarrer PostgreSQL et charger le schéma `database/rh_management_schema_v1.sql` ainsi que le jeu de test de l'équipe.
4. Depuis `Backend/` : `python manage.py check`, `python manage.py test accounts rh`, puis `python manage.py runserver`.

Les modèles métier utilisent `managed = False` : Django ne crée ni ne modifie les tables PostgreSQL. Ne pas lancer de migrations sur les tables RH.

## Authentification
- `POST /api/auth/login/` avec `{ "email": "...", "password": "..." }`.
- `GET /api/auth/me/` avec `Authorization: Bearer <access>`.
- `POST /api/auth/refresh/` avec `{ "refresh": "..." }`.
- `POST /api/auth/logout/` : la révocation côté client consiste à supprimer les deux jetons ; le backend ne dispose pas de blacklist JWT dans cette version.
- `GET /api/health/` vérifie API et PostgreSQL.

Le mot de passe en base doit être un hash compatible avec les hasheurs Django (`make_password`). Les comptes inactifs sont refusés.

## Ressources REST
Toutes les routes CRUD sont sous `/api/` : `services`, `employes`, `candidats`, `offres`, `candidatures`, `entretiens`, `besoins`, `contrats`, `affectations`, `permissions`, `periodes-paie`, `heures-sup`, `bulletins`, `elements-paie`, `roles`, `droits` et `comptes` (lecture seule). Les accès sont filtrés côté serveur par rôle et, lorsque possible, par service ou identité.

Actions métier :
- `POST /api/candidatures/{id}/change_stage/`
- `POST /api/permissions/{id}/decide/`
- `POST /api/besoins/{id}/decide/`
- `POST /api/heures-sup/{id}/decide/`
- `POST /api/bulletins/generate/` avec `id_periode`.

Les candidats consultent uniquement les offres publiées, leurs candidatures et leurs entretiens. Une candidature est liée au candidat authentifié côté serveur ; le client ne peut pas choisir l'identité du candidat.

## Paie
La génération V1 actuellement présente utilise le salaire de base et les heures supplémentaires validées. Les primes, retenues et cotisations ne sont pas encore intégrées au calcul. Ne pas considérer ce calcul comme une paie finale conforme au droit camerounais.

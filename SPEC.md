# SPEC : Soona
> Version : v0.1 (à valider par Éric) | Propriétaire : Éric | Modifiable uniquement avec l'accord d'Éric.
> L'avancement est dans `STATUS.md`, jamais ici. « (déduit) » = déduit du code, à confirmer.

## 1. Objectif et périmètre
- **Problème résolu :** réserver un professionnel en ligne et réduire les rendez-vous non honorés.
- **Utilisateurs cibles :** clients particuliers et professionnels non médicaux en France : avocats, notaires, comptables, coiffeurs, garages… (déduit)
- **Dans le MVP :** (déduit)
  - F-1 : compte client ou pro, connexion par mot de passe
  - F-2 : recherche d'un pro et réservation d'un créneau
  - F-3 : score de fiabilité du client et garantie bancaire
  - F-4 : avis après un rendez-vous honoré
  - F-5 : espace pro : agenda, clients, tableau de bord
  - F-6 : export et suppression des données personnelles
  - F-7 : assistant de discussion avec mémoire anonymisée
- **Hors périmètre :** professions médicales et données de santé.

## 2. Contraintes et contexte
- **Stack :** front en un seul fichier HTML sans bibliothèque ; assistant en Node.js 20+ / TypeScript / Express, Supabase (pgvector), Claude, Voyage AI.
- **Budget :** à préciser par Éric.
- **Contraintes :** RGPD, WCAG 2 AA, dépôt public, `main` publiée par GitHub Pages.
- **Données personnelles traitées :**
  - Front : nom, email, téléphone, adresse des pros, rendez-vous, motif, avis, score. Stockées dans le navigateur (`localStorage`), sans durée limite.
  - Assistant : messages anonymisés, 180 jours par défaut.
- **Sources :** `soona/SECURITE.md`, `soona/AUDIT.md`, `soona/assistant/README.md`.

## 3. Architecture et règles critiques
- **Structure :**
  - `soona/index.html` : toute l'appli, en démo. Pas de serveur ; la discussion donne des réponses préécrites.
  - `soona/assistant/` : service de l'assistant, pas encore relié au front.
  - `soona/assistant/supabase/migrations/` : tables de l'assistant uniquement. Aucune table pour les comptes ni les rendez-vous.
  - `soona/tools/update-csp.mjs` : recalcule l'empreinte de sécurité du script.
- **Variables d'environnement (assistant) :** liste dans `soona/assistant/.env.example`, plus `ADMIN_TOKEN`. Valeurs jamais dans Git.
- **Invariants (toujours vrais) :**
  - INV-1 : aucune clé secrète côté navigateur (`SUPABASE_SERVICE_ROLE_KEY`, Claude, Voyage, Stripe).
  - INV-2 : aucun numéro de carte ne passe par Soona. En production : Stripe uniquement.
  - INV-3 : toute valeur affichée est échappée (gabarit `html` du front).
  - INV-4 : un utilisateur n'accède qu'à ses propres données et rendez-vous.
  - INV-5 : l'assistant anonymise avant tout envoi à l'IA et tout stockage.
  - INV-6 : une correction d'utilisateur ne s'applique aux autres qu'après validation humaine.
  - INV-7 : pas de vrais clients tant que comptes, droits et réservations ne sont pas vérifiés par un serveur.
- **Critères d'acceptation :** (« T-3 » = test à écrire dans cette tâche)

  | ID | Fonction | Condition mesurable | Vérification |
  |---|---|---|---|
  | AC-1 | F-1 | 5 mots de passe faux bloquent la connexion au moins 30 s | T-3 |
  | AC-2 | F-2 | Un créneau pris, passé ou au-delà de 14 jours est refusé ; 5 rendez-vous à venir maximum | T-3 |
  | AC-3 | F-3 | Garantie demandée en visio, sans rendez-vous honoré, ou si score < 50 | T-3 |
  | AC-4 | F-3 | Score : 50 au départ, honoré +10, absent −30, annulation < 24 h −15, plus tôt −5 ; annulation par le pro sans effet | T-3 |
  | AC-5 | F-4 | Avis possible une seule fois, et seulement après un rendez-vous honoré | T-3 |
  | AC-6 | F-5 | Un pro ne peut marquer que ses rendez-vous, après l'heure prévue | T-3 |
  | AC-7 | F-6 | L'export ne contient pas l'empreinte du mot de passe ; la suppression retire le compte et anonymise ses rendez-vous | T-3 |
  | AC-8 | F-1, F-2, F-4 | Un nom, motif ou avis contenant du HTML n'exécute aucun code | T-3 |
  | AC-9 | F-7 | Aucune donnée personnelle détectée n'atteint l'IA ni la base ; 401 sans jeton, 429 au-delà de 20 messages/min | `cd soona/assistant && npm test` |
  | AC-10 | Toutes | L'empreinte CSP correspond au script | CI, étape « Empreinte CSP » |

- **Décisions (5 max, 1 ligne chacune) :**
  - D-1 : front en un seul fichier, car simple à publier et sans dépendance (déduit).
  - D-2 : Supabase pour l'assistant, car base, vecteurs et connexion au même endroit (déduit).
  - D-3 : serveur des comptes et rendez-vous : à décider par Éric (T-5).

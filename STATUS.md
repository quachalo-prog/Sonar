# STATUS
État : A_VALIDER
Tâche : T-0, installer le kit multi-IA
Main à : Éric
Branche : claude/project-thread-0xp84i
Commit testé : aucun (pas de code applicatif modifié)
Vérifié : `bash scripts/verifier-relais.sh`, relais valide
Essais ratés : 0/2
Risque : sensible
Prochaine action : Relire SPEC.md §1 et §2, puis fusionner cette PR.
Question pour Éric : aucune

## File d'attente (dans l'ordre, entre crochets : qui commence)
- T-1 [Claude Code] : intégrer dans `main` la branche `claude/soona-security-review-flk2us`, qui contient tout Soona (AC-9, AC-10). La fusionner met la démo en ligne.
- T-2 [Antigravity] : corriger les 2 alertes `npm audit` (body-parser, qs) et ajouter `ADMIN_TOKEN` à `.env.example` (AC-9)
- T-3 [Antigravity] : écrire les tests navigateur du front et les lancer dans la CI (AC-1 à AC-8)
- T-4 [Antigravity] : héberger les polices dans le dépôt, créer manifest et icônes Soona (AC-10)
- T-5 [Éric] : choisir le serveur et le budget, avec des faits sourcés par Gemini : Supabase en UE, Stripe, RGPD (INV-7)
- T-6 [Claude Code] : concevoir tables, droits et règles serveur des comptes et rendez-vous (INV-1, INV-4)
- T-7 [Antigravity] : relier le front à ce serveur (AC-1 à AC-8)
- T-8 [Antigravity] : relier l'assistant au front (AC-9, INV-5)
- T-9 [Antigravity] : garantie bancaire avec Stripe en mode test (AC-3, INV-2)

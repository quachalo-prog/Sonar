# AGENTS.md : règles communes à toutes les IA

Projet : **Soona** (dossier `soona/`). Les fichiers à la racine (`index.html`, icônes, manifest, zip) sont une autre appli, **Sonar** : n'y touche pas sans demande d'Éric.

## Avant d'agir
1. Lis `STATUS.md`, puis seulement les parties de `SPEC.md` citées par la tâche (INV-*, AC-*, D-*).
2. N'écris que si « Main à » te désigne. Sinon, arrête-toi et dis-le.
3. S'il existe une PR ouverte, le `STATUS.md` de sa branche fait foi. Sinon, c'est celui de `main`.

## Qui fait quoi
| Acteur | Fait | Ne fait pas |
|---|---|---|
| Éric | Décide du périmètre, des dépenses, des fusions et des mises en production | |
| Muse | Prépare les tâches, trie les diffs, relance, tient `STATUS.md` | Coder, fusionner, valider seul |
| Antigravity | Code et teste la tâche en cours | Changer l'architecture |
| Claude Code | Relit le sensible, débloque après 2 échecs, fait les tâches qui lui sont attribuées | Relire les diffs normaux |
| Gemini | Apporte des faits et des sources pour `SPEC.md` | Écrire dans le dépôt |

## Règles de travail
- Une tâche = une branche `tache/T-n` = une PR. Une seule tâche ouverte à la fois. Claude Code en ligne peut utiliser une branche `claude/…` : le champ « Branche » de `STATUS.md` fait foi.
- Jamais de commit direct sur `main`. Seul Éric fusionne.
- `SPEC.md` et `AGENTS.md` ne changent qu'avec l'accord d'Éric.
- **Ce dépôt est public** : aucun secret ni donnée client dans le code, les consignes, les PR ou les journaux.
- Après toute modification du `<script>` de `soona/index.html` : `node soona/tools/update-csp.mjs`, sinon la page ne fonctionne plus.
- N'écris jamais « OK » sans la commande et son résultat. En cas de désaccord, la CI a raison.
- Ne supprime pas et n'affaiblis pas un test pour le faire passer.
- `SPEC.md` contredit le code, ou la demande est ambiguë : état `BLOQUE` et une question pour Éric.

## Risque
`sensible` si le diff touche à : connexion et droits d'accès, paiement, données personnelles, secrets, migration ou suppression de données, CI, `AGENTS.md`.
En cas de doute : `sensible`. Seul Éric peut décider de se passer de la revue Claude.

## Passer la main
1. Lance les tests (`cd soona/assistant && npm ci && npm run typecheck && npm test`) et, depuis la racine, `bash scripts/verifier-relais.sh`. Puis fais un commit du code.
2. **Écrase** `STATUS.md` (30 lignes max, pas de journal : Git garde l'historique), puis commit et push.

| Situation | État | Main à |
|---|---|---|
| Tâche préparée par Muse | EN_COURS | L'IA indiquée dans la file d'attente |
| Code terminé, tests passés | A_REVOIR | Muse |
| Tri de Muse : risque normal, CI verte | A_VALIDER | Éric |
| Tri de Muse : risque sensible | A_REVOIR | Claude Code |
| Revue Claude sans point bloquant | A_VALIDER | Éric |
| Revue Claude avec points bloquants | EN_COURS | Antigravity |
| 2 essais ratés sur le même problème | BLOQUE | Claude Code |
| Question de périmètre, dépense, ambiguïté | BLOQUE | Éric |

## Revue par Claude Code
Relis `git diff origin/main...HEAD` au regard des INV-* et des AC-* de la tâche.
Bloquants uniquement, 5 maximum, avec fichier:ligne. Écris-les dans la PR, ou dans « Prochaine action » si tu n'y as pas accès.

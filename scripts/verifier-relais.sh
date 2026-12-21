#!/usr/bin/env bash
# Vérifie STATUS.md et le classement du risque.
# Usage : bash scripts/verifier-relais.sh [branche de base, par défaut origin/main]
set -uo pipefail
cd "$(dirname "$0")/.." || exit 1

base="${1:-origin/main}"
erreurs=0
erreur() { echo "ERREUR : $1"; erreurs=$((erreurs + 1)); }

# Chemins qui imposent « Risque : sensible ».
sensibles='(^|/)(auth|authentication|authorization|middleware|login|session|security|payment|paiement|billing|stripe|migrations?)([/._-]|$)|^\.github/|^scripts/verifier-relais\.sh$|^AGENTS\.md$|^soona/assistant/(src|supabase|scripts|client)/|^soona/tools/'

# soona/index.html contient toute l'appli : on regarde les lignes modifiées, pas le nom du fichier.
mots_sensibles='password|hashPassword|PBKDF2|session|requireUser|lockedFor|registerFail|localStorage|store\.|innerHTML|clientId|proId|reliability|guarantee|finalizeBooking|exportData|deleteAccount|Content-Security-Policy|fetch\('

if [ ! -f STATUS.md ]; then
  echo "ERREUR : STATUS.md est absent"
  exit 1
fi

# Lit la valeur d'un champ, en tolérant les espaces insécables et les fins de ligne Windows.
champ() {
  sed -e 's/\xc2\xa0/ /g' -e 's/\xe2\x80\xaf/ /g' -e 's/\r$//' STATUS.md |
    sed -n "s/^$1 *: *//p" | head -n 1 | sed 's/ *$//'
}

lignes=$(awk 'END { print NR }' STATUS.md)
[ "$lignes" -le 30 ] || erreur "STATUS.md fait $lignes lignes (30 max)"

for nom in "État" "Tâche" "Main à" "Branche" "Commit testé" "Vérifié" \
  "Essais ratés" "Risque" "Prochaine action" "Question pour Éric"; do
  [ -n "$(champ "$nom")" ] || erreur "champ vide ou absent : $nom"
done

etat=$(champ "État")
main_a=$(champ "Main à")
risque=$(champ "Risque")

case "$etat" in
  EN_COURS | A_REVOIR | BLOQUE | A_VALIDER) ;;
  *) erreur "État inconnu : $etat" ;;
esac
case "$main_a" in
  "Éric" | "Muse" | "Antigravity" | "Claude Code") ;;
  *) erreur "Main à inconnu : $main_a" ;;
esac
case "$risque" in
  normal | sensible) ;;
  *) erreur "Risque inconnu : $risque" ;;
esac
if [ "$etat" = A_VALIDER ] && [ "$main_a" != "Éric" ]; then
  erreur "A_VALIDER doit donner la main à Éric"
fi

env_suivis=$(git ls-files | grep -E '(^|/)\.env($|\.)' | grep -vE '\.(example|sample|template)$')
[ -z "$env_suivis" ] || erreur "fichier de secrets suivi par Git : $env_suivis"

if git rev-parse --verify --quiet "$base" >/dev/null; then
  if modifies=$(git -c core.quotePath=false diff --name-only --no-renames "$base...HEAD"); then
    touches=$(printf '%s\n' "$modifies" | grep -iE "$sensibles")
    if [ -n "$touches" ] && [ "$risque" != sensible ]; then
      erreur "Risque doit être « sensible », car le diff touche : $(echo "$touches" | tr '\n' ' ')"
    fi
    # La ligne CSP change à chaque mise à jour du script : on ignore un simple changement d'empreinte.
    lignes_html=$(git diff -U0 "$base...HEAD" -- soona/index.html | grep -E '^[+-]' | grep -vE '^(\+\+\+|---) ')
    csp=$(printf '%s\n' "$lignes_html" | grep 'Content-Security-Policy' |
      sed -e 's/^[+-]//' -e "s/sha256-[^']*//" | sort | uniq -u)
    mots=$(printf '%s\n%s\n' "$(printf '%s\n' "$lignes_html" | grep -v 'Content-Security-Policy')" "$csp" |
      grep -ioE "$mots_sensibles" | sort -fu | head -n 5)
    if [ -n "$mots" ] && [ "$risque" != sensible ]; then
      erreur "Risque doit être « sensible », car soona/index.html change : $(echo "$mots" | tr '\n' ' ')"
    fi
  else
    erreur "impossible de comparer avec $base"
  fi
else
  echo "Note : $base introuvable, classement du risque non vérifié"
fi

if [ "$erreurs" -gt 0 ]; then
  echo "$erreurs erreur(s)"
  exit 1
fi
echo "Relais valide"

#!/usr/bin/env bash
set -eu
controle=scripts/verifier-sauvegardes.sh
verifier() {
    local fichier=$1 attendu=$2 message=$3 code=0 resultat
    resultat=$(bash "$controle" config/services-production.txt journaux/nuit.tsv production "$fichier") || code=$?
    [[ "$code" -eq "$attendu" ]]
    printf '%s\n' "$resultat" | grep -Fq "$message"
    if [[ "$attendu" -eq 0 ]]; then
        printf '%s\n' "$resultat" | grep -Fxq 'GO : 3/3 sauvegardes OK (production)'
    else
        printf '%s\n' "$resultat" | grep -Fxq 'STOP : 3/3 sauvegardes OK (production)'
    fi
    printf 'OK : %s (code %s)\n' "$fichier" "$code"
}
verifier journaux/restaurations-ok.tsv 0 'restauration OK pour INS-20261209-001'
verifier journaux/restaurations-absentes.tsv 1 'restauration ABSENTE pour INS-20261209-001'
verifier journaux/restaurations-echec.tsv 1 'restauration ECHEC pour INS-20261209-001'
# Une restauration réussie dans un autre environnement doit être refusée.
autre_environnement=$(mktemp)
trap 'rm -f "$autre_environnement"' EXIT

printf '03:06\tstaging\tinscriptions\tINS-20261209-001\tOK\n' > "$autre_environnement"

verifier "$autre_environnement" 1 'restauration ABSENTE pour INS-20261209-001'
code=0
resultat=$(bash "$controle" config/services-production.txt journaux/nuit.tsv production) || code=$?
[[ "$code" -eq 1 ]]
printf '%s\n' "$resultat" | grep -Fq 'restauration ABSENTE'
printf 'OK : sans quatrième argument, la preuve manquante déclenche STOP.\n'

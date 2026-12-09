#!/usr/bin/env bash
set -eu
source scripts/afficher-restauration.sh
[[ "$(afficher_restauration GO production INS-001 'essai réussi')" == 'Restauration Inscriptions : GO | environnement=production | sauvegarde=INS-001 | raison=essai réussi' ]]
[[ "$(afficher_restauration STOP production INS-001 'preuve manquante')" == 'Restauration Inscriptions : STOP | environnement=production | sauvegarde=INS-001 | raison=preuve manquante' ]]
for scenario in ticket temoin; do
    code=0
    resultat=$(bash scripts/verifier-sauvegardes.sh config/services-production.txt journaux/nuit.tsv production "journaux/restaurations-$scenario.tsv") || code=$?
    if [[ "$scenario" == ticket ]]; then
        [[ "$code" -eq 1 ]]
        printf '%s\n' "$resultat" | grep -Fq 'STOP | environnement=production | sauvegarde=INS-20261209-001 | raison=essai de restauration échoué'
    else
        [[ "$code" -eq 0 ]]
        printf '%s\n' "$resultat" | grep -Fq 'GO | environnement=production | sauvegarde=INS-20261209-001 | raison=essai de restauration réussi'
    fi
    printf 'OK : rapport %s, code %s\n' "$scenario" "$code"
done

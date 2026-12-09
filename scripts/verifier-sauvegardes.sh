#!/usr/bin/env bash
set -u

if [[ $# -lt 3 || $# -gt 4 ]]; then
    printf 'Usage : bash %s INVENTAIRE JOURNAL ENVIRONNEMENT [RESTAURATIONS]\n' "$0" >&2
    exit 2
fi

inventaire=$1
journal=$2
environnement=$3
if [[ ! -r "$inventaire" || ! -r "$journal" ]]; then
    printf 'Inventaire ou journal illisible.\n' >&2
    exit 2
fi

restaurations=${4:-/dev/null}
if [[ ! -r "$restaurations" ]]; then
    printf 'Journal des restaurations illisible.\n' >&2
    exit 2
fi

source "$(dirname "${BASH_SOURCE[0]}")/afficher-restauration.sh"
rapport=$(mktemp) || exit 2
trap 'rm -f "$rapport"' EXIT
awk -F '\t' -v environnement="$environnement" -v rapport="$rapport" '
    FILENAME == ARGV[1] {
        if ($0 != "" && !($0 in attendu)) {
            attendu[$0] = 1
            ordre[++nombre] = $0
        }
        next
    }

    FILENAME == ARGV[3] {
        if ($2 == environnement && $3 == "inscriptions") {
            if (!($4 in heure_restauration) || $1 >= heure_restauration[$4]) {
                heure_restauration[$4] = $1
                restauration[$4] = $5
            }
        }
        next
    }

    $3 in attendu && $2 == environnement {
        if (!($3 in heure) || $1 >= heure[$3]) {
            heure[$3] = $1
            statut[$3] = $4
            identifiant[$3] = $5
        }
    }

    END {
        if (nombre == 0) {
            print "Inventaire vide." > "/dev/stderr"
            exit 2
        }
        for (i = 1; i <= nombre; i++) {
            service = ordre[i]
            if (service in statut) {
                printf "%s : %s (%s)\n", service, statut[service], heure[service]
                if (statut[service] == "OK") {
                    succes++
                }
            } else {
                printf "%s : ABSENT\n", service
            }
        }
        restauration_ok = 1
        raison = "restauration non requise"
        id = "non applicable"
        if ("inscriptions" in attendu) {
            id = identifiant["inscriptions"]
            if (id == "" || !(id in restauration)) {
                printf "inscriptions : restauration ABSENTE pour %s\n", (id == "" ? "identifiant inconnu" : id)
                restauration_ok = 0
                raison = "preuve manquante dans le bon environnement"
            } else {
                printf "inscriptions : restauration %s pour %s (%s)\n", restauration[id], id, heure_restauration[id]
                restauration_ok = (restauration[id] == "OK")
                raison = restauration_ok ? "essai de restauration réussi" : "essai de restauration échoué"
            }
        }
        go = (succes == nombre && restauration_ok)
        printf "%s : %d/%d sauvegardes OK (%s)\n",
            go ? "GO" : "STOP", succes, nombre, environnement
        printf "%s\t%s\t%s\t%s\n", go ? "GO" : "STOP", environnement, (id == "" ? "inconnu" : id), raison > rapport
        exit (go ? 0 : 1)
    }
' "$inventaire" "$journal" "$restaurations"
code=$?
if [[ -s "$rapport" ]]; then
    IFS=$'\t' read -r verdict preuve_environnement preuve_identifiant raison < "$rapport"
    afficher_restauration "$verdict" "$preuve_environnement" "$preuve_identifiant" "$raison"
fi
exit "$code"

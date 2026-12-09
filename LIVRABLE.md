# Git A3 · Contrôle des sauvegardes d’Inscriptions

Document à compléter après vos propres vérifications et opérations Git.

- URL du dépôt GitHub public : à renseigner
- Participant 1 : Evan — identité et compte GitHub à confirmer
- Participant 2 : à renseigner

## Partie 1

### Q1 · Travail avec l’IA

Demande de départ : aide à la réalisation du TP à partir de la fiche et de l’archive fournies.
Contraintes tirées de la fiche : conserver les trois arguments existants, accepter un quatrième journal facultatif, garder les contrôles historiques et vérifier une restauration réussie pour l’identifiant exact de la dernière sauvegarde d’Inscriptions dans l’environnement choisi.

Proposition préparée : ajout d’Inscriptions à l’inventaire, mémorisation de l’identifiant de la dernière sauvegarde, rapprochement exact avec les restaurations du même service et du même environnement. Si plusieurs essais concernent cet identifiant, le plus récent est retenu. Sans preuve, le verdict reste STOP. Les codes 0, 1 et 2 conservent leurs significations.

Tests exécutés par l’agent : les trois contrôles historiques passent ; restauration correcte → GO/code 0 ; restauration pour un autre identifiant → STOP/code 1 ; restauration échouée → STOP/code 1 ; quatrième argument absent avec Inscriptions attendu → STOP/code 1. Une incompatibilité de syntaxe awk a été corrigée en parenthésant l’expression conditionnelle utilisée dans printf.

À compléter personnellement : ce que vous avez relu, retenu ou corrigé, les commandes exécutées vous-mêmes et leurs résultats. Ne pas présenter les essais de l’agent comme vos propres manipulations.

### Q2 · Commits et pull request

À la demande explicite de l’utilisateur, l’agent a créé la branche controle/inscriptions et enregistré les changements avec l’identité Git locale existante. Aucun deuxième auteur ni retour de revue humaine n’est revendiqué. Aucune pull request distante n’est créée faute de dépôt GitHub indiqué.

- ea9f749 : script et inventaire, pour isoler la règle métier.
- 83ed4d4 : tests et adaptation CI, pour isoler les preuves automatisées et leur exécution.

Découpage proposé à discuter : contribution contrôle (script et inventaire) ; contribution tests (nouveau fichier de tests) ; adaptation CI associée aux commandes réellement vérifiées. Chacun doit relire son diff et créer ses propres commits sous son identité.

À renseigner pour chaque participant : compte GitHub, SHA personnel, changement exact, justification du découpage. Ajouter le lien de la pull request et le retour réel de revue avec un cas rejoué.

### Q3 · Décision de livraison

SHA du code testé par l’agent après enregistrement : 83ed4d4feeac04d04a560b91ef55ea78c0cd89de. Les deux suites passent sur ce commit. Les essais de l’agent ne sont pas présentés comme une manipulation personnelle des étudiants.

Résultats de préparation : les sauvegardes des trois services sont OK. Seul le journal restaurations-ok.tsv autorise GO ; restaurations-absentes.tsv et restaurations-echec.tsv déclenchent STOP avec une explication dans le rapport.

Décision de préparation : STOP pour une livraison complète tant que vos tests personnels, les deux contributions personnelles, la revue et les preuves GitHub ne sont pas renseignés. Le scénario fonctionnel avec restauration correcte est GO/code 0 dans les essais de l’agent.

À compléter : commandes réellement rejouées, journaux, verdicts, codes de sortie, SHA exact et décision personnelle justifiée. Figer livraison-matin seulement après vos opérations conformément à la fiche.

Mabrouk Hani ESGI3
SHA du commit : 7852cf60d72be81f50b4030689082b419f712244

Justification : 
J'ai ajouté un scénario de test dans tests/test-restaurations.sh afin de vérifier qu'une restauration réussie avec le bon identifiant, mais réalisée dans un environnement différent de production, est refusée. Ce test permet de s'assurer que le contrôle prend bien en compte l'environnement de restauration et ne valide pas une preuve provenant d'un autre environnement.

Confirmation / Résultats observés
J'ai exécuté les tests avec les commandes `bash tests/test-controle.sh` et `bash tests/test-restaurations.sh`.

Les tests se sont déroulés correctement :
- Bonne restauration : GO, code 0.
- Preuve absente : STOP, code 1.
- Restauration échouée : STOP, code 1.
- Bonne restauration dans un autre environnement : STOP, code 1.
- Sans quatrième argument : STOP, code 1.

Le nouveau scénario a donc produit le résultat attendu.

Q1. J'ai demandé à l'IA de m'aider à développer et tester le script de vérification des restaurations. Je lui ai imposé de ne pas valider une restauration sans preuve. J'ai vérifié les résultats en exécutant les tests.

Q2. J'ai séparé les commits pour distinguer les tests de restauration et la documentation. Mes commits principaux sont :
- 83ed4d4 : tester les verdicts de restauration.
- 7852cf6 : tester une restauration dans le mauvais environnement.
- 5544c74 : modifier le fichier livrable.
Ma branche est tests/hani. Mon dernier commit est 3ffd0c9.

Q3. Je propose de livrer la version b563eba de la branche main. La décision doit être basée sur les journaux et les tests de restauration. Le GO n'est confirmé que si toutes les vérifications sont conformes.
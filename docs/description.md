# Description du projet

## Le besoin

Le site regroupe les programmes des cinémas de Dijon. Il doit permettre de retrouver les films et leurs séances, de comparer les prix et de connaître le remplissage des salles. Il conserve aussi les séances qui ne sont pas dans la semaine de référence.

## Règles métier

- Un cinéma a un nom unique et une adresse obligatoire.
- Un cinéma possède au moins une salle, mais peut n'avoir aucune séance programmée.
- Une salle appartient à un seul cinéma et son nom est unique dans ce cinéma.
- La capacité d'une salle est un nombre entier strictement positif.
- Un film est identifié par son titre unique. Il possède un genre, une durée et une année de sortie.
- Un genre peut être associé à plusieurs films ; son nom est unique.
- La durée d'un film et son année de sortie sont des nombres entiers positifs.
- Une séance correspond à un seul film dans une seule salle, à une date et une heure de début.
- Deux séances d'une même salle ne peuvent pas avoir exactement le même début.
- Le prix d'une séance est soit inconnu (`NULL`), soit un montant positif ou nul.
- Le nombre de places vendues est obligatoire et compris entre zéro et la capacité de la salle, bornes incluses.
- Une modification de capacité ne doit pas rendre les ventes existantes impossibles.
- On conserve les séances passées et futures.

## Hypothèses et raisons

- Un film a un seul genre principal, car le sujet demande un genre par film et ne nécessite pas de genres secondaires.
- Le titre est unique, conformément au sujet : on ne distingue pas deux remakes portant exactement le même titre.
- Une séance gratuite est autorisée : un prix de zéro est un prix connu, contrairement à `NULL`.
- Le prix est exprimé en euros avec deux décimales pour manipuler des montants sans utiliser de nombres flottants.
- Les horaires sont des heures locales de Dijon, sans fuseau enregistré : toutes les séances concernent la même ville.
- L'année de sortie est seulement limitée aux entiers positifs : on peut enregistrer un film à venir sans modifier les contraintes chaque année.
- Un cinéma et sa première salle sont créés dans une même transaction. Cela permet de respecter le minimum d'une salle sans imposer un ordre impossible lors des insertions.
- Pour les questions, une séance appartient à la semaine si son début est supérieur ou égal au 11 janvier 2027 à minuit et strictement inférieur au 18 janvier à minuit. Cela inclut tout le dimanche 17.

## Limites connues

- Pas de tarifs réduits, de réservation individuelle ni de plan des sièges.
- Pas de contrôle du chevauchement complet des films : seul un même horaire de début dans une salle est interdit par le sujet.
- Une salle garde une seule capacité dans le modèle ; il n'y a pas d'historique de ses changements.
- Les données servent à tester les requêtes et ne représentent pas un programme réel.
- Les contrôles par triggers sont conçus pour les opérations ordinaires du projet. Les modifications concurrentes, notamment de salles et de cinémas, demanderaient des tests et une stratégie de verrouillage supplémentaires ; elles ne sont pas validées ici.

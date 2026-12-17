# Vérification d'une proposition d'IA

Document de travail assisté par ChatGPT. La vérification décrite ci-dessous est fournie avec le projet ; l'étudiant doit la reproduire sur PostgreSQL et noter son propre résultat avant le rendu.

## 1. Prompt reçu

> Là tu a tout vzy

Ce message fait suite aux photos des consignes du projet SQL, dont la question Q1 demande d'inclure les cinémas sans séance dans la semaine.

## 2. Proposition à examiner

Une première approche possible proposée par ChatGPT est de joindre les deux vues, puis de filtrer la semaine dans WHERE :

```sql
SELECT c.cinema, COUNT(s.debut) AS nb_seances,
       ROUND(AVG(s.prix), 2) AS prix_moyen
FROM v_cinema c
LEFT JOIN v_seance s ON c.cinema = s.cinema
WHERE s.debut >= '2027-01-11' AND s.debut < '2027-01-18'
GROUP BY c.cinema;
```

## 3. Vérification

Dans le jeu de données, Le Studio possède deux séances : le 10 janvier à 23 h 59 et le 18 janvier à minuit. Il n'en a aucune pendant la semaine demandée. La ligne attendue à la main est donc `Le Studio | 0 | NULL`.

La première requête supprime les deux séances au moment du WHERE ; elle ne renvoie aucune ligne pour Le Studio. Le même problème existe pour un cinéma qui n'a jamais eu de séance : le WHERE élimine la ligne dont la date est NULL.

Autre contrôle : Le Central compte trois séances dont une à prix inconnu. Son prix moyen est (7 + 8) / 2 = 7,50, et non 5,00.

Le contrôle a aussi été exécuté par ChatGPT sur une adaptation SQLite des tables et données : la première requête a rendu 3 lignes sans Le Studio ; la seconde a rendu 4 lignes, avec `Le Studio | 0 | NULL`. Ce contrôle ne remplace pas l’exécution sur PostgreSQL 18.

## 4. Décision proposée

Corriger la proposition en mettant les conditions de date dans le ON du LEFT JOIN :

```sql
SELECT c.cinema, COUNT(s.debut) AS nb_seances,
       ROUND(AVG(s.prix), 2) AS prix_moyen
FROM v_cinema c
LEFT JOIN v_seance s ON c.cinema = s.cinema
    AND s.debut >= '2027-01-11' AND s.debut < '2027-01-18'
GROUP BY c.cinema
ORDER BY c.cinema;
```

COUNT(s.debut) vaut zéro lorsque la séance est absente, contrairement à COUNT(*). AVG ignore les prix NULL. Cette correction est utilisée dans `queries.sql`.

## 5. Prompt à refaire

> Écris Q1 avec les vues v_cinema et v_seance. Garde tous les cinémas, même ceux qui ont seulement des séances hors de la semaine du 11 au 17 janvier 2027. Compte les séances dont le prix est inconnu, mais ignore ces prix dans AVG. Pour un cinéma sans séance, renvoie zéro et NULL. Vérifie le résultat sur le cas du Studio.

## Vérification personnelle à compléter après exécution

- Résultat obtenu avec la première requête : seulement
  3 cinémas apparaissent. Le Studio est absent.

- Résultat obtenu avec la requête corrigée : les 4
  cinémas apparaissent. Le Studio affiche 0 séance
  et un prix moyen NULL.

- Décision personnelle et justification : je garde
  la requête corrigée car le filtre dans WHERE
  supprimait les cinémas sans séance. En mettant
  le filtre dans ON, tous les cinémas sont conservés.
  J'ai vérifié les deux requêtes sur PostgreSQL
  avec Docker et les données de seed.sql.
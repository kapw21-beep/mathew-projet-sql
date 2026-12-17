-- Q1
-- Le filtre est dans ON pour conserver les cinémas sans séance.
SELECT c.cinema, COUNT(s.debut) AS nb_seances,
       ROUND(AVG(s.prix), 2) AS prix_moyen
FROM v_cinema c
LEFT JOIN v_seance s ON s.cinema = c.cinema
    AND s.debut >= '2027-01-11' AND s.debut < '2027-01-18'
GROUP BY c.cinema
ORDER BY c.cinema;

-- Q2
-- On compare les taux non arrondis, puis on arrondit seulement l'affichage.
WITH taux AS (
    SELECT cinema, salle, film, debut,
           places_vendues * 100.0 / capacite AS remplissage
    FROM v_seance
    WHERE debut >= '2027-01-11' AND debut < '2027-01-18'
)
SELECT cinema, salle, film, debut, ROUND(remplissage, 2) AS taux_remplissage
FROM taux
WHERE remplissage = (SELECT MIN(remplissage) FROM taux)
ORDER BY cinema, salle, debut;

-- Q3
SELECT film, COUNT(DISTINCT cinema) AS nb_cinemas
FROM v_seance
WHERE debut >= '2027-01-11' AND debut < '2027-01-18'
GROUP BY film
HAVING COUNT(DISTINCT cinema) >= 3
ORDER BY nb_cinemas DESC, film;

-- Q4
-- On part des films pour inclure ceux qui n'ont aucune séance.
SELECT f.film
FROM v_film f
WHERE NOT EXISTS (
    SELECT 1 FROM v_seance s
    WHERE s.film = f.film
      AND s.debut >= '2027-01-11' AND s.debut < '2027-01-18'
      AND s.prix < 7
)
ORDER BY f.film;

-- Q5
-- RANK conserve les ex aequo à la troisième place.
WITH ventes AS (
    SELECT film, SUM(places_vendues) AS places_vendues
    FROM v_seance
    WHERE debut >= '2027-01-11' AND debut < '2027-01-18'
    GROUP BY film
), classement AS (
    SELECT film, places_vendues,
           RANK() OVER (ORDER BY places_vendues DESC) AS rang
    FROM ventes
)
SELECT film, places_vendues
FROM classement
WHERE rang <= 3
ORDER BY places_vendues DESC, film;

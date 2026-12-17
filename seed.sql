-- Données fictives pour tester le projet (pas un programme réel).
-- Sur une base vide, les identifiants générés commencent à 1.
BEGIN;

INSERT INTO cinema (nom, adresse) VALUES
    ('Les Arcades', '10 rue des Arcades, Dijon'),
    ('Le Central', '20 rue du Centre, Dijon'),
    ('Le Darcy', '30 place du Darcy, Dijon'),
    ('Le Studio', '40 rue du Studio, Dijon');

INSERT INTO genre (nom) VALUES
    ('Science-fiction'), ('Animation'), ('Comédie'), ('Drame');

INSERT INTO salle (id_cinema, nom, capacite) VALUES
    (1, 'Salle 1', 100),
    (1, 'Salle 2', 40),
    (2, 'Salle 1', 80),
    (3, 'Salle 1', 50),
    (4, 'Salle 1', 60);

INSERT INTO film (titre, id_genre, duree_min, annee_sortie) VALUES
    ('Dune', 1, 155, 2021),
    ('Wish', 2, 95, 2023),
    ('Intouchables', 3, 112, 2011),
    ('Le Voyage de Chihiro', 2, 125, 2001),
    ('Interstellar', 1, 169, 2014),
    ('Le Fabuleux Destin d''Amélie Poulain', 3, 122, 2001),
    ('Les Choristes', 4, 97, 2004),
    ('Ratatouille', 2, 111, 2007),
    ('Le Grand Bain', 3, 122, 2018),
    ('La La Land', 4, 128, 2016);

INSERT INTO seance (id_salle, id_film, debut, prix, places_vendues) VALUES
    (1, 1, '2027-01-11 14:00', 8.50, 60),
    (2, 2, '2027-01-11 18:00', 6.50, 4), -- 10 %
    (3, 1, '2027-01-12 18:00', NULL, 8), -- 10 %, prix inconnu
    (4, 1, '2027-01-13 20:00', 9.00, 40), -- Dune dans 3 cinémas
    (1, 1, '2027-01-14 14:00', 7.00, 20), -- 7 n'est pas inférieur à 7
    (3, 3, '2027-01-14 19:00', 7.00, 80), -- salle complète
    (4, 2, '2027-01-15 18:00', 6.00, 35),
    (2, 3, '2027-01-16 16:00', 8.00, 20),
    (1, 5, '2027-01-16 20:00', 10.00, 40),
    (4, 4, '2027-01-17 16:00', 8.00, 40),
    (3, 5, '2027-01-17 18:00', 8.00, 30),
    (4, 4, '2027-01-17 21:00', 7.00, 30), -- dimanche après 20 h
    (4, 7, '2027-01-15 20:00', NULL, 20), -- film uniquement à prix inconnu
    (5, 10, '2027-01-10 23:59', 5.00, 60), -- avant la semaine
    (5, 5, '2027-01-18 00:00', 5.00, 60); -- après la semaine
-- Le Studio n'a pas de séance dans la semaine ; Ratatouille non plus.
-- Interstellar et Le Voyage de Chihiro ont chacun 70 places vendues (3e).
COMMIT;

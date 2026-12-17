-- À lancer après seed.sql. Le vérificateur isole et annule chaque bloc.

-- @refuse nom de cinéma déjà utilisé
INSERT INTO cinema (nom, adresse) VALUES ('Les Arcades', 'Autre adresse');

-- @refuse capacité nulle
INSERT INTO salle (id_cinema, nom, capacite) VALUES (1, 'Salle test', 0);

-- @refuse salle dupliquée dans un même cinéma
INSERT INTO salle (id_cinema, nom, capacite) VALUES (1, 'Salle 1', 20);

-- @refuse cinéma inexistant
INSERT INTO salle (id_cinema, nom, capacite) VALUES (-1, 'Salle test', 20);

-- @refuse titre de film déjà utilisé
INSERT INTO film (titre, id_genre, duree_min, annee_sortie) VALUES ('Dune', 1, 100, 2020);

-- @refuse durée du film égale à zéro
INSERT INTO film (titre, id_genre, duree_min, annee_sortie) VALUES ('Film test', 1, 0, 2020);

-- @refuse prix négatif
INSERT INTO seance (id_salle, id_film, debut, prix, places_vendues) VALUES (1, 1, '2027-01-20 10:00', -1, 0);

-- @refuse nombre de places vendues négatif
INSERT INTO seance (id_salle, id_film, debut, prix, places_vendues) VALUES (1, 1, '2027-01-20 10:00', 7, -1);

-- @refuse plus de places vendues que la capacité (100)
INSERT INTO seance (id_salle, id_film, debut, prix, places_vendues) VALUES (1, 1, '2027-01-20 10:00', 7, 101);

-- @refuse deux séances au même début dans la même salle
INSERT INTO seance (id_salle, id_film, debut, prix, places_vendues) VALUES (1, 2, '2027-01-11 14:00', 7, 0);

-- @refuse film inexistant
INSERT INTO seance (id_salle, id_film, debut, prix, places_vendues) VALUES (1, -1, '2027-01-20 10:00', 7, 0);

-- @refuse réduction de la capacité sous les ventes existantes
UPDATE salle SET capacite = 79 WHERE id_salle = 3;

-- @accepte salle d'une seule place
INSERT INTO salle (id_cinema, nom, capacite) VALUES (1, 'Salle test', 1);

-- @accepte même nom de salle dans un autre cinéma
INSERT INTO salle (id_cinema, nom, capacite) VALUES (2, 'Salle 2', 20);

-- @accepte séance complète
INSERT INTO seance (id_salle, id_film, debut, prix, places_vendues) VALUES (1, 1, '2027-01-20 10:00', 7, 100);

-- @accepte prix inconnu et zéro place vendue
INSERT INTO seance (id_salle, id_film, debut, prix, places_vendues) VALUES (1, 1, '2027-01-20 10:00', NULL, 0);

-- @accepte même début dans deux salles différentes
INSERT INTO seance (id_salle, id_film, debut, prix, places_vendues) VALUES (2, 1, '2027-01-11 14:00', 7, 10);

-- @accepte séance gratuite (hypothèse du modèle)
INSERT INTO seance (id_salle, id_film, debut, prix, places_vendues) VALUES (1, 1, '2027-01-20 10:00', 0, 0);

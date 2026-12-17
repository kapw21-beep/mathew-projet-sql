CREATE TABLE cinema (
    id_cinema integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nom text NOT NULL UNIQUE,
    adresse text NOT NULL
);

CREATE TABLE genre (
    id_genre integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nom text NOT NULL UNIQUE
);

CREATE TABLE salle (
    id_salle integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_cinema integer NOT NULL REFERENCES cinema(id_cinema),
    nom text NOT NULL,
    capacite integer NOT NULL CHECK (capacite > 0),
    -- Une Salle 1 peut exister dans plusieurs cinémas.
    UNIQUE (id_cinema, nom)
);

CREATE TABLE film (
    id_film integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    titre text NOT NULL UNIQUE,
    id_genre integer NOT NULL REFERENCES genre(id_genre),
    duree_min integer NOT NULL CHECK (duree_min > 0),
    annee_sortie integer NOT NULL CHECK (annee_sortie > 0)
);

CREATE TABLE seance (
    id_seance integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_salle integer NOT NULL REFERENCES salle(id_salle),
    id_film integer NOT NULL REFERENCES film(id_film),
    debut timestamp NOT NULL,
    -- NULL signifie que le prix est encore inconnu.
    prix numeric(8,2) CHECK (prix >= 0),
    places_vendues integer NOT NULL CHECK (places_vendues >= 0),
    UNIQUE (id_salle, debut)
);

-- La capacité appartient à la salle, pas à la séance. Un CHECK ne peut
-- pas consulter une autre table : on contrôle donc ce cas par un trigger.
CREATE FUNCTION verifier_places() RETURNS trigger AS $$
DECLARE
    nb_max integer;
BEGIN
    SELECT capacite INTO nb_max FROM salle
    WHERE id_salle = NEW.id_salle FOR UPDATE;
    IF NEW.places_vendues > nb_max THEN
        RAISE EXCEPTION 'Places vendues supérieures à la capacité de la salle'
            USING ERRCODE = '23514';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER controle_places
BEFORE INSERT OR UPDATE OF id_salle, places_vendues ON seance
FOR EACH ROW EXECUTE FUNCTION verifier_places();

-- Une baisse de capacité ne doit pas rendre une séance existante invalide.
CREATE FUNCTION verifier_capacite() RETURNS trigger AS $$
BEGIN
    IF EXISTS (SELECT 1 FROM seance
               WHERE id_salle = NEW.id_salle
                 AND places_vendues > NEW.capacite) THEN
        RAISE EXCEPTION 'Capacité inférieure aux places déjà vendues'
            USING ERRCODE = '23514';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER controle_capacite
BEFORE UPDATE OF capacite ON salle
FOR EACH ROW EXECUTE FUNCTION verifier_capacite();

-- Le cinéma et sa première salle doivent pouvoir être créés ensemble.
-- Le contrôle du minimum d'une salle se fait à la fin de la transaction.
CREATE FUNCTION verifier_cinema_salles() RETURNS trigger AS $$
DECLARE
    cinema_a_verifier integer;
BEGIN
    IF TG_TABLE_NAME = 'cinema' THEN
        cinema_a_verifier := NEW.id_cinema;
    ELSE
        cinema_a_verifier := OLD.id_cinema;
    END IF;
    -- Le cinéma a éventuellement été supprimé dans la même transaction.
    IF EXISTS (SELECT 1 FROM cinema WHERE id_cinema = cinema_a_verifier)
       AND NOT EXISTS (SELECT 1 FROM salle WHERE id_cinema = cinema_a_verifier) THEN
        RAISE EXCEPTION 'Un cinéma doit avoir au moins une salle'
            USING ERRCODE = '23514';
    END IF;
    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

CREATE CONSTRAINT TRIGGER cinema_avec_salle
AFTER INSERT OR UPDATE ON cinema
DEFERRABLE INITIALLY DEFERRED
FOR EACH ROW EXECUTE FUNCTION verifier_cinema_salles();

CREATE CONSTRAINT TRIGGER salle_du_cinema
AFTER DELETE OR UPDATE ON salle
DEFERRABLE INITIALLY DEFERRED
FOR EACH ROW EXECUTE FUNCTION verifier_cinema_salles();

-- Les noms et l'ordre des colonnes sont ceux du contrat du README.
CREATE VIEW v_cinema AS
SELECT nom AS cinema FROM cinema;

CREATE VIEW v_film AS
SELECT f.titre AS film, g.nom AS genre, f.duree_min
FROM film f
JOIN genre g ON g.id_genre = f.id_genre;

CREATE VIEW v_seance AS
SELECT c.nom AS cinema, s.nom AS salle, f.titre AS film,
       se.debut, s.capacite, se.places_vendues, se.prix
FROM seance se
JOIN salle s ON s.id_salle = se.id_salle
JOIN cinema c ON c.id_cinema = s.id_cinema
JOIN film f ON f.id_film = se.id_film;

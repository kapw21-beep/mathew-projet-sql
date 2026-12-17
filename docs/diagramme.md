# Diagramme entité-relation

```mermaid
erDiagram
    cinema ||--|{ salle : possede
    genre ||--o{ film : classe
    salle ||--o{ seance : accueille
    film ||--o{ seance : est_projete

    cinema {
        integer id_cinema PK
        text nom UK
        text adresse
    }
    genre {
        integer id_genre PK
        text nom UK
    }
    salle {
        integer id_salle PK
        integer id_cinema FK
        text nom
        integer capacite
    }
    film {
        integer id_film PK
        text titre UK
        integer id_genre FK
        integer duree_min
        integer annee_sortie
    }
    seance {
        integer id_seance PK
        integer id_salle FK
        integer id_film FK
        timestamp debut
        numeric prix
        integer places_vendues
    }
```

## Cardinalités

- Un cinéma possède de 1 à N salles ; une salle appartient à exactement 1 cinéma. Le minimum d'une salle est contrôlé à la fin de la transaction.
- Un genre classe de 0 à N films ; un film possède exactement 1 genre. Un genre peut exister avant qu'un film y soit ajouté.
- Une salle accueille de 0 à N séances ; une séance se déroule dans exactement 1 salle. Une salle peut rester inutilisée.
- Un film est projeté dans de 0 à N séances ; une séance projette exactement 1 film. Un film peut être ajouté au catalogue avant sa programmation.

## Unicités composées

- `salle (id_cinema, nom)` : pas deux salles du même nom dans un cinéma.
- `seance (id_salle, debut)` : pas deux débuts identiques dans une salle.

Le prix peut être NULL. La capacité vient de la salle et le nombre de places vendues de la séance.

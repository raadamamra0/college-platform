CREATE TABLE IF NOT EXISTS eleves (
    id      integer PRIMARY KEY,
    nom     text NOT NULL,
    prenom  text NOT NULL,
    classe  text NOT NULL
);
CREATE TABLE IF NOT EXISTS notes (
    id        integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    eleve_id  integer NOT NULL REFERENCES eleves (id),
    matiere   text NOT NULL,
    note      numeric(3, 1) NOT NULL CHECK (note BETWEEN 0 AND 20),
    UNIQUE (eleve_id, matiere)
);
CREATE TABLE IF NOT EXISTS comptes (
    identifiant   text PRIMARY KEY,
    mot_de_passe  text NOT NULL,
    role          text NOT NULL CHECK (role IN ('personnel', 'eleve')),
    eleve_id      integer REFERENCES eleves (id)
);
-- Données fictives de démonstration
INSERT INTO eleves (id, nom, prenom, classe) VALUES
    (1, 'Dupont', 'Jean', '3e A'), (2, 'Martin', 'Lucas', '4e B'),
    (3, 'Bernard', 'Léa', '3e A'), (4, 'Petit', 'Inès', '5e C')
ON CONFLICT DO NOTHING;
INSERT INTO notes (eleve_id, matiere, note) VALUES
    (1, 'Mathématiques', 15), (1, 'Technologie', 18), (2, 'Anglais', 14),
    (3, 'Histoire', 12), (4, 'Géographie', 18)
ON CONFLICT DO NOTHING;

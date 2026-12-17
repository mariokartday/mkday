--- 2006
INSERT INTO editions (annee, vainqueur_id, nombre_participants) 
VALUES (
    2026,
    (SELECT id FROM participants WHERE nom = 'Sro'),
    10
);
INSERT INTO participations (participant_id, annee, rang) VALUES
((SELECT id FROM participants WHERE nom = 'Sro'), 2026, 1),
((SELECT id FROM participants WHERE nom = 'Clément'), 2026, 2),
((SELECT id FROM participants WHERE nom = 'Aurélien'), 2026, 3),
((SELECT id FROM participants WHERE nom = 'Bao'), 2026, 4),
((SELECT id FROM participants WHERE nom = 'La Touz'), 2026, 5),
((SELECT id FROM participants WHERE nom = 'Scal'), 2026, 6),
((SELECT id FROM participants WHERE nom = 'Ludo'), 2026, 7),
((SELECT id FROM participants WHERE nom = 'Courtot'), 2026, 8),
((SELECT id FROM participants WHERE nom = 'Carlino'), 2026, 9),
((SELECT id FROM participants WHERE nom = 'Vix'), 2026, 10);

INSERT INTO editions (annee, nombre_participants, lieu, date) VALUES
(2026, 12, 'Sro-Wattwiller','2027-01-02');
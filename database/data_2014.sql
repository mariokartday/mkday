USE mk;

-- ========================================
-- PERFORMANCES ÉDITION 2014
-- ========================================
-- Rescale en retirant 1 pts par journée
-- Consoles utilisées : N64 (id=1), GC (id=2), Wii (id=4)

-- Aurélien (id=1) - 1er avec 31.5 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(1, 2014, 1, 7, 9),        -- N64: 5/6
(1, 2014, 2, 7.5, 8.5),  -- GC: 10.5/11.5
(1, 2014, 4, 8, 9);      -- Wii: 11/12

-- Clément (id=11) - 2ème avec 31 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(11, 2014, 1, 8.5, 8.5), -- N64: 11.5/11.5
(11, 2014, 2, 6, 9),       -- GC: 3/4
(11, 2014, 4, 7.5, 8.5); -- Wii: 10.5/11.5

-- Bao (id=4) - 3ème avec 26 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(4, 2014, 1, 7.5, 8.5),  -- N64: 10.5/11.5
(4, 2014, 2, 7.5, 7.5),  -- GC: 10.5/10.5
(4, 2014, 4, 2, 8);       -- Wii: 5/11

-- La Touz (id=5) - 4ème avec 22.5 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(5, 2014, 1, 5, 9),        -- N64: 8/12
(5, 2014, 2, 4.5, 8.5),   -- GC: 7.5/11.5
(5, 2014, 4, 4, 9);       -- Wii: 7/12

-- Sro (id=2) - 5ème avec 21.5 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(2, 2014, 1, 2.5, 8.5),   -- N64: 5.5/11.5
(2, 2014, 2, 5.5, 7.5),   -- GC: 8.5/10.5
(2, 2014, 4, 4.5, 8.5);   -- Wii: 7.5/11.5

-- Ludo (id=8) - 6ème avec 21.5 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(8, 2014, 1, 6.5, 8.5),   -- N64: 9.5/11.5
(8, 2014, 2, 4, 9),       -- GC: 7/12
(8, 2014, 4, 2, 9);       -- Wii: 5/12

-- Courtot (id=6) - 7ème avec 19.5 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(6, 2014, 1, 4, 9),       -- N64: 7/12
(6, 2014, 2, 1.5, 8.5),   -- GC: 4.5/11.5
(6, 2014, 4, 5, 9);        -- Wii: 2/3

-- Bimbos (id=29) - 8ème avec 19.5 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(29, 2014, 1, 5, 8),      -- N64: 8/11
(29, 2014, 2, 1.5, 8.5),  -- GC: 4.5/11.5
(29, 2014, 4, 4, 8);      -- Wii: 7/11

-- Scal (id=3) - 9ème avec 19.5 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(3, 2014, 1, 1, 8),       -- N64: 4/11
(3, 2014, 2, 7, 9),        -- GC: 5/6
(3, 2014, 4, 2.5, 8.5);   -- Wii: 5.5/11.5

-- Johnny (id=14) - 10ème avec 18.5 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(14, 2014, 1, 1.5, 8.5),  -- N64: 4.5/11.5
(14, 2014, 2, 3.5, 8.5),  -- GC: 6.5/11.5
(14, 2014, 4, 4.5, 8.5);  -- Wii: 7.5/11.5

-- Benoit (id=30) - 11ème avec 16.5 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(30, 2014, 1, 1, 9),       -- N64: 1/3
(30, 2014, 2, 1, 9),       -- GC: 1/3
(30, 2014, 4, 5.5, 8.5);  -- Wii: 8.5/11.5


-- ========================================
-- TITRES ÉDITION 2014
-- ========================================
-- Aurélien ***** : 5 titres
-- Bao * : 1 titre
-- Sro *** : 3 titres

INSERT INTO titres (participant_id, annee, nombre_titres) VALUES
(1, 2014, 5),   -- Aurélien: 5 titres
(4, 2014, 1),   -- Bao: 1 titre
(2, 2014, 3);   -- Sro: 3 titres


-- ========================================
-- VÉRIFICATIONS
-- ========================================

SELECT 
    p.nom,
    SUM(perf.score_obtenu) as total_points,
    COUNT(DISTINCT perf.console_id) as nb_consoles
FROM participants p
JOIN performances perf ON p.id = perf.participant_id
WHERE perf.annee = 2014
GROUP BY p.id, p.nom
ORDER BY total_points DESC;

SELECT 
    p.nom,
    t.nombre_titres
FROM participants p
JOIN titres t ON p.id = t.participant_id
WHERE t.annee = 2014
ORDER BY t.nombre_titres DESC;

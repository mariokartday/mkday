USE mk;

-- ========================================
-- PERFORMANCES ÉDITION 2017
-- ========================================
-- Consoles utilisées : N64 (id=1), GC (id=2), Wii (id=4)
-- Pas de DS (id=3) cette année !

-- Aurélien (id=1) - 1er avec 21 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(1, 2017, 1, 7.5, 7.5),  -- N64: 7.5/7.5
(1, 2017, 2, 6.5, 7.5),  -- GC: 6.5/7.5
(1, 2017, 4, 7, 8);      -- Wii: 7/8

-- Sro (id=2) - 2ème avec 18.5 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(2, 2017, 1, 5, 8),      -- N64: 5/8
(2, 2017, 2, 7, 8),      -- GC: 7/8
(2, 2017, 4, 6.5, 7.5);  -- Wii: 6.5/7.5

-- Bao (id=4) - 3ème avec 16.5 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(4, 2017, 1, 4, 8),      -- N64: 4/8
(4, 2017, 2, 6, 8),      -- GC: 6/8
(4, 2017, 4, 6.5, 8.5);  -- Wii: 6.5/8.5

-- Aubin (id=31) - 4ème avec 15 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(31, 2017, 1, 3, 8),     -- N64: 3/8
(31, 2017, 2, 6, 8),     -- GC: 6/8
(31, 2017, 4, 6, 8);     -- Wii: 6/8

-- Ludo (id=8) - 5ème avec 13.5 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(8, 2017, 1, 7, 8),      -- N64: 7/8
(8, 2017, 2, 4, 8),      -- GC: 4/8
(8, 2017, 4, 2.5, 7.5);  -- Wii: 2.5/7.5

-- Scal (id=3) - 6ème avec 13.5 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(3, 2017, 1, 6, 8),      -- N64: 6/8
(3, 2017, 2, 4, 8),      -- GC: 4/8
(3, 2017, 4, 3.5, 7.5);  -- Wii: 3.5/7.5

-- Courtot (id=6) - 7ème avec 13 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(6, 2017, 1, 2, 8),      -- N64: 2/8
(6, 2017, 2, 5, 8),      -- GC: 5/8
(6, 2017, 4, 4, 8);      -- Wii: 4/8

-- Carlino (id=7) - 8ème avec 11.5 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(7, 2017, 1, 5, 8),      -- N64: 5/8
(7, 2017, 2, 3, 8),      -- GC: 3/8
(7, 2017, 4, 3.5, 8.5);  -- Wii: 3.5/8.5

-- Johnny (id=14) - 9ème avec 10 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(14, 2017, 1, 5, 9),     -- N64: 5/9
(14, 2017, 2, 3, 9),     -- GC: 3/9
(14, 2017, 4, 2, 9);     -- Wii: 2/9

-- Hamdoune (id=16) - 10ème avec 2.5 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(16, 2017, 1, 0.5, 8.5),  -- N64: 0.5/8.5
(16, 2017, 2, 0.5, 8.5),  -- GC: 0.5/8.5
(16, 2017, 4, 1.5, 8.5);  -- Wii: 1.5/8.5

-- ========================================
-- TITRES ÉDITION 2017
-- ========================================

-- Les * représentent les titres AVANT l'édition 2017
-- Aurélien ******* : 7 titres
-- Sro *** : 3 titres
-- Bao * : 1 titre
-- Ludo * : 1 titre

INSERT INTO titres (participant_id, annee, nombre_titres) VALUES
(1, 2017, 7),   -- Aurélien: 7 titres
(2, 2017, 3),   -- Sro: 3 titres
(4, 2017, 1),   -- Bao: 1 titre
(8, 2017, 1);   -- Ludo: 1 titre

-- ========================================
-- VÉRIFICATIONS
-- ========================================

SELECT 
    p.nom,
    SUM(perf.score_obtenu) as total_points,
    COUNT(DISTINCT perf.console_id) as nb_consoles
FROM participants p
JOIN performances perf ON p.id = perf.participant_id
WHERE perf.annee = 2017
GROUP BY p.id, p.nom
ORDER BY total_points DESC;

SELECT 
    p.nom,
    t.nombre_titres
FROM participants p
JOIN titres t ON p.id = t.participant_id
WHERE t.annee = 2017
ORDER BY t.nombre_titres DESC;

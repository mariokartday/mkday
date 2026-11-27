USE mk;

-- ========================================
-- PERFORMANCES ÉDITION 2015
-- ========================================
-- Consoles utilisées : N64 (id=1), GC (id=2), Wii (id=4)

-- Ludo (id=8) - 1er avec 22.5 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(8, 2015, 1, 8, 9),      -- N64: 8/9
(8, 2015, 2, 7, 8),      -- GC: 7/8
(8, 2015, 4, 7.5, 8.5);  -- Wii: 7.5/8.5

-- La Touz (id=5) - 2ème avec 19 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(5, 2015, 1, 8.5, 8.5),  -- N64: 8.5/8.5
(5, 2015, 2, 4.5, 8.5),  -- GC: 4.5/8.5
(5, 2015, 4, 6, 8);      -- Wii: 6/8

-- Clément (id=11) - 3ème avec 16 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(11, 2015, 1, 5, 8),     -- N64: 5/8
(11, 2015, 2, 4, 8),     -- GC: 4/8
(11, 2015, 4, 7, 8);     -- Wii: 7/8

-- Bao (id=4) - 4ème avec 15 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(4, 2015, 1, 5.5, 8.5),  -- N64: 5.5/8.5
(4, 2015, 2, 8, 8),      -- GC: 8/8
(4, 2015, 4, 1.5, 8.5);  -- Wii: 1.5/8.5

-- Sro (id=2) - 5ème avec 14.5 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(2, 2015, 1, 1, 9),      -- N64: 1/9
(2, 2015, 2, 7.5, 8.5),   -- GC: 7.5/8.5
(2, 2015, 4, 6, 8);      -- Wii: 6/8

-- Aurélien (id=1) - 6ème avec 13 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(1, 2015, 1, 5, 8),      -- N64: 5/8
(1, 2015, 2, 6, 8),      -- GC: 6/8
(1, 2015, 4, 2, 8);      -- Wii: 2/8

-- Scal (id=3) - 7ème avec 12 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(3, 2015, 1, 3.5, 8.5),  -- N64: 3.5/8.5
(3, 2015, 2, 3.5, 8.5),  -- GC: 3.5/8.5
(3, 2015, 4, 5, 8);      -- Wii: 5/8

-- Courtot (id=6) - 8ème avec 11 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(6, 2015, 1, 3, 8),      -- N64: 3/8
(6, 2015, 2, 2, 8),      -- GC: 2/8
(6, 2015, 4, 6, 8);      -- Wii: 6/8

-- Carlino (id=7) - 9ème avec 8 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(7, 2015, 1, 3.5, 8.5),  -- N64: 3.5/8.5
(7, 2015, 2, 1.5, 7.5),   -- GC: 1.5/7.5
(7, 2015, 4, 3, 8);      -- Wii: 3/8

-- Hamdoune (id=16) - 10ème avec 5 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(16, 2015, 1, 2, 7),     -- N64: 2/7
(16, 2015, 2, 1.5, 7.5),  -- GC: 1.5/7.5
(16, 2015, 4, 1, 8);      -- Wii: 1/8


-- ========================================
-- TITRES ÉDITION 2015
-- ========================================

-- Ludo * : 1 titre
-- La Touz *** : 3 titres
-- Bao * : 1 titre

INSERT INTO titres (participant_id, annee, nombre_titres) VALUES
(1, 2015, 6),   -- Aurélien: 6 titres
(2, 2015, 3),   -- Sro: 3 titres
(4, 2015, 1);   -- Bao: 1 titre


-- ========================================
-- VÉRIFICATIONS
-- ========================================

SELECT 
    p.nom,
    SUM(perf.score_obtenu) as total_points,
    COUNT(DISTINCT perf.console_id) as nb_consoles
FROM participants p
JOIN performances perf ON p.id = perf.participant_id
WHERE perf.annee = 2015
GROUP BY p.id, p.nom
ORDER BY total_points DESC;

SELECT 
    p.nom,
    t.nombre_titres
FROM participants p
JOIN titres t ON p.id = t.participant_id
WHERE t.annee = 2015
ORDER BY t.nombre_titres DESC;

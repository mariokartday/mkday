USE mk;

-- ========================================
-- PERFORMANCES ÉDITION 2012
-- ========================================
-- Consoles utilisées : Wii (id=4), GC (id=2), N64 (id=1)

-- Aurélien (id=1) - 1er avec 26 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(1, 2012, 4, 3, 3),    -- Wii: 3/3
(1, 2012, 2, 10, 12),  -- GC: 10/12
(1, 2012, 1, 13, 15);  -- N64: 13/15

-- Bao (id=4) - 2ème avec 22 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(4, 2012, 4, 4, 9),    -- Wii: 4/9
(4, 2012, 2, 18, 21),  -- GC: 18/21
(4, 2012, 1, NULL, NULL); -- N64: 0/0 NA

-- Ludo (id=8) - 3ème avec 18 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(8, 2012, 4, 3, 6),    -- Wii: 3/6
(8, 2012, 2, 5, 9),    -- GC: 5/9
(8, 2012, 1, 10, 12);  -- N64: 10/12

-- Courtot (id=6) - 4ème avec 16 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(6, 2012, 4, 11, 12),  -- Wii: 11/12
(6, 2012, 2, 2, 9),    -- GC: 2/9
(6, 2012, 1, 3, 9);    -- N64: 3/9

-- Alex (id=28) - 5ème avec 16 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(28, 2012, 4, 11, 12), -- Wii: 11/12
(28, 2012, 2, 0, 6),   -- GC: 0/6
(28, 2012, 1, 5, 12);  -- N64: 5/12

-- Sro (id=2) - 6ème avec 15 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(2, 2012, 4, 2, 6),    -- Wii: 2/6
(2, 2012, 2, 6, 6),    -- GC: 6/6
(2, 2012, 1, 7, 18);   -- N64: 7/18

-- Wanack (id=18) - 7ème avec 15 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(18, 2012, 4, 5, 6),   -- Wii: 5/6
(18, 2012, 2, 4, 12),  -- GC: 4/12
(18, 2012, 1, 6, 12);  -- N64: 6/12

-- Carlino (id=7) - 8ème avec 13 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(7, 2012, 4, 10, 12),  -- Wii: 10/12
(7, 2012, 2, 0, 9),    -- GC: 0/9
(7, 2012, 1, 3, 3);    -- N64: 3/3

-- La Touz (id=5) - 9ème avec 12 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(5, 2012, 4, 3, 15),   -- Wii: 3/15
(5, 2012, 2, 6, 12),   -- GC: 6/12
(5, 2012, 1, 3, 3);    -- N64: 3/3

-- Scal (id=3) - 10ème avec 11 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(3, 2012, 4, 1, 6),    -- Wii: 1/6
(3, 2012, 2, 8, 12),   -- GC: 8/12
(3, 2012, 1, 2, 12);   -- N64: 2/12

-- La Cave (id=10) - 11ème avec 10 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(10, 2012, 4, 5, 15),  -- Wii: 5/15
(10, 2012, 2, 1, 3),   -- GC: 1/3
(10, 2012, 1, 4, 12);  -- N64: 4/12

-- Alej (id=15) - 12ème avec 6 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(15, 2012, 4, 2, 12),  -- Wii: 2/12
(15, 2012, 2, 0, 6),   -- GC: 0/6
(15, 2012, 1, 4, 12);  -- N64: 4/12


-- ========================================
-- TITRES ÉDITION 2012
-- ========================================
-- Aurélien *** : 3 titres
-- Bao * : 1 titre
-- Sro *** : 3 titres

INSERT INTO titres (participant_id, annee, nombre_titres) VALUES
(1, 2012, 3),   -- Aurélien: 3 titres
(4, 2012, 1),   -- Bao: 1 titre
(2, 2012, 3);   -- Sro: 3 titres


-- ========================================
-- VÉRIFICATIONS
-- ========================================

SELECT 
    p.nom,
    SUM(perf.score_obtenu) as total_points,
    COUNT(DISTINCT perf.console_id) as nb_consoles
FROM participants p
JOIN performances perf ON p.id = perf.participant_id
WHERE perf.annee = 2012
GROUP BY p.id, p.nom
ORDER BY total_points DESC;

SELECT 
    p.nom,
    t.nombre_titres
FROM participants p
JOIN titres t ON p.id = t.participant_id
WHERE t.annee = 2012
ORDER BY t.nombre_titres DESC;

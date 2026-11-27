USE mk;

-- ========================================
-- PERFORMANCES ÉDITION 2013
-- ========================================
-- Consoles utilisées : Wii (id=4), GC (id=2), N64 (id=1)

-- Aurélien (id=1) - 1er avec 14 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(1, 2013, 4, 4, 6),   -- Wii: 4/6
(1, 2013, 2, 5, 6),   -- GC: 5/6
(1, 2013, 1, 5, 6);   -- N64: 5/6

-- La Touz (id=5) - 2ème avec 13 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(5, 2013, 4, 3, 6),   -- Wii: 3/6
(5, 2013, 2, 5, 6),   -- GC: 5/6
(5, 2013, 1, 5, 6);   -- N64: 5/6

-- Ludo (id=8) - 3ème avec 11 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(8, 2013, 4, 4, 6),   -- Wii: 4/6
(8, 2013, 2, 2, 6),   -- GC: 2/6
(8, 2013, 1, 5, 6);   -- N64: 5/6

-- Sro (id=2) - 4ème avec 10 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(2, 2013, 4, 3, 6),   -- Wii: 3/6
(2, 2013, 2, 6, 6),   -- GC: 6/6
(2, 2013, 1, 1, 6);   -- N64: 1/6

-- Courtot (id=6) - 5ème avec 9 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(6, 2013, 4, 6, 6),   -- Wii: 6/6
(6, 2013, 2, 2, 6),   -- GC: 2/6
(6, 2013, 1, 1, 6);   -- N64: 1/6

-- La Cave (id=10) - 6ème avec 8 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(10, 2013, 4, 4, 6),  -- Wii: 4/6
(10, 2013, 2, 1, 6),  -- GC: 1/6
(10, 2013, 1, 3, 6);  -- N64: 3/6

-- Bao (id=4) - 7ème avec 7 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(4, 2013, 4, 0, 6),   -- Wii: 0/6
(4, 2013, 2, 3, 6),   -- GC: 3/6
(4, 2013, 1, 4, 6);   -- N64: 4/6

-- Johnny (id=14) - 8ème avec 5 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(14, 2013, 4, 1, 6),  -- Wii: 1/6
(14, 2013, 2, 1, 6),  -- GC: 1/6
(14, 2013, 1, 3, 6);  -- N64: 3/6

-- Alej (id=15) - 9ème avec 4 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(15, 2013, 4, 2, 6),  -- Wii: 2/6
(15, 2013, 2, 2, 6),  -- GC: 2/6
(15, 2013, 1, 0, 6);  -- N64: 0/6


-- ========================================
-- TITRES ÉDITION 2013
-- ========================================
-- Aurélien **** : 4 titres
-- Sro *** : 3 titres
-- Bao * : 1 titre

INSERT INTO titres (participant_id, annee, nombre_titres) VALUES
(1, 2013, 4),   -- Aurélien: 4 titres
(2, 2013, 3),   -- Sro: 3 titres
(4, 2013, 1);   -- Bao: 1 titre


-- ========================================
-- VÉRIFICATIONS
-- ========================================

SELECT 
    p.nom,
    SUM(perf.score_obtenu) as total_points,
    COUNT(DISTINCT perf.console_id) as nb_consoles
FROM participants p
JOIN performances perf ON p.id = perf.participant_id
WHERE perf.annee = 2013
GROUP BY p.id, p.nom
ORDER BY total_points DESC;

SELECT 
    p.nom,
    t.nombre_titres
FROM participants p
JOIN titres t ON p.id = t.participant_id
WHERE t.annee = 2013
ORDER BY t.nombre_titres DESC;

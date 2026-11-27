USE mk;

-- ========================================
-- PERFORMANCES ÉDITION 2019
-- ========================================
-- Consoles utilisées : N64 (id=1), GC (id=2), Wii (id=4)
-- Pas de DS (id=3) cette année !

-- Scal (id=3) - 1er avec 12 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(3, 2019, 1, 4, 6),  -- N64: 4/6
(3, 2019, 2, 6, 6),  -- GC: 6/6
(3, 2019, 4, 2, 6);  -- Wii: 2/6

-- Bao (id=4) - 2ème avec 12 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(4, 2019, 1, 5, 6),  -- N64: 5/6
(4, 2019, 2, 5, 6),  -- GC: 5/6
(4, 2019, 4, 2, 6);  -- Wii: 2/6

-- Ludo (id=8) - 3ème avec 12 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(8, 2019, 1, 5, 6),  -- N64: 5/6
(8, 2019, 2, 3, 6),  -- GC: 3/6
(8, 2019, 4, 4, 6);  -- Wii: 4/6

-- Aurélien (id=1) - 4ème avec 11 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(1, 2019, 1, 5, 6),  -- N64: 5/6
(1, 2019, 2, 2, 6),  -- GC: 2/6
(1, 2019, 4, 4, 6);  -- Wii: 4/6

-- La Touz (id=5) - 5ème avec 11 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(5, 2019, 1, 4, 6),  -- N64: 4/6
(5, 2019, 2, 4, 6),  -- GC: 4/6
(5, 2019, 4, 3, 6);  -- Wii: 3/6

-- Wanack (id=18) - 6ème avec 8 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(18, 2019, 1, 1, 6),  -- N64: 1/6
(18, 2019, 2, 4, 6),  -- GC: 4/6
(18, 2019, 4, 3, 6);  -- Wii: 3/6

-- Carlino (id=7) - 7ème avec 7 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(7, 2019, 1, 3, 6),  -- N64: 3/6
(7, 2019, 2, 2, 6),  -- GC: 2/6
(7, 2019, 4, 2, 6);  -- Wii: 2/6

-- Courtot (id=6) - 8ème avec 5 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(6, 2019, 1, 0, 6),  -- N64: 0/6
(6, 2019, 2, 0, 6),  -- GC: 0/6
(6, 2019, 4, 5, 6);  -- Wii: 5/6

-- Yvan (id=32) - 9ème avec 3 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(32, 2019, 1, 2, 6),  -- N64: 2/6
(32, 2019, 2, 1, 6),  -- GC: 1/6
(32, 2019, 4, 0, 6);  -- Wii: 0/6

-- ========================================
-- TITRES ÉDITION 2019
-- ========================================

-- Les * représentent les titres AVANT l'édition 2019
-- Scal : 0 titre
-- Bao * : 1 titre
-- Ludo * : 1 titre
-- Aurélien ********* : 9 titres

INSERT INTO titres (participant_id, annee, nombre_titres) VALUES
(4, 2019, 1),   -- Bao: 1 titre
(8, 2019, 1),   -- Ludo: 1 titre
(1, 2019, 9);   -- Aurélien: 9 titres

-- ========================================
-- VÉRIFICATIONS
-- ========================================

SELECT 
    p.nom,
    SUM(perf.score_obtenu) as total_points,
    COUNT(DISTINCT perf.console_id) as nb_consoles
FROM participants p
JOIN performances perf ON p.id = perf.participant_id
WHERE perf.annee = 2019
GROUP BY p.id, p.nom
ORDER BY total_points DESC;

SELECT 
    p.nom,
    t.nombre_titres
FROM participants p
JOIN titres t ON p.id = t.participant_id
WHERE t.annee = 2019
ORDER BY t.nombre_titres DESC;

USE mk;

-- ========================================
-- PERFORMANCES ÉDITION 2018
-- ========================================
-- Consoles utilisées : N64 (id=1), GC (id=2), Wii (id=4)
-- Pas de DS (id=3) cette année !

-- Aurélien (id=1) - 1er avec 14 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(1, 2018, 1, 5, 6),  -- N64: 5/6 (83%)
(1, 2018, 2, 4, 6),  -- GC: 4/6 (67%)
(1, 2018, 4, 5, 6);  -- Wii: 5/6 (83%)

-- Ludo (id=8) - 2ème avec 11 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(8, 2018, 1, 3, 6),  -- N64: 3/6 (50%)
(8, 2018, 2, 3, 6),  -- GC: 3/6 (50%)
(8, 2018, 4, 5, 6);  -- Wii: 5/6 (83%)

-- La Touz (id=5) - 3ème avec 10 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(5, 2018, 1, 6, 6),  -- N64: 6/6 (100%)
(5, 2018, 2, 4, 6),  -- GC: 4/6 (67%)
(5, 2018, 4, 0, 6);  -- Wii: 0/6 (0%)

-- Scal (id=3) - 4ème avec 10 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(3, 2018, 1, 1, 6),  -- N64: 1/6 (17%)
(3, 2018, 2, 6, 6),  -- GC: 6/6 (100%)
(3, 2018, 4, 3, 6);  -- Wii: 3/6 (50%)

-- Bao (id=4) - 5ème avec 10 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(4, 2018, 1, 3, 6),  -- N64: 3/6 (50%)
(4, 2018, 2, 5, 6),  -- GC: 5/6 (83%)
(4, 2018, 4, 2, 6);  -- Wii: 2/6 (33%)

-- Carlino (id=7) - 6ème avec 8 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(7, 2018, 1, 5, 6),  -- N64: 5/6 (83%)
(7, 2018, 2, 0, 6),  -- GC: 0/6 (0%)
(7, 2018, 4, 3, 6);  -- Wii: 3/6 (50%)

-- Sro (id=2) - 7ème avec 8 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(2, 2018, 1, 1, 6),  -- N64: 1/6 (17%)
(2, 2018, 2, 3, 6),  -- GC: 3/6 (50%)
(2, 2018, 4, 4, 6);  -- Wii: 4/6 (67%)

-- Courtot (id=6) - 8ème avec 7 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(6, 2018, 1, 0, 6),  -- N64: 0/6 (0%)
(6, 2018, 2, 1, 6),  -- GC: 1/6 (17%)
(6, 2018, 4, 6, 6);  -- Wii: 6/6 (100%)

-- Johnny (id=14) - 9ème avec 3 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(14, 2018, 1, 0, 6),  -- N64: 0/6 (0%)
(14, 2018, 2, 2, 6),  -- GC: 2/6 (33%)
(14, 2018, 4, 1, 6);  -- Wii: 1/6 (17%)

-- ========================================
-- TITRES ÉDITION 2018
-- ========================================

-- Les * représentent les titres AVANT l'édition 2018
-- Aurélien ******** : 8 titres
-- Ludo * : 1 titre
-- Bao * : 1 titre
-- Sro *** : 3 titres

INSERT INTO titres (participant_id, annee, nombre_titres) VALUES
(1, 2018, 8),   -- Aurélien: 8 titres
(8, 2018, 1),   -- Ludo: 1 titre
(4, 2018, 1),   -- Bao: 1 titre
(2, 2018, 3);   -- Sro: 3 titres

-- ========================================
-- VÉRIFICATIONS
-- ========================================

SELECT 
    p.nom,
    SUM(perf.score_obtenu) as total_points,
    COUNT(DISTINCT perf.console_id) as nb_consoles
FROM participants p
JOIN performances perf ON p.id = perf.participant_id
WHERE perf.annee = 2018
GROUP BY p.id, p.nom
ORDER BY total_points DESC;

SELECT 
    p.nom,
    t.nombre_titres
FROM participants p
JOIN titres t ON p.id = t.participant_id
WHERE t.annee = 2018
ORDER BY t.nombre_titres DESC;

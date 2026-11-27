USE mk;

-- ========================================
-- PERFORMANCES ÉDITION 2016
-- ========================================
-- Consoles utilisées : GC (id=2), Wii (id=4)

-- Aurélien (id=1) - 1er avec 19 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(1, 2016, 2, 9, 12),   -- GC: 9/12 (75%)
(1, 2016, 4, 10, 12);  -- Wii: 10/12 (83%)

-- La Touz (id=5) - 2ème avec 17 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(5, 2016, 2, 7, 12),   -- GC: 7/12 (58%)
(5, 2016, 4, 10, 12);  -- Wii: 10/12 (83%)

-- Scal (id=3) - 3ème avec 16 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(3, 2016, 2, 8, 12),   -- GC: 8/12 (67%)
(3, 2016, 4, 8, 12);   -- Wii: 8/12 (67%)

-- Sro (id=2) - 4ème avec 15 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(2, 2016, 2, 9, 12),   -- GC: 9/12 (75%)
(2, 2016, 4, 6, 12);   -- Wii: 6/12 (50%)

-- Bao (id=4) - 5ème avec 14 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(4, 2016, 2, 5, 12),   -- GC: 5/12 (42%)
(4, 2016, 4, 9, 12);   -- Wii: 9/12 (75%)

-- Ludo (id=8) - 6ème avec 11 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(8, 2016, 2, 5, 12),   -- GC: 5/12 (42%)
(8, 2016, 4, 6, 12);   -- Wii: 6/12 (50%)

-- Johnny (id=14) - 7ème avec 4 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(14, 2016, 2, 1, 12),  -- GC: 1/12 (8%)
(14, 2016, 4, 3, 12);  -- Wii: 3/12 (25%)

-- ========================================
-- TITRES ÉDITION 2016
-- ========================================
-- Aurélien ****** : 6 titres
-- Sro *** : 3 titres
-- Ludo * : 1 titre
-- Bao * : 1 titre

INSERT INTO titres (participant_id, annee, nombre_titres) VALUES
(1, 2016, 6),   -- Aurélien: 6 titres
(2, 2016, 3),   -- Sro: 3 titres
(4, 2016, 1),   -- Bao: 1 titre
(8, 2016, 1);   -- Ludo: 1 titre

-- ========================================
-- VÉRIFICATIONS
-- ========================================

SELECT 
    p.nom,
    SUM(perf.score_obtenu) as total_points,
    COUNT(DISTINCT perf.console_id) as nb_consoles
FROM participants p
JOIN performances perf ON p.id = perf.participant_id
WHERE perf.annee = 2016
GROUP BY p.id, p.nom
ORDER BY total_points DESC;

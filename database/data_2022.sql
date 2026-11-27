USE mk;

-- ========================================
-- PERFORMANCES ÉDITION 2022
-- ========================================
-- Consoles utilisées : N64 (id=1), GC (id=2), Wii (id=4)
-- Pas de DS (id=3) cette année !

-- Bao (id=4) - 1er avec 13 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(4, 2022, 1, 5, 6),  -- N64: 4/6
(4, 2022, 2, 5, 6),  -- GC: 5/6
(4, 2022, 4, 3, 6);  -- Wii: 3/6

-- Sro (id=2) - 2ème avec 13 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(2, 2022, 1, 3, 6),  -- N64: 3/6
(2, 2022, 2, 5, 6),  -- GC: 5/6
(2, 2022, 4, 5, 6);  -- Wii: 5/6

-- Aurélien (id=1) - 3ème avec 12 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(1, 2022, 1, 4, 6),  -- N64: 4/6
(1, 2022, 2, 5, 6),  -- GC: 5/6
(1, 2022, 4, 3, 6);  -- Wii: 3/6

-- Ludo (id=8) - 4ème avec 10 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(8, 2022, 1, 6, 6),  -- N64: 6/6
(8, 2022, 2, 1, 6),  -- GC: 1/6
(8, 2022, 4, 3, 6);  -- Wii: 3/6

-- La Touz (id=5) - 5ème avec 10 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(5, 2022, 1, 4, 6),  -- N64: 4/6
(5, 2022, 2, 5, 6),  -- GC: 5/6
(5, 2022, 4, 1, 6);  -- Wii: 1/6

-- Scal (id=3) - 6ème avec 10 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(3, 2022, 1, 1, 6),  -- N64: 1/6
(3, 2022, 2, 4, 6),  -- GC: 4/6
(3, 2022, 4, 5, 6);  -- Wii: 5/6

-- Courtot (id=6) - 7ème avec 6 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(6, 2022, 1, 1, 6),  -- N64: 1/6
(6, 2022, 2, 1, 6),  -- GC: 1/6
(6, 2022, 4, 4, 6);  -- Wii: 4/6

-- Carlino (id=7) - 8ème avec 4 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(7, 2022, 1, 2, 6),  -- N64: 2/6
(7, 2022, 2, 0, 6),  -- GC: 0/6
(7, 2022, 4, 2, 6);  -- Wii: 2/6

-- Johnny (id=14) - 9ème avec 3 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(14, 2022, 1, 1, 6),  -- N64: 1/6
(14, 2022, 2, 1, 6),  -- GC: 1/6
(14, 2022, 4, 1, 6);  -- Wii: 1/6

-- ========================================
-- TITRES ÉDITION 2022
-- ========================================

-- Les * représentent les titres AVANT l'édition 2022
-- Bao *: 1 titre
-- Sro ***: 3 titres
-- Aurélien **********: 9 titres
-- Ludo *: 1 titre

INSERT INTO titres (participant_id, annee, nombre_titres) VALUES
(4, 2022, 1),   -- Bao: 1 titre
(2, 2022, 3),   -- Sro: 3 titres
(1, 2022, 9),   -- Aurélien: 9 titres
(8, 2022, 1);   -- Ludo: 1 titre

-- ========================================
-- VÉRIFICATIONS
-- ========================================

SELECT 
    p.nom,
    SUM(perf.score_obtenu) as total_points,
    COUNT(DISTINCT perf.console_id) as nb_consoles
FROM participants p
JOIN performances perf ON p.id = perf.participant_id
WHERE perf.annee = 2022
GROUP BY p.id, p.nom
ORDER BY total_points DESC;

SELECT 
    p.nom,
    t.nombre_titres
FROM participants p
JOIN titres t ON p.id = t.participant_id
WHERE t.annee = 2022
ORDER BY t.nombre_titres DESC;

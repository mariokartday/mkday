USE mk;

-- ========================================
-- PERFORMANCES ÉDITION 2024
-- ========================================

-- Scal (id=3) - 1er avec 13 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(3, 2024, 1, 2, 2),  -- N64: 2/2
(3, 2024, 2, 4, 4),  -- GC: 4/4
(3, 2024, 3, 4, 6),  -- DS: 4/6
(3, 2024, 4, 3, 6);  -- Wii: 3/6

-- Clément (id=11) - 2ème avec 12 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(11, 2024, 1, 2, 4),  -- N64: 2/4
(11, 2024, 2, 2, 4),  -- GC: 2/4
(11, 2024, 3, 2, 4),  -- DS: 2/4
(11, 2024, 4, 6, 6);  -- Wii: 6/6

-- Sro (id=2) - 3ème avec 11 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(2, 2024, 1, 3, 6),  -- N64: 3/6
(2, 2024, 2, 4, 4),  -- GC: 1/1
(2, 2024, 3, 2, 6),  -- DS: 2/6
(2, 2024, 4, 2, 2);  -- Wii: 2/2

-- La Touz (id=5) - 4ème avec 10 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(5, 2024, 1, 5, 6),  -- N64: 5/6
(5, 2024, 2, 2, 2),  -- GC: 2/2
(5, 2024, 3, 2, 4),  -- DS: 2/4
(5, 2024, 4, 1, 6);  -- Wii: 1/6

-- Bao (id=4) - 5ème avec 10 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(4, 2024, 1, 3, 4),  -- N64: 3/4
(4, 2024, 2, 3, 6),  -- GC: 3/6
(4, 2024, 3, 3, 4),  -- DS: 3/4
(4, 2024, 4, 1, 4);  -- Wii: 1/4

-- Ludo (id=8) - 6ème avec 8 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(8, 2024, 1, 3, 4),  -- N64: 3/4
(8, 2024, 2, 2, 6),  -- GC: 2/6
(8, 2024, 3, 2, 4),  -- DS: 2/4
(8, 2024, 4, 1, 4);  -- Wii: 1/4

-- Courtot (id=6) - 7ème avec 8 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(6, 2024, 1, 1, 6),  -- N64: 1/6
(6, 2024, 2, 2, 6),  -- GC: 2/6
(6, 2024, 3, 3, 4),  -- DS: 3/4
(6, 2024, 4, 2, 2);  -- Wii: 2/2

-- Aurélien (id=1) - 8ème avec 8 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(1, 2024, 1, 2, 4),  -- N64: 2/4
(1, 2024, 2, 2, 6),  -- GC: 2/6
(1, 2024, 3, 2, 4),  -- DS: 2/4
(1, 2024, 4, 2, 4);  -- Wii: 2/4

-- Heddy (id=19) - 9ème avec 1 point
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(19, 2024, 1, 0, 6),  -- N64: 0/6
(19, 2024, 2, 0, 4),  -- GC: 0/4
(19, 2024, 3, 1, 6),  -- DS: 1/6
(19, 2024, 4, 0, 2);  -- Wii: 0/2

-- ========================================
-- TITRES ÉDITION 2024
-- ========================================

INSERT INTO titres (participant_id, annee, nombre_titres) VALUES
(3, 2024, 1),   -- Scal: 1 titre
(11, 2024, 1),  -- Clément: 1 titre
(2, 2024, 3),   -- Sro: 3 titres
(4, 2024, 3),   -- Bao: 3 titres
(8, 2024, 1),   -- Ludo: 1 titre
(1, 2024, 9);   -- Aurélien: 9 titres

-- ========================================
-- VÉRIFICATIONS
-- ========================================

-- Vérifier les performances
SELECT 
    p.nom,
    SUM(perf.score_obtenu) as total_points,
    COUNT(DISTINCT perf.console_id) as nb_consoles
FROM participants p
JOIN performances perf ON p.id = perf.participant_id
WHERE perf.annee = 2024
GROUP BY p.id, p.nom
ORDER BY total_points DESC;

-- Vérifier les titres
SELECT 
    p.nom,
    t.nombre_titres
FROM participants p
JOIN titres t ON p.id = t.participant_id
WHERE t.annee = 2024
ORDER BY t.nombre_titres DESC;

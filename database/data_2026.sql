USE mk;

-- ========================================
-- INSERTION DES PARTICIPATIONS
-- ========================================

INSERT INTO participations (participant_id, annee, rang) VALUES
(1, 2026, 1), -- Aurélien (id=1)
(2, 2026, 2), -- Sro (id=2)
(3, 2026, 9),-- Scal (id=3)
(4, 2026, 8);-- Bao (id=4)

-- ========================================
-- PERFORMANCES ÉDITION 2026
-- ========================================

-- Clément (id=11) - 1er avec 27 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(11, 2026, 1, 5, 9),   -- N64: 5/9
(11, 2026, 2, 11, 12), -- GC: 11/12
(11, 2026, 3, 5, 6),   -- DS: 5/6
(11, 2026, 4, 6, 6);   -- Wii: 6/6

-- Sro (id=2) - 2ème avec 25 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(2, 2026, 1, 3, 6),    -- N64: 3/6
(2, 2026, 2, 7, 9),    -- GC: 7/9
(2, 2026, 3, 6, 6),    -- DS: 6/6
(2, 2026, 4, 9, 12);   -- Wii: 9/12

-- La Touz (id=5) - 3ème avec 25 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(5, 2026, 1, 9, 9),    -- N64: 9/9
(5, 2026, 2, 6, 6),    -- GC: 6/6
(5, 2026, 3, 6, 9),    -- DS: 6/9
(5, 2026, 4, 4, 9);    -- Wii: 4/9

-- Courtot (id=6) - 4ème avec 19 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(6, 2026, 1, 0, 6),    -- N64: 0/6
(6, 2026, 2, 1, 6),    -- GC: 1/6
(6, 2026, 3, 10, 12),  -- DS: 10/12
(6, 2026, 4, 8, 9);    -- Wii: 8/9

-- Carlino (id=7) - 5ème avec 19 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(7, 2026, 1, 9, 12),   -- N64: 9/12
(7, 2026, 2, 1, 6),    -- GC: 1/6
(7, 2026, 3, 4, 6),    -- DS: 4/6
(7, 2026, 4, 5, 9);    -- Wii: 5/9

-- Aurélien (id=1) - 6ème avec 19 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(1, 2026, 1, 5, 9),    -- N64: 5/9
(1, 2026, 2, 8, 12),   -- GC: 8/12
(1, 2026, 3, 3, 6),    -- DS: 3/6
(1, 2026, 4, 3, 6);    -- Wii: 3/6

-- Ludo (id=8) - 7ème avec 17 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(8, 2026, 1, 6, 9),    -- N64: 6/9
(8, 2026, 2, 3, 9),    -- GC: 3/9
(8, 2026, 3, 3, 9),    -- DS: 3/9
(8, 2026, 4, 5, 6);    -- Wii: 5/6

-- Bao (id=4) - 8ème avec 14 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(4, 2026, 1, 7, 9),    -- N64: 7/9
(4, 2026, 2, 3, 6),    -- GC: 3/6
(4, 2026, 3, 1, 6),    -- DS: 1/6
(4, 2026, 4, 3, 12);   -- Wii: 3/12

-- Scal (id=3) - 9ème avec 14 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(3, 2026, 1, 2, 6),    -- N64: 2/6
(3, 2026, 2, 5, 9),    -- GC: 5/9
(3, 2026, 3, 2, 9),    -- DS: 2/9
(3, 2026, 4, 5, 9);    -- Wii: 5/9

-- Vix (id=12) - 10ème avec 10 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(12, 2026, 1, 2, 9),   -- N64: 2/9
(12, 2026, 2, 1, 9),   -- GC: 1/9
(12, 2026, 3, 4, 6),   -- DS: 4/6
(12, 2026, 4, 3, 9);   -- Wii: 3/9

-- Mathieu (id=34) - 11ème avec 9 points
INSERT INTO performances (participant_id, annee, console_id, score_obtenu, score_total) VALUES
(34, 2026, 1, 0, 9),   -- N64: 0/9
(34, 2026, 2, 2, 6),   -- GC: 2/6
(34, 2026, 3, 4, 9),   -- DS: 4/9
(34, 2026, 4, 3, 9);   -- Wii: 3/9

-- ========================================
--  ÉDITION 2026
-- ========================================
INSERT INTO editions (annee, nombre_participants, lieu, date) VALUES
(2026, 12, 'Sro-Wattwiller','2027-01-02');

-- ========================================
-- TITRES ÉDITION 2026
-- ========================================


INSERT INTO titres (participant_id, annee, nombre_titres) VALUES
(11, 2026, 2),  -- Clément: 2 titre
(2, 2026, 3),   -- Sro: 3 titres
(3, 2026, 2),   -- Scal: 2 titres
(8, 2026, 1),   -- Ludo: 1 titre
(4, 2026, 3),   -- Bao: 3 titres
(1, 2026, 9);   -- Aurélien: 9 titres



-- ========================================
-- VÉRIFICATIONS
-- ========================================

SELECT 
    p.nom,
    SUM(perf.score_obtenu) as total_points,
    COUNT(DISTINCT perf.console_id) as nb_consoles
FROM participants p
JOIN performances perf ON p.id = perf.participant_id
WHERE perf.annee = 2026
GROUP BY p.id, p.nom
ORDER BY total_points DESC;

SELECT 
    p.nom,
    t.nombre_titres
FROM participants p
JOIN titres t ON p.id = t.participant_id
WHERE t.annee = 2026
ORDER BY t.nombre_titres DESC;

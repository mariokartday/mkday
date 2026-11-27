USE mk;

-- Insertion des participants
INSERT INTO participants (nom, photo) VALUES
('Aurélien', 'photoID/aurelien.png'),#1
('Sro', 'photoID/sro.png'),#2
('Scal', 'photoID/scal.png'),#3
('Bao', 'photoID/bao.png'),#4
('La Touz', 'photoID/latouz.png'),#5
('Courtot', 'photoID/courtot.png'),#6
('Carlino', 'photoID/carlino.png'),#7
('Ludo', 'photoID/ludo.png'),#8
('Janssen', 'photoID/janssen.png'),#9
('La Cave', 'photoID/lacave.png'),#10
('Clément', 'photoID/clement.png'),#11
('Vix', 'photoID/vix.png'),#12
('Weibel', 'photoID/weibel.png'),#13
('Johnny', 'photoID/johnny.png'),#14
('Alej', 'photoID/alej.png'),#15
('Hamdoune', 'photoID/hamdoune.png'),#16
('Adao', 'photoID/adao.png'),#17
('Wanack', 'photoID/wanack.png'),#18
('Heddy', 'photoID/heddy.png'),#19
('Goutte', 'photoID/goutte.png'),
('Jeremy', 'photoID/jeremy.png'),
('Gaspard', 'photoID/gaspard.png'),
('Fanny', 'photoID/fanny.png'),
('Le Gold', 'photoID/legold.png'),
('Stéphane', 'photoID/stephane.png'),
('Fab', 'photoID/fab.png'),
('Yann', 'photoID/yann.png'),
('Alex', 'photoID/alex.png'),
('Bimbos', 'photoID/bimbos.png'),
('Benoit', 'photoID/benoit.png'),
('Aubin', 'photoID/aubin.png'),
('Yvan', 'photoID/yvan.png'),
('Loïc', 'photoID/loic.png'),
('Mathieu', 'photoID/mathieu.png');

-- ========================================
-- INSERTION DES ÉDITIONS
-- ========================================

INSERT INTO editions (annee, nombre_participants, lieu, date) VALUES
(2003, 7, 'Sro-Mulhouse',NULL),
(2004, 8, 'Sro-Mulhouse',NULL),
(2005, 8, 'Sro-Mulhouse',NULL),
(2006, 8, 'Sro-Mulhouse',NULL),
(2007, 8, 'Sro-Mulhouse',NULL),
(2008, 7, 'Sro-Mulhouse',NULL),
(2009, 12, 'Sro-Mulhouse','2009-12-28'),
(2010, 10, 'Sro-Mulhouse','2010-12-28'),
(2011, 9, 'Sro-Mulhouse','2011-12-28'),
(2012, 12, 'Sro-Mulhouse','2012-12-29'),
(2013, 9, 'Sro-Mulhouse','2013-12-28'),
(2014, 11, 'Sro-Mulhouse','2014-12-28'),
(2015, 10, 'Sro-Mulhouse','2015-12-27'),
(2016, 7, 'Sro-Mulhouse','2016-12-28'),
(2017, 10, 'Sro-Mulhouse','2017-12-30'),
(2018, 9, 'Sro-Mulhouse','2018-12-29'),
(2019, 9, 'Sro-Mulhouse','2019-12-28'),
(2022, 9, 'Sro-Wittelsheim','2022-12-30'),
(2023, 13, 'Sro-Wittelsheim','2023-12-23'),
(2024, 9, 'Sro-Wattwiller','2024-12-28'),
(2025, 11, 'Sro-Wattwiller','2025-12-27');

-- ========================================
-- INSERTION DES PARTICIPATIONS
-- ========================================

-- Aurélien (id=1)
INSERT INTO participations (participant_id, annee, rang) VALUES
(1, 2003, 1),
(1, 2004, 1),
(1, 2005, 1),
(1, 2006, 3),
(1, 2007, 3),
(1, 2008, NULL),  -- ?
(1, 2009, 3),
(1, 2010, 2),
(1, 2011, 2),
(1, 2012, 1),
(1, 2013, 1),
(1, 2014, 1),
(1, 2015, 6),
(1, 2016, 1),
(1, 2017, 1),
(1, 2018, 1),
(1, 2019, 4),
(1, 2022, 3),
(1, 2023, 3),
(1, 2024, 8),
(1, 2025, 6);

-- Sro (id=2)
INSERT INTO participations (participant_id, annee, rang) VALUES
(2, 2003, 2),
(2, 2004, 2),
(2, 2005, 3),
(2, 2006, 2),
(2, 2007, 2),
(2, 2008, 2),
(2, 2009, 1),
(2, 2010, 1),
(2, 2011, 1),
(2, 2012, 6),
(2, 2013, 4),
(2, 2014, 5),
(2, 2015, 5),
(2, 2016, 4),
(2, 2017, 2),
(2, 2018, 7),
(2, 2022, 2),
(2, 2023, 8),
(2, 2024, 3),
(2, 2025, 2);

-- Scal (id=3)
INSERT INTO participations (participant_id, annee, rang) VALUES
(3, 2007, 7),
(3, 2008, NULL),  -- ?
(3, 2009, NULL),  -- >3
(3, 2010, 5),
(3, 2011, 3),
(3, 2012, 10),
(3, 2014, 9),
(3, 2015, 7),
(3, 2016, 3),
(3, 2017, 6),
(3, 2018, 4),
(3, 2019, 1),
(3, 2022, 6),
(3, 2023, 5),
(3, 2024, 1),
(3, 2025, 9);

-- Bao (id=4)
INSERT INTO participations (participant_id, annee, rang) VALUES
(4, 2008, 1),
(4, 2009, 2),
(4, 2011, 4),
(4, 2012, 2),
(4, 2013, 7),
(4, 2014, 3),
(4, 2015, 4),
(4, 2016, 5),
(4, 2017, 3),
(4, 2018, 5),
(4, 2019, 2),
(4, 2022, 1),
(4, 2023, 1),
(4, 2024, 5),
(4, 2025, 8);

-- La Touz (id=5)
INSERT INTO participations (participant_id, annee, rang) VALUES
(5, 2008, NULL),  -- ?
(5, 2009, NULL),  -- ?>3
(5, 2010, 3),
(5, 2011, 5),
(5, 2012, 9),
(5, 2013, 2),
(5, 2014, 4),
(5, 2015, 2),
(5, 2016, 2),
(5, 2018, 3),
(5, 2019, 5),
(5, 2022, 5),
(5, 2023, 6),
(5, 2024, 4),
(5, 2025, 3);

-- Courtot (id=6)
INSERT INTO participations (participant_id, annee, rang) VALUES
(6, 2009, 10),  -- 3eme en partant de la fin
(6, 2010, 10),
(6, 2011, 9),
(6, 2012, 4),
(6, 2013, 5),
(6, 2014, 7),
(6, 2015, 8),
(6, 2017, 7),
(6, 2018, 8),
(6, 2019, 8),
(6, 2022, 7),
(6, 2023, 4),
(6, 2024, 7),
(6, 2025, 4);

-- Carlino (id=7)
INSERT INTO participations (participant_id, annee, rang) VALUES
(7, 2006, 8),
(7, 2007, 6),
(7, 2008, NULL),  -- ?
(7, 2009, NULL),  -- >3
(7, 2010, 8),
(7, 2012, 8),
(7, 2015, 9),
(7, 2017, 8),
(7, 2018, 6),
(7, 2019, 7),
(7, 2022, 8),
(7, 2023, 9),
(7, 2025, 5);

-- Ludo (id=8)
INSERT INTO participations (participant_id, annee, rang) VALUES
(8, 2010, 6),
(8, 2012, 3),
(8, 2013, 3),
(8, 2014, 6),
(8, 2015, 1),
(8, 2016, 6),
(8, 2017, 5),
(8, 2018, 2),
(8, 2019, 3),
(8, 2022, 4),
(8, 2023, 6),
(8, 2024, 6),
(8, 2025, 7);

-- Janssen (id=9)
INSERT INTO participations (participant_id, annee, rang) VALUES
(9, 2003, 5),
(9, 2004, 3),
(9, 2005, 2),
(9, 2006, 4),
(9, 2007, 1),
(9, 2008, NULL),  -- ?
(9, 2009, NULL),  -- >3
(9, 2010, 4);

-- La Cave (id=10)
INSERT INTO participations (participant_id, annee, rang) VALUES
(10, 2004, 7),
(10, 2005, 6),
(10, 2006, 7),
(10, 2007, 5),
(10, 2011, 7),
(10, 2012, 11),
(10, 2013, 6);

-- Clément (id=11)
INSERT INTO participations (participant_id, annee, rang) VALUES
(11, 2005, 5),
(11, 2006, 1),
(11, 2014, 2),
(11, 2015, 3),
(11, 2023, 2),
(11, 2024, 2),
(11, 2025, 1);

-- Vix (id=12)
INSERT INTO participations (participant_id, annee, rang) VALUES
(12, 2003, 6),
(12, 2004, 8),
(12, 2005, 7),
(12, 2006, 5),
(12, 2023, 10),
(12, 2025, 10);

-- Weibel (id=13)
INSERT INTO participations (participant_id, annee, rang) VALUES
(13, 2003, 4),
(13, 2004, 5),
(13, 2005, 4),
(13, 2006, 6),
(13, 2007, 4),
(13, 2023, 11);

-- Johnny (id=14)
INSERT INTO participations (participant_id, annee, rang) VALUES
(14, 2013, 8),
(14, 2014, 10),
(14, 2016, 7),
(14, 2017, 9),
(14, 2018, 9),
(14, 2022, 9);

-- Alej (id=15)
INSERT INTO participations (participant_id, annee, rang) VALUES
(15, 2010, 9),
(15, 2011, 6),
(15, 2012, 12),
(15, 2013, 9);

-- Hamdoune (id=16)
INSERT INTO participations (participant_id, annee, rang) VALUES
(16, 2009, NULL),  -- >3
(16, 2015, 10),
(16, 2017, 10);

-- Adao (id=17)
INSERT INTO participations (participant_id, annee, rang) VALUES
(17, 2003, 3),
(17, 2004, 4);

-- Wanack (id=18)
INSERT INTO participations (participant_id, annee, rang) VALUES
(18, 2012, 7),
(18, 2019, 6);

-- Heddy (id=19)
INSERT INTO participations (participant_id, annee, rang) VALUES
(19, 2023, 13),
(19, 2024, 9);

-- Goutte (id=20)
INSERT INTO participations (participant_id, annee, rang) VALUES
(20, 2003, 7);

-- Jeremy (id=21)
INSERT INTO participations (participant_id, annee, rang) VALUES
(21, 2004, 6);

-- Gaspard (id=22)
INSERT INTO participations (participant_id, annee, rang) VALUES
(22, 2005, 8);

-- Fanny (id=23)
INSERT INTO participations (participant_id, annee, rang) VALUES
(23, 2007, 8);

-- Le Gold (id=24)
INSERT INTO participations (participant_id, annee, rang) VALUES
(24, 2009, 12);  -- dernier

-- Stéphane (id=25)
INSERT INTO participations (participant_id, annee, rang) VALUES
(25, 2009, NULL);  -- >3

-- Fab (id=26)
INSERT INTO participations (participant_id, annee, rang) VALUES
(26, 2010, 7);

-- Yann (id=27)
INSERT INTO participations (participant_id, annee, rang) VALUES
(27, 2011, 8);

-- Alex (id=28)
INSERT INTO participations (participant_id, annee, rang) VALUES
(28, 2012, 5);

-- Bimbos (id=29)
INSERT INTO participations (participant_id, annee, rang) VALUES
(29, 2014, 8);

-- Benoit (id=30)
INSERT INTO participations (participant_id, annee, rang) VALUES
(30, 2014, 11);

-- Aubin (id=31)
INSERT INTO participations (participant_id, annee, rang) VALUES
(31, 2017, 4);

-- Yvan (id=32)
INSERT INTO participations (participant_id, annee, rang) VALUES
(32, 2019, 9);

-- Loïc (id=33)
INSERT INTO participations (participant_id, annee, rang) VALUES
(33, 2023, 12);

-- Mathieu (id=34)
INSERT INTO participations (participant_id, annee, rang) VALUES
(34, 2025, 11);


-- ========================================
-- VÉRIFICATIONS
-- ========================================

-- Compter les participants
SELECT COUNT(*) as total_participants FROM participants;

-- Compter les éditions
SELECT COUNT(*) as total_editions FROM editions;

-- Compter les participations
SELECT COUNT(*) as total_participations FROM participations;

-- Compter les participations avec rang inconnu
SELECT COUNT(*) as participations_rang_inconnu 
FROM participations 
WHERE rang IS NULL;

-- Afficher les participations avec rang inconnu
SELECT 
    p.nom,
    pa.annee,
    pa.rang
FROM participants p
JOIN participations pa ON p.id = pa.participant_id
WHERE pa.rang IS NULL
ORDER BY p.nom, pa.annee;

-- Vérifier le nombre de participations par édition
SELECT 
    e.annee,
    e.nombre_participants as attendu,
    COUNT(pa.id) as reel
FROM editions e
LEFT JOIN participations pa ON e.annee = pa.annee
GROUP BY e.annee, e.nombre_participants
ORDER BY e.annee;

-- Afficher tous les participants dans l'ordre
SELECT id, nom FROM participants ORDER BY id;
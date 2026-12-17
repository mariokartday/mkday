-- ========================================
-- DONNÉES EXEMPLE POUR 2026
-- ========================================

-- Exemple de pari 1 : Vainqueur 2026
INSERT INTO mkbet_paris (annee, question, est_cloture) VALUES (2026, 'Qui va remporter le tournoi ?', FALSE);
SET @pari2026_1_id = LAST_INSERT_ID();

INSERT INTO mkbet_options (pari_id, texte_option, cote, est_gagnant, ordre) VALUES
(@pari2026_1_id, 'Clément', 1.35, FALSE, 1),
(@pari2026_1_id, 'La Touz', 9.78, FALSE, 2),
(@pari2026_1_id, 'Sro', 12.06, FALSE, 3),
(@pari2026_1_id, 'Aurélien', 24.94, FALSE, 4),
(@pari2026_1_id, 'Scal', 86.21, FALSE, 5),
(@pari2026_1_id, 'Stéphane', 126.58, FALSE, 6),
(@pari2026_1_id, 'Courtot', 153.85, FALSE, 7),
(@pari2026_1_id, 'Bao', 208.33, FALSE, 8),
(@pari2026_1_id, 'Ludo', 769.23, FALSE, 9),
(@pari2026_1_id, 'Carlino', 1000.00, FALSE, 10),
(@pari2026_1_id, 'Hamdoune', 20000.00, FALSE, 11),
(@pari2026_1_id, 'Mathieu', 20000.00, FALSE, 12)
;


-- Exemple de pari 2 
INSERT INTO mkbet_paris (annee, question, est_cloture) VALUES (2026, 'Qui va finir sur le podium ?', FALSE);
SET @pari2026_2_id = LAST_INSERT_ID();

INSERT INTO mkbet_options (pari_id, texte_option, cote, est_gagnant, ordre) VALUES
(@pari2026_2_id, 'Clément', 1.05, FALSE, 1),
(@pari2026_2_id, 'La Touz', 1.63, FALSE, 2),
(@pari2026_2_id, 'Sro', 1.88, FALSE, 3),
(@pari2026_2_id, 'Aurélien', 2.91, FALSE, 4),
(@pari2026_2_id, 'Scal', 5.96, FALSE, 5),
(@pari2026_2_id, 'Courtot', 7.69, FALSE, 6),
(@pari2026_2_id, 'Stéphane', 9.62, FALSE, 7),
(@pari2026_2_id, 'Bao', 10.18, FALSE, 8),
(@pari2026_2_id, 'Ludo', 27.47, FALSE, 9),
(@pari2026_2_id, 'Carlino', 43.86, FALSE, 10),
(@pari2026_2_id, 'Hamdoune', 20000.00, FALSE, 11),
(@pari2026_2_id, 'Mathieu', 20000.00, FALSE, 12)
;

INSERT INTO mkbet_paris (annee, question, est_cloture) VALUES (2026, 'Qui va finir dernier ?', FALSE);
SET @pari2026_3_id = LAST_INSERT_ID();

INSERT INTO mkbet_options (pari_id, texte_option, cote, est_gagnant, ordre) VALUES
(@pari2026_3_id, 'Hamdoune', 1.68, FALSE, 1),
(@pari2026_3_id, 'Mathieu', 2.60, FALSE, 2),
(@pari2026_3_id, 'Carlino', 138.89, FALSE, 3),
(@pari2026_3_id, 'Ludo', 175.44, FALSE, 4),
(@pari2026_3_id, 'Stéphane', 217.39, FALSE, 5),
(@pari2026_3_id, 'Bao', 625.00, FALSE, 6),
(@pari2026_3_id, 'Scal', 909.09, FALSE, 7),
(@pari2026_3_id, 'Courtot', 1428.57, FALSE, 8),
(@pari2026_3_id, 'Aurélien', 20000.00, FALSE, 9),
(@pari2026_3_id, 'Clément', 20000.00, FALSE, 10),
(@pari2026_3_id, 'La Touz', 20000.00, FALSE, 11),
(@pari2026_3_id, 'Sro', 20000.00, FALSE, 12)
;

INSERT INTO mkbet_paris (annee, question, est_cloture) VALUES (2026, 'Qui va finir bottom 3 ?', FALSE);
SET @pari2026_4_id = LAST_INSERT_ID();

INSERT INTO mkbet_options (pari_id, texte_option, cote, est_gagnant, ordre) VALUES
(@pari2026_4_id, 'Hamdoune', 1.02, FALSE, 1),
(@pari2026_4_id, 'Mathieu', 1.03, FALSE, 2),
(@pari2026_4_id, 'Carlino', 3.15, FALSE, 3),
(@pari2026_4_id, 'Ludo', 3.53, FALSE, 4),
(@pari2026_4_id, 'Stéphane', 6.20, FALSE, 5),
(@pari2026_4_id, 'Bao', 8.91, FALSE, 6),
(@pari2026_4_id, 'Courtot', 14.10, FALSE, 7),
(@pari2026_4_id, 'Scal', 15.22, FALSE, 8),
(@pari2026_4_id, 'Aurélien', 43.29, FALSE, 9),
(@pari2026_4_id, 'Sro', 102.04, FALSE, 10),
(@pari2026_4_id, 'La Touz', 188.68, FALSE, 11),
(@pari2026_4_id, 'Clément', 20000.00, FALSE, 12)
;

INSERT INTO mkbet_paris (annee, question, est_cloture) VALUES (2026, 'Paris insolites : que va-t-il se produire ?', FALSE);
SET @pari2026_5_id = LAST_INSERT_ID();

INSERT INTO mkbet_options (pari_id, texte_option, cote, est_gagnant, ordre) VALUES
(@pari2026_5_id, 'Le vainqueur sera désigné avant la dernière journée', 2.18, FALSE, 1),
(@pari2026_5_id, 'Nouveau vainqueur (parmi Carlino, Courtot, Hamdoune, La Touz, Mathieu, Stéphane)', 8.55, FALSE, 4),
(@pari2026_5_id, 'Nouveau loser (parmi Aurélien, Bao, Clément, La Touz, Ludo, Scal, Sro, Stéphane)', 70.42, FALSE, 6),
(@pari2026_5_id, 'Courtot ne perdra aucun point sur Wii', 11.88, FALSE, 5),
(@pari2026_5_id, 'Carlino ne perdra aucun point sur N64', 102.67, FALSE, 7),
(@pari2026_5_id, 'Bao finira devant Scal', 2.47, FALSE, 2),
(@pari2026_5_id, 'Hamdoune remportera au moins une journée (parmi les 12 journées)',5.97, FALSE, 3)
;


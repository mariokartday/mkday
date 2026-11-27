-- ========================================
-- DONNÉES EXEMPLE POUR 2026
-- ========================================

-- Exemple de pari 1 : Vainqueur 2026
INSERT INTO mkbet_paris (annee, question, est_cloture) 
VALUES (2026, 'Qui va remporter le tournoi ?', FALSE);

SET @pari2026_1_id = LAST_INSERT_ID();

INSERT INTO mkbet_options (pari_id, texte_option, cote, est_gagnant, ordre) VALUES
(@pari2026_1_id, 'Clément', 1.36, FALSE, 1),
(@pari2026_1_id, 'Bao', 142.86, FALSE,7),
(@pari2026_1_id, 'Scal', 52.63, FALSE, 6),
(@pari2026_1_id, 'Courtot', 34.48, FALSE, 5),
(@pari2026_1_id, 'La Touz', 14.71, FALSE, 3),
(@pari2026_1_id, 'Aurélien', 16.13, FALSE, 4),
(@pari2026_1_id, 'Sro', 13.89, FALSE, 2),
(@pari2026_1_id, 'Ludo', 250, FALSE, 8),
(@pari2026_1_id, 'Carlino', 333.33, FALSE, 9),
(@pari2026_1_id, 'Vix', 1000, FALSE, 10),
(@pari2026_1_id, 'Mathieu', 1000, FALSE, 11);

-- Exemple de votes (à adapter selon vos IDs participants)
INSERT INTO mkbet_votes (pari_id, option_id, participant_id) VALUES
(@pari1_id, (SELECT id FROM mkbet_options WHERE pari_id = @pari1_id AND texte_option = 'Clément'), 2),
(@pari1_id, (SELECT id FROM mkbet_options WHERE pari_id = @pari1_id AND texte_option = 'Clément'), 4),
(@pari1_id, (SELECT id FROM mkbet_options WHERE pari_id = @pari1_id AND texte_option = 'Clément'), 12),
(@pari1_id, (SELECT id FROM mkbet_options WHERE pari_id = @pari1_id AND texte_option = 'Scal'), 3),
(@pari1_id, (SELECT id FROM mkbet_options WHERE pari_id = @pari1_id AND texte_option = 'Scal'), 5),
(@pari1_id, (SELECT id FROM mkbet_options WHERE pari_id = @pari1_id AND texte_option = 'Scal'), 11),
(@pari1_id, (SELECT id FROM mkbet_options WHERE pari_id = @pari1_id AND texte_option = 'Bao'), 1),
(@pari1_id, (SELECT id FROM mkbet_options WHERE pari_id = @pari1_id AND texte_option = 'Bao'), 6),
(@pari1_id, (SELECT id FROM mkbet_options WHERE pari_id = @pari1_id AND texte_option = 'Aurélien'), 7),
(@pari1_id, (SELECT id FROM mkbet_options WHERE pari_id = @pari1_id AND texte_option = 'Ludo'), 8);

-- Exemple de pari 2 : Nombre de journées
INSERT INTO mkbet_paris (annee, question, est_cloture) 
VALUES (2026, 'Qui va finir sur le podium ?', FALSE);

SET @pari2026_2_id = LAST_INSERT_ID();

INSERT INTO mkbet_options (pari_id, texte_option, cote, est_gagnant, ordre) VALUES
(@pari2026_2_id, 'Clément', 1.21, FALSE, 1),
(@pari2026_2_id, 'Bao', 1.62, FALSE, 2),
(@pari2026_2_id, 'Scal', 1.72, FALSE, 3),
(@pari2026_2_id, 'Courtot', 3.07, FALSE, 4),
(@pari2026_2_id, 'La Touz', 4.19, FALSE, 5),
(@pari2026_2_id, 'Aurélien', 5.39, FALSE, 6),
(@pari2026_2_id, 'Sro', 5.73, FALSE, 7),
(@pari2026_2_id, 'Ludo', 29.07, FALSE, 8),
(@pari2026_2_id, 'Carlino', 75.19, FALSE, 9),
(@pari2026_2_id, 'Vix', 10000, FALSE, 10),
(@pari2026_1_id, 'Mathieu', 1000, FALSE, 11);

-- Exemple de votes (à adapter selon vos IDs participants)
INSERT INTO mkbet_votes (pari_id, option_id, participant_id) VALUES
(@pari2_id, (SELECT id FROM mkbet_options WHERE pari_id = @pari2_id AND texte_option = 'Aurélien'), 6),
(@pari2_id, (SELECT id FROM mkbet_options WHERE pari_id = @pari2_id AND texte_option = 'Aurélien'), 11),
(@pari2_id, (SELECT id FROM mkbet_options WHERE pari_id = @pari2_id AND texte_option = 'Aurélien'), 12),
(@pari2_id, (SELECT id FROM mkbet_options WHERE pari_id = @pari2_id AND texte_option = 'Ludo'), 2),
(@pari2_id, (SELECT id FROM mkbet_options WHERE pari_id = @pari2_id AND texte_option = 'Ludo'), 4),
(@pari2_id, (SELECT id FROM mkbet_options WHERE pari_id = @pari2_id AND texte_option = 'Ludo'), 8),
(@pari2_id, (SELECT id FROM mkbet_options WHERE pari_id = @pari2_id AND texte_option = 'Clément'), 7),
(@pari2_id, (SELECT id FROM mkbet_options WHERE pari_id = @pari2_id AND texte_option = 'Courtot'), 1),
(@pari2_id, (SELECT id FROM mkbet_options WHERE pari_id = @pari2_id AND texte_option = 'Scal'), 3),
(@pari2_id, (SELECT id FROM mkbet_options WHERE pari_id = @pari2_id AND texte_option = 'La Touz'), 5),
(@pari2_id, (SELECT id FROM mkbet_options WHERE pari_id = @pari2_id AND texte_option = 'Sro'), 19);

-- PARI 3
INSERT INTO mkbet_paris (annee, question, est_cloture) 
VALUES (2025, 'Qui va finir dernier ?', TRUE);

SET @pari3_id = LAST_INSERT_ID();

INSERT INTO mkbet_options (pari_id, texte_option, cote, est_gagnant, ordre) VALUES
(@pari3_id, 'Vix', 1.04, TRUE, 1),
(@pari3_id, 'Carlino', 50, FALSE, 2),
(@pari3_id, 'Ludo', 83, FALSE, 3),
(@pari3_id, 'Aurélien', 625, FALSE, 4),
(@pari3_id, 'Sro', 1429, TRUE, 5),
(@pari3_id, 'La Touz', 2500, TRUE, 6),
(@pari3_id, 'Courtot', 10000, FALSE, 7),
(@pari3_id, 'Scal', 10000, FALSE, 8),
(@pari3_id, 'Bao', 10000, FALSE, 9),
(@pari3_id, 'Clément', 10000, FALSE, 10);

-- Exemple de votes (à adapter selon vos IDs participants)
INSERT INTO mkbet_votes (pari_id, option_id, participant_id) VALUES
(@pari3_id, (SELECT id FROM mkbet_options WHERE pari_id = @pari3_id AND texte_option = 'Vix'), 1),
(@pari3_id, (SELECT id FROM mkbet_options WHERE pari_id = @pari3_id AND texte_option = 'Vix'), 2),
(@pari3_id, (SELECT id FROM mkbet_options WHERE pari_id = @pari3_id AND texte_option = 'Vix'), 3),
(@pari3_id, (SELECT id FROM mkbet_options WHERE pari_id = @pari3_id AND texte_option = 'Vix'), 4),
(@pari3_id, (SELECT id FROM mkbet_options WHERE pari_id = @pari3_id AND texte_option = 'Vix'), 5),
(@pari3_id, (SELECT id FROM mkbet_options WHERE pari_id = @pari3_id AND texte_option = 'Vix'), 6),
(@pari3_id, (SELECT id FROM mkbet_options WHERE pari_id = @pari3_id AND texte_option = 'Vix'), 7),
(@pari3_id, (SELECT id FROM mkbet_options WHERE pari_id = @pari3_id AND texte_option = 'Vix'), 8),
(@pari3_id, (SELECT id FROM mkbet_options WHERE pari_id = @pari3_id AND texte_option = 'Carlino'), 11),
(@pari3_id, (SELECT id FROM mkbet_options WHERE pari_id = @pari3_id AND texte_option = 'Carlino'), 12),
(@pari3_id, (SELECT id FROM mkbet_options WHERE pari_id = @pari3_id AND texte_option = 'Carlino'), 19);

-- PARI 4
INSERT INTO mkbet_paris (annee, question, est_cloture) 
VALUES (2025, 'Qui va finir bottom 3 ?', TRUE);

SET @pari4_id = LAST_INSERT_ID();

INSERT INTO mkbet_options (pari_id, texte_option, cote, est_gagnant, ordre) VALUES
(@pari4_id, 'Vix', 1.00, TRUE, 1),
(@pari4_id, 'Carlino', 1.39, FALSE, 2),
(@pari4_id, 'Ludo', 1.70, FALSE, 3),
(@pari4_id, 'Aurélien', 4.71, FALSE, 4),
(@pari4_id, 'Sro', 5.14, TRUE, 5),
(@pari4_id, 'La Touz', 7.16, TRUE, 6),
(@pari4_id, 'Courtot', 11.57, FALSE, 7),
(@pari4_id, 'Scal', 32.47, FALSE, 8),
(@pari4_id, 'Bao', 39.06, FALSE, 9),
(@pari4_id, 'Clément', 161, FALSE, 10);

-- Exemple de votes (à adapter selon vos IDs participants)
INSERT INTO mkbet_votes (pari_id, option_id, participant_id) VALUES
(@pari4_id, (SELECT id FROM mkbet_options WHERE pari_id = @pari4_id AND texte_option = 'Carlino'), 1),
(@pari4_id, (SELECT id FROM mkbet_options WHERE pari_id = @pari4_id AND texte_option = 'Carlino'), 3),
(@pari4_id, (SELECT id FROM mkbet_options WHERE pari_id = @pari4_id AND texte_option = 'Carlino'), 6),
(@pari4_id, (SELECT id FROM mkbet_options WHERE pari_id = @pari4_id AND texte_option = 'Carlino'), 12),
(@pari4_id, (SELECT id FROM mkbet_options WHERE pari_id = @pari4_id AND texte_option = 'Courtot'), 4),
(@pari4_id, (SELECT id FROM mkbet_options WHERE pari_id = @pari4_id AND texte_option = 'Courtot'), 5),
(@pari4_id, (SELECT id FROM mkbet_options WHERE pari_id = @pari4_id AND texte_option = 'Courtot'), 7),
(@pari4_id, (SELECT id FROM mkbet_options WHERE pari_id = @pari4_id AND texte_option = 'Sro'), 8),
(@pari4_id, (SELECT id FROM mkbet_options WHERE pari_id = @pari4_id AND texte_option = 'Sro'), 11),
(@pari4_id, (SELECT id FROM mkbet_options WHERE pari_id = @pari4_id AND texte_option = 'Aurélien'), 19);

-- PARI 5
INSERT INTO mkbet_paris (annee, question, est_cloture) 
VALUES (2025, 'Paris insolites : que va-t-il se produire ?', TRUE);

SET @pari5_id = LAST_INSERT_ID();

INSERT INTO mkbet_options (pari_id, texte_option, cote, est_gagnant, ordre) VALUES
(@pari5_id, 'Bao finira devant Scal', 1.78, TRUE, 1),
(@pari5_id, 'Courtot ne perdra aucun point sur Wii', 4.27, FALSE, 3),
(@pari5_id, 'Le vainqueur sera désigné avant la dernière journée', 5.13, FALSE, 3),
(@pari5_id, 'Vix remportera au moins une journée', 6.56, TRUE, 4),
(@pari5_id, 'Nouveau vainqueur (Courtot, La Touz, Carlino, Vix)', 11.36, FALSE, 5);

-- Exemple de votes (à adapter selon vos IDs participants)
INSERT INTO mkbet_votes (pari_id, option_id, participant_id) VALUES
(@pari5_id, (SELECT id FROM mkbet_options WHERE pari_id = @pari5_id AND texte_option = 'Le vainqueur sera désigné avant la dernière journée'), 1),
(@pari5_id, (SELECT id FROM mkbet_options WHERE pari_id = @pari5_id AND texte_option = 'Le vainqueur sera désigné avant la dernière journée'), 4),
(@pari5_id, (SELECT id FROM mkbet_options WHERE pari_id = @pari5_id AND texte_option = 'Le vainqueur sera désigné avant la dernière journée'), 5),
(@pari5_id, (SELECT id FROM mkbet_options WHERE pari_id = @pari5_id AND texte_option = 'Le vainqueur sera désigné avant la dernière journée'), 6),
(@pari5_id, (SELECT id FROM mkbet_options WHERE pari_id = @pari5_id AND texte_option = 'Le vainqueur sera désigné avant la dernière journée'), 7),
(@pari5_id, (SELECT id FROM mkbet_options WHERE pari_id = @pari5_id AND texte_option = 'Le vainqueur sera désigné avant la dernière journée'), 11),
(@pari5_id, (SELECT id FROM mkbet_options WHERE pari_id = @pari5_id AND texte_option = 'Le vainqueur sera désigné avant la dernière journée'), 12),
(@pari5_id, (SELECT id FROM mkbet_options WHERE pari_id = @pari5_id AND texte_option = 'Le vainqueur sera désigné avant la dernière journée'), 19),
(@pari5_id, (SELECT id FROM mkbet_options WHERE pari_id = @pari5_id AND texte_option = 'Bao finira devant Scal'), 2),
(@pari5_id, (SELECT id FROM mkbet_options WHERE pari_id = @pari5_id AND texte_option = 'Bao finira devant Scal'), 8);
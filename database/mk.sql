-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Hôte : 127.0.0.1
-- Généré le : ven. 27 mars 2026 à 11:45
-- Version du serveur : 10.4.32-MariaDB
-- Version de PHP : 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Base de données : `mk`
--

-- --------------------------------------------------------

--
-- Structure de la table `editions`
--

CREATE TABLE `editions` (
  `annee` int(11) NOT NULL,
  `nombre_participants` int(11) NOT NULL,
  `date` date DEFAULT NULL,
  `lieu` varchar(255) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Déchargement des données de la table `editions`
--

INSERT INTO `editions` (`annee`, `nombre_participants`, `date`, `lieu`) VALUES
(2003, 7, NULL, 'SroMulhouse'),
(2004, 8, NULL, 'SroMulhouse'),
(2005, 8, NULL, 'SroMulhouse'),
(2006, 8, NULL, 'SroMulhouse'),
(2007, 8, NULL, 'SroMulhouse'),
(2008, 7, NULL, 'SroMulhouse'),
(2009, 12, '2009-12-28', 'SroMulhouse'),
(2010, 10, '2010-12-28', 'SroMulhouse'),
(2011, 9, '2011-12-28', 'SroMulhouse'),
(2012, 12, '2012-12-29', 'SroMulhouse'),
(2013, 9, '2013-12-28', 'SroMulhouse'),
(2014, 11, NULL, 'SroMulhouse'),
(2015, 10, NULL, 'SroMulhouse'),
(2016, 7, NULL, 'SroMulhouse'),
(2017, 10, NULL, 'SroMulhouse'),
(2018, 9, NULL, 'SroMulhouse'),
(2019, 9, NULL, 'SroMulhouse'),
(2022, 9, NULL, 'SroWittelsheim'),
(2023, 13, '2023-12-23', 'SroWittelsheim'),
(2024, 9, '2024-12-28', 'SroWattwiller'),
(2025, 11, '2025-12-27', 'SroWattwiller');

-- --------------------------------------------------------

--
-- Structure de la table `participants`
--

CREATE TABLE `participants` (
  `id` int(11) NOT NULL,
  `nom` varchar(100) NOT NULL,
  `photo` varchar(255) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Déchargement des données de la table `participants`
--

INSERT INTO `participants` (`id`, `nom`, `photo`) VALUES
(1, 'Aurélien', 'photoID/aurelien.png'),
(2, 'Sro', 'photoID/sro.png'),
(3, 'Scal', 'photoID/scal.png'),
(4, 'Bao', 'photoID/bao.png'),
(5, 'La Touz', 'photoID/latouz.png'),
(6, 'Courtot', 'photoID/courtot.png'),
(7, 'Carlino', 'photoID/carlino.png'),
(8, 'Ludo', 'photoID/ludo.png'),
(9, 'Janssen', 'photoID/janssen.png'),
(10, 'La Cave', 'photoID/lacave.png'),
(11, 'Clément', 'photoID/clement.png'),
(12, 'Vix', 'photoID/vix.png'),
(13, 'Weibel', 'photoID/weibel.png'),
(14, 'Johnny', 'photoID/johnny.png'),
(15, 'Alej', 'photoID/alej.png'),
(16, 'Hamdoune', 'photoID/hamdoune.png'),
(17, 'Adao', 'photoID/adao.png'),
(18, 'Wanack', 'photoID/wanack.png'),
(19, 'Heddy', 'photoID/heddy.png'),
(20, 'Goutte', 'photoID/goutte.png'),
(21, 'Jeremy', 'photoID/jeremy.png'),
(22, 'Gaspard', 'photoID/gaspard.png'),
(23, 'Fanny', 'photoID/fanny.png'),
(24, 'Le Gold', 'photoID/legold.png'),
(25, 'Stéphane', 'photoID/stephane.png'),
(26, 'Fab', 'photoID/fab.png'),
(27, 'Yann', 'photoID/yann.png'),
(28, 'Alex', 'photoID/alex.png'),
(29, 'Bimbos', 'photoID/bimbos.png'),
(30, 'Benoit', 'photoID/benoit.png'),
(31, 'Aubin', 'photoID/aubin.png'),
(32, 'Yvan', 'photoID/yvan.png'),
(33, 'Loïc', 'photoID/loic.png'),
(34, 'Mathieu', 'photoID/mathieu.png');

-- --------------------------------------------------------

--
-- Structure de la table `participations`
--

CREATE TABLE `participations` (
  `id` int(11) NOT NULL,
  `participant_id` int(11) NOT NULL,
  `annee` int(11) NOT NULL,
  `rang` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Déchargement des données de la table `participations`
--

INSERT INTO `participations` (`id`, `participant_id`, `annee`, `rang`) VALUES
(1, 1, 2003, 1),
(2, 1, 2004, 1),
(3, 1, 2005, 1),
(4, 1, 2006, 3),
(5, 1, 2007, 3),
(6, 1, 2008, NULL),
(7, 1, 2009, 3),
(8, 1, 2010, 2),
(9, 1, 2011, 2),
(10, 1, 2012, 1),
(11, 1, 2013, 1),
(12, 1, 2014, 1),
(13, 1, 2015, 6),
(14, 1, 2016, 1),
(15, 1, 2017, 1),
(16, 1, 2018, 1),
(17, 1, 2019, 4),
(18, 1, 2022, 3),
(19, 1, 2023, 3),
(20, 1, 2024, 8),
(21, 1, 2025, 6),
(22, 2, 2003, 2),
(23, 2, 2004, 2),
(24, 2, 2005, 3),
(25, 2, 2006, 2),
(26, 2, 2007, 2),
(27, 2, 2008, 2),
(28, 2, 2009, 1),
(29, 2, 2010, 1),
(30, 2, 2011, 1),
(31, 2, 2012, 6),
(32, 2, 2013, 4),
(33, 2, 2014, 5),
(34, 2, 2015, 5),
(35, 2, 2016, 4),
(36, 2, 2017, 2),
(37, 2, 2018, 7),
(38, 2, 2022, 2),
(39, 2, 2023, 8),
(40, 2, 2024, 3),
(41, 2, 2025, 2),
(42, 3, 2007, 7),
(43, 3, 2008, NULL),
(44, 3, 2009, NULL),
(45, 3, 2010, 5),
(46, 3, 2011, 3),
(47, 3, 2012, 10),
(48, 3, 2014, 9),
(49, 3, 2015, 7),
(50, 3, 2016, 3),
(51, 3, 2017, 6),
(52, 3, 2018, 4),
(53, 3, 2019, 1),
(54, 3, 2022, 6),
(55, 3, 2023, 5),
(56, 3, 2024, 1),
(57, 3, 2025, 9),
(58, 4, 2008, 1),
(59, 4, 2009, 2),
(60, 4, 2011, 4),
(61, 4, 2012, 2),
(62, 4, 2013, 7),
(63, 4, 2014, 3),
(64, 4, 2015, 4),
(65, 4, 2016, 5),
(66, 4, 2017, 3),
(67, 4, 2018, 5),
(68, 4, 2019, 2),
(69, 4, 2022, 1),
(70, 4, 2023, 1),
(71, 4, 2024, 5),
(72, 4, 2025, 8),
(73, 5, 2008, NULL),
(74, 5, 2009, NULL),
(75, 5, 2010, 3),
(76, 5, 2011, 5),
(77, 5, 2012, 9),
(78, 5, 2013, 2),
(79, 5, 2014, 4),
(80, 5, 2015, 2),
(81, 5, 2016, 2),
(82, 5, 2018, 3),
(83, 5, 2019, 5),
(84, 5, 2022, 5),
(85, 5, 2023, 6),
(86, 5, 2024, 4),
(87, 5, 2025, 3),
(88, 6, 2009, 10),
(89, 6, 2010, 10),
(90, 6, 2011, 9),
(91, 6, 2012, 4),
(92, 6, 2013, 5),
(93, 6, 2014, 7),
(94, 6, 2015, 8),
(95, 6, 2017, 7),
(96, 6, 2018, 8),
(97, 6, 2019, 8),
(98, 6, 2022, 7),
(99, 6, 2023, 4),
(100, 6, 2024, 7),
(101, 6, 2025, 4),
(102, 7, 2006, 8),
(103, 7, 2007, 6),
(104, 7, 2008, NULL),
(105, 7, 2009, NULL),
(106, 7, 2010, 8),
(107, 7, 2012, 8),
(108, 7, 2015, 9),
(109, 7, 2017, 8),
(110, 7, 2018, 6),
(111, 7, 2019, 7),
(112, 7, 2022, 8),
(113, 7, 2023, 9),
(114, 7, 2025, 5),
(115, 8, 2010, 6),
(116, 8, 2012, 3),
(117, 8, 2013, 3),
(118, 8, 2014, 6),
(119, 8, 2015, 1),
(120, 8, 2016, 6),
(121, 8, 2017, 5),
(122, 8, 2018, 2),
(123, 8, 2019, 3),
(124, 8, 2022, 4),
(125, 8, 2023, 6),
(126, 8, 2024, 6),
(127, 8, 2025, 7),
(128, 9, 2003, 5),
(129, 9, 2004, 3),
(130, 9, 2005, 2),
(131, 9, 2006, 4),
(132, 9, 2007, 1),
(133, 9, 2008, NULL),
(134, 9, 2009, NULL),
(135, 9, 2010, 4),
(136, 10, 2004, 7),
(137, 10, 2005, 6),
(138, 10, 2006, 7),
(139, 10, 2007, 5),
(140, 10, 2011, 7),
(141, 10, 2012, 11),
(142, 10, 2013, 6),
(143, 11, 2005, 5),
(144, 11, 2006, 1),
(145, 11, 2014, 2),
(146, 11, 2015, 3),
(147, 11, 2023, 2),
(148, 11, 2024, 2),
(149, 11, 2025, 1),
(150, 12, 2003, 6),
(151, 12, 2004, 8),
(152, 12, 2005, 7),
(153, 12, 2006, 5),
(154, 12, 2023, 10),
(155, 12, 2025, 10),
(156, 13, 2003, 4),
(157, 13, 2004, 5),
(158, 13, 2005, 4),
(159, 13, 2006, 6),
(160, 13, 2007, 4),
(161, 13, 2023, 11),
(162, 14, 2013, 8),
(163, 14, 2014, 10),
(164, 14, 2016, 7),
(165, 14, 2017, 9),
(166, 14, 2018, 9),
(167, 14, 2022, 9),
(168, 15, 2010, 9),
(169, 15, 2011, 6),
(170, 15, 2012, 12),
(171, 15, 2013, 9),
(172, 16, 2009, NULL),
(173, 16, 2015, 10),
(174, 16, 2017, 10),
(175, 17, 2003, 3),
(176, 17, 2004, 4),
(177, 18, 2012, 7),
(178, 18, 2019, 6),
(179, 19, 2023, 13),
(180, 19, 2024, 9),
(181, 20, 2003, 7),
(182, 21, 2004, 6),
(183, 22, 2005, 8),
(184, 23, 2007, 8),
(185, 24, 2009, 12),
(186, 25, 2009, NULL),
(187, 26, 2010, 7),
(188, 27, 2011, 8),
(189, 28, 2012, 5),
(190, 29, 2014, 8),
(191, 30, 2014, 11),
(192, 31, 2017, 4),
(193, 32, 2019, 9),
(194, 33, 2023, 12),
(195, 34, 2025, 11);

--
-- Index pour les tables déchargées
--

--
-- Index pour la table `editions`
--
ALTER TABLE `editions`
  ADD PRIMARY KEY (`annee`);

--
-- Index pour la table `participants`
--
ALTER TABLE `participants`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_nom` (`nom`);

--
-- Index pour la table `participations`
--
ALTER TABLE `participations`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `unique_participation` (`participant_id`,`annee`),
  ADD KEY `idx_participant` (`participant_id`),
  ADD KEY `idx_annee` (`annee`),
  ADD KEY `idx_rang` (`rang`);

--
-- AUTO_INCREMENT pour les tables déchargées
--

--
-- AUTO_INCREMENT pour la table `participants`
--
ALTER TABLE `participants`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=35;

--
-- AUTO_INCREMENT pour la table `participations`
--
ALTER TABLE `participations`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=196;

--
-- Contraintes pour les tables déchargées
--

--
-- Contraintes pour la table `participations`
--
ALTER TABLE `participations`
  ADD CONSTRAINT `participations_ibfk_1` FOREIGN KEY (`participant_id`) REFERENCES `participants` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `participations_ibfk_2` FOREIGN KEY (`annee`) REFERENCES `editions` (`annee`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;

-- Sélectionner la base de données
USE mk;

-- Supprimer les tables si elles existent (pour repartir de zéro)
DROP TABLE IF EXISTS participations;
DROP TABLE IF EXISTS editions;
DROP TABLE IF EXISTS participants;

-- ========================================
-- CRÉATION DES TABLES
-- ========================================

-- Table des participants
CREATE TABLE participants (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nom VARCHAR(100) NOT NULL,
    photo VARCHAR(255) DEFAULT NULL,
    INDEX idx_nom (nom)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Table des éditions
CREATE TABLE editions (
    annee INT PRIMARY KEY,
    nombre_participants INT NOT NULL,
    date DATE DEFAULT NULL,
    lieu VARCHAR(255) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Table des participations
CREATE TABLE participations (
    id INT AUTO_INCREMENT PRIMARY KEY,
    participant_id INT NOT NULL,
    annee INT NOT NULL,
    rang INT DEFAULT NULL,
    FOREIGN KEY (participant_id) REFERENCES participants(id) ON DELETE CASCADE,
    FOREIGN KEY (annee) REFERENCES editions(annee) ON DELETE CASCADE,
    UNIQUE KEY unique_participation (participant_id, annee),
    INDEX idx_participant (participant_id),
    INDEX idx_annee (annee),
    INDEX idx_rang (rang)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

USE mk;

-- Supprimer les tables si elles existent
DROP TABLE IF EXISTS performances;
DROP TABLE IF EXISTS consoles;
DROP TABLE IF EXISTS titres;

-- ========================================
-- TABLE DES CONSOLES
-- ========================================

CREATE TABLE consoles (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nom VARCHAR(50) NOT NULL,
    ordre INT NOT NULL,
    classe_css VARCHAR(50) NOT NULL COMMENT 'Classe CSS pour le background (ex: bg-n64)',
    INDEX idx_ordre (ordre)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Insertion des consoles
INSERT INTO consoles (nom, ordre, classe_css) VALUES
('N64', 1, 'bg-n64'),
('GC', 2, 'bg-gc'),
('DS', 3, 'bg-ds'),
('Wii', 4, 'bg-wii');

-- ========================================
-- TABLE DES PERFORMANCES
-- ========================================

CREATE TABLE performances (
    id INT AUTO_INCREMENT PRIMARY KEY,
    participant_id INT NOT NULL,
    annee INT NOT NULL,
    console_id INT NOT NULL,
    score_obtenu INT NOT NULL DEFAULT 0,
    score_total INT NOT NULL DEFAULT 0,
    FOREIGN KEY (participant_id) REFERENCES participants(id) ON DELETE CASCADE,
    FOREIGN KEY (annee) REFERENCES editions(annee) ON DELETE CASCADE,
    FOREIGN KEY (console_id) REFERENCES consoles(id) ON DELETE CASCADE,
    UNIQUE KEY unique_performance (participant_id, annee, console_id),
    INDEX idx_participant_annee (participant_id, annee),
    INDEX idx_console (console_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ========================================
-- TABLE DES TITRES
-- ========================================

CREATE TABLE titres (
    id INT AUTO_INCREMENT PRIMARY KEY,
    participant_id INT NOT NULL,
    annee INT NOT NULL,
    nombre_titres INT NOT NULL DEFAULT 0,
    FOREIGN KEY (participant_id) REFERENCES participants(id) ON DELETE CASCADE,
    FOREIGN KEY (annee) REFERENCES editions(annee) ON DELETE CASCADE,
    UNIQUE KEY unique_titre (participant_id, annee),
    INDEX idx_participant (participant_id),
    INDEX idx_annee (annee)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

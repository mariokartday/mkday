-- ========================================
-- TABLE DES PARTICIPANTS MKBET
-- ========================================

CREATE TABLE mkbet_participants (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nom VARCHAR(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL UNIQUE,
    email VARCHAR(255),
    date_creation TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci AUTO_INCREMENT=101;

-- Si vide, insérer les participants
INSERT INTO mkbet_participants (id, nom) 
SELECT id, nom FROM participants;

-- ========================================
-- TABLE DES PARIS (QUESTIONS)
-- ========================================

CREATE TABLE mkbet_paris (
    id INT AUTO_INCREMENT PRIMARY KEY,
    annee INT NOT NULL,
    question TEXT NOT NULL,
    date_ouverture DATE,
    date_fermeture DATE,
    est_cloture BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_annee (annee)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ========================================
-- TABLE DES OPTIONS DE RÉPONSE
-- ========================================

CREATE TABLE mkbet_options (
    id INT AUTO_INCREMENT PRIMARY KEY,
    pari_id INT NOT NULL,
    texte_option VARCHAR(255) NOT NULL,
    cote DECIMAL(10,2) NOT NULL,
    est_gagnant BOOLEAN DEFAULT FALSE,
    ordre INT DEFAULT 0,
    FOREIGN KEY (pari_id) REFERENCES mkbet_paris(id) ON DELETE CASCADE,
    INDEX idx_pari (pari_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ========================================
-- TABLE DES VOTES
-- ========================================

CREATE TABLE mkbet_votes (
    id INT AUTO_INCREMENT PRIMARY KEY,
    pari_id INT NOT NULL,
    option_id INT NOT NULL,
    mkbet_participant_id INT NOT NULL,
    date_vote TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (pari_id) REFERENCES mkbet_paris(id) ON DELETE CASCADE,
    FOREIGN KEY (option_id) REFERENCES mkbet_options(id) ON DELETE CASCADE,
    FOREIGN KEY (mkbet_participant_id) REFERENCES mkbet_participants(id) ON DELETE CASCADE,
    UNIQUE KEY unique_vote (pari_id, mkbet_participant_id),
    INDEX idx_pari (pari_id),
    INDEX idx_option (option_id),
    INDEX idx_participant (mkbet_participant_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ALTER TABLE mkbet_paris AUTO_INCREMENT = 10;

<?php
require_once 'config.php';

header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: *');

try {
    $pdo = getDB();
    
    // Vérifier si une action spécifique est demandée
    $action = $_GET['action'] ?? 'stats_generales';
    
    // ========================================
    // ACTION : LISTE DES PARTICIPANTS
    // ========================================
    if ($action === 'participants') {
        $sql = "
            SELECT 
                p.id,
                p.nom,
                COUNT(pa.id) as nb_participations
            FROM participants p
            LEFT JOIN participations pa ON p.id = pa.participant_id
            GROUP BY p.id, p.nom
            HAVING nb_participations > 0
            ORDER BY nb_participations DESC
        ";
        
        $stmt = $pdo->query($sql);
        $participants = $stmt->fetchAll(PDO::FETCH_ASSOC);
        
        echo json_encode([
            'success' => true,
            'participants' => $participants
        ], JSON_UNESCAPED_UNICODE);
        exit;
    }
    
    // ========================================
    // ACTION : CLASSEMENTS D'UN PARTICIPANT
    // ========================================
    elseif ($action === 'classements') {
        $participant_id = $_GET['participant_id'] ?? 0;
        
        if (!$participant_id) {
            echo json_encode([
                'success' => false,
                'message' => 'ID participant manquant'
            ], JSON_UNESCAPED_UNICODE);
            exit;
        }
        
        // Récupérer le nom du participant
        $stmt = $pdo->prepare("SELECT nom FROM participants WHERE id = ?");
        $stmt->execute([$participant_id]);
        $participant = $stmt->fetch(PDO::FETCH_ASSOC);
        
        if (!$participant) {
            echo json_encode([
                'success' => false,
                'message' => 'Participant introuvable'
            ], JSON_UNESCAPED_UNICODE);
            exit;
        }
        
        // ✅ CORRECTION : Utiliser 'annee' directement depuis participations
        $sql = "
            SELECT 
                pa.annee,
                pa.rang as classement
            FROM participations pa
            WHERE pa.participant_id = ?
            ORDER BY pa.annee DESC
        ";
        
        $stmt = $pdo->prepare($sql);
        $stmt->execute([$participant_id]);
        $classements = $stmt->fetchAll(PDO::FETCH_ASSOC);
        
        echo json_encode([
            'success' => true,
            'nom' => $participant['nom'],
            'classements' => $classements
        ], JSON_UNESCAPED_UNICODE);
        exit;
    }

// ========================================
// ACTION : NOMBRE MAX DE PARTICIPANTS
// ========================================
elseif ($action === 'max_participants') {
    $annees = $_GET['annees'] ?? '';
    
    // ✅ Si pas d'années spécifiées, prendre toutes les éditions
    if (!$annees) {
        $sql = "
            SELECT MAX(nombre_participants) as max_participants
            FROM editions
        ";
        
        $stmt = $pdo->query($sql);
        $result = $stmt->fetch(PDO::FETCH_ASSOC);
        
        echo json_encode([
            'success' => true,
            'max_participants' => (int)$result['max_participants']
        ], JSON_UNESCAPED_UNICODE);
        exit;
    }
    
    // Convertir la chaîne en tableau
    $annees_array = explode(',', $annees);
    
    // Créer les placeholders pour la requête préparée
    $placeholders = implode(',', array_fill(0, count($annees_array), '?'));
    
    // Récupérer le nombre max de participants sur ces années
    $sql = "
        SELECT MAX(nombre_participants) as max_participants
        FROM editions
        WHERE annee IN ($placeholders)
    ";
    
    $stmt = $pdo->prepare($sql);
    $stmt->execute($annees_array);
    $result = $stmt->fetch(PDO::FETCH_ASSOC);
    
    echo json_encode([
        'success' => true,
        'max_participants' => (int)$result['max_participants']
    ], JSON_UNESCAPED_UNICODE);
    exit;
}

// ========================================
// ACTION : NOMBRE DE PARTICIPANTS PAR ANNÉE
// ========================================
elseif ($action === 'participants_par_annee') {
    $sql = "
        SELECT 
            annee,
            nombre_participants
        FROM editions
        ORDER BY annee ASC
    ";
    
    $stmt = $pdo->query($sql);
    $data = $stmt->fetchAll(PDO::FETCH_ASSOC);
    
    // Convertir en format clé-valeur
    $result = [];
    foreach ($data as $row) {
        $result[(int)$row['annee']] = (int)$row['nombre_participants'];
    }
    
    echo json_encode([
        'success' => true,
        'participants_par_annee' => $result
    ], JSON_UNESCAPED_UNICODE);
    exit;
}



// ========================================
// ACTION : TOUTES LES ANNÉES D'ÉDITIONS
// ========================================
elseif ($action === 'toutes_annees') {
    $sql = "
        SELECT annee
        FROM editions
        ORDER BY annee ASC
    ";
    
    $stmt = $pdo->query($sql);
    $annees = $stmt->fetchAll(PDO::FETCH_COLUMN);
    
    echo json_encode([
        'success' => true,
        'annees' => array_map('intval', $annees)
    ], JSON_UNESCAPED_UNICODE);
    exit;
}

// Dans ton switch/if sur $action, ajouter :

elseif ($action === 'performances_consoles') {
    $participant_id = intval($_GET['participant_id']);
    
    $sql = "
        SELECT 
            c.nom AS console,
            c.classe_css,
            SUM(p.score_obtenu) AS total_obtenu,
            SUM(p.score_total) AS total_possible
        FROM performances p
        JOIN consoles c ON p.console_id = c.id
        WHERE p.participant_id = ?
          AND p.score_total IS NOT NULL
          AND p.score_total > 0
        GROUP BY c.id, c.nom, c.classe_css, c.ordre
        ORDER BY c.ordre
    ";
    
    $stmt = $pdo->prepare($sql);
    $stmt->execute([$participant_id]);
    $rows = $stmt->fetchAll(PDO::FETCH_ASSOC);
    
    $consoles = [];
    foreach ($rows as $row) {
        $pourcentage = round(
            ($row['total_obtenu'] / $row['total_possible']) * 100, 
            1
        );
        $consoles[] = [
            'console'        => $row['console'],
            'classe_css'     => $row['classe_css'],
            'total_obtenu'   => (float)$row['total_obtenu'],
            'total_possible' => (float)$row['total_possible'],
            'pourcentage'    => $pourcentage
        ];
    }
    
    echo json_encode(['success' => true, 'consoles' => $consoles]);
    exit;
}
elseif ($action === 'meilleurs_par_console') {
    $sql = "
        SELECT 
            c.nom AS console,
            c.classe_css,
            p.nom AS participant,
            ROUND(
                SUM(perf.score_obtenu) / SUM(perf.score_total) * 100
            , 1) AS pourcentage
        FROM performances perf
        JOIN consoles c ON perf.console_id = c.id
        JOIN participants p ON perf.participant_id = p.id
        WHERE perf.score_total IS NOT NULL
          AND perf.score_total > 0
        GROUP BY c.id, c.nom, c.classe_css, c.ordre, p.id, p.nom
        ORDER BY c.ordre ASC, pourcentage DESC
    ";

    $stmt = $pdo->query($sql);
    $rows = $stmt->fetchAll(PDO::FETCH_ASSOC);

    // ✅ Garder le TOP 3 par console
    $meilleurs = [];
    foreach ($rows as $row) {
        $console = $row['console'];
        if (!isset($meilleurs[$console])) {
            $meilleurs[$console] = [];
        }
        if (count($meilleurs[$console]) < 3) { // ✅ AVANT : < 1
            $meilleurs[$console][] = [
                'participant' => $row['participant'],
                'pourcentage' => (float)$row['pourcentage']
            ];
        }
    }

    // ✅ Reformater pour le JSON
    $result = [];
    foreach ($meilleurs as $console => $joueurs) {
        $result[] = [
            'console'    => $console,
            'classe_css' => null, // non utilisé côté JS
            'top3'       => $joueurs
        ];
    }

    echo json_encode([
        'success'   => true,
        'meilleurs' => $result
    ], JSON_UNESCAPED_UNICODE);
    exit;
}
elseif ($action === 'participants_mkbet') {
    $sql = "SELECT DISTINCT nom FROM participants ORDER BY nom ASC";
    $stmt = $pdo->query($sql);
    $participants = $stmt->fetchAll(PDO::FETCH_COLUMN);

    echo json_encode([
        'success'      => true,
        'participants' => $participants
    ], JSON_UNESCAPED_UNICODE);
    exit;
}
elseif ($action === 'participants_derniere_edition') {
    $sql = "
        SELECT DISTINCT p.nom
        FROM participants p
        JOIN participations pa ON p.id = pa.participant_id
        WHERE pa.annee = (SELECT MAX(annee) FROM editions)
        ORDER BY p.nom ASC
    ";
    $stmt = $pdo->query($sql);
    $participants = $stmt->fetchAll(PDO::FETCH_COLUMN);

    echo json_encode([
        'success'      => true,
        'participants' => $participants
    ], JSON_UNESCAPED_UNICODE);
    exit;
}
elseif ($action === 'vainqueurs_historiques') {
    $sql = "
        SELECT DISTINCT p.nom
        FROM participants p
        JOIN participations pa ON p.id = pa.participant_id
        WHERE pa.rang = 1
        ORDER BY p.nom ASC
    ";
    $stmt = $pdo->query($sql);
    $vainqueurs = $stmt->fetchAll(PDO::FETCH_COLUMN);

    echo json_encode([
        'success'     => true,
        'vainqueurs'  => $vainqueurs
    ], JSON_UNESCAPED_UNICODE);
    exit;
}
elseif ($action === 'derniers_historiques') {
    $sql = "
        SELECT DISTINCT p.nom
        FROM participants p
        JOIN participations pa ON p.id = pa.participant_id
        JOIN editions e ON pa.annee = e.annee
        WHERE pa.rang = e.nombre_participants
        ORDER BY p.nom ASC
    ";
    $stmt = $pdo->query($sql);
    $derniers = $stmt->fetchAll(PDO::FETCH_COLUMN);

    echo json_encode([
        'success'  => true,
        'derniers' => $derniers
    ], JSON_UNESCAPED_UNICODE);
    exit;
}
// ========================================
// ACTION : PERFORMANCE VS
// ========================================
elseif ($action === 'performance_vs') {
    $participant_id = intval($_GET['participant_id']);

    $sql = "
        SELECT 
            p2.nom AS adversaire,
            COUNT(*) AS nb_editions_communes,

            SUM(
                CASE 
                    -- Cas 1 : les deux rangs sont connus → comparaison directe
                    WHEN pa1.rang IS NOT NULL AND pa2.rang IS NOT NULL 
                         AND pa1.rang < pa2.rang THEN 1

                    -- Cas 2 : J a un rang connu <= seuil_devant, A est NULL
                    -- J est forcément devant A
                    WHEN pa1.rang IS NOT NULL AND pa2.rang IS NULL 
                         AND pa1.annee = 2008 AND pa1.rang <= 2 THEN 1

                    WHEN pa1.rang IS NOT NULL AND pa2.rang IS NULL 
                         AND pa1.annee = 2009 AND pa1.rang <= 3 THEN 1

                    -- Cas 3 : J est NULL, A a un rang connu >= seuil_derriere
                    -- J est forcément devant A (A est dernier ou quasi)
                    -- 2009 : Le Gold est 12/12, les NULL sont entre 4 et 11
                    WHEN pa1.rang IS NULL AND pa2.rang IS NOT NULL 
                         AND pa1.annee = 2009 AND pa2.rang >= 12 THEN 1

                    ELSE 0
                END
            ) AS nb_victoires,

            SUM(
                CASE 
                    -- Cas 1 : les deux rangs sont connus → comparaison directe
                    WHEN pa1.rang IS NOT NULL AND pa2.rang IS NOT NULL 
                         AND pa1.rang > pa2.rang THEN 1

                    -- Cas 4 : J est NULL, A a un rang connu <= seuil_devant
                    -- A est forcément devant J
                    WHEN pa1.rang IS NULL AND pa2.rang IS NOT NULL 
                         AND pa1.annee = 2008 AND pa2.rang <= 2 THEN 1

                    WHEN pa1.rang IS NULL AND pa2.rang IS NOT NULL 
                         AND pa1.annee = 2009 AND pa2.rang <= 3 THEN 1

                    -- Cas 5 : J a un rang connu >= seuil_derriere, A est NULL
                    -- A est forcément devant J
                    -- 2009 : Le Gold est 12/12, les NULL sont entre 4 et 11
                    WHEN pa1.rang IS NOT NULL AND pa2.rang IS NULL 
                         AND pa1.annee = 2009 AND pa1.rang >= 12 THEN 1

                    ELSE 0
                END
            ) AS nb_defaites,

            SUM(
                CASE 
                    -- Les deux rangs sont connus et égaux
                    WHEN pa1.rang IS NOT NULL AND pa2.rang IS NOT NULL 
                         AND pa1.rang = pa2.rang THEN 1
                    ELSE 0
                END
            ) AS nb_egalites,

            SUM(
                CASE 
                    -- Les deux sont NULL → indéterminé
                    WHEN pa1.rang IS NULL AND pa2.rang IS NULL THEN 1

                    -- J connu mais > seuil_devant, A NULL, 
                    -- et J n'est pas >= seuil_derriere → indéterminé
                    WHEN pa1.rang IS NOT NULL AND pa2.rang IS NULL 
                         AND pa1.annee = 2008 
                         AND pa1.rang > 2 THEN 1

                    WHEN pa1.rang IS NOT NULL AND pa2.rang IS NULL 
                         AND pa1.annee = 2009 
                         AND pa1.rang > 3 AND pa1.rang < 12 THEN 1

                    -- J NULL, A connu mais > seuil_devant,
                    -- et A n'est pas >= seuil_derriere → indéterminé
                    WHEN pa1.rang IS NULL AND pa2.rang IS NOT NULL 
                         AND pa1.annee = 2008 
                         AND pa2.rang > 2 THEN 1

                    WHEN pa1.rang IS NULL AND pa2.rang IS NOT NULL 
                         AND pa1.annee = 2009 
                         AND pa2.rang > 3 AND pa2.rang < 12 THEN 1

                    ELSE 0
                END
            ) AS nb_inconnus,

            -- Pourcentage calculé sur les éditions déterminées uniquement
            ROUND(
                SUM(
                    CASE 
                        -- Victoires
                        WHEN pa1.rang IS NOT NULL AND pa2.rang IS NOT NULL 
                             AND pa1.rang < pa2.rang THEN 1
                        WHEN pa1.rang IS NOT NULL AND pa2.rang IS NULL 
                             AND pa1.annee = 2008 AND pa1.rang <= 2 THEN 1
                        WHEN pa1.rang IS NOT NULL AND pa2.rang IS NULL 
                             AND pa1.annee = 2009 AND pa1.rang <= 3 THEN 1
                        WHEN pa1.rang IS NULL AND pa2.rang IS NOT NULL 
                             AND pa1.annee = 2009 AND pa2.rang >= 12 THEN 1
                        ELSE 0
                    END
                ) * 100.0 / NULLIF(
                    SUM(
                        CASE 
                            -- On exclut les indéterminés du dénominateur
                            WHEN pa1.rang IS NULL AND pa2.rang IS NULL THEN 0

                            WHEN pa1.rang IS NOT NULL AND pa2.rang IS NULL 
                                 AND pa1.annee = 2008 
                                 AND pa1.rang > 2 THEN 0

                            WHEN pa1.rang IS NOT NULL AND pa2.rang IS NULL 
                                 AND pa1.annee = 2009 
                                 AND pa1.rang > 3 AND pa1.rang < 12 THEN 0

                            WHEN pa1.rang IS NULL AND pa2.rang IS NOT NULL 
                                 AND pa1.annee = 2008 
                                 AND pa2.rang > 2 THEN 0

                            WHEN pa1.rang IS NULL AND pa2.rang IS NOT NULL 
                                 AND pa1.annee = 2009 
                                 AND pa2.rang > 3 AND pa2.rang < 12 THEN 0

                            ELSE 1
                        END
                    ), 0
                ), 1
            ) AS pourcentage

        FROM participations pa1
        JOIN participations pa2 
            ON pa1.annee = pa2.annee 
            AND pa2.participant_id != pa1.participant_id
        JOIN participants p2 
            ON pa2.participant_id = p2.id
        WHERE pa1.participant_id = ?
        GROUP BY pa2.participant_id, p2.nom
        ORDER BY pourcentage DESC, nb_editions_communes DESC
    ";

    $stmt = $pdo->prepare($sql);
    $stmt->execute([$participant_id]);
    $adversaires = $stmt->fetchAll(PDO::FETCH_ASSOC);

    echo json_encode([
        'success' => true, 
        'adversaires' => $adversaires
    ], JSON_UNESCAPED_UNICODE);
    exit;
}




    
    // ========================================
    // STATS GÉNÉRALES (CODE EXISTANT)
    // ========================================
    
    // 1. NOMBRE TOTAL D'ÉDITIONS
    $stmt = $pdo->query("SELECT COUNT(*) as total FROM editions");
    $nb_editions = $stmt->fetch()['total'];
    
    // Première et dernière année
    $stmt = $pdo->query("SELECT MIN(annee) as premiere, MAX(annee) as derniere FROM editions");
    $annees = $stmt->fetch();
    
    // 2. NOMBRE TOTAL DE PARTICIPANTS
    $stmt = $pdo->query("SELECT COUNT(*) as total FROM participants");
    $nb_participants = $stmt->fetch()['total'];
    
    // 3. PLUS GRAND NOMBRE DE PARTICIPANTS SUR UNE ÉDITION
    $stmt = $pdo->query("
        SELECT 
            annee,
            nombre_participants
        FROM editions
        ORDER BY nombre_participants DESC
        LIMIT 1
    ");
    $edition_max = $stmt->fetch();
    
    // 4. PLUS GRAND NOMBRE D'ÉDITIONS ENTRE DEUX PARTICIPATIONS CONSÉCUTIVES
    $stmt = $pdo->query("
        SELECT 
            p.id,
            p.nom,
            MAX(nb_editions_manquees) as max_ecart,
            annee1,
            annee2
        FROM (
            SELECT 
                pa1.participant_id,
                pa1.annee as annee1,
                (
                    SELECT MIN(pa2.annee)
                    FROM participations pa2
                    WHERE pa2.participant_id = pa1.participant_id
                    AND pa2.annee > pa1.annee
                ) as annee2,
                (
                    -- Compter le nombre d'éditions entre annee1 et annee2
                    SELECT COUNT(*)
                    FROM editions e
                    WHERE e.annee > pa1.annee
                    AND e.annee < (
                        SELECT MIN(pa2.annee)
                        FROM participations pa2
                        WHERE pa2.participant_id = pa1.participant_id
                        AND pa2.annee > pa1.annee
                    )
                ) as nb_editions_manquees
            FROM participations pa1
        ) as ecarts
        JOIN participants p ON ecarts.participant_id = p.id
        WHERE annee2 IS NOT NULL
        GROUP BY p.id, p.nom, annee1, annee2, nb_editions_manquees
        ORDER BY max_ecart DESC
        LIMIT 1
    ");
    $ecart_max = $stmt->fetch();
    
    // 5. PLUS GRAND NOMBRE D'ANNÉES ENTRE DEUX VICTOIRES
    $stmt = $pdo->query("
        SELECT 
            p.id,
            p.nom,
            MAX(ecart) as max_ecart
        FROM (
            SELECT 
                pa1.participant_id,
                pa1.annee as annee1,
                pa2.annee as annee2,
                pa2.annee - pa1.annee as ecart
            FROM participations pa1
            JOIN participations pa2 ON pa1.participant_id = pa2.participant_id
            WHERE pa1.rang = 1 
            AND pa2.rang = 1
            AND pa2.annee > pa1.annee
        ) as ecarts
        JOIN participants p ON ecarts.participant_id = p.id
        GROUP BY p.id, p.nom
        ORDER BY max_ecart DESC
        LIMIT 1
    ");
    $ecart_victoires = $stmt->fetch();
    
    // RETOURNER LES STATISTIQUES
    echo json_encode([
        'nb_editions' => (int)$nb_editions,
        'premiere_annee' => (int)$annees['premiere'],
        'derniere_annee' => (int)$annees['derniere'],
        'nb_participants' => (int)$nb_participants,
        'edition_max' => [
            'annee' => (int)$edition_max['annee'],
            'nombre' => (int)$edition_max['nombre_participants']
        ],
        'ecart_participations_max' => [
            'participant_id' => (int)$ecart_max['id'],
            'participant_nom' => $ecart_max['nom'],
            'ecart' => (int)$ecart_max['max_ecart'],
            'annee1' => (int)$ecart_max['annee1'],
            'annee2' => (int)$ecart_max['annee2']
        ],
        'ecart_victoires_max' => $ecart_victoires ? [
            'participant_id' => (int)$ecart_victoires['id'],
            'participant_nom' => $ecart_victoires['nom'],
            'ecart' => (int)$ecart_victoires['max_ecart']
        ] : null
    ], JSON_UNESCAPED_UNICODE | JSON_PRETTY_PRINT);
    
} catch (Exception $e) {
    http_response_code(500);
    echo json_encode([
        'error' => true,
        'message' => $e->getMessage()
    ], JSON_UNESCAPED_UNICODE);
}

?>

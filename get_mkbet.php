<?php
header('Content-Type: application/json; charset=utf-8');

require_once 'config.php';

try {
    $pdo = getDB();

    $action = $_GET['action'] ?? '';
    $annee = $_GET['annee'] ?? date('Y');

    switch ($action) {
        case 'paris_annee':
            getParisByAnnee($pdo, $annee);
            break;

        case 'stats_annee':          // ⬅️ AJOUT
            getStatsByAnnee($pdo, $annee);
            break;
        
        default:
            echo json_encode(['success' => false, 'message' => 'Action non reconnue']);
    }

} catch (Exception $e) {
    echo json_encode(['success' => false, 'message' => $e->getMessage()]);
}
function getStatsByAnnee($pdo, $annee) {
    try {
        // Stats globales (inchangé)
        $stmt = $pdo->prepare("
            SELECT 
                COUNT(DISTINCT v.mkbet_participant_id) AS nb_parieurs,
                COUNT(v.id) AS nb_votes_total
            FROM mkbet_votes v
            INNER JOIN mkbet_paris p ON v.pari_id = p.id
            WHERE p.annee = ?
        ");
        $stmt->execute([$annee]);
        $stats = $stmt->fetch(PDO::FETCH_ASSOC);

        // ✅ NOUVEAU : liste des noms des parieurs distincts
        $stmtNoms = $pdo->prepare("
            SELECT DISTINCT mp.nom
            FROM mkbet_votes v
            INNER JOIN mkbet_paris p ON v.pari_id = p.id
            INNER JOIN mkbet_participants mp ON v.mkbet_participant_id = mp.id
            WHERE p.annee = ?
            ORDER BY mp.nom ASC
        ");
        $stmtNoms->execute([$annee]);
        $parieurs = $stmtNoms->fetchAll(PDO::FETCH_COLUMN);

        echo json_encode([
            'success' => true,
            'annee' => (int)$annee,
            'nb_parieurs' => (int)$stats['nb_parieurs'],
            'nb_votes_total' => (int)$stats['nb_votes_total'],
            'liste_parieurs' => $parieurs   // ⬅️ AJOUT
        ], JSON_UNESCAPED_UNICODE);

    } catch (Exception $e) {
        echo json_encode(['success' => false, 'message' => $e->getMessage()]);
    }
}


function getParisByAnnee($pdo, $annee) {
    try {
        $stmt = $pdo->prepare("
            SELECT id, question, date_ouverture, date_fermeture, est_cloture
            FROM mkbet_paris
            WHERE annee = ?
            ORDER BY id
        ");
        $stmt->execute([$annee]);
        $paris = $stmt->fetchAll();

        $result = [];

        foreach ($paris as $pari) {
            $stmtOptions = $pdo->prepare("
                SELECT id, texte_option, cote, est_gagnant, ordre
                FROM mkbet_options
                WHERE pari_id = ?
                ORDER BY ordre
            ");
            $stmtOptions->execute([$pari['id']]);
            $options = $stmtOptions->fetchAll();

            foreach ($options as &$option) {
                // MODIFICATION ICI : Utiliser mkbet_participants au lieu de participants
                $stmtVotes = $pdo->prepare("
                    SELECT p.id, p.nom
                    FROM mkbet_votes v
                    JOIN mkbet_participants p ON v.mkbet_participant_id = p.id
                    WHERE v.option_id = ?
                    ORDER BY p.nom
                ");
                $stmtVotes->execute([$option['id']]);
                $option['votes'] = $stmtVotes->fetchAll();
                $option['nb_votes'] = count($option['votes']);
            }

            $pari['options'] = $options;
            $result[] = $pari;
        }

        echo json_encode([
            'success' => true,
            'annee' => (int)$annee,
            'paris' => $result
        ], JSON_UNESCAPED_UNICODE);
        
    } catch (Exception $e) {
        echo json_encode(['success' => false, 'message' => $e->getMessage()]);
    }
}
?>
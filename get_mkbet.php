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
        
        default:
            echo json_encode(['success' => false, 'message' => 'Action non reconnue']);
    }

} catch (Exception $e) {
    echo json_encode(['success' => false, 'message' => $e->getMessage()]);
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
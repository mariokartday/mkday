<?php
header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: *');

require_once 'config.php';

try {
    $pdo = getDB();

    $participant_id = $_GET['participant_id'] ?? null;
    $nom = $_GET['nom'] ?? null;
    $annee = $_GET['annee'] ?? date('Y');

    // Si pas d'id mais un nom, chercher l'id correspondant
    if (!$participant_id && $nom) {
        $stmt = $pdo->prepare("SELECT id FROM mkbet_participants WHERE nom = ?");
        $stmt->execute([$nom]);
        $row = $stmt->fetch();
        $participant_id = $row['id'] ?? null;
    }

    if (!$participant_id) {
        echo json_encode(['success' => true, 'votes' => []]);
        exit;
    }

    $stmt = $pdo->prepare("
        SELECT v.pari_id, v.option_id
        FROM mkbet_votes v
        INNER JOIN mkbet_paris p ON v.pari_id = p.id
        WHERE v.mkbet_participant_id = ? AND p.annee = ?
    ");
    $stmt->execute([$participant_id, $annee]);
    $rows = $stmt->fetchAll(PDO::FETCH_ASSOC);

    $votes = [];
    foreach ($rows as $row) {
        $votes[$row['pari_id']] = $row['option_id'];
    }

    echo json_encode([
        'success' => true,
        'votes' => $votes,
        'participant_id' => (int)$participant_id
    ]);

} catch (Exception $e) {
    echo json_encode(['success' => false, 'error' => $e->getMessage()]);
}
?>

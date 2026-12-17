<?php
header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: *');

require_once 'config.php';

$input = json_decode(file_get_contents('php://input'), true);

$participant_id = $input['participant_id'] ?? null;
$participant_nom = $input['participant_nom'] ?? null;
$votes = $input['votes'] ?? [];
$votes_a_supprimer = $input['votes_a_supprimer'] ?? [];   // ⬅️ NOUVEAU
$annee = $input['annee'] ?? null;

// ⬅️ MODIFIÉ : on accepte même si "votes" est vide, tant qu'il y a quelque chose à faire
if ((empty($votes) && empty($votes_a_supprimer)) || !$annee) {
    echo json_encode(['success' => false, 'error' => 'Données manquantes']);
    exit;
}

try {
    $pdo = getDB();
    $pdo->beginTransaction();

    // Gérer le participant (inchangé)
    if ($participant_nom) {
        $stmt = $pdo->prepare("SELECT id FROM participants WHERE nom = ?");
        $stmt->execute([$participant_nom]);
        $participantPrincipal = $stmt->fetch();

        if ($participantPrincipal) {
            $participant_id = $participantPrincipal['id'];

            $stmt = $pdo->prepare("SELECT id FROM mkbet_participants WHERE id = ?");
            $stmt->execute([$participant_id]);
            $existingMkbet = $stmt->fetch();

            if (!$existingMkbet) {
                $stmt = $pdo->prepare("INSERT INTO mkbet_participants (id, nom) VALUES (?, ?)");
                $stmt->execute([$participant_id, $participant_nom]);
            }
        } else {
            $stmt = $pdo->prepare("SELECT id FROM mkbet_participants WHERE nom = ?");
            $stmt->execute([$participant_nom]);
            $existingMkbet = $stmt->fetch();

            if ($existingMkbet) {
                $participant_id = $existingMkbet['id'];
            } else {
                $stmt = $pdo->prepare("INSERT INTO mkbet_participants (nom) VALUES (?)");
                $stmt->execute([$participant_nom]);
                $participant_id = $pdo->lastInsertId();
            }
        }
    }

    if (!$participant_id) {
        throw new Exception('Participant non identifié');
    }

    // ✅ UPSERT : ajoute ou remplace le vote pour chaque pari sélectionné
    if (!empty($votes)) {
        $stmt = $pdo->prepare("
            INSERT INTO mkbet_votes (pari_id, option_id, mkbet_participant_id)
            VALUES (?, ?, ?)
            ON DUPLICATE KEY UPDATE 
                option_id = VALUES(option_id),
                date_vote = CURRENT_TIMESTAMP
        ");

        foreach ($votes as $pari_id => $option_id) {
            $stmt->execute([$pari_id, $option_id, $participant_id]);
        }
    }

    // ✅ NOUVEAU : supprime les votes désélectionnés (sans remplacement)
    if (!empty($votes_a_supprimer)) {
        $placeholders = implode(',', array_fill(0, count($votes_a_supprimer), '?'));
        $stmt = $pdo->prepare("
            DELETE FROM mkbet_votes 
            WHERE mkbet_participant_id = ? 
            AND pari_id IN ($placeholders)
        ");
        $stmt->execute(array_merge([$participant_id], $votes_a_supprimer));
    }

    
    $pdo->commit();
    
    echo json_encode([
        'success' => true,
        'participant_id' => $participant_id,
        'nb_votes' => count($votes),
        'nb_supprimes' => count($votes_a_supprimer)
    ]);
    
} catch (Exception $e) {
    if (isset($pdo)) {
        $pdo->rollBack();
    }
    echo json_encode([
        'success' => false,
        'error' => $e->getMessage()
    ]);
}
?>
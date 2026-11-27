<?php
header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: *');

require_once 'config.php';

$input = json_decode(file_get_contents('php://input'), true);

$participant_id = $input['participant_id'] ?? null;
$participant_nom = $input['participant_nom'] ?? null;
$votes = $input['votes'] ?? [];
$annee = $input['annee'] ?? null;

if (empty($votes) || !$annee) {
    echo json_encode(['success' => false, 'error' => 'Données manquantes']);
    exit;
}

try {
    $pdo = getDB();
    $pdo->beginTransaction();
    
    // Gérer le participant
    if ($participant_nom) {
        // 1. Chercher dans la table participants principale
        $stmt = $pdo->prepare("SELECT id FROM participants WHERE nom = ?");
        $stmt->execute([$participant_nom]);
        $participantPrincipal = $stmt->fetch();
        
        if ($participantPrincipal) {
            // Le participant existe dans la table principale
            $participant_id = $participantPrincipal['id'];
            
            // Vérifier s'il existe déjà dans mkbet_participants
            $stmt = $pdo->prepare("SELECT id FROM mkbet_participants WHERE id = ?");
            $stmt->execute([$participant_id]);
            $existingMkbet = $stmt->fetch();
            
            if (!$existingMkbet) {
                // Créer dans mkbet_participants avec le MÊME ID
                $stmt = $pdo->prepare("INSERT INTO mkbet_participants (id, nom) VALUES (?, ?)");
                $stmt->execute([$participant_id, $participant_nom]);
            }
        } else {
            // Le participant n'existe pas dans participants
            // Vérifier s'il existe dans mkbet_participants
            $stmt = $pdo->prepare("SELECT id FROM mkbet_participants WHERE nom = ?");
            $stmt->execute([$participant_nom]);
            $existingMkbet = $stmt->fetch();
            
            if ($existingMkbet) {
                // Il existe déjà dans mkbet_participants
                $participant_id = $existingMkbet['id'];
            } else {
                // Créer UNIQUEMENT dans mkbet_participants
                $stmt = $pdo->prepare("INSERT INTO mkbet_participants (nom) VALUES (?)");
                $stmt->execute([$participant_nom]);
                $participant_id = $pdo->lastInsertId();
            }
        }
    }
    
    if (!$participant_id) {
        throw new Exception('Participant non identifié');
    }
    
    // Supprimer les anciens votes du participant pour cette année
    $stmt = $pdo->prepare("
        DELETE v FROM mkbet_votes v
        INNER JOIN mkbet_paris p ON v.pari_id = p.id
        WHERE v.mkbet_participant_id = ? AND p.annee = ?
    ");
    $stmt->execute([$participant_id, $annee]);
    
    // Insérer les nouveaux votes
    $stmt = $pdo->prepare("
        INSERT INTO mkbet_votes (pari_id, option_id, mkbet_participant_id)
        VALUES (?, ?, ?)
    ");
    
    foreach ($votes as $pari_id => $option_id) {
        $stmt->execute([$pari_id, $option_id, $participant_id]);
    }
    
    $pdo->commit();
    
    echo json_encode([
        'success' => true,
        'participant_id' => $participant_id,
        'nb_votes' => count($votes)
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

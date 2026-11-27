<?php

require_once 'config.php';

header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: *');

try {
    $pdo = getDB();
    
    // Forcer la collation utf8mb4_unicode_ci pour les deux tables
    $stmt = $pdo->query("
        SELECT id, nom COLLATE utf8mb4_unicode_ci as nom
        FROM participants
        UNION
        SELECT id, nom COLLATE utf8mb4_unicode_ci as nom
        FROM mkbet_participants
        ORDER BY id ASC
    ");
    
    $participants = $stmt->fetchAll(PDO::FETCH_ASSOC);
    
    echo json_encode([
        'success' => true,
        'participants' => $participants
    ]);
    
} catch (PDOException $e) {
    http_response_code(500);
    echo json_encode([
        'success' => false,
        'error' => $e->getMessage()
    ]);
}
?>

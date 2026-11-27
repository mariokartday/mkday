<?php
header('Content-Type: application/json; charset=utf-8');

// Connexion à la base de données
require_once 'config.php';

try {
    $pdo = getDB();
} catch(PDOException $e) {
    echo json_encode(['error' => 'Erreur de connexion : ' . $e->getMessage()]);
    exit;
}

// Récupérer l'année
$annee = isset($_GET['annee']) ? (int)$_GET['annee'] : 2024;

// ✅ Récupérer les informations de l'édition
$stmt = $pdo->prepare("SELECT annee, date, lieu, nombre_participants FROM editions WHERE annee = ?");
$stmt->execute([$annee]);
$edition = $stmt->fetch(PDO::FETCH_ASSOC);

// Récupérer les consoles
// $stmt = $pdo->query("SELECT * FROM consoles ORDER BY ordre");
// $consoles = $stmt->fetchAll(PDO::FETCH_ASSOC);

// Récupérer uniquement les consoles jouées cette année
$stmt = $pdo->prepare("
    SELECT DISTINCT c.* 
    FROM consoles c
    JOIN performances perf ON c.id = perf.console_id
    WHERE perf.annee = ?
    ORDER BY c.ordre
");
$stmt->execute([$annee]);
$consoles = $stmt->fetchAll(PDO::FETCH_ASSOC);


// Récupérer les performances avec calcul des points totaux
$sql = "
SELECT 
    p.id as participant_id,
    p.nom,
    COALESCE(t.nombre_titres, 0) as titres,
    SUM(perf.score_obtenu) as points_total,
    pa.rang as rang_reel
FROM participants p
JOIN performances perf ON p.id = perf.participant_id
LEFT JOIN titres t ON p.id = t.participant_id AND t.annee = perf.annee
LEFT JOIN participations pa ON p.id = pa.participant_id AND pa.annee = perf.annee
WHERE perf.annee = ?
GROUP BY p.id, p.nom, t.nombre_titres, pa.rang
ORDER BY points_total DESC, pa.rang ASC, p.nom ASC
";

$stmt = $pdo->prepare($sql);
$stmt->execute([$annee]);
$joueurs = $stmt->fetchAll(PDO::FETCH_ASSOC);

// ✅ Forcer le cast en float pour les points
foreach ($joueurs as &$joueur) {
    $joueur['points_total'] = (float) $joueur['points_total'];
}
unset($joueur);

// Récupérer les performances détaillées
$performances = [];
foreach ($joueurs as $joueur) {
    $stmt = $pdo->prepare("
        SELECT 
            c.id as console_id,
            c.classe_css,
            perf.score_obtenu,
            perf.score_total
        FROM performances perf
        JOIN consoles c ON perf.console_id = c.id
        WHERE perf.participant_id = ? AND perf.annee = ?
        ORDER BY c.ordre
    ");
    $stmt->execute([$joueur['participant_id'], $annee]);
    $perfs = $stmt->fetchAll(PDO::FETCH_ASSOC);
    
    // ✅ Forcer le cast en float pour les scores
    foreach ($perfs as &$perf) {
        $perf['score_obtenu'] = (float) $perf['score_obtenu'];
        $perf['score_total'] = (float) $perf['score_total'];
    }
    unset($perf);
    
    $performances[$joueur['participant_id']] = $perfs;
}


// ✅ Retourner les données en JSON avec les infos de l'édition
echo json_encode([
    'edition' => $edition,
    'consoles' => $consoles,
    'joueurs' => $joueurs,
    'performances' => $performances
], JSON_UNESCAPED_UNICODE | JSON_PRESERVE_ZERO_FRACTION);


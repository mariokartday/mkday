<?php

require_once 'config.php';

header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: *');

try {
    $pdo = getDB();
    $action = $_GET['action'] ?? 'classement';

    // ========================================
    // ACTION : CLASSEMENT DERNIÈRE ÉDITION
    // ========================================
    if ($action === 'classement') {

        $stmt = $pdo->query("SELECT MAX(annee) as derniere_annee FROM participations WHERE rang IS NOT NULL");
        $row  = $stmt->fetch(PDO::FETCH_ASSOC);
        $derniere_annee = (int)$row['derniere_annee'];

        $sql = "
            SELECT 
                p.id,
                p.nom,
                pa.rang,
                COALESCE(SUM(perf.score_obtenu), 0) AS points,
                COALESCE(t.nombre_titres, 0) AS nb_titres
            FROM participants p
            JOIN participations pa 
                ON pa.participant_id = p.id
                AND pa.annee = :annee1
            LEFT JOIN performances perf
                ON perf.participant_id = p.id
                AND perf.annee = :annee2
            LEFT JOIN titres t
                ON t.participant_id = p.id
                AND t.annee = :annee3
            WHERE pa.rang IS NOT NULL
            GROUP BY p.id, p.nom, pa.rang, t.nombre_titres
            ORDER BY pa.rang ASC
        ";

        $stmt = $pdo->prepare($sql);
        $stmt->execute([
            ':annee1' => $derniere_annee,
            ':annee2' => $derniere_annee,
            ':annee3' => $derniere_annee,
        ]);
        $rows = $stmt->fetchAll(PDO::FETCH_ASSOC);

        $classement = array_map(function($joueur) {
            return [
                'id'        => (int)$joueur['id'],
                'nom'       => $joueur['nom'],
                'rang'      => (int)$joueur['rang'],
                'points'    => (int)$joueur['points'],
                'nb_titres' => (int)$joueur['nb_titres'],
            ];
        }, $rows);

        echo json_encode([
            'success'    => true,
            'annee'      => $derniere_annee,
            'classement' => $classement
        ], JSON_UNESCAPED_UNICODE);
        exit;
    }

    // ========================================
    // ACTION : HALL OF FAME
    // ========================================
    elseif ($action === 'hall_of_fame') {

        // Récupérer l'année de la dernière édition
        $stmt = $pdo->query("
            SELECT MAX(annee) as derniere_annee 
            FROM participations 
            WHERE rang IS NOT NULL
        ");
        $row = $stmt->fetch(PDO::FETCH_ASSOC);
        $derniere_annee = (int)$row['derniere_annee'];

        // Récupérer le(s) vainqueur(s) de la dernière édition
        $stmt = $pdo->prepare("
            SELECT participant_id 
            FROM participations 
            WHERE annee = :annee AND rang = 1
        ");
        $stmt->execute([':annee' => $derniere_annee]);
        $vainqueurs = array_map('intval', $stmt->fetchAll(PDO::FETCH_COLUMN));

        // Récupérer les titres cumulés à la dernière année connue par participant
        $sql = "
            SELECT 
                p.id,
                p.nom,
                t.nombre_titres AS nb_titres,
                t.annee AS annee_titre
            FROM participants p
            JOIN titres t ON p.id = t.participant_id
            WHERE t.annee = (
                SELECT MAX(t2.annee)
                FROM titres t2
                WHERE t2.participant_id = p.id
            )
        ";
        $stmt = $pdo->query($sql);
        $hof  = $stmt->fetchAll(PDO::FETCH_ASSOC);

        // Construire un tableau indexé par participant_id
        $hofById = [];
        foreach ($hof as $row) {
            $hofById[(int)$row['id']] = $row;
        }

        // Récupérer toutes les entrées de titres triées par année ASC
        $stmt = $pdo->query("
            SELECT participant_id, annee, nombre_titres 
            FROM titres 
            ORDER BY annee ASC
        ");
        $tousLesTitres = $stmt->fetchAll(PDO::FETCH_ASSOC);

        // Indexer : [participant_id][n] => première année où le participant avait >= n titres
        // La table stockant les titres AVANT l'édition, l'année réelle d'obtention
        // du Nième titre = la première année où nombre_titres >= N dans la table
        $anneeAtteinte = [];
        foreach ($tousLesTitres as $t) {
            $pid   = (int)$t['participant_id'];
            $nb    = (int)$t['nombre_titres'];
            $annee = (int)$t['annee'];

            // Pour chaque palier de 1 à nb, si pas encore enregistré
            for ($i = 1; $i <= $nb; $i++) {
                if (!isset($anneeAtteinte[$pid][$i])) {
                    $anneeAtteinte[$pid][$i] = $annee-1;
                }
            }
        }

        // Ajouter +1 au(x) vainqueur(s) + forcer l'année d'atteinte
        foreach ($vainqueurs as $vid) {
            if (isset($hofById[$vid])) {
                // Vainqueur existant : +1
                $hofById[$vid]['nb_titres']   = (int)$hofById[$vid]['nb_titres'] + 1;
                $hofById[$vid]['annee_titre'] = $derniere_annee;
            } else {
                // Nouveau vainqueur sans historique dans titres
                $stmt = $pdo->prepare("SELECT id, nom FROM participants WHERE id = :id");
                $stmt->execute([':id' => $vid]);
                $participant = $stmt->fetch(PDO::FETCH_ASSOC);

                if ($participant) {
                    $hofById[$vid] = [
                        'id'          => (int)$participant['id'],
                        'nom'         => $participant['nom'],
                        'nb_titres'   => 1,
                        'annee_titre' => $derniere_annee,
                    ];
                }
            }

            // Forcer l'année d'atteinte du nouveau total
            $nouveauNb = (int)$hofById[$vid]['nb_titres'];
            $anneeAtteinte[$vid][$nouveauNb] = $derniere_annee;
        }

        $hof = array_values($hofById);

        // Tri : nb_titres DESC, puis première année d'atteinte ASC, puis alphabétique
        usort($hof, function($a, $b) use ($anneeAtteinte) {
            $nbA = (int)$a['nb_titres'];
            $nbB = (int)$b['nb_titres'];

            // 1. Nombre de titres décroissant
            if ($nbB !== $nbA) {
                return $nbB - $nbA;
            }

            // 2. Celui qui a atteint ce nombre en premier
            $idA    = (int)$a['id'];
            $idB    = (int)$b['id'];
            $anneeA = $anneeAtteinte[$idA][$nbA] ?? 9999;
            $anneeB = $anneeAtteinte[$idB][$nbB] ?? 9999;

            if ($anneeA !== $anneeB) {
                return $anneeA - $anneeB;
            }

            // 3. Alphabétique en dernier recours
            return strcmp($a['nom'], $b['nom']);
        });

        // Ajouter le flag est_vainqueur_recent
        $hof = array_map(function($row) use ($vainqueurs) {
            return [
                'id'                   => (int)$row['id'],
                'nom'                  => $row['nom'],
                'nb_titres'            => (int)$row['nb_titres'],
                'est_vainqueur_recent' => in_array((int)$row['id'], $vainqueurs),
            ];
        }, $hof);

        echo json_encode([
            'success'      => true,
            'hall_of_fame' => $hof
        ], JSON_UNESCAPED_UNICODE);
        exit;
    }

    echo json_encode([
        'success' => false,
        'message' => 'Action inconnue'
    ], JSON_UNESCAPED_UNICODE);

} catch (Exception $e) {
    http_response_code(500);
    echo json_encode([
        'error'   => true,
        'message' => $e->getMessage()
    ], JSON_UNESCAPED_UNICODE);
}
?>

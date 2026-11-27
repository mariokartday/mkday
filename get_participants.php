<?php
require_once 'config.php';

header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: *');

try {
    $pdo = getDB();
    
    $query = "
        SELECT 
            p.id,
            p.nom,
            p.photo,
            
            -- Nombre total de participations
            COUNT(DISTINCT pa.annee) as nb_participations,
            GROUP_CONCAT(DISTINCT pa.annee ORDER BY pa.annee SEPARATOR ', ') as annees_participation,
            
            -- Première et dernière participation
            MIN(pa.annee) as premiere_participation,
            MAX(pa.annee) as derniere_participation,
            
            -- Nombre de titres (rang = 1)
            SUM(CASE WHEN pa.rang = 1 THEN 1 ELSE 0 END) as nb_titres,
            GROUP_CONCAT(DISTINCT CASE WHEN pa.rang = 1 THEN pa.annee END ORDER BY pa.annee SEPARATOR ', ') as annees_titres,
            
            -- Meilleur rang (ignorer les NULL)
            MIN(pa.rang) as meilleur_rang,
            GROUP_CONCAT(DISTINCT CASE WHEN pa.rang = (SELECT MIN(rang) FROM participations WHERE participant_id = p.id AND rang IS NOT NULL) THEN pa.annee END ORDER BY pa.annee SEPARATOR ', ') as annees_meilleur_rang,
            
            -- Pire rang (ignorer les NULL)
            MAX(pa.rang) as pire_rang,
            GROUP_CONCAT(DISTINCT CASE WHEN pa.rang = (SELECT MAX(rang) FROM participations WHERE participant_id = p.id AND rang IS NOT NULL) THEN pa.annee END ORDER BY pa.annee SEPARATOR ', ') as annees_pire_rang,
            
            -- Rang moyen (ignorer les NULL)
            ROUND(AVG(CASE WHEN pa.rang IS NOT NULL THEN pa.rang END), 2) as rang_moyen,
            
            -- Nombre de participations avec rang connu
            SUM(CASE WHEN pa.rang IS NOT NULL THEN 1 ELSE 0 END) as nb_participations_avec_rang,
            
            -- Nombre de participations avec rang inconnu
            SUM(CASE WHEN pa.rang IS NULL THEN 1 ELSE 0 END) as nb_participations_sans_rang,
            
            -- Années avec rang inconnu
            GROUP_CONCAT(DISTINCT CASE WHEN pa.rang IS NULL THEN pa.annee END ORDER BY pa.annee SEPARATOR ', ') as annees_rang_inconnu,
            
            -- Nombre moyen de participants (UNIQUEMENT pour les années où le rang est connu)
            (
                SELECT ROUND(AVG(e2.nombre_participants), 2)
                FROM participations pa2
                JOIN editions e2 ON pa2.annee = e2.annee
                WHERE pa2.participant_id = p.id
                AND pa2.rang IS NOT NULL
            ) as nb_participants_moyen,
            
            -- Nombre moyen de participants (TOUTES les années, même celles avec rang inconnu)
            (
                SELECT ROUND(AVG(e3.nombre_participants), 2)
                FROM participations pa3
                JOIN editions e3 ON pa3.annee = e3.annee
                WHERE pa3.participant_id = p.id
            ) as nb_participants_moyen_total
            
        FROM participants p
        LEFT JOIN participations pa ON p.id = pa.participant_id
        LEFT JOIN editions e ON pa.annee = e.annee
        GROUP BY p.id, p.nom, p.photo
        HAVING nb_participations > 0
        ORDER BY 
            nb_participations DESC,           -- 1. Nombre de participations (décroissant)
            derniere_participation DESC,      -- 2. Dernière participation (décroissant = plus tard)
            premiere_participation ASC,       -- 3. Première participation (croissant = plus tôt)
            nb_titres DESC                    -- 4. Nb titre (decroissant)
    ";
    
    $stmt = $pdo->query($query);
    $participants = $stmt->fetchAll();
    
    // Traiter les données
    foreach ($participants as &$participant) {
        // Vérifier si l'image existe
        if (!empty($participant['photo']) && !file_exists(__DIR__ . '/' . $participant['photo'])) {
            $participant['photo'] = 'photoID/missing.png';
        }
        if (empty($participant['photo'])) {
            $participant['photo'] = 'photoID/missing.png';
        }
        
        // Nettoyer les NULL
        $participant['annees_titres'] = $participant['annees_titres'] ?? '';
        $participant['annees_meilleur_rang'] = $participant['annees_meilleur_rang'] ?? '';
        $participant['annees_pire_rang'] = $participant['annees_pire_rang'] ?? '';
        $participant['annees_rang_inconnu'] = $participant['annees_rang_inconnu'] ?? '';
        
        // Si TOUS les rangs sont inconnus
        $participant['tous_rangs_inconnus'] = ($participant['nb_participations_sans_rang'] == $participant['nb_participations']);
        
        // Si tous les rangs sont inconnus, utiliser le nombre moyen total
        if ($participant['tous_rangs_inconnus']) {
            $participant['nb_participants_moyen'] = $participant['nb_participants_moyen_total'];
        }
        
        // Convertir les entiers en nombres
        $participant['nb_participations'] = (int)$participant['nb_participations'];
        $participant['nb_titres'] = (int)$participant['nb_titres'];
        $participant['nb_participations_avec_rang'] = (int)$participant['nb_participations_avec_rang'];
        $participant['nb_participations_sans_rang'] = (int)$participant['nb_participations_sans_rang'];
        $participant['premiere_participation'] = (int)$participant['premiere_participation'];
        $participant['derniere_participation'] = (int)$participant['derniere_participation'];
        $participant['meilleur_rang'] = $participant['meilleur_rang'] ? (int)$participant['meilleur_rang'] : null;
        $participant['pire_rang'] = $participant['pire_rang'] ? (int)$participant['pire_rang'] : null;
        $participant['rang_moyen'] = $participant['rang_moyen'] ? (float)$participant['rang_moyen'] : null;
        $participant['nb_participants_moyen'] = $participant['nb_participants_moyen'] ? (float)$participant['nb_participants_moyen'] : null;
    }
    
    echo json_encode($participants, JSON_UNESCAPED_UNICODE | JSON_PRETTY_PRINT);
    
} catch (Exception $e) {
    http_response_code(500);
    echo json_encode([
        'error' => true,
        'message' => $e->getMessage()
    ], JSON_UNESCAPED_UNICODE);
}
?>

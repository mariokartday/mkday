-- Requête pour obtenir toutes les statistiques des participants
SELECT 
    p.id,
    p.nom,
    p.photo,
    COUNT(pa.annee) AS nombre_participations,
    GROUP_CONCAT(pa.annee ORDER BY pa.annee SEPARATOR ', ') AS annees_participations,
    SUM(CASE WHEN pa.rang = 1 THEN 1 ELSE 0 END) AS titres,
    GROUP_CONCAT(CASE WHEN pa.rang = 1 THEN pa.annee END ORDER BY pa.annee SEPARATOR ', ') AS annees_titres,
    MIN(pa.rang) AS meilleur_rang,
    GROUP_CONCAT(CASE WHEN pa.rang = (SELECT MIN(rang) FROM participations WHERE participant_id = p.id) 
                 THEN pa.annee END ORDER BY pa.annee SEPARATOR ', ') AS annees_meilleur_rang,
    MAX(pa.rang) AS pire_rang,
    GROUP_CONCAT(CASE WHEN pa.rang = (SELECT MAX(rang) FROM participations WHERE participant_id = p.id) 
                 THEN pa.annee END ORDER BY pa.annee SEPARATOR ', ') AS annees_pire_rang,
    ROUND(AVG(pa.rang), 2) AS rang_moyen
FROM participants p
LEFT JOIN participations pa ON p.id = pa.participant_id
GROUP BY p.id, p.nom, p.photo
ORDER BY p.id;

-- Requête pour obtenir le classement d'une année spécifique
SELECT 
    p.nom,
    pa.rang,
    pa.annee
FROM participations pa
JOIN participants p ON pa.participant_id = p.id
WHERE pa.annee = 2025
ORDER BY pa.rang;

-- Requête pour obtenir l'historique d'un participant
SELECT 
    pa.annee,
    pa.rang
FROM participations pa
WHERE pa.participant_id = 1
ORDER BY pa.annee;

<?php
// Connexion à la base de données
require_once 'config.php';

try {
    $pdo = getDB();
} catch (PDOException $e) {
    die("Erreur de connexion : " . $e->getMessage());
}

// Récupérer l'année depuis l'URL (par défaut 2024)
$annee = isset($_GET['annee']) ? (int) $_GET['annee'] : 2024;

// Fonction pour générer le tableau d'une édition
function genererTableau($pdo, $annee)
{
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


    return [
        'consoles' => $consoles,
        'joueurs' => $joueurs,
        'performances' => $performances
    ];
}

// Générer le tableau
$data = genererTableau($pdo, $annee);

// Récupérer les infos de l'édition
$stmt = $pdo->prepare("SELECT * FROM editions WHERE annee = ?");
$stmt->execute([$annee]);
$edition = $stmt->fetch(PDO::FETCH_ASSOC);
?>

<!DOCTYPE html>
<html lang="fr">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Tableau Edition <?= $annee ?></title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
    <link rel="stylesheet" href="style.css">
</head>

<body>
    <div class="container mt-4">
        <h2 class="text-center mb-4">Edition <?= $annee ?></h2>
        <?php if ($edition): ?>
            <p class="text-center text-muted">
                <?= $edition['nombre_participants'] ?> participants -
                <?= $edition['lieu'] ?> -
                <?= $edition['date'] ? date('d/m/Y', strtotime($edition['date'])) : 'Date inconnue' ?>
            </p>
        <?php endif; ?>

        <div class="card">
            <div class="card-body p-0">
                <div class="table-responsive">
                    <table class="table table-bordered mb-0 historique-table">
                        <thead>
                            <tr>
                                <th rowspan="2" class="text-center align-middle fw-bold" style="width: 50px;">#</th>
                                <th rowspan="2" class="text-center align-middle fw-bold" style="width: 200px;">Joueur
                                </th>
                                <th rowspan="2" class="text-center align-middle fw-bold" style="width: 80px;">Points
                                </th>
                                <?php foreach ($data['consoles'] as $console): ?>
                                    <th colspan="2" class="text-center fw-bold <?= $console['classe_css'] ?>">
                                        <?= htmlspecialchars($console['nom']) ?>
                                    </th>
                                <?php endforeach; ?>
                            </tr>
                            <tr>
                                <?php foreach ($data['consoles'] as $console): ?>
                                    <th class="text-center fw-bold <?= $console['classe_css'] ?>">Score</th>
                                    <th class="text-center fw-bold <?= $console['classe_css'] ?>">%</th>
                                <?php endforeach; ?>
                            </tr>
                        </thead>
                        <tbody>
                            <?php
                            $rang = 1;
                            foreach ($data['joueurs'] as $joueur):
                                ?>
                                <tr data-rank="<?= $rang ?>">
                                    <td class="text-center"><?= $rang ?></td>
                                    <td>
                                        <?= htmlspecialchars($joueur['nom']) ?>
                                        <?php if ($joueur['titres'] > 0): ?>
                                            <span class="titres-desktop">
                                                <?php for ($i = 0; $i < $joueur['titres']; $i++): ?>
                                                    <i class="bi bi-star-fill text-warning"></i>
                                                <?php endfor; ?>
                                            </span>
                                            <sup class="titres-mobile"><?= $joueur['titres'] ?></sup>
                                        <?php endif; ?>
                                    </td>
                                    <td class="text-center fw-bold">
                                        <?= rtrim(rtrim(number_format($joueur['points_total'], 1, '.', ''), '0'), '.') ?>
                                    </td>



                                    <?php
                                    $perfs = $data['performances'][$joueur['participant_id']];
                                    foreach ($perfs as $perf):
                                        ?>
                                        <td class="text-center fraction <?= $perf['classe_css'] ?>">
                                            <?= rtrim(rtrim(number_format($perf['score_obtenu'], 1, '.', ''), '0'), '.') ?>/<?= rtrim(rtrim(number_format($perf['score_total'], 1, '.', ''), '0'), '.') ?>
                                        </td>

                                        <td class="text-center percentage <?= $perf['classe_css'] ?>">
                                            <?= $perf['score_total'] > 0 ? round(($perf['score_obtenu'] / $perf['score_total']) * 100) : 0 ?>%
                                        </td>
                                    <?php endforeach; ?>
                                </tr>
                                <?php
                                $rang++;
                            endforeach;
                            ?>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>

        <!-- Navigation entre éditions -->
        <div class="text-center mt-4">
            <?php
            $stmt = $pdo->query("SELECT annee FROM editions ORDER BY annee");
            $editions = $stmt->fetchAll(PDO::FETCH_COLUMN);

            foreach ($editions as $ed):
                ?>
                <a href="?annee=<?= $ed ?>"
                    class="btn btn-sm <?= $ed == $annee ? 'btn-primary' : 'btn-outline-primary' ?> m-1">
                    <?= $ed ?>
                </a>
            <?php endforeach; ?>
        </div>
    </div>

    <script>
        // ✅ Coloration automatique des pourcentages ET des fractions + Traits de séparation
        document.addEventListener('DOMContentLoaded', function () {
            function calculerPourcentage(texte) {
                if (texte.includes('%')) {
                    return parseFloat(texte.replace('%', '')); // ✅ parseFloat au lieu de parseInt
                }

                if (texte.includes('/')) {
                    const parts = texte.split('/');
                    const numerateur = parseFloat(parts[0]); // ✅ parseFloat au lieu de parseInt
                    const denominateur = parseFloat(parts[1]); // ✅ parseFloat au lieu de parseInt

                    if (denominateur === 0) return 0;
                    return Math.round((numerateur / denominateur) * 100);
                }

                return null;
            }


            function appliquerCouleur(cell, pourcentage) {
                if (pourcentage === null) return;

                if (pourcentage === 100) {
                    cell.style.color = '#FFD700';
                    cell.style.fontWeight = 'bold';
                } else if (pourcentage > 50) {
                    cell.style.color = '#007bff';
                } else if (pourcentage < 50) {
                    cell.style.color = '#dc3545';
                } else if (pourcentage === 50) {
                    cell.style.color = '#000';
                }
            }

            const percentageCells = document.querySelectorAll('.percentage');
            percentageCells.forEach(cell => {
                const texte = cell.textContent.trim();
                const pourcentage = calculerPourcentage(texte);
                appliquerCouleur(cell, pourcentage);
            });

            const fractionCells = document.querySelectorAll('.fraction');
            fractionCells.forEach(cell => {
                const texte = cell.textContent.trim();
                const pourcentage = calculerPourcentage(texte);
                appliquerCouleur(cell, pourcentage);
            });

            const rows = document.querySelectorAll('.historique-table tbody tr');
            const totalRows = rows.length;

            if (totalRows >= 3) {
                rows[2].style.borderBottom = '3px solid #007bff';
            }

            if (totalRows >= 3) {
                const indexTraitRouge = totalRows - 3;
                if (indexTraitRouge > 2) {
                    rows[indexTraitRouge].style.borderTop = '3px solid #dc3545';
                }
            }
        });
    </script>
</body>

</html>
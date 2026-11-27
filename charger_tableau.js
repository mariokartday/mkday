/**
 * Charge et affiche un tableau d'édition Mario Kart
 * @param {number} annee - L'année de l'édition à charger
 * @param {string} containerId - L'ID du conteneur où insérer le tableau
 */
async function chargerTableauEdition(annee, containerId) {
    try {
        const response = await fetch(`get_tableau_json.php?annee=${annee}`);
        const data = await response.json();

        if (data.error) {
            console.error('Erreur:', data.error);
            document.getElementById(containerId).innerHTML =
                `<div class="alert alert-danger">Erreur lors du chargement des données : ${data.error}</div>`;
            return;
        }

        // Générer le tableau complet
        const tableauHTML = genererTableauHTML(data);
        document.getElementById(containerId).innerHTML = tableauHTML;

        // Appliquer les styles (couleurs, traits)
        appliquerStylesTableau(containerId);

    } catch (error) {
        console.error('Erreur lors du chargement du tableau:', error);
        document.getElementById(containerId).innerHTML =
            `<div class="alert alert-danger">Erreur de connexion au serveur</div>`;
    }
}

/**
 * Génère le HTML complet du tableau
 */
function genererTableauHTML(data) {
    let html = `
        <div class="container mt-4">
            <div class="card">
                <div class="card-body p-0">
                    <div class="table-responsive">
                        <table class="table table-bordered mb-0 historique-table">
                            <thead>
                                <tr>
                                    <th rowspan="2" class="text-center align-middle fw-bold" style="width: 50px;">#</th>
                                    <th rowspan="2" class="text-center align-middle fw-bold" style="width: 200px;">Joueur</th>
                                    <th rowspan="2" class="text-center align-middle fw-bold" style="width: 80px;">Points</th>
    `;

    // En-têtes des consoles
    data.consoles.forEach(console => {
        html += `<th colspan="2" class="text-center fw-bold ${console.classe_css}">${console.nom}</th>`;
    });

    html += `</tr><tr>`;

    // Sous-en-têtes (Score / %)
    data.consoles.forEach(console => {
        html += `
            <th class="text-center fw-bold ${console.classe_css}">Score</th>
            <th class="text-center fw-bold ${console.classe_css}">%</th>
        `;
    });

    html += `</tr></thead><tbody>`;

    // Lignes de joueurs
    let rang = 1;
    data.joueurs.forEach(joueur => {
        html += `<tr data-rank="${rang}">`;
        html += `<td class="text-center">${rang}</td>`;

        // Nom + titres
        html += `<td>${joueur.nom}`;
        if (joueur.titres > 0) {
            html += `<span class="titres-desktop">`;
            for (let i = 0; i < joueur.titres; i++) {
                html += `<i class="bi bi-star-fill text-warning"></i>`;
            }
            html += `</span>`;
            html += `<sup class="titres-mobile">${joueur.titres}</sup>`;
        }
        html += `</td>`;

        // Points totaux
        html += `<td class="text-center fw-bold">${joueur.points_total}</td>`;

        // Performances par console
        const perfs = data.performances[joueur.participant_id];
        perfs.forEach(perf => {
            const pourcentage = perf.score_total > 0
                ? Math.round((perf.score_obtenu / perf.score_total) * 100)
                : 0;

            html += `<td class="text-center fraction ${perf.classe_css}">${perf.score_obtenu}/${perf.score_total}</td>`;
            html += `<td class="text-center percentage ${perf.classe_css}">${pourcentage}%</td>`;
        });

        html += `</tr>`;
        rang++;
    });
    html += `</tbody></table></div>`;

    html += `</div></div>`; // ferme card-body et card

    // ✅ Ajouter les informations d'édition (date et lieu) EN DEHORS de la card
    if (data.edition) {
        const infos = [];

        if (data.edition.date) {
            const dateObj = new Date(data.edition.date);
            const options = { year: 'numeric', month: 'long', day: 'numeric' };
            const dateFormatee = dateObj.toLocaleDateString('fr-FR', options);
            infos.push(dateFormatee);
        }

        if (data.edition.lieu) {
            infos.push(data.edition.lieu);
        }

        if (infos.length > 0) {
            html += `<div class="info-edition">${infos.join(' • ')}</div>`;
        }
    }

    html += `</div>`; // ferme container



    return html;
}


/**
 * Applique les styles (couleurs et traits de séparation)
 */
function appliquerStylesTableau(containerId) {
    const container = document.getElementById(containerId);

    // Fonction pour calculer le pourcentage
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


    // Fonction pour appliquer la couleur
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

    // Colorer les pourcentages
    const percentageCells = container.querySelectorAll('.percentage');
    percentageCells.forEach(cell => {
        const texte = cell.textContent.trim();
        const pourcentage = calculerPourcentage(texte);
        appliquerCouleur(cell, pourcentage);
    });

    // Colorer les fractions
    const fractionCells = container.querySelectorAll('.fraction');
    fractionCells.forEach(cell => {
        const texte = cell.textContent.trim();
        const pourcentage = calculerPourcentage(texte);
        appliquerCouleur(cell, pourcentage);
    });

    // Ajouter les traits de séparation
    const rows = container.querySelectorAll('.historique-table tbody tr');
    const totalRows = rows.length;

    if (totalRows >= 3) {
        // Trait bleu après le 3ème
        rows[2].style.borderBottom = '3px solid #007bff';
    }

    if (totalRows >= 3) {
        // Trait rouge avant les 3 derniers
        const indexTraitRouge = totalRows - 3;
        if (indexTraitRouge > 2) {
            rows[indexTraitRouge].style.borderTop = '3px solid #dc3545';
        }
    }
}

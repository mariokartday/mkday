// ========================================
// SIDEBAR : CLASSEMENT + HALL OF FAME
// ========================================

document.addEventListener('DOMContentLoaded', async () => {
    await Promise.all([
        chargerClassementSidebar(),
        chargerHallOfFame()
    ]);
});

// ----------------------------------------
// CLASSEMENT DERNIÈRE ÉDITION
// ----------------------------------------
async function chargerClassementSidebar() {
    const tbody = document.getElementById('classement-sidebar-body');
    const titre = document.getElementById('classement-sidebar-titre');

    if (!tbody) return;

    try {
        const response = await fetch('get_sidebar.php?action=classement');
        if (!response.ok) throw new Error('Erreur réseau ' + response.status);

        const data = await response.json();

        if (!data.success) throw new Error(data.message ?? 'Erreur inconnue');
        if (!data.classement || data.classement.length === 0) {
            tbody.innerHTML = `<tr><td colspan="3" class="text-center text-muted small">Aucune donnée</td></tr>`;
            return;
        }

        if (titre) {
            titre.textContent = `🏆 Classement ${data.annee}`;
        }

        tbody.innerHTML = '';

        data.classement.forEach((joueur) => {
            const tr = document.createElement('tr');
            const etoiles = genererEtoiles(joueur.nb_titres);
            
            // Générer le nom du participant
            const participantId = normaliserTexte(joueur.nom);

            tr.innerHTML = `
                <td class="text-nowrap">${joueur.rang}.</td>
                <td>
                    <a href="participants.html#${participantId}" class="sidebar-link">
                        ${joueur.nom}${etoiles}
                    </a>
                </td>
                <td>
                    <span class="badge points-badge">${joueur.points}</span>
                </td>
            `;

            tbody.appendChild(tr);
        });

        if (typeof applyGradientToClassement === 'function') {
            applyGradientToClassement();
        }

    } catch (error) {
        console.error('Erreur chargement classement sidebar:', error);
        tbody.innerHTML = `
            <tr>
                <td colspan="3" class="text-center text-danger small">
                    Erreur : ${error.message}
                </td>
            </tr>`;
    }
}

// ----------------------------------------
// HALL OF FAME
// ----------------------------------------
async function chargerHallOfFame() {
    const tbody = document.getElementById('hall-of-fame-body');

    if (!tbody) return;

    try {
        const response = await fetch('get_sidebar.php?action=hall_of_fame');
        if (!response.ok) throw new Error('Erreur réseau ' + response.status);

        const data = await response.json();
        if (!data.success) throw new Error(data.message ?? 'Erreur inconnue');

        tbody.innerHTML = '';

        let rangAffiche      = 1;
        let titresPrecedents = null;

        data.hall_of_fame.forEach((joueur, index) => {
            const tr = document.createElement('tr');

            // Rang affiché
            if (titresPrecedents !== null && joueur.nb_titres < titresPrecedents) {
                rangAffiche = index + 1;
            }
            titresPrecedents = joueur.nb_titres;

            // Flèche bleue si vainqueur de la dernière édition
            const fleche = joueur.est_vainqueur_recent
                ? ' <i class="bi bi-arrow-up-circle-fill text-primary" title="Vainqueur de la dernière édition"></i>'
                : '';

            // Générer le nom du participant
           const participantId = normaliserTexte(joueur.nom);

            tr.innerHTML = `
                <td>${rangAffiche}.</td>
                <td>
                    <a href="participants.html#${participantId}" class="sidebar-link">
                        ${joueur.nom}${fleche}
                    </a>
                </td>
                <td><span class="badge ${getBadgeClassHof(joueur.nb_titres)}">${joueur.nb_titres} 🏆</span></td>
            `;

            tbody.appendChild(tr);
        });

    } catch (error) {
        console.error('Erreur chargement Hall of Fame:', error);
        tbody.innerHTML = `
            <tr>
                <td colspan="3" class="text-center text-danger small">
                    Erreur : ${error.message}
                </td>
            </tr>`;
    }
}


// ----------------------------------------
// UTILITAIRES
// ----------------------------------------

/**
 * Génère les icônes étoiles Bootstrap en exposant
 * @param {number} nbTitres
 * @returns {string} HTML des étoiles
 */
function genererEtoiles(nbTitres) {
    if (!nbTitres || nbTitres === 0) return '';

    let etoiles = '<sup>';
    for (let i = 0; i < nbTitres; i++) {
        etoiles += '<i class="bi bi-star-fill text-warning"></i>';
    }
    etoiles += '</sup>';
    return etoiles;
}

/**
 * Retourne la classe Bootstrap du badge selon le nombre de titres
 * @param {number} nbTitres
 * @returns {string}
 */
function getBadgeClassHof(nbTitres) {
    if (nbTitres >= 9)  return 'bg-warning text-dark';  // Or  (Aurélien)
    if (nbTitres >= 3)  return 'bg-info';               // Bleu (3+)
    if (nbTitres >= 2)  return 'bg-secondary';          // Gris (2)
    return 'bg-light text-dark';                        // Blanc (1)
}


/**
 * Convertit une chaîne en minuscules sans accents
 * @param {string} str - La chaîne à convertir
 * @returns {string} - Chaîne en minuscules sans accents
 */
function normaliserTexte(str) {
    return str
        .toLowerCase()
        .normalize('NFD')
        .replace(/[\u0300-\u036f]/g, '')
        .replace(/\s+/g, ''); // Supprime tous les espaces
}


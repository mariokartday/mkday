// ========================================
// INITIALISATION AU CHARGEMENT DE LA PAGE
// ========================================

document.addEventListener('DOMContentLoaded', () => {
    // ✅ Ajouter ceci
    scrollToAnchor();
    // Boutons "Lire plus"
    document.querySelectorAll('.toggleButton').forEach(btn => {
        btn.addEventListener('click', () => {
            const article = btn.closest('article');
            const content = article.querySelector('.article-content');

            if (content.classList.contains('article-collapsed')) {
                content.classList.remove('article-collapsed');
                btn.textContent = 'Lire moins';
            } else {
                content.classList.add('article-collapsed');
                btn.textContent = 'Lire plus';
                btn.scrollIntoView({ behavior: 'smooth', block: 'center' });
            }
        });
    });

    applyGradientToClassement()

    // Charger les statistiques
    if (document.getElementById('stats-container')) {
        loadStats();
    }

    // Charger les participants
    if (document.getElementById('participants-container')) {
        loadParticipants();
    }
});
// ← IMPORTANT : Fermeture du DOMContentLoaded

// ========================================
// CHARGEMENT DES PARTICIPANTS
// ========================================

async function loadParticipants() {
    const container = document.getElementById('participants-container');

    try {
        const response = await fetch('get_participants.php');
        if (!response.ok) throw new Error('Erreur réseau');

        const participants = await response.json();

        container.innerHTML = '';

        participants.forEach((participant, index) => {
            const card = createParticipantCard(participant, index + 1);
            container.appendChild(card);
        });

        // ✅ SCROLLER VERS L'ANCRE APRÈS GÉNÉRATION
        scrollToAnchor();

    } catch (error) {
        container.innerHTML = '<p class="error">Erreur lors du chargement des participants.</p>';
        console.error('Erreur:', error);
    }
}

// ========================================
// CHARGEMENT DES STATISTIQUES
// ========================================

async function loadStats() {
    const container = document.getElementById('stats-container');

    if (!container) {
        console.log('Pas de conteneur stats sur cette page');
        return;
    }

    try {
        console.log('Chargement des statistiques...');

        const response = await fetch('get_stats.php');

        if (!response.ok) {
            throw new Error(`Erreur HTTP: ${response.status}`);
        }

        const stats = await response.json();

        console.log('Statistiques reçues:', stats);

        if (stats.error) {
            throw new Error(stats.message);
        }

        // Générer le HTML
        container.innerHTML = `
    <p><b>Nombre total d'éditions :</b> ${stats.nb_editions} (${stats.premiere_annee}-${stats.derniere_annee}, en retirant les années Covid 2020-2021)</p>
    <p><b>Nombre total de participants :</b> ${stats.nb_participants}</p>
    <p><b>Plus grand nombre de participants sur une édition :</b> ${stats.edition_max.nombre} (${stats.edition_max.annee})</p>
    <p><b>Plus grand nombre d'éditions entre deux participations consécutives pour un joueur :</b> ${stats.ecart_participations_max.ecart} (<a href="participants.html#${removeAccents(stats.ecart_participations_max.participant_nom.toLowerCase()).replace(/\s+/g, '')}">${stats.ecart_participations_max.participant_nom}</a>)</p>
    ${stats.ecart_victoires_max ? `<p><b>Plus grand nombre d'années entre deux victoires pour un joueur :</b> ${stats.ecart_victoires_max.ecart} ans (<a href="participants.html#${removeAccents(stats.ecart_victoires_max.participant_nom.toLowerCase()).replace(/\s+/g, '')}">${stats.ecart_victoires_max.participant_nom}</a>)</p>` : ''}
`;


        console.log('Statistiques chargées avec succès');

    } catch (error) {
        console.error('Erreur lors du chargement des statistiques:', error);
        container.innerHTML = `
            <p class="error">❌ Erreur lors du chargement des statistiques: ${error.message}</p>
        `;
    }
}


// ========================================
// CRÉER UNE CARTE PARTICIPANT
// ========================================
function createParticipantCard(participant, numero) {
    // ✅ Créer une colonne Bootstrap
    const col = document.createElement('div');
    col.className = 'col-12 col-md-6 col-xl-4'; // 1 colonne mobile, 2 tablette, 3 desktop

    const card = document.createElement('div');
    card.className = 'card h-100 shadow-sm';
    card.id = removeAccents(participant.nom.toLowerCase()).replace(/\s+/g, '');

    // Formater les données
    const anneesTitres = participant.annees_titres
        ? `(${formaterAnneesAvecLiens(participant.annees_titres)})`
        : '';
    // Vérifier si TOUS les rangs sont inconnus
    const tousRangsInconnus = participant.tous_rangs_inconnus;

    // Meilleur rang
    let meilleurRangText;
    if (participant.meilleur_rang === null) {
        meilleurRangText = `? (${formaterAnneesAvecLiens(participant.annees_participation)})`;
    } else {
        const anneesMeilleurRang = participant.annees_meilleur_rang
            ? `(${formaterAnneesAvecLiens(participant.annees_meilleur_rang)})`
            : '';
        meilleurRangText = `${participant.meilleur_rang} ${anneesMeilleurRang}`;
    }

    // Pire rang
    let pireRangText;
    if (participant.pire_rang === null) {
        pireRangText = `? (${formaterAnneesAvecLiens(participant.annees_participation)})`;
    } else {
        const anneesPireRang = participant.annees_pire_rang
            ? `(${formaterAnneesAvecLiens(participant.annees_pire_rang)})`
            : '';
        pireRangText = `${participant.pire_rang} ${anneesPireRang}`;
    }

    // Rang moyen
    // ✅ APRÈS (complet avec nb_participants_moyen)
    let rangMoyenText;
    if (tousRangsInconnus) {
        rangMoyenText = '?';
    } else if (participant.rang_moyen) {
        rangMoyenText = `${participant.rang_moyen.toFixed(2)} / ${participant.nb_participants_moyen.toFixed(2)}`;
        // Indiquer qu'il y a des rangs inconnus
        if (participant.nb_participations_sans_rang > 0) {
            // Formater les années avec liens pour 2008 et 2009
            const anneesFormatees = formaterAnneesAvecLiens(participant.annees_rang_inconnu);
            rangMoyenText += ` (${participant.nb_participations_sans_rang} rang(s) inconnu(s) : ${anneesFormatees})`;
        }
    } else {
        rangMoyenText = '?';
    }


    card.innerHTML = `
        <div class="card-body position-relative d-flex flex-column">
            <!-- Numéro -->
            <span class="badge bg-primary position-absolute top-0 end-0 m-2 fs-6">#${numero}</span>
            
            <!-- Photo -->
            <div class="text-center mb-3">
            <img src="${participant.photo}" 
                alt="Photo de ${participant.nom}" 
                class="rounded-circle img-fluid shadow photo-participant"
                onerror="this.src='photoID/missing.png'" />

            </div>
            
            <!-- Nom -->
            <h5 class="card-title text-center fw-bold mb-3">${participant.nom}</h5>
            
            <!-- Statistiques -->
            <ul class="list-group list-group-flush small">
                <li class="list-group-item d-flex justify-content-between align-items-center">
                    <strong>Participations :</strong>
                    <span class="badge bg-secondary rounded-pill">${participant.nb_participations}</span>
                </li>
                <li class="list-group-item">
                    <small class="text-muted">${formaterAnneesAvecLiens(participant.annees_participation)}</small>
                </li>
                <li class="list-group-item d-flex justify-content-between align-items-center">
                    <strong>Titres :</strong>
                    <span class="badge bg-warning text-dark rounded-pill">${participant.nb_titres}</span>
                </li>
                ${participant.annees_titres ? `
                <li class="list-group-item">
                    <small class="text-muted">${formaterAnneesAvecLiens(participant.annees_titres)}</small>
                </li>
                ` : ''}
                <li class="list-group-item">
                    <strong>Meilleur Rang :</strong> ${meilleurRangText}
                </li>
                <li class="list-group-item">
                    <strong>Pire Rang :</strong> ${pireRangText}
                </li>
                <li class="list-group-item">
                    <strong>Rang Moyen :</strong> ${rangMoyenText}
                </li>
            </ul>
            <!-- ✅ mt-auto pousse le bouton vers le bas -->
            <div class="text-center mt-auto pt-3">
                <a href="statistiques.html?participant_id=${participant.id}" 
                class="btn btn-sm btn-outline-success w-100">
                    <i class="bi bi-bar-chart-fill"></i> Voir les statistiques
                </a>
            </div>

    </div>
`;
    col.appendChild(card);
    return col;
}




// ========================================
// FORMATER LES ANNÉES AVEC LIENS
// ========================================
function formaterAnneesAvecLiens(anneesString) {
    if (!anneesString) return '';

    // Séparer les années par virgule
    const annees = anneesString.split(',').map(a => a.trim());

    // Transformer chaque année en lien
    const anneesFormatees = annees.map(annee => {
        return `<a href="historique.html#${annee}">${annee}</a>`;
    });

    // Rejoindre avec des virgules
    return anneesFormatees.join(', ');
}


// ========================================
// FONCTION POUR SUPPRIMER LES ACCENTS
// ========================================
function removeAccents(str) {
    return str.normalize("NFD").replace(/[\u0300-\u036f]/g, "");
}

// ========================================
// SCROLLER VERS L'ANCRE APRÈS CHARGEMENT
// ========================================
function scrollToAnchor() {
    const hash = window.location.hash;
    if (hash) {
        setTimeout(() => {
            // ✅ Échapper les IDs qui commencent par un chiffre
            const id = hash.substring(1); // Enlever le #
            const element = document.getElementById(id);

            if (element) {
                element.scrollIntoView({ behavior: 'smooth', block: 'start' });
            }
        }, 100);
    }
}

// ========================================
// FORMATER LES ANNÉES AVEC LIENS
// ========================================
function formaterAnneesAvecLiens(annees) {
    if (!annees) return '';

    return annees.split(', ').map(annee => {
        return `<a href="historique.html#${annee}">${annee}</a>`;
    }).join(', ');
}

/**
 * Applique un dégradé de couleurs aux badges de points du classement
 * Bleu (1er) → Noir (milieu) → Rouge (dernier)
 */
function applyGradientToClassement() {
    const tbody = document.getElementById('classement-sidebar-body');
    if (!tbody) return;

    const badges = tbody.querySelectorAll('.points-badge');
    const total = badges.length;

    if (total === 0) return;

    badges.forEach((badge, index) => {
        let hue, saturation, lightness, textColor;

        // ✅ Les 3 premiers : BLEU PUR
        if (index < 3) {
            hue = 240;
            saturation = 100;
            lightness = 55 - (index * 5); // 55%, 50%, 45%
            textColor = 'white';
        }
        // ✅ Les 3 derniers : ROUGE VIF
        else if (index >= total - 3) {
            hue = 0;
            saturation = 100;
            const reverseIndex = total - 1 - index; // 2, 1, 0
            lightness = 55 - (reverseIndex * 5); // 45%, 50%, 55%
            textColor = 'white';
        }
        // ⚫ Le milieu : Dégradé Bleu → Noir → Rouge
        else {
            const middleStart = 3;
            const middleEnd = total - 3;
            const middleTotal = middleEnd - middleStart;
            const middlePosition = (index - middleStart) / middleTotal; // 0 à 1

            if (middlePosition <= 0.5) {
                // Bleu → Noir
                const localPos = middlePosition * 2;
                hue = 240;
                saturation = 100 * (1 - localPos);
                lightness = 45 - (20 * localPos); // 45% → 25%
                textColor = 'white';
            } else {
                // Noir → Rouge
                const localPos = (middlePosition - 0.5) * 2;
                hue = 0;
                saturation = 100 * localPos;
                lightness = 25 + (20 * localPos); // 25% → 45%
                textColor = 'white';
            }
        }

        badge.style.background = `hsl(${hue}, ${saturation}%, ${lightness}%)`;
        badge.style.color = textColor;
    });
}

// ========================================
// LIGHTBOX
// ========================================
let currentGalerie = [];
let currentIndex = 0;

function initLightbox() {
    const lightbox = document.getElementById('lightbox');
    const lightboxImg = document.getElementById('lightbox-img');
    const lightboxCaption = document.getElementById('lightbox-caption');
    const closeBtn = document.getElementById('lightbox-close');
    const prevBtn = document.getElementById('lightbox-prev');
    const nextBtn = document.getElementById('lightbox-next');

    // Clic sur une miniature
    document.querySelectorAll('.galerie-photos img').forEach((img, index) => {
        img.addEventListener('click', () => {
            // Récupérer toutes les images de la même galerie
            const galerie = img.closest('.galerie-photos');
            currentGalerie = Array.from(galerie.querySelectorAll('img'));
            currentIndex = currentGalerie.indexOf(img);
            ouvrirLightbox();
        });
    });

    // Fermer
    closeBtn.addEventListener('click', fermerLightbox);
    lightbox.addEventListener('click', (e) => {
        if (e.target === lightbox) fermerLightbox();
    });

    // Navigation
    prevBtn.addEventListener('click', () => {
        currentIndex = (currentIndex - 1 + currentGalerie.length) % currentGalerie.length;
        ouvrirLightbox();
    });

    nextBtn.addEventListener('click', () => {
        currentIndex = (currentIndex + 1) % currentGalerie.length;
        ouvrirLightbox();
    });

    // Clavier
    document.addEventListener('keydown', (e) => {
        if (!lightbox.classList.contains('active')) return;
        if (e.key === 'Escape') fermerLightbox();
        if (e.key === 'ArrowLeft') {
            currentIndex = (currentIndex - 1 + currentGalerie.length) % currentGalerie.length;
            ouvrirLightbox();
        }
        if (e.key === 'ArrowRight') {
            currentIndex = (currentIndex + 1) % currentGalerie.length;
            ouvrirLightbox();
        }
    });

    function ouvrirLightbox() {
        const img = currentGalerie[currentIndex];
        lightboxImg.src = img.src;
        lightboxCaption.textContent = img.alt || '';
        lightbox.classList.add('active');
        document.body.style.overflow = 'hidden';
    }

    function fermerLightbox() {
        lightbox.classList.remove('active');
        document.body.style.overflow = '';
    }
}

// ========================================
// NAVIGATION MATÉRIEL - MENU DÉROULANT
// ========================================

document.addEventListener('DOMContentLoaded', () => {
    const materielSelect = document.getElementById('materiel-select');
    
    if (materielSelect) {
        materielSelect.addEventListener('change', function() {
            const selectedValue = this.value;
            
            if (selectedValue) {
                // Scroller vers l'article sélectionné
                const targetElement = document.querySelector(selectedValue);
                
                if (targetElement) {
                    targetElement.scrollIntoView({ 
                        behavior: 'smooth', 
                        block: 'start' 
                    });
                    
                    // Réinitialiser le select après navigation
                    setTimeout(() => {
                        this.value = '';
                    }, 500);
                }
            }
        });
    }
});

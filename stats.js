// ========================================
// CONFIGURATION
// ========================================

const API_URL = 'get_stats.php';
let chartInstance = null;
let evolutionChartInstance = null;
let participantIdCourant = null;


// ========================================
// CHARGEMENT DES PARTICIPANTS
// ========================================

async function chargerParticipants() {
    try {
        const response = await fetch(`${API_URL}?action=participants`);
        const data = await response.json();

        if (data.success) {
            const select = document.getElementById('participantSelect');
            select.innerHTML = '<option value="">-- Choisir un participant --</option>';

            data.participants.forEach(participant => {
                const option = document.createElement('option');
                option.value = participant.id;
                option.textContent = `${participant.nom} (${participant.nb_participations} participations)`;
                select.appendChild(option);
            });
        } else {
            console.error('Erreur:', data.message);
            document.getElementById('participantSelect').innerHTML =
                '<option value="">Erreur de chargement</option>';
        }
    } catch (error) {
        console.error('Erreur de chargement:', error);
        document.getElementById('participantSelect').innerHTML =
            '<option value="">Erreur de chargement</option>';
    }
}

// ========================================
// PRÉSÉLECTION DEPUIS L'URL
// ========================================

async function preselectParticipantDepuisURL() {
    const params = new URLSearchParams(window.location.search);
    const participantId = params.get('participant_id');

    if (!participantId) return;

    const select = document.getElementById('participantSelect');

    // ✅ Vérifier que l'option existe bien dans le select
    const option = select.querySelector(`option[value="${participantId}"]`);
    if (option) {
        select.value = participantId;
        participantIdCourant = participantId;
        chargerStats(participantId);
    } else {
        console.warn(`Participant ID ${participantId} non trouvé dans le select`);
    }
}


// ========================================
// CHARGEMENT DES STATS D'UN PARTICIPANT
// ========================================

async function chargerStats(participantId) {
    try {
        const response = await fetch(`${API_URL}?action=classements&participant_id=${participantId}`);
        const data = await response.json();

        if (data.success) {
            afficherGraphiques(data.classements, data.nom);
        } else {
            console.error('Erreur:', data.message);
            alert('Erreur : ' + data.message);
        }
    } catch (error) {
        console.error('Erreur de chargement des stats:', error);
        alert('Erreur de chargement des statistiques');
    }
}

// ========================================
// AFFICHAGE DES GRAPHIQUES
// ========================================

async function afficherGraphiques(classements, nomParticipant) {
    document.getElementById('chartContainer').classList.remove('d-none');

    document.getElementById('chartTitle').innerHTML =
        `<i class="bi bi-bar-chart-fill"></i> Distribution des classements - ${nomParticipant}`;
    document.getElementById('evolutionTitle').innerHTML =
        `<i class="bi bi-graph-up"></i> Évolution du classement - ${nomParticipant}`;
    document.getElementById('consoleTitle').innerHTML =
        `<i class="bi bi-controller"></i> Performances par console (depuis 2012) - ${nomParticipant}`;
    // ✅ NOUVEAU
    document.getElementById('vsTitle').innerHTML =
        `<i class="bi bi-people-fill"></i> Performance VS (classement final par année) - ${nomParticipant}`;

    await afficherGraphiqueDistribution(classements, nomParticipant);
    await afficherGraphiqueEvolution(classements, nomParticipant);
    await afficherPerformancesConsoles(participantIdCourant);
    await afficherPerformanceVS(participantIdCourant); // ✅ NOUVEAU

    setTimeout(() => {
        document.getElementById('chartContainer').scrollIntoView({
            behavior: 'smooth',
            block: 'start'
        });
    }, 100);
}


// ========================================
// GRAPHIQUE 1 : DISTRIBUTION (bar chart)
// ========================================

async function afficherGraphiqueDistribution(classements, nomParticipant) {
    // ✅ Récupérer le nombre max de participants pour les années où le joueur a participé
    const anneesParticipation = classements.map(c => c.annee).join(',');

    const responseMax = await fetch(`${API_URL}?action=max_participants&annees=${anneesParticipation}`);
    const dataMax = await responseMax.json();

    if (!dataMax.success) {
        console.error('Erreur récupération du max participants');
        return;
    }

    const maxParticipants = dataMax.max_participants;

    // Compter les occurrences
    const compteur = {};
    classements.forEach(c => {
        if (c.classement !== null && c.classement !== undefined) {
            compteur[c.classement] = (compteur[c.classement] || 0) + 1;
        }
    });

    // ✅ Créer les données de 1 au max (échelle fixe)
    const tousLesRangs = [];
    const occurrences = [];

    for (let i = 1; i <= maxParticipants; i++) {
        tousLesRangs.push(i);
        occurrences.push(compteur[i] || 0);
    }

    // Fonction pour générer les couleurs
    function getCouleurDegrade(rang, max) {
        if (rang == 1) return '#FFD700';
        if (rang == 2) return '#C0C0C0';
        if (rang == 3) return '#CD7F32';
        if (!compteur[rang]) return '#E0E0E0';

        const ratio = (rang - 4) / (max - 4);
        const r = Math.round(66 + ratio * (220 - 66));
        const g = Math.round(135 + ratio * (53 - 135));
        const b = Math.round(245 + ratio * (69 - 245));

        return `rgb(${r}, ${g}, ${b})`;
    }

    const couleurs = tousLesRangs.map(rang => getCouleurDegrade(rang, maxParticipants));

    // Détruire l'ancien graphique
    if (chartInstance) {
        chartInstance.destroy();
    }

    // ✅ Forcer la hauteur du canvas selon la taille d'écran
    const canvas = document.getElementById('rankChart');
    canvas.style.height = window.innerWidth <= 768 ? '300px' : '500px';
    canvas.parentElement.style.height = window.innerWidth <= 768 ? '300px' : '400px';
    // Créer le graphique
    const ctx = document.getElementById('rankChart').getContext('2d');
    chartInstance = new Chart(ctx, {
        type: 'bar',
        data: {
            labels: tousLesRangs.map(r => r == 1 ? '1er' : `${r}ème`),
            datasets: [{
                label: 'Nombre de fois',
                data: occurrences,
                backgroundColor: couleurs,
                borderColor: couleurs.map(c => c === '#E0E0E0' ? '#CCCCCC' : c),
                borderWidth: 2,
                borderRadius: 5,
            }]
        },
        options: {
            responsive: true,
            maintainAspectRatio: false,
            plugins: {
                legend: { display: false },
                title: {
                    display: true,
                    text: `Répartition des classements de ${nomParticipant}`,
                    font: { size: 16, weight: 'bold' },
                    padding: { top: 10, bottom: 20 }
                },
                tooltip: {
                    backgroundColor: 'rgba(0, 0, 0, 0.8)',
                    padding: 12,
                    callbacks: {
                        label: function (context) {
                            const label = context.label;
                            const value = context.parsed.y;

                            if (value === 0) return `Jamais ${label}`;

                            const total = occurrences.reduce((a, b) => a + b, 0);
                            const pourcentage = ((value / total) * 100).toFixed(1);
                            return `${value} fois ${label} (${pourcentage}%)`;
                        }
                    }
                }
            },
            scales: {
                y: {
                    beginAtZero: true,
                    ticks: {
                        stepSize: 1,
                        precision: 0
                    },
                    title: {
                        display: true,
                        text: 'Nombre de fois',
                        font: { size: 14, weight: 'bold' }
                    }
                },
                x: {
                    title: {
                        display: true,
                        text: 'Classement',
                        font: { size: 14, weight: 'bold' }
                    }
                }
            }
        }
    });
}

// ========================================
// GRAPHIQUE 2 : ÉVOLUTION (line chart)
// ========================================

async function afficherGraphiqueEvolution(classements, nomParticipant) {
    // Récupérer toutes les années d'éditions
    const responseAnnees = await fetch(`${API_URL}?action=toutes_annees`);
    const dataAnnees = await responseAnnees.json();

    if (!dataAnnees.success) {
        console.error('Erreur récupération des années');
        return;
    }

    // ✅ Récupérer le nombre max de participants toutes éditions confondues
    const responseMax = await fetch(`${API_URL}?action=max_participants`);
    const dataMax = await responseMax.json();

    if (!dataMax.success) {
        console.error('Erreur récupération du max participants');
        return;
    }

    // ✅ Récupérer le nombre de participants par année
    const responseParticipants = await fetch(`${API_URL}?action=participants_par_annee`);
    const dataParticipants = await responseParticipants.json();

    if (!dataParticipants.success) {
        console.error('Erreur récupération participants par année');
        return;
    }

    const toutesLesAnnees = dataAnnees.annees;
    const maxParticipants = dataMax.max_participants;
    const participantsParAnnee = dataParticipants.participants_par_annee;

    // Créer un map des classements par année
    const classementsMap = {};
    classements.forEach(c => {
        classementsMap[c.annee] = parseInt(c.classement);
    });


    // Préparer les données pour le graphique
    const labels = [];
    const rangs = [];
    const absences = [];
    const rangManquant = []; // ✅ Rang manquant
    const nbParticipants = [];

    let dernierRangObserve = null;

    toutesLesAnnees.forEach(annee => {
        labels.push(annee);

        const classement = classementsMap[annee];

        if (classement !== undefined) {
            // Le joueur a participé
            if (classement === null || classement === 0 || isNaN(classement)) {
                // ✅ Rang manquant : participé mais classement inconnu
                rangs.push(null);
                absences.push(null);
                rangManquant.push(dernierRangObserve); // ✅ Afficher au dernier rang connu
                nbParticipants.push(participantsParAnnee[annee] || null);
            } else {
                // Classement connu
                rangs.push(classement);
                absences.push(null);
                rangManquant.push(null);
                nbParticipants.push(participantsParAnnee[annee] || null);
                dernierRangObserve = classement;
            }
        } else {
            // ✅ Absence : le joueur n'a pas participé
            rangs.push(null);
            absences.push(dernierRangObserve);
            rangManquant.push(null);
            nbParticipants.push(null);
        }
    });

    // ✅ DEBUG : Afficher les données dans la console
    console.log('Rangs manquants:', rangManquant);
    console.log('Absences:', absences);



    // Détruire l'ancien graphique
    if (evolutionChartInstance) {
        evolutionChartInstance.destroy();
    }



    // ✅ Plugin pour afficher un "?" sur les points de rang manquant
    const questionMarkPlugin = {
        id: 'questionMark',
        afterDatasetsDraw(chart) {
            const ctx = chart.ctx;
            const meta = chart.getDatasetMeta(2); // Dataset "Rang manquant" (index 2)

            if (!meta || meta.hidden) return;

            const yAxis = chart.scales.y;

            meta.data.forEach((point, index) => {
                const valeur = rangManquant[index];

                if (valeur !== null && valeur !== undefined) {
                    // ✅ Calculer la position Y en fonction de la valeur
                    const yPos = yAxis.getPixelForValue(valeur);

                    ctx.save();

                    // ✅ Dessiner le cercle rouge
                    ctx.beginPath();
                    ctx.arc(point.x, yPos, 8, 0, 2 * Math.PI);
                    ctx.fillStyle = '#dc3545';
                    ctx.fill();
                    ctx.strokeStyle = '#dc3545';
                    ctx.lineWidth = 2;
                    ctx.stroke();

                    // ✅ Dessiner le "?" en blanc
                    ctx.font = 'bold 14px Arial';
                    ctx.fillStyle = '#fff';
                    ctx.textAlign = 'center';
                    ctx.textBaseline = 'middle';
                    ctx.fillText('?', point.x, yPos);

                    ctx.restore();
                }
            });
        }
    };

    // ✅ Plugin pour afficher "?" dans la légende
    const legendQuestionMarkPlugin = {
        id: 'legendQuestionMark',
        afterDraw(chart) {
            const legend = chart.legend;
            if (!legend || !legend.legendItems) return;

            const ctx = chart.ctx;

            legend.legendItems.forEach((item, index) => {
                if (item.text === 'Rang manquant') {
                    // ✅ Calculer la position exacte du symbole dans la légende
                    const legendBox = legend.legendHitBoxes[index];

                    if (legendBox) {
                        const x = legendBox.left + 10; // Position X du symbole
                        const y = legendBox.top + legendBox.height / 2; // Centre vertical

                        ctx.save();

                        // Cercle rouge
                        ctx.beginPath();
                        ctx.arc(x, y, 7, 0, 2 * Math.PI);
                        ctx.fillStyle = '#dc3545';
                        ctx.fill();

                        // "?" blanc par-dessus
                        ctx.font = 'bold 12px Arial';
                        ctx.fillStyle = '#fff';
                        ctx.textAlign = 'center';
                        ctx.textBaseline = 'middle';
                        ctx.fillText('?', x, y);

                        ctx.restore();
                    }
                }
            });
        }
    };


    // ✅ Forcer la hauteur du canvas selon la taille d'écran
    const canvas = document.getElementById('evolutionChart');
    canvas.style.height = window.innerWidth <= 768 ? '600px' : '500px';
    canvas.parentElement.style.height = window.innerWidth <= 768 ? '600px' : '500px';


    // Créer le graphique
    const ctx = document.getElementById('evolutionChart').getContext('2d');
    evolutionChartInstance = new Chart(ctx, {
        type: 'line',
        data: {
            labels: labels,
            datasets: [
                {
                    label: 'Classement',
                    data: rangs,
                    borderColor: '#007bff',
                    backgroundColor: 'rgba(0, 123, 255, 0.1)',
                    borderWidth: 3,
                    pointRadius: 6,
                    pointHoverRadius: 8,
                    pointBackgroundColor: '#007bff',
                    pointBorderColor: '#fff',
                    pointBorderWidth: 2,
                    tension: 0.3,
                    spanGaps: false,
                    order: 3,
                    yAxisID: 'y'
                },
                {
                    label: 'Absence',
                    data: absences,
                    borderColor: 'transparent',
                    backgroundColor: 'transparent',
                    pointRadius: 12,
                    pointHoverRadius: 15,
                    pointBackgroundColor: '#dc3545',
                    pointBorderColor: '#dc3545',
                    pointBorderWidth: 5,
                    pointStyle: 'crossRot',
                    showLine: false,
                    order: 2,
                    yAxisID: 'y'
                },
                // ✅ Rang manquant (points complètement masqués)
                {
                    label: 'Rang manquant',
                    data: rangManquant,
                    borderColor: 'transparent',
                    backgroundColor: 'transparent',
                    pointRadius: 0,              // ✅ Rayon 0
                    pointHoverRadius: 0,         // ✅ Pas de hover
                    pointBackgroundColor: 'transparent',  // ✅ Transparent
                    pointBorderColor: 'transparent',      // ✅ Transparent
                    pointBorderWidth: 0,         // ✅ Pas de bordure
                    showLine: false,
                    order: 1,
                    yAxisID: 'y'
                },
                {
                    label: 'Nb participants',
                    data: nbParticipants,
                    borderColor: '#dc3545',
                    backgroundColor: 'transparent',
                    borderWidth: 2,
                    borderDash: [5, 5],
                    pointRadius: 4,
                    pointHoverRadius: 6,
                    pointBackgroundColor: '#dc3545',
                    pointBorderColor: '#fff',
                    pointBorderWidth: 2,
                    tension: 0.3,
                    spanGaps: false,
                    order: 0,
                    yAxisID: 'y'
                }
            ]

        },
        options: {
            responsive: true,
            maintainAspectRatio: false,
            plugins: {
                legend: {
                    display: true,
                    labels: {
                        usePointStyle: true, // ✅ Utilise le style des points au lieu des carrés
                        filter: function (item) {
                            if (item.text === 'Absence') {
                                return absences.some(a => a !== null);
                            }
                            return true;
                        },
                        generateLabels: function (chart) {
                            const datasets = chart.data.datasets;
                            return datasets.map((dataset, i) => {
                                const meta = chart.getDatasetMeta(i);

                                if (dataset.label === 'Absence') {
                                    return {
                                        text: 'Absence',
                                        fillStyle: '#dc3545',
                                        strokeStyle: '#dc3545',
                                        lineWidth: 2,
                                        hidden: !meta.visible,
                                        index: i,
                                        pointStyle: 'crossRot',
                                        rotation: 0
                                    };
                                } else if (dataset.label === 'Rang manquant') {
                                    return {
                                        text: 'Rang manquant',  // ✅ Sans (?) car le plugin le dessine
                                        fillStyle: '#dc3545',
                                        strokeStyle: '#fff',
                                        lineWidth: 2,
                                        hidden: !meta.visible,
                                        index: i,
                                        pointStyle: 'circle',
                                        rotation: 0
                                    };
                                } else if (dataset.label === 'Nb participants') {
                                    return {
                                        text: 'Nb participants',
                                        fillStyle: 'transparent',
                                        strokeStyle: '#dc3545',
                                        lineWidth: 2,
                                        lineDash: [5, 5],
                                        hidden: !meta.visible,
                                        index: i,
                                        pointStyle: 'line'
                                    };
                                } else {
                                    return {
                                        text: 'Classement',
                                        fillStyle: 'transparent',
                                        strokeStyle: '#007bff',
                                        lineWidth: 3,
                                        hidden: !meta.visible,
                                        index: i,
                                        pointStyle: 'line'
                                    };
                                }
                            });
                        }
                    }
                }
                ,
                title: {
                    display: true,
                    text: `Évolution du classement de ${nomParticipant}`,
                    font: { size: 16, weight: 'bold' },
                    padding: { top: 10, bottom: 20 }
                },
                tooltip: {
                    backgroundColor: 'rgba(0, 0, 0, 0.8)',
                    padding: 12,
                    callbacks: {
                        label: function (context) {
                            if (context.dataset.label === 'Absence') {
                                return '❌ Non participant';
                            }
                            if (context.dataset.label === 'Rang manquant') {
                                return '❓ Rang inconnu (participé mais classement non renseigné)';
                            }
                            if (context.dataset.label === 'Nb participants') {
                                return `👥 ${context.parsed.y} participants`;
                            }
                            const rang = context.parsed.y;
                            return rang == 1 ? '🥇 1er' : rang == 2 ? '🥈 2ème' : rang == 3 ? '🥉 3ème' : `${rang}ème`;
                        }
                    }


                }
            },
            scales: {
                y: {
                    reverse: true,
                    min: 0,
                    max: maxParticipants + 0.5,
                    ticks: {
                        stepSize: 1,
                        callback: function (value) {
                            // ✅ Masquer 0 et max+0.5
                            if (value === 0 || value === maxParticipants + 0.5) {
                                return '';
                            }
                            // Afficher les autres valeurs
                            return value == 1 ? '1er' : `${value}ème`;
                        },
                        font: {
                            size: 11
                        }
                    },
                    title: {
                        display: true,
                        text: 'Classement',
                        font: { size: 14, weight: 'bold' }
                    }
                },
                x: {
                    title: {
                        display: true,
                        text: 'Année',
                        font: { size: 14, weight: 'bold' }
                    }
                }
            }

        },
        plugins: [questionMarkPlugin, legendQuestionMarkPlugin]  // ✅ Ajouter ici
    });
}

// ========================================
// EVENT LISTENERS
// ========================================

document.getElementById('participantSelect').addEventListener('change', function () {
    const participantId = this.value;
    participantIdCourant = participantId; // ✅ Stocker l'id

    if (!participantId) {
        document.getElementById('chartContainer').classList.add('d-none');
        if (chartInstance) {
            chartInstance.destroy();
            chartInstance = null;
        }
        if (evolutionChartInstance) {
            evolutionChartInstance.destroy();
            evolutionChartInstance = null;
        }
        return;
    }

    chargerStats(participantId);
});

// ========================================
// INITIALISATION
// ========================================

document.addEventListener('DOMContentLoaded', async function () {
    await chargerParticipants();          // ✅ Charger d'abord les participants
    preselectParticipantDepuisURL();      // ✅ Puis présélectionner si URL contient un ID
});


async function afficherPerformancesConsoles(participantId) {
    try {
        // ✅ Deux fetch en parallèle
        const [responsePerf, responseMeilleurs] = await Promise.all([
            fetch(`${API_URL}?action=performances_consoles&participant_id=${participantId}`),
            fetch(`${API_URL}?action=meilleurs_par_console`)
        ]);

        const dataPerf = await responsePerf.json();
        const dataMeilleurs = await responseMeilleurs.json();

        if (!dataPerf.success) {
            console.error('Erreur performances consoles:', dataPerf.message);
            return;
        }

        // ✅ Trier du meilleur au moins bon
        const consoles = [...dataPerf.consoles].sort(
            (a, b) => b.pourcentage - a.pourcentage
        );

        // ✅ Indexer le top 3 par nom de console
        const meilleurs = {};
        if (dataMeilleurs.success) {
            dataMeilleurs.meilleurs.forEach(m => {
                meilleurs[m.console] = m.top3; // ✅ AVANT : m (objet), maintenant tableau
            });
        }

        const container = document.getElementById('consoleBars');
        container.innerHTML = '';

        const couleursBg = {
            'bg-n64': { bg: '#e8f4f8', border: '#5bc0de', text: '#1a6a8a' },
            'bg-gc': { bg: '#f0e8f8', border: '#9b59b6', text: '#6a1a8a' },
            'bg-ds': { bg: '#fff4e8', border: '#f39c12', text: '#8a5a1a' },
            'bg-wii': { bg: '#e8f8f0', border: '#2ecc71', text: '#1a8a4a' },
        };

        consoles.forEach((console_data, index) => {
            const couleur = couleursBg[console_data.classe_css] ||
                { bg: '#f5f5f5', border: '#999', text: '#333' };
            const medailles = ['🥇', '🥈', '🥉', ''];
            const medaille = medailles[index] || '';

            // ✅ Top 3 sur cette console
            const top3 = meilleurs[console_data.console] || [];
            const podiumIcons = ['🥇', '🥈', '🥉'];

            const meilleurHTML = top3.length > 0 ? `
    <div class="mb-2">
        <div class="top3-titre" style="color:${couleur.text};">
            <i class="bi bi-trophy-fill" style="color: gold;"></i>
            TOP 3
        </div>
        <div class="meilleur-console"
             style="color:${couleur.text}; border-left: 3px solid ${couleur.border};">
            ${top3.map((joueur, i) => `
                <span class="meilleur-item">
                    ${podiumIcons[i]}
                    <span class="meilleur-nom">${joueur.participant}</span>
                    <span class="meilleur-pct">${joueur.pourcentage}%</span>
                </span>
            `).join('<span class="meilleur-separateur">|</span>')}
        </div>
    </div>
` : '';


            const barreHTML = `
                <div class="console-barre-wrapper mb-4">

                    <!-- En-tête : nom console + médaille -->
                    <div class="d-flex align-items-center justify-content-between mb-1">
                        <div class="d-flex align-items-center gap-2">
                            <span class="console-label"
                                  style="background:${couleur.bg};
                                         border: 2px solid ${couleur.border};
                                         color:${couleur.text};">
                                ${medaille} ${console_data.console}
                            </span>
                            <small class="text-muted">
                                ${console_data.total_obtenu} / ${console_data.total_possible} pts
                            </small>
                        </div>

                        <!-- Macaron étoile -->
                        <div class="macaron-etoile"
                             style="--couleur-border: ${couleur.border};
                                    --couleur-bg: ${couleur.bg};
                                    --couleur-text: ${couleur.text};">
                            <svg viewBox="0 0 100 100" class="etoile-svg">
                                <polygon
                                    points="50,5 61,35 95,35 68,57 79,91 50,70 21,91 32,57 5,35 39,35"
                                    fill="${couleur.bg}"
                                    stroke="${couleur.border}"
                                    stroke-width="3"
                                />
                            </svg>
                            <span class="etoile-score" style="color:${couleur.text};">
                                ${console_data.pourcentage}%
                            </span>
                        </div>
                    </div>

                    <!-- ✅ Meilleur joueur sur cette console -->
                    ${meilleurHTML}

                    <!-- Barre de progression -->
                    <div class="progress console-progress" style="height: 28px; border-radius: 14px;">
                        <div
                            class="progress-bar console-progress-bar"
                            role="progressbar"
                            style="
                                width: 0%;
                                background: ${couleur.border};
                                border-radius: 14px;
                                transition: width 1s ease-in-out;
                            "
                            data-width="${console_data.pourcentage}"
                            aria-valuenow="${console_data.pourcentage}"
                            aria-valuemin="0"
                            aria-valuemax="100">
                        </div>
                    </div>
                </div>
            `;

            container.insertAdjacentHTML('beforeend', barreHTML);
        });

        // ✅ Animation des barres
        setTimeout(() => {
            document.querySelectorAll('.console-progress-bar').forEach(bar => {
                bar.style.width = bar.dataset.width + '%';
            });
        }, 100);

    } catch (error) {
        console.error('Erreur affichage performances consoles:', error);
    }
}

// ========================================
// PERFORMANCE VS
// ========================================

async function afficherPerformanceVS(participantId) {
    try {
        const response = await fetch(`${API_URL}?action=performance_vs&participant_id=${participantId}`);
        const data = await response.json();

        if (!data.success) {
            console.error('Erreur performance VS:', data.message);
            return;
        }

        const container = document.getElementById('vsBars');
        container.innerHTML = '';

        if (data.adversaires.length === 0) {
            container.innerHTML = '<p class="text-muted text-center">Aucun adversaire trouvé.</p>';
            return;
        }

        data.adversaires.forEach(adv => {
            const pct = adv.pourcentage !== null ? parseFloat(adv.pourcentage) : null;

            // Couleur selon le résultat
            let classeBar, classePct, emoji;
            if (pct === null) {
                classeBar = 'vs-draw';
                classePct = 'text-secondary';
                emoji = '❓';
            } else if (pct > 50) {
                classeBar = 'vs-win';
                classePct = 'text-primary';
                emoji = '✅';
            } else if (pct === 50) {
                classeBar = 'vs-draw';
                classePct = 'text-secondary';
                emoji = '➖';
            } else {
                classeBar = 'vs-lose';
                classePct = 'text-danger';
                emoji = '❌';
            }

            const pctAffiche = pct !== null ? `${pct}%` : 'N/A';
            const largeur = pct !== null ? pct : 0;

            // Détail : V/N/D + inconnus
            let detail = `${adv.nb_victoires}V - ${adv.nb_egalites}N - ${adv.nb_defaites}D`;
            if (parseInt(adv.nb_inconnus) > 0) {
                detail += ` <span class="text-muted" title="Éditions où l'un des deux rangs est inconnu">
                    (${adv.nb_inconnus} rang${adv.nb_inconnus > 1 ? 's' : ''} inconnu${adv.nb_inconnus > 1 ? 's' : ''})
                </span>`;
            }
            detail += ` — ${adv.nb_editions_communes} édition${adv.nb_editions_communes > 1 ? 's' : ''} commune${adv.nb_editions_communes > 1 ? 's' : ''}`;

            const html = `
                <div class="vs-barre-wrapper">
                    <div class="d-flex align-items-center justify-content-between mb-1">
                        <span class="vs-nom">${emoji} ${adv.adversaire}</span>
                        <span class="vs-pct-label ${classePct}">${pctAffiche}</span>
                    </div>
                    <div class="vs-progress-container">
                        <div class="progress vs-progress">
                            <div class="progress-bar vs-progress-bar ${classeBar}"
                                 role="progressbar"
                                 style="width: 0%"
                                 data-width="${largeur}"
                                 aria-valuenow="${largeur}"
                                 aria-valuemin="0"
                                 aria-valuemax="100">
                            </div>
                        </div>
                    </div>
                    <div class="vs-detail">${detail}</div>
                </div>
            `;

            container.insertAdjacentHTML('beforeend', html);
        });

        // ✅ Animation des barres
        setTimeout(() => {
            document.querySelectorAll('#vsBars .vs-progress-bar').forEach(bar => {
                bar.style.width = bar.dataset.width + '%';
            });
        }, 100);

    } catch (error) {
        console.error('Erreur affichage performance VS:', error);
    }
}



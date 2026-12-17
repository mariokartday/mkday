// ========================================
// GESTION DE L'IDENTIFICATION
// ========================================

let participantActuel = null;
let votesEnCours = {};     // Votes actuels (modifiables)
let votesInitiaux = {};    // Votes chargés depuis la BDD à l'identification


// Charger la liste des participants
async function chargerParticipants() {
    try {
        const response = await fetch('get_participants_mkbets.php');
        const data = await response.json();
        
        if (data.success) {
            const select = document.getElementById('participant-select');
            
            data.participants.forEach(participant => {
                const option = document.createElement('option');
                option.value = participant.id;
                option.textContent = participant.nom;
                select.appendChild(option);
            });
        }
    } catch (error) {
        console.error('Erreur chargement participants:', error);
    }
}

// Gérer la sélection
document.addEventListener('DOMContentLoaded', () => {
    chargerParticipants();
    
    const select = document.getElementById('participant-select');
    const customInput = document.getElementById('participant-custom');
    const info = document.getElementById('participant-info');
    const nomSpan = document.getElementById('participant-nom');
    
    // Sélection dans la liste
select.addEventListener('change', () => {
    if (select.value) {
        customInput.value = '';
        customInput.disabled = true;
        
        participantActuel = {
            id: select.value,
            nom: select.options[select.selectedIndex].text
        };
        
        afficherParticipant();
        chargerEtAppliquerVotesExistants();   // ⬅️ AJOUT
    } else {
        customInput.disabled = false;
        participantActuel = null;
        votesInitiaux = {};
        votesEnCours = {};
        retirerSurbrillanceVotes();           // ⬅️ AJOUT
        info.classList.add('d-none');
    }
});

customInput.addEventListener('input', () => {
    if (customInput.value.trim()) {
        select.value = '';
        select.disabled = true;
        
        participantActuel = {
            id: null,
            nom: customInput.value.trim()
        };
        
        afficherParticipant();
        chargerEtAppliquerVotesExistants();   // ⬅️ AJOUT
    } else {
        select.disabled = false;
        participantActuel = null;
        votesInitiaux = {};
        votesEnCours = {};
        retirerSurbrillanceVotes();           // ⬅️ AJOUT
        info.classList.add('d-none');
    }
});

    
    function afficherParticipant() {
        nomSpan.textContent = participantActuel.nom;
        info.classList.remove('d-none');
    }
    
    // Charger les paris
    const containers = document.querySelectorAll('.mkbet-container[data-annee]');
    containers.forEach(container => {
        const annee = container.getAttribute('data-annee');
        chargerParisMKBet(annee, container);
    });
});

// ========================================
// MKBET - SYSTÈME DE PARIS
// ========================================

document.addEventListener('DOMContentLoaded', () => {
    const containers = document.querySelectorAll('.mkbet-container[data-annee]');
    
    containers.forEach(container => {
        const annee = container.getAttribute('data-annee');
        chargerParisMKBet(annee, container);
        chargerStatsMKBet(annee);
    });
});

// ----------------------------------------
// NORMALISER UN NOM POUR LES FICHIERS
// ----------------------------------------
function normaliserNom(nom) {
    return nom
        .toLowerCase()
        .normalize('NFD')
        .replace(/[\u0300-\u036f]/g, '') // Supprimer les accents
        .replace(/\s+/g, ''); // Supprimer les espaces
}

// ----------------------------------------
// CHARGER LES PARIS D'UNE ANNÉE
// ----------------------------------------
async function chargerParisMKBet(annee, container) {
    if (!container) return;

    try {
        const response = await fetch(`get_mkbet.php?action=paris_annee&annee=${annee}`);
        
        const contentType = response.headers.get('content-type');
        if (!contentType || !contentType.includes('application/json')) {
            const text = await response.text();
            console.error('Réponse non-JSON reçue:', text);
            throw new Error('Le serveur n\'a pas retourné du JSON');
        }
        
        if (!response.ok) throw new Error('Erreur réseau: ' + response.status);

        const data = await response.json();

        if (!data.success) throw new Error(data.message);

        container.innerHTML = '';

        if (!data.paris || data.paris.length === 0) {
            container.innerHTML = `
                <div class="alert alert-info text-center">
                    <i class="bi bi-info-circle"></i> Aucun pari pour l'année ${annee}
                </div>
            `;
            return;
        }

        data.paris.forEach(pari => {
            container.appendChild(creerCartePari(pari));
        });

    } catch (error) {
        console.error('Erreur chargement paris:', error);
        container.innerHTML = `
            <div class="alert alert-danger">
                <i class="bi bi-exclamation-triangle"></i> Erreur : ${error.message}
            </div>
        `;
    }
}

// ----------------------------------------
// CRÉER UNE CARTE PARI
// ----------------------------------------
function creerCartePari(pari) {
    const div = document.createElement('div');
    div.className = `mkbet-pari ${pari.est_cloture ? 'cloture' : ''}`;

    const statutClass = pari.est_cloture ? 'cloture' : 'ouvert';
    const statutTexte = pari.est_cloture ? 'Clôturé' : 'Ouvert';

    let optionsHTML = '';
    pari.options.forEach(option => {
        // Ajouter pari_id à chaque option
        option.pari_id = pari.id;
        optionsHTML += creerOptionHTML(option, pari.est_cloture);
    });

    const datesHTML = pari.date_ouverture && pari.date_fermeture
        ? `<div class="mkbet-dates">
               Ouvert du ${formatDate(pari.date_ouverture)} au ${formatDate(pari.date_fermeture)}
           </div>`
        : '';

    div.innerHTML = `
        <div class="mkbet-question">
            ${pari.question}
            <span class="mkbet-statut ${statutClass}">${statutTexte}</span>
        </div>
        ${optionsHTML}
        ${datesHTML}
    `;

    // Ajouter les événements de clic APRÈS avoir inséré le HTML
    if (!pari.est_cloture) {
        setTimeout(() => {
            div.querySelectorAll('.mkbet-option[data-option-id]').forEach(optionEl => {
                const pariId = optionEl.getAttribute('data-pari-id');
                const optionId = optionEl.getAttribute('data-option-id');
                
                optionEl.addEventListener('click', function() {
                    gererClicOption(pariId, optionId, this);
                });
            });
        }, 0);
    }

    return div;
}


// ----------------------------------------
// CRÉER HTML D'UNE OPTION
// ----------------------------------------
function creerOptionHTML(option, estCloture) {
    const gagnantClass = option.est_gagnant ? 'gagnant' : '';
    
    let votesHTML = '';
    if (option.votes && option.votes.length > 0) {
        const avatarsHTML = option.votes.map(vote => {
            const nomNormalise = normaliserNom(vote.nom);
            const photoPath = `photoID/${nomNormalise}.png`;
            return `<img src="${photoPath}" 
                         alt="${vote.nom}" 
                         title="${vote.nom}" 
                         class="mkbet-vote-avatar"
                         onerror="this.src='photoID/missing.png'">`;
        }).join('');

        votesHTML = `
            <div class="mkbet-votes-container">
                <span class="mkbet-votes-label">Votes :</span>
                ${avatarsHTML}
                <span class="mkbet-nb-votes">${option.nb_votes}</span>
            </div>
        `;
    } else {
        votesHTML = `
            <div class="mkbet-votes-container">
                <span class="mkbet-aucun-vote">Aucun vote</span>
            </div>
        `;
    }

    // Ajouter les attributs data pour rendre cliquable
    const cliquableAttrs = !estCloture 
        ? `data-pari-id="${option.pari_id}" data-option-id="${option.id}" style="cursor: pointer;"` 
        : '';

    return `
        <div class="mkbet-option ${gagnantClass}" ${cliquableAttrs}>
            <div class="mkbet-option-header">
                <span class="mkbet-option-texte">${option.texte_option}</span>
                <span class="mkbet-cote">Cote: ${option.cote}</span>
            </div>
            ${votesHTML}
        </div>
    `;
}


// ----------------------------------------
// UTILITAIRES
// ----------------------------------------
function formatDate(dateStr) {
    const date = new Date(dateStr);
    return date.toLocaleDateString('fr-FR', {
        day: '2-digit',
        month: '2-digit',
        year: 'numeric'
    });
}

// ========================================
// GESTION DES VOTES
// ========================================

// Gérer le clic sur une option
function gererClicOption(pariId, optionId, element) {
    pariId = String(pariId);
    optionId = String(optionId);

    // Si déjà sélectionné (violet ou normal), on retire le vote
    if (votesEnCours[pariId] === optionId) {
        delete votesEnCours[pariId];
        element.classList.remove('option-selectionnee', 'option-deja-vote');
    } else {
        // Désélectionner l'ancienne option du même pari (violet OU sélection normale)
        const ancienneOption = document.querySelector(
            `.mkbet-option[data-pari-id="${pariId}"].option-selectionnee, 
             .mkbet-option[data-pari-id="${pariId}"].option-deja-vote`
        );
        if (ancienneOption) {
            ancienneOption.classList.remove('option-selectionnee', 'option-deja-vote');
        }
        
        // Sélectionner la nouvelle option
        votesEnCours[pariId] = optionId;
        element.classList.add('option-selectionnee');
    }
    
    afficherBoutonValidation();
}

// Afficher le bouton de validation si au moins un vote
function afficherBoutonValidation() {
    const container = document.getElementById('validation-container');
    
    const aChange = Object.keys(votesEnCours).length !== Object.keys(votesInitiaux).length ||
        Object.entries(votesEnCours).some(([k, v]) => votesInitiaux[k] !== v);
    
    if (aChange) {
        container.style.display = 'block';
        const nbModifs = Object.keys(votesEnCours).length;
        document.getElementById('btn-valider-votes').textContent = 
            `✅ Valider ${nbModifs} pari${nbModifs > 1 ? 's' : ''}`;
    } else {
        container.style.display = 'none';
    }
}


// Valider tous les votes
async function validerVotes() {
    if (!participantActuel) {
        afficherMessage('Veuillez d\'abord vous identifier', 'danger');
        return;
    }
    
    // Calculer les votes à supprimer (présents initialement, absents maintenant)
    const votesASupprimer = Object.keys(votesInitiaux).filter(
        pariId => !(pariId in votesEnCours)
    );

    // Calculer les votes réellement nouveaux/modifiés
    const votesAEnvoyer = {};
    Object.entries(votesEnCours).forEach(([pariId, optionId]) => {
        if (votesInitiaux[pariId] !== optionId) {
            votesAEnvoyer[pariId] = optionId;
        }
    });

    if (Object.keys(votesAEnvoyer).length === 0 && votesASupprimer.length === 0) {
        afficherMessage('Aucune modification à enregistrer', 'warning');
        return;
    }
    
    const btnValider = document.getElementById('btn-valider-votes');
    btnValider.disabled = true;
    btnValider.innerHTML = '<span class="spinner-border spinner-border-sm"></span> Enregistrement...';
    
    try {
        const response = await fetch('enregistrer_votes.php', {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json'
            },
            body: JSON.stringify({
                participant_id: participantActuel.id,
                participant_nom: participantActuel.nom,
                votes: votesAEnvoyer,
                votes_a_supprimer: votesASupprimer,
                annee: 2026
            })
        });
        
        const data = await response.json();
        
        if (data.success) {
            afficherMessage('✅ Vos paris ont été enregistrés avec succès !', 'success');
            
            setTimeout(() => {
                location.reload();
            }, 2000);
        } else {
            afficherMessage('❌ Erreur : ' + data.error, 'danger');
        }
        
    } catch (error) {
        console.error('Erreur:', error);
        afficherMessage('❌ Erreur lors de l\'enregistrement', 'danger');
    } finally {
        btnValider.disabled = false;
        btnValider.textContent = '✅ Valider mes paris';
    }
}

// ----------------------------------------
// CHARGER LES STATISTIQUES D'UNE ANNÉE
// ----------------------------------------
async function chargerStatsMKBet(annee) {
    try {
        const response = await fetch(`get_mkbet.php?action=stats_annee&annee=${annee}`);
        const data = await response.json();

        if (data.success) {
            const spanParieurs = document.getElementById(`nb-parieurs-${annee}`);
            const spanVotes = document.getElementById(`nb-votes-${annee}`);
            const spanListe = document.getElementById(`liste-parieurs-${annee}`);   // ⬅️ AJOUT

            if (spanParieurs) spanParieurs.textContent = data.nb_parieurs;
            if (spanVotes) spanVotes.textContent = data.nb_votes_total;

            if (spanListe) {                                                        // ⬅️ AJOUT
                spanListe.textContent = (data.liste_parieurs && data.liste_parieurs.length > 0)
                    ? data.liste_parieurs.join(', ')
                    : 'Aucun pour l\'instant';
            }
        }
    } catch (error) {
        console.error('Erreur chargement stats:', error);
    }
}



// Afficher un message
function afficherMessage(texte, type) {
    const messageDiv = document.getElementById('message-validation');
    messageDiv.className = `alert alert-${type}`;
    messageDiv.textContent = texte;
    
    setTimeout(() => {
        messageDiv.className = '';
        messageDiv.textContent = '';
    }, 5000);
}

// Initialiser le bouton de validation
document.addEventListener('DOMContentLoaded', () => {
    const btnValider = document.getElementById('btn-valider-votes');
    if (btnValider) {
        btnValider.addEventListener('click', validerVotes);
    }
});

// ----------------------------------------
// CHARGER LES VOTES DÉJÀ EFFECTUÉS
// ----------------------------------------
async function chargerEtAppliquerVotesExistants() {
    if (!participantActuel) return;

    const containers = document.querySelectorAll('.mkbet-container[data-annee]');
    
    votesInitiaux = {};
    votesEnCours = {};

    for (const container of containers) {
        const annee = container.getAttribute('data-annee');

        const params = new URLSearchParams({ annee });
        if (participantActuel.id) {
            params.append('participant_id', participantActuel.id);
        } else {
            params.append('nom', participantActuel.nom);
        }

        try {
            const response = await fetch(`get_votes_participant.php?${params}`);
            const data = await response.json();

            if (data.success && data.votes) {
                // ✅ Conversion explicite en String pour cohérence des types
                Object.entries(data.votes).forEach(([pariId, optionId]) => {
                    votesInitiaux[String(pariId)] = String(optionId);
                    votesEnCours[String(pariId)] = String(optionId);
                });
            }
        } catch (error) {
            console.error('Erreur chargement votes existants:', error);
        }
    }

    appliquerSurbrillanceVotes();
}


// ----------------------------------------
// AFFICHER EN VIOLET LES OPTIONS DÉJÀ VOTÉES
// ----------------------------------------
function appliquerSurbrillanceVotes() {
    retirerSurbrillanceVotes();

    Object.entries(votesEnCours).forEach(([pariId, optionId]) => {
        const optionEl = document.querySelector(
            `.mkbet-option[data-pari-id="${pariId}"][data-option-id="${optionId}"]`
        );
        if (optionEl) {
            optionEl.classList.add('option-deja-vote');
        }
    });

    afficherBoutonValidation();
}

function retirerSurbrillanceVotes() {
    document.querySelectorAll('.option-deja-vote, .option-selectionnee').forEach(el => {
        el.classList.remove('option-deja-vote', 'option-selectionnee');
    });
    afficherBoutonValidation();
}


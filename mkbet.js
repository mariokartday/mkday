// ========================================
// GESTION DE L'IDENTIFICATION
// ========================================

let participantActuel = null;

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
        } else {
            customInput.disabled = false;
            participantActuel = null;
            info.classList.add('d-none');
        }
    });
    
    // Saisie manuelle
    customInput.addEventListener('input', () => {
        if (customInput.value.trim()) {
            select.value = '';
            select.disabled = true;
            
            participantActuel = {
                id: null,
                nom: customInput.value.trim()
            };
            
            afficherParticipant();
        } else {
            select.disabled = false;
            participantActuel = null;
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

let votesEnCours = {}; // Stocke les votes : { pari_id: option_id }

// Gérer le clic sur une option
function gererClicOption(pariId, optionId, element) {
    // Si déjà sélectionné, désélectionner
    if (votesEnCours[pariId] === optionId) {
        delete votesEnCours[pariId];
        element.classList.remove('option-selectionnee');
    } else {
        // Désélectionner l'ancienne option du même pari
        const ancienneOption = document.querySelector(
            `.mkbet-option[data-pari-id="${pariId}"].option-selectionnee`
        );
        if (ancienneOption) {
            ancienneOption.classList.remove('option-selectionnee');
        }
        
        // Sélectionner la nouvelle option
        votesEnCours[pariId] = optionId;
        element.classList.add('option-selectionnee');
    }
    
    // Afficher/masquer le bouton de validation
    afficherBoutonValidation();
}

// Afficher le bouton de validation si au moins un vote
function afficherBoutonValidation() {
    const container = document.getElementById('validation-container');
    const nbVotes = Object.keys(votesEnCours).length;
    
    if (nbVotes > 0) {
        container.style.display = 'block';
        document.getElementById('btn-valider-votes').textContent = 
            `✅ Valider mes ${nbVotes} pari${nbVotes > 1 ? 's' : ''}`;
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
    
    if (Object.keys(votesEnCours).length === 0) {
        afficherMessage('Aucun pari sélectionné', 'warning');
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
                votes: votesEnCours,
                annee: 2026
            })
        });
        
        const data = await response.json();
        
        if (data.success) {
            afficherMessage('✅ Vos paris ont été enregistrés avec succès !', 'success');
            votesEnCours = {};
            
            // Désélectionner toutes les options
            document.querySelectorAll('.option-selectionnee').forEach(el => {
                el.classList.remove('option-selectionnee');
            });
            
            afficherBoutonValidation();
            
            // Recharger les paris pour afficher les votes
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

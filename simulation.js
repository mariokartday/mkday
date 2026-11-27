// ============================================================
// simulation.js
// ============================================================

// Données globales
let confrontationKey = [];
let confrontation = [];
let plannings = {};

// Liste des joueurs (extraite dynamiquement du JSON)
let tousLesJoueurs = [];
let joueursderniereEdition = [];
let vainqueursHistoriques = [];
let derniersHistoriques = [];


// ============================================================
// CHARGEMENT DES DONNÉES
// ============================================================
async function chargerDonnees() {
  const [ck, c, p9, p10, p11, p12, derniereEdition, vainqueurs, derniers] = await Promise.all([
    fetch('Rcode/data/confrontation_key.json').then(r => r.json()),
    fetch('Rcode/data/confrontation.json').then(r => r.json()),
    fetch('Rcode/data/planning_9.json').then(r => r.json()),
    fetch('Rcode/data/planning_10.json').then(r => r.json()),
    fetch('Rcode/data/planning_11.json').then(r => r.json()),
    fetch('Rcode/data/planning_12.json').then(r => r.json()),
    fetch('get_stats.php?action=participants_derniere_edition').then(r => r.json()),
    fetch('get_stats.php?action=vainqueurs_historiques').then(r => r.json()),
    fetch('get_stats.php?action=derniers_historiques').then(r => r.json()), // ✅ NOUVEAU
  ]);

  confrontationKey = ck;
  confrontation = c;
  plannings = { 9: p9, 10: p10, 11: p11, 12: p12 };
  tousLesJoueurs = [...new Set(confrontationKey.map(r => r.P1))].sort();
  joueursderniereEdition = derniereEdition.success ? derniereEdition.participants : [];
  vainqueursHistoriques = vainqueurs.success ? vainqueurs.vainqueurs : [];
  derniersHistoriques = derniers.success ? derniers.derniers : []; // ✅ NOUVEAU

  console.log("✅ Données chargées !", tousLesJoueurs);
  console.log("✅ Dernière édition :", joueursderniereEdition);
  console.log("✅ Vainqueurs historiques :", vainqueursHistoriques);
  console.log("✅ Derniers historiques :", derniersHistoriques); // ✅ NOUVEAU
  return tousLesJoueurs;
}


// ============================================================
// FONCTIONS UTILITAIRES
// ============================================================

function bernoulli(prob) {
  return Math.random() < prob ? 1 : 0;
}

function rbinomVec(n, prob) {
  return Array.from({ length: n }, () => bernoulli(prob));
}

function shuffle(array) {
  const arr = [...array];
  for (let i = arr.length - 1; i > 0; i--) {
    const j = Math.floor(Math.random() * (i + 1));
    [arr[i], arr[j]] = [arr[j], arr[i]];
  }
  return arr;
}

function leftJoin(left, right, keys) {
  return left.map(rowL => {
    const match = right.find(rowR => keys.every(k => rowL[k] === rowR[k]));
    return match ? { ...rowL, ...match } : rowL;
  });
}

// ============================================================
// SIMULATION PRINCIPALE
// ============================================================
function lancerSimulation(players_input, nb_simulations) {

  const nb_players = players_input.length;
  const nb_J = nb_players;

  // Vérifie que le planning existe
  if (!plannings[nb_players]) {
    throw new Error(`Pas de planning disponible pour ${nb_players} joueurs.`);
  }

  const planning_raw = plannings[nb_players];

  // Filtre confrontationKey sur les joueurs sélectionnés
  const confrontationShort = confrontationKey.filter(row =>
    players_input.includes(row.P1) && players_input.includes(row.P2)
  );

  // Journées : J1, J2, ... Jn
  const journees = Array.from({ length: nb_J }, (_, i) => `J${i + 1}`);

  let cote_scenario = [];

  // Compteurs spéciaux
  let Vix_first_total = 0;
  let Courtot_only_first_W = 0;
  let Carlino_only_first_N = 0;
  let Bao_above_scal = 0;
  let useless_last_J = 0;

  for (let s = 1; s <= nb_simulations; s++) {

    // 1) Mélange des joueurs
    const players_shuffled = shuffle(players_input);

    // 2) Reconstruit le planning avec les joueurs mélangés
    let planning = players_shuffled.map((player, i) => {
      const row = { Player: player };
      journees.forEach((j, ji) => {
        row[j] = planning_raw[i][`V${ji + 1}`];
      });
      return row;
    });

    // 3) pivot_longer : une ligne par (Player, Journée, Console)
    let planning_longer = [];
    planning.forEach(row => {
      journees.forEach((j, ji) => {
        planning_longer.push({
          Player: row.Player,
          J: ji + 1,
          Console: row[j]
        });
      });
    });

    // 4) Toutes les paires sur même console/journée
    let planning_confrontation = [];
    for (let a = 0; a < planning_longer.length; a++) {
      for (let b = 0; b < planning_longer.length; b++) {
        const rowA = planning_longer[a];
        const rowB = planning_longer[b];
        if (
          rowA.J === rowB.J &&
          rowA.Console === rowB.Console &&
          rowA.Player !== rowB.Player
        ) {
          planning_confrontation.push({
            J: rowA.J,
            Console: rowA.Console,
            P1: rowA.Player,
            P2: rowB.Player
          });
        }
      }
    }

    // 5) left_join avec confrontationShort
    planning_confrontation = leftJoin(
      planning_confrontation,
      confrontationShort,
      ['P1', 'P2', 'Console']
    );

    // 6) Tirage Bernoulli par confront_key
    const keys_seen = {};
    const results_temp = planning_confrontation.map(row => {
      const k = row.confront_key;
      if (k === undefined) return { ...row, Pts: 0.5 };
      if (!(k in keys_seen)) {
        keys_seen[k] = bernoulli(row.W_Proba ?? 0.5);
        return { ...row, Pts: keys_seen[k] };
      } else {
        return { ...row, Pts: 1 - keys_seen[k] };
      }
    });

    // 7) Compteurs spéciaux
    const courtot_W = results_temp.filter(r => r.P1 === "Courtot" && r.Console === "W");
    if (courtot_W.length > 0 && courtot_W.every(r => r.Pts > 0.9)) Courtot_only_first_W++;

    const carlino_N = results_temp.filter(r => r.P1 === "Carlino" && r.Console === "N");
    if (carlino_N.length > 0 && carlino_N.every(r => r.Pts > 0.9)) Carlino_only_first_N++;

    // 8) Total par joueur/journée
    const grouped_PJ = {};
    results_temp.forEach(row => {
      const k = `${row.P1}|${row.J}`;
      if (!grouped_PJ[k]) {
        grouped_PJ[k] = { P1: row.P1, J: row.J, Total: 0, nb_player: 0 };
      }
      grouped_PJ[k].Total += row.Pts;
      grouped_PJ[k].nb_player += 1;
    });

    let results_def = Object.values(grouped_PJ).map(r => ({
      ...r,
      nb_first: r.Total === r.nb_player ? 1 : 0,
      Total: r.nb_player === 2 ? r.Total + 1 : r.Total
    }));

    // 9) useless_last_J
    const totals_without_last = {};
    results_def.filter(r => r.J < nb_J).forEach(r => {
      if (!totals_without_last[r.P1]) totals_without_last[r.P1] = 0;
      totals_without_last[r.P1] += r.Total;
    });
    const sorted_totals = Object.values(totals_without_last).sort((a, b) => b - a);
    if (sorted_totals.length >= 2 && sorted_totals[0] - sorted_totals[1] > 2) useless_last_J++;

    // 10) Agrège par joueur
    const grouped_P = {};
    results_def.forEach(r => {
      if (!grouped_P[r.P1]) grouped_P[r.P1] = { P1: r.P1, Total: 0, nb_first: 0 };
      grouped_P[r.P1].Total += r.Total;
      grouped_P[r.P1].nb_first += r.nb_first;
    });

    results_def = Object.values(grouped_P).sort((a, b) =>
      b.Total - a.Total || b.nb_first - a.nb_first
    );

    // Vix_first_total
    const vix = results_def.find(r => r.P1 === "Vix");
    if (vix) Vix_first_total += Math.min(vix.nb_first, 1);

    // 11) Tie-breaking si 2 joueurs à égalité au sommet
    const maxTotal = results_def[0].Total;
    const winners = results_def.filter(r => r.Total === maxTotal);
    if (winners.length === 2) {
      const P_1 = winners[0].P1;
      const P_2 = winners[1].P1;
      const matchTB = confrontation.find(r =>
        r.P1 === P_1 && r.P2 === P_2 && r.Console !== "D"
      );
      const proba_P1 = matchTB ? matchTB.W_Proba : 0.5;
      const TB = rbinomVec(3, proba_P1).reduce((a, b) => a + b, 0);
      if (TB < 2) {
        const idx0 = results_def.findIndex(r => r.P1 === P_1);
        const idx1 = results_def.findIndex(r => r.P1 === P_2);
        [results_def[idx0], results_def[idx1]] = [results_def[idx1], results_def[idx0]];
      }
    }

    // Bao above Scal
    const rankBao = results_def.findIndex(r => r.P1 === "Bao");
    const rankScal = results_def.findIndex(r => r.P1 === "Scal");
    if (rankBao !== -1 && rankScal !== -1 && rankBao < rankScal) Bao_above_scal++;

    // 12) Rang final
    const results_fin = players_input.map(player => {
      const idx = results_def.findIndex(r => r.P1 === player);
      return {
        Player: player,
        IT: `IT${s}`,
        Rank: idx !== -1 ? idx + 1 : nb_players
      };
    });

    cote_scenario = cote_scenario.concat(results_fin);
  }

  // ============================================================
  // CALCUL DES COTES FINALES
  // ============================================================
  return calculerCotes(cote_scenario, players_input, nb_players, nb_simulations);
}

// ============================================================
// CALCUL DES COTES
// ============================================================
function calculerCotes(cote_scenario, players_input, nb_players, nb_simulations) {

  const summary = {};
  players_input.forEach(p => {
    summary[p] = Array(nb_players + 1).fill(0);
  });

  cote_scenario.forEach(row => {
    if (summary[row.Player] !== undefined) {
      summary[row.Player][row.Rank]++;
    }
  });

  const resultats = players_input.map(p => {
    const top1_count = summary[p][1] || 0;
    const top3_count = (summary[p][1] || 0) + (summary[p][2] || 0) + (summary[p][3] || 0);
    const last_count = summary[p][nb_players] || 0;
    const bottom3_count = (summary[p][nb_players] || 0)
      + (summary[p][nb_players - 1] || 0)
      + (summary[p][nb_players - 2] || 0);

    // ✅ Si jamais arrivé : cote = nb_simulations (au lieu de N/A)
    const top1_cote = top1_count > 0
      ? Math.round(nb_simulations / top1_count * 100) / 100
      : nb_simulations;

    const top3_cote = top3_count > 0
      ? Math.round(nb_simulations / top3_count * 100) / 100
      : nb_simulations;

    const last_cote = last_count > 0
      ? Math.round(nb_simulations / last_count * 100) / 100
      : nb_simulations;

    const bottom3_cote = bottom3_count > 0
      ? Math.round(nb_simulations / bottom3_count * 100) / 100
      : nb_simulations;

    return {
      Player: p,
      top1_cote,
      top3_cote,
      last_cote,
      bottom3_cote,
    };
  });

  // ✅ NOUVEAU : cote_new_winner
  // Joueurs participants qui n'ont JAMAIS gagné
  const nouveauxVainqueursPotentiels = players_input.filter(p =>
    !vainqueursHistoriques.includes(p)
  );

  // Somme des victoires de ces joueurs
  const nb_new_winner = nouveauxVainqueursPotentiels.reduce((acc, p) => {
    return acc + (summary[p][1] || 0);
  }, 0);

  const cote_new_winner = nb_new_winner > 0
    ? Math.round(nb_simulations / nb_new_winner * 100) / 100
    : nb_simulations;


  // ✅ NOUVEAU : cote_new_loser
  // Joueurs participants qui n'ont JAMAIS fini derniers
  const nouveauxDerniersPotentiels = players_input.filter(p =>
    !derniersHistoriques.includes(p)
  );

  // Somme des dernières places de ces joueurs
  const nb_new_loser = nouveauxDerniersPotentiels.reduce((acc, p) => {
    return acc + (summary[p][nb_players] || 0);
  }, 0);

  const cote_new_loser = nb_new_loser > 0
    ? Math.round(nb_simulations / nb_new_loser * 100) / 100
    : nb_simulations;

  // Retourne tout
  return {
    joueurs: resultats.sort((a, b) => a.top1_cote - b.top1_cote || b.last_cote - a.last_cote),
    cote_new_winner,
    nouveauxVainqueursPotentiels,
    cote_new_loser,        // ✅ NOUVEAU
    nouveauxDerniersPotentiels, // ✅ NOUVEAU
  };

}

// ============================================================
// MKBET — Initialisation (seulement si on est sur la page)
// ============================================================
document.addEventListener('DOMContentLoaded', async () => {

  // ✅ Vérifie qu'on est bien sur la page MKBet
  const checkboxContainer = document.getElementById('checkboxJoueurs');
  if (!checkboxContainer) return; // On n'est pas sur MKBet, on s'arrête

  // Charge les données JSON
  await chargerDonnees();

  // Génère les checkboxes dynamiquement
  tousLesJoueurs.forEach(joueur => {

    // ✅ Coché si le joueur était dans la dernière édition
    const estDansderniereEdition = joueursderniereEdition.includes(joueur);

    const div = document.createElement('div');
    div.classList.add('form-check', 'form-check-inline');
    div.innerHTML = `
        <input 
            class="form-check-input player-checkbox" 
            type="checkbox" 
            id="cb_${joueur}" 
            value="${joueur}" 
            ${estDansderniereEdition ? 'checked' : ''}
        />
        <label class="form-check-label" for="cb_${joueur}">
            ${joueur}
        </label>
    `;
    checkboxContainer.appendChild(div);
  });

  // ============================================================
  // COMPTEUR DE JOUEURS SÉLECTIONNÉS
  // ============================================================
  function mettreAJourCompteur() {
    const nb = document.querySelectorAll('.player-checkbox:checked').length;
    const badge = document.getElementById('compteurJoueurs');
    if (!badge) return;

    badge.textContent = `${nb} sélectionné(s)`;

    // ✅ Couleur dynamique selon la validité
    if (nb < 9 || nb > 12) {
      badge.className = 'badge bg-danger';
    } else {
      badge.className = 'badge bg-success';
    }
  }

  // ✅ Branche l'événement sur chaque checkbox
  checkboxContainer.addEventListener('change', mettreAJourCompteur);

  // ✅ Initialise le compteur au chargement
  mettreAJourCompteur();



  // Bouton simulation
  document.getElementById('btnSimuler').addEventListener('click', () => {

    const players_input = [...document.querySelectorAll('.player-checkbox:checked')]
      .map(cb => cb.value);

    const nb_simulations = parseInt(document.getElementById('nbSimulations').value);
    const erreurDiv = document.getElementById('erreurProba');
    const loadingDiv = document.getElementById('loadingProba');
    const resultatDiv = document.getElementById('resultatProba');

    // Reset
    erreurDiv.classList.add('d-none');
    resultatDiv.classList.add('d-none');
    document.getElementById('cotesSpeciales').classList.add('d-none');

    // Validations
    if (players_input.length < 9 || players_input.length > 12) {
      erreurDiv.textContent = `⚠️ Sélectionne entre 9 et 12 joueurs (actuellement : ${players_input.length})`;
      erreurDiv.classList.remove('d-none');
      return;
    }
    if (nb_simulations < 100 || nb_simulations > 1000) {
      erreurDiv.textContent = "⚠️ Le nombre de simulations doit être entre 100 et 1000.";
      erreurDiv.classList.remove('d-none');
      return;
    }

    // ✅ Affiche la barre de progression
    const progressContainer = document.getElementById('progressContainer');
    const progressBar = document.getElementById('progressBar');
    const progressLabel = document.getElementById('progressLabel');

    progressContainer.classList.remove('d-none');
    progressBar.style.width = '0%';
    progressBar.setAttribute('aria-valuenow', 0);
    progressLabel.textContent = '0%';

    // ✅ Lance la simulation en chunks asynchrones
    lancerSimulationAsync(players_input, nb_simulations, (percent) => {
      // Callback de progression
      progressBar.style.width = percent + '%';
      progressBar.setAttribute('aria-valuenow', percent);
      progressLabel.textContent = percent + '%';

    }).then(resultats => {
      // ✅ Succès : affiche les résultats
      afficherResultats(resultats.joueurs, nb_simulations);
      afficherCotesSpeciales(resultats, nb_simulations);
      progressContainer.classList.add('d-none');

    }).catch(e => {
      erreurDiv.textContent = `❌ Erreur : ${e.message}`;
      erreurDiv.classList.remove('d-none');
      progressContainer.classList.add('d-none');
    });
  });
});

// ============================================================
// AFFICHAGE DES RÉSULTATS
// ============================================================
function afficherResultats(resultats, nb_simulations) {
  const tbody = document.getElementById('resultatBody');
  const resultatDiv = document.getElementById('resultatProba');

  // ✅ Vide le tbody
  tbody.innerHTML = '';

  // ✅ Supprime l'ancienne caption si elle existe
  const oldCaption = tbody.parentElement.querySelector('caption');
  if (oldCaption) oldCaption.remove();

  resultats.forEach((row, index) => {
    const medal = index === -1 ? '🥇' : index === -1 ? '🥈' : index === -2 ? '🥉' : '';

    const tr = document.createElement('tr');
    tr.innerHTML = `
      <td>${medal} <strong>${row.Player}</strong></td>
      <td>${row.top1_cote}</td>
      <td>${row.top3_cote}</td>
      <td>${row.bottom3_cote}</td>
      <td>${row.last_cote}</td>
    `;
    tbody.appendChild(tr);
  });

  // ✅ Crée une nouvelle caption
  const info = document.createElement('caption');
  info.classList.add('caption-top', 'text-muted', 'small');
  info.textContent = `Résultats basés sur ${nb_simulations} simulations`;
  tbody.parentElement.prepend(info);

  resultatDiv.classList.remove('d-none');
}


function afficherCotesSpeciales(resultats, nb_simulations) {
  const zone = document.getElementById('cotesSpeciales');
  if (!zone) return;

  zone.innerHTML = '';

  const listeNouveaux = resultats.nouveauxVainqueursPotentiels.join(', ') || 'Aucun';
  const listeDerniers = resultats.nouveauxDerniersPotentiels.join(', ') || 'Aucun'; // ✅

  zone.innerHTML = `
        <table class="table table-bordered table-hover mt-3">
            <thead class="table-dark">
                <tr>
                    <th>Paris spéciaux</th>
                    <th>Joueurs concernés</th>
                    <th>Cote</th>
                </tr>
            </thead>
            <tbody>
                <tr>
                    <td>🏆 Nouveau vainqueur</td>
                    <td><small class="text-muted">${listeNouveaux}</small></td>
                    <td><strong>${resultats.cote_new_winner}</strong></td>
                </tr>
                <tr>
                    <td>💀 Nouveau dernier</td>
                    <td><small class="text-muted">${listeDerniers}</small></td>
                    <td><strong>${resultats.cote_new_loser}</strong></td>
                </tr>
            </tbody>
        </table>
    `;
  zone.classList.remove('d-none');
}


// ============================================================
// SIMULATION ASYNCHRONE AVEC PROGRESSION
// ============================================================
function lancerSimulationAsync(players_input, nb_simulations, onProgress) {
  return new Promise((resolve, reject) => {

    const nb_players = players_input.length;
    const nb_J = nb_players;

    if (!plannings[nb_players]) {
      return reject(new Error(`Pas de planning disponible pour ${nb_players} joueurs.`));
    }

    const planning_raw = plannings[nb_players];
    const confrontationShort = confrontationKey.filter(row =>
      players_input.includes(row.P1) && players_input.includes(row.P2)
    );
    const journees = Array.from({ length: nb_J }, (_, i) => `J${i + 1}`);

    // ✅ Compteurs spéciaux déclarés ICI (scope partagé avec simulerUneIteration)
    let Vix_first_total = 0;
    let Courtot_only_first_W = 0;
    let Carlino_only_first_N = 0;
    let Bao_above_scal = 0;
    let useless_last_J = 0;

    // Accumulateur
    let cote_scenario = [];
    let s = 1;

    // ✅ Chunk dynamique = 5% des simulations
    const CHUNK_SIZE = Math.max(1, Math.round(nb_simulations * 0.05));

    function runChunk() {
      const end = Math.min(s + CHUNK_SIZE - 1, nb_simulations);

      for (; s <= end; s++) {
        const result = simulerUneIteration(
          s, players_input, nb_players, nb_J,
          planning_raw, confrontationShort, journees,
          // ✅ On passe les compteurs en paramètres
          counters
        );
        cote_scenario = cote_scenario.concat(result);
      }

      // ✅ Mise à jour barre de progression
      const percent = Math.round((Math.min(s - 1, nb_simulations) / nb_simulations) * 100);
      onProgress(percent);

      if (s <= nb_simulations) {
        setTimeout(runChunk, 0);
      } else {
        try {
          const resultats = calculerCotes(
            cote_scenario, players_input, nb_players, nb_simulations
          );
          resolve(resultats);
        } catch (e) {
          reject(e);
        }
      }
    }

    // ✅ Objet compteurs partagé entre les itérations
    const counters = {
      Vix_first_total,
      Courtot_only_first_W,
      Carlino_only_first_N,
      Bao_above_scal,
      useless_last_J
    };

    setTimeout(runChunk, 0);
  });
}

// ============================================================
// UNE SEULE ITÉRATION DE SIMULATION
// ============================================================
function simulerUneIteration(s, players_input, nb_players, nb_J, planning_raw, confrontationShort, journees, counters) {

  // 1) Mélange des joueurs
  const players_shuffled = shuffle(players_input);

  // 2) Reconstruit le planning avec les joueurs mélangés
  let planning = players_shuffled.map((player, i) => {
    const row = { Player: player };
    journees.forEach((j, ji) => {
      row[j] = planning_raw[i][`V${ji + 1}`];
    });
    return row;
  });

  // 3) pivot_longer : une ligne par (Player, Journée, Console)
  let planning_longer = [];
  planning.forEach(row => {
    journees.forEach((j, ji) => {
      planning_longer.push({
        Player: row.Player,
        J: ji + 1,
        Console: row[j]
      });
    });
  });

  // 4) Toutes les paires sur même console/journée
  let planning_confrontation = [];
  for (let a = 0; a < planning_longer.length; a++) {
    for (let b = 0; b < planning_longer.length; b++) {
      const rowA = planning_longer[a];
      const rowB = planning_longer[b];
      if (
        rowA.J === rowB.J &&
        rowA.Console === rowB.Console &&
        rowA.Player !== rowB.Player
      ) {
        planning_confrontation.push({
          J: rowA.J,
          Console: rowA.Console,
          P1: rowA.Player,
          P2: rowB.Player
        });
      }
    }
  }

  // 5) left_join avec confrontationShort
  planning_confrontation = leftJoin(
    planning_confrontation,
    confrontationShort,
    ['P1', 'P2', 'Console']
  );

  // 6) Tirage Bernoulli par confront_key
  const keys_seen = {};
  const results_temp = planning_confrontation.map(row => {
    const k = row.confront_key;
    if (k === undefined) return { ...row, Pts: 0.5 };
    if (!(k in keys_seen)) {
      keys_seen[k] = bernoulli(row.W_Proba ?? 0.5);
      return { ...row, Pts: keys_seen[k] };
    } else {
      return { ...row, Pts: 1 - keys_seen[k] };
    }
  });

  // 7) ✅ Compteurs spéciaux via l'objet counters
  const courtot_W = results_temp.filter(r => r.P1 === "Courtot" && r.Console === "W");
  if (courtot_W.length > 0 && courtot_W.every(r => r.Pts > 0.9)) counters.Courtot_only_first_W++;

  const carlino_N = results_temp.filter(r => r.P1 === "Carlino" && r.Console === "N");
  if (carlino_N.length > 0 && carlino_N.every(r => r.Pts > 0.9)) counters.Carlino_only_first_N++;

  // 8) Total par joueur/journée
  const grouped_PJ = {};
  results_temp.forEach(row => {
    const k = `${row.P1}|${row.J}`;
    if (!grouped_PJ[k]) {
      grouped_PJ[k] = { P1: row.P1, J: row.J, Total: 0, nb_player: 0 };
    }
    grouped_PJ[k].Total += row.Pts;
    grouped_PJ[k].nb_player += 1;
  });

  let results_def = Object.values(grouped_PJ).map(r => ({
    ...r,
    nb_first: r.Total === r.nb_player ? 1 : 0,
    Total: r.nb_player === 2 ? r.Total + 1 : r.Total
  }));

  // 9) useless_last_J
  const totals_without_last = {};
  results_def.filter(r => r.J < nb_J).forEach(r => {
    if (!totals_without_last[r.P1]) totals_without_last[r.P1] = 0;
    totals_without_last[r.P1] += r.Total;
  });
  const sorted_totals = Object.values(totals_without_last).sort((a, b) => b - a);
  if (sorted_totals.length >= 2 && sorted_totals[0] - sorted_totals[1] > 2) counters.useless_last_J++;

  // 10) Agrège par joueur
  const grouped_P = {};
  results_def.forEach(r => {
    if (!grouped_P[r.P1]) grouped_P[r.P1] = { P1: r.P1, Total: 0, nb_first: 0 };
    grouped_P[r.P1].Total += r.Total;
    grouped_P[r.P1].nb_first += r.nb_first;
  });

  results_def = Object.values(grouped_P).sort((a, b) =>
    b.Total - a.Total || b.nb_first - a.nb_first
  );

  // ✅ Vix_first_total via counters
  const vix = results_def.find(r => r.P1 === "Vix");
  if (vix) counters.Vix_first_total += Math.min(vix.nb_first, 1);

  // 11) Tie-breaking si 2 joueurs à égalité au sommet
  const maxTotal = results_def[0].Total;
  const winners = results_def.filter(r => r.Total === maxTotal);
  if (winners.length === 2) {
    const P_1 = winners[0].P1;
    const P_2 = winners[1].P1;
    const matchTB = confrontation.find(r =>
      r.P1 === P_1 && r.P2 === P_2 && r.Console !== "D"
    );
    const proba_P1 = matchTB ? matchTB.W_Proba : 0.5;
    const TB = rbinomVec(3, proba_P1).reduce((a, b) => a + b, 0);
    if (TB < 2) {
      const idx0 = results_def.findIndex(r => r.P1 === P_1);
      const idx1 = results_def.findIndex(r => r.P1 === P_2);
      [results_def[idx0], results_def[idx1]] = [results_def[idx1], results_def[idx0]];
    }
  }

  // ✅ Bao above Scal via counters
  const rankBao = results_def.findIndex(r => r.P1 === "Bao");
  const rankScal = results_def.findIndex(r => r.P1 === "Scal");
  if (rankBao !== -1 && rankScal !== -1 && rankBao < rankScal) counters.Bao_above_scal++;

  // 12) Rang final
  const results_fin = players_input.map(player => {
    const idx = results_def.findIndex(r => r.P1 === player);
    return {
      Player: player,
      IT: `IT${s}`,
      Rank: idx !== -1 ? idx + 1 : nb_players
    };
  });

  return results_fin;
}




// ========================================
// MKBET - PROBABILITÉS- LOCAL
// ========================================
// const PLUMBER_URL = "http://localhost:8000";
// const API_URL_MKBET = "get_stats.php";

// // ✅ Charger la liste des participants depuis la BDD
// async function chargerParticipantsMKBet() {
//     const select = document.getElementById('selectParticipantMKBet');
//     if (!select) return; // ✅ On n'est pas sur la page MKBet

//     try {
//         const response = await fetch(`${API_URL_MKBET}?action=participants_mkbet`);
//         const data     = await response.json();

//         if (data.success) {
//             data.participants.forEach(nom => {
//                 const option       = document.createElement('option');
//                 option.value       = nom;
//                 option.textContent = nom;
//                 select.appendChild(option);
//             });
//         }
//     } catch (error) {
//         console.error('Erreur chargement participants MKBet:', error);
//     }
// }

// // ✅ Appeler R quand on choisit un participant
// async function afficherProba(nom) {
//     const zoneResultat = document.getElementById('resultatProba');
//     const zoneLoading  = document.getElementById('loadingProba');
//     const zoneErreur   = document.getElementById('erreurProba');
//     const probaNom     = document.getElementById('probaNom');
//     const probaValeur  = document.getElementById('probaValeur');

//     // Reset
//     zoneResultat.classList.add('d-none');
//     zoneErreur.classList.add('d-none');
//     zoneLoading.classList.remove('d-none');

//     try {
//         const response = await fetch(
//             `${PLUMBER_URL}/proba?nom=${encodeURIComponent(nom)}`
//         );
//         const data = await response.json();

//         zoneLoading.classList.add('d-none');

//         if (data.success) {
//             probaNom.textContent   = data.participant;
//             probaValeur.textContent = data.proba_pct;
//             zoneResultat.classList.remove('d-none');
//         } else {
//             zoneErreur.textContent = data.message;
//             zoneErreur.classList.remove('d-none');
//         }

//     } catch (error) {
//         zoneLoading.classList.add('d-none');
//         zoneErreur.textContent = "Impossible de contacter le serveur R.";
//         zoneErreur.classList.remove('d-none');
//     }
// }

// // ✅ Écouter le changement de sélection
// document.addEventListener('DOMContentLoaded', () => {
//     chargerParticipantsMKBet();

//     const select = document.getElementById('selectParticipantMKBet');
//     if (select) {
//         select.addEventListener('change', (e) => {
//             const nom = e.target.value;
//             if (nom) afficherProba(nom);
//         });
//     }
// });

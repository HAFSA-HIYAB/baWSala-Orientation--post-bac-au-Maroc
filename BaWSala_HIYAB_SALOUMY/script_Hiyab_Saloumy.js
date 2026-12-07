/**
 * PROJET : Système Expert d'Orientation Universitaire des Bacheliers au Maroc
 * NOM DE CODE : BaWSala (بوصلة)
 * FICHIER : script_Hiyab_Saloumy.js (Logique Applicative, Appels API SWI-Prolog & Mode Autonome)
 * DATE : 2026-2027
 */

// Configuration de l'API SWI-Prolog
const API_BASE_URL = window.location.origin.startsWith('http') 
  ? window.location.origin 
  : 'http://localhost:8080';

let isBackendConnected = false;
let currentResults = null;
let currentStudentProfile = null;

/* ==========================================================================
   1. INITIALISATION AU CHARGEMENT DE LA PAGE
   ========================================================================== */
document.addEventListener('DOMContentLoaded', () => {
  initThemeToggle();
  initFormSync();
  initCitySelector();
  checkBackendHealth();
  attachFormListeners();
});

/* ==========================================================================
   2. GESTION DU THÈME CLAIR / SOMBRE
   ========================================================================== */
function initThemeToggle() {
  const themeToggleBtn = document.getElementById('theme-toggle');
  const savedTheme = localStorage.getItem('bawsala_theme') || 'light';
  document.documentElement.setAttribute('data-theme', savedTheme);

  themeToggleBtn.addEventListener('click', () => {
    const currentTheme = document.documentElement.getAttribute('data-theme');
    const newTheme = currentTheme === 'dark' ? 'light' : 'dark';
    document.documentElement.setAttribute('data-theme', newTheme);
    localStorage.setItem('bawsala_theme', newTheme);
  });
}

/* ==========================================================================
   3. SYNCHRONISATION DES INPUTS SLIDERS & NUMBERS
   ========================================================================== */
function initFormSync() {
  const moySlider = document.getElementById('moyenne_slider');
  const moyInput = document.getElementById('moyenne');
  const budgetSlider = document.getElementById('budget_slider');
  const budgetInput = document.getElementById('budget_max');

  // Synchronisation Moyenne
  moySlider.addEventListener('input', (e) => {
    moyInput.value = parseFloat(e.target.value).toFixed(2);
  });
  moyInput.addEventListener('input', (e) => {
    let val = parseFloat(e.target.value);
    if (isNaN(val)) val = 10;
    if (val < 0) val = 0;
    if (val > 20) val = 20;
    moySlider.value = val;
  });

  // Synchronisation Budget
  budgetSlider.addEventListener('input', (e) => {
    budgetInput.value = e.target.value;
  });
  budgetInput.addEventListener('input', (e) => {
    let val = parseInt(e.target.value, 10);
    if (isNaN(val) || val < 0) val = 0;
    budgetSlider.value = Math.min(val, 100000);
  });

  // Bouton Hero "Commencer"
  const btnStart = document.getElementById('btn-start');
  if (btnStart) {
    btnStart.addEventListener('click', () => {
      document.getElementById('section-formulaire').scrollIntoView({ behavior: 'smooth' });
    });
  }

  // Modale Close Buttons
  const btnCloseModal = document.getElementById('btn-close-modal');
  const btnModalDone = document.getElementById('btn-modal-done');
  const modal = document.getElementById('modal-explanation');

  [btnCloseModal, btnModalDone].forEach(btn => {
    if (btn) btn.addEventListener('click', () => modal.hidden = true);
  });
  modal.addEventListener('click', (e) => {
    if (e.target === modal) modal.hidden = true;
  });

  // Bouton Recommencer
  const btnRestart = document.getElementById('btn-restart');
  if (btnRestart) {
    btnRestart.addEventListener('click', () => {
      document.getElementById('section-resultats').hidden = true;
      document.getElementById('section-formulaire').scrollIntoView({ behavior: 'smooth' });
    });
  }

  // Accordéon Formations Écartées
  const btnToggleDiscarded = document.getElementById('btn-toggle-discarded');
  const discardedSection = document.getElementById('discarded-section');
  if (btnToggleDiscarded && discardedSection) {
    btnToggleDiscarded.addEventListener('click', () => {
      discardedSection.hidden = !discardedSection.hidden;
      btnToggleDiscarded.querySelector('.chevron-icon').textContent = discardedSection.hidden ? '▼' : '▲';
    });
  }
}

/* ==========================================================================
   4. SÉLECTION ET MOBILITÉ GÉOGRAPHIQUE
   ========================================================================== */
function initCitySelector() {
  const btnToggleAll = document.getElementById('btn-toggle-all-cities');
  const cityCheckboxes = document.querySelectorAll('#cities-container input[type="checkbox"]');

  btnToggleAll.addEventListener('click', () => {
    const allChecked = Array.from(cityCheckboxes).every(c => c.checked);
    cityCheckboxes.forEach(c => c.checked = !allChecked);
    btnToggleAll.textContent = allChecked ? 'Sélectionner toutes les villes' : 'Désélectionner tout';
  });
}

/* ==========================================================================
   5. HEALTH CHECK BACKEND SWI-PROLOG
   ========================================================================== */
async function checkBackendHealth() {
  const statusIndicator = document.getElementById('backend-status');
  const statusLabel = statusIndicator.querySelector('.status-label');

  try {
    const response = await fetch(`${API_BASE_URL}/api/status`, { method: 'GET' });
    if (response.ok) {
      const data = await response.json();
      isBackendConnected = true;
      statusIndicator.classList.add('connected');
      statusLabel.textContent = 'Moteur connecté';
      return;
    }
  } catch (err) {
    // Backend hors ligne ou page ouverte en file://
    isBackendConnected = false;
  }

  statusIndicator.classList.remove('connected');
  statusLabel.textContent = 'Moteur hors ligne';
}

/* ==========================================================================
   6. CHARGEMENT DES PROFILS DÉMO EN 1 CLIC
   ========================================================================== */
function chargerProfilDemo(profilId) {
  const form = document.getElementById('orientation-form');
  
  const profils = {
    sm_elite: {
      type_bac: 'sm',
      moyenne: 16.80,
      notes: { maths: 17.5, physique: 16.0, svt: 14.0, francais: 14.5, anglais: 16.0, economie: 10.0 },
      interets: ['informatique', 'ingenierie', 'technologie'],
      villes: ['marrakech', 'casablanca', 'rabat'],
      duree_max: '5',
      statut: 'public',
      budget_max: 0
    },
    svt_sante: {
      type_bac: 'svt',
      moyenne: 15.50,
      notes: { maths: 14.0, physique: 15.0, svt: 17.0, francais: 15.0, anglais: 14.0, economie: 10.0 },
      interets: ['sante', 'medecine', 'biologie'],
      villes: ['marrakech', 'casablanca'],
      duree_max: '7',
      statut: 'public',
      budget_max: 0
    },
    eco_gestion: {
      type_bac: 'eco',
      moyenne: 14.20,
      notes: { maths: 14.0, physique: 10.0, svt: 10.0, francais: 15.0, anglais: 14.5, economie: 16.5 },
      interets: ['gestion', 'commerce', 'finance'],
      villes: ['marrakech', 'settat', 'casablanca'],
      duree_max: '5',
      statut: 'public',
      budget_max: 0
    },
    pc_polyvalent: {
      type_bac: 'spc',
      moyenne: 12.80,
      notes: { maths: 12.5, physique: 13.5, svt: 11.5, francais: 12.0, anglais: 13.0, economie: 10.0 },
      interets: ['informatique', 'mecanique', 'technologie'],
      villes: ['marrakech', 'safi'],
      duree_max: '3',
      statut: 'public',
      budget_max: 0
    },
    prive_um6p: {
      type_bac: 'sm',
      moyenne: 17.20,
      notes: { maths: 18.0, physique: 17.0, svt: 13.0, francais: 16.0, anglais: 17.5, economie: 10.0 },
      interets: ['informatique', 'technologie', 'recherche'],
      villes: ['benguerir', 'marrakech', 'rabat'],
      duree_max: '5',
      statut: 'indifferent',
      budget_max: 90000
    }
  };

  const p = profils[profilId];
  if (!p) return;

  // Remplissage Type Bac
  form.type_bac.value = p.type_bac;

  // Moyenne
  document.getElementById('moyenne').value = p.moyenne.toFixed(2);
  document.getElementById('moyenne_slider').value = p.moyenne;

  // Notes
  document.getElementById('note_maths').value = p.notes.maths;
  document.getElementById('note_physique').value = p.notes.physique;
  document.getElementById('note_svt').value = p.notes.svt;
  document.getElementById('note_francais').value = p.notes.francais;
  document.getElementById('note_anglais').value = p.notes.anglais;
  document.getElementById('note_economie').value = p.notes.economie;

  // Centres d'intérêt
  document.querySelectorAll('#interests-container input[type="checkbox"]').forEach(cb => {
    cb.checked = p.interets.includes(cb.value);
  });

  // Villes
  document.querySelectorAll('#cities-container input[type="checkbox"]').forEach(cb => {
    cb.checked = p.villes.includes(cb.value);
  });

  // Contraintes
  form.duree_max.value = p.duree_max;
  form.statut.value = p.statut;
  document.getElementById('budget_max').value = p.budget_max;
  document.getElementById('budget_slider').value = Math.min(p.budget_max, 100000);

  // Scroll fluide vers le formulaire
  document.getElementById('section-formulaire').scrollIntoView({ behavior: 'smooth' });
}

/* ==========================================================================
   7. SOUMISSION DU FORMULAIRE ET VALIDATION
   ========================================================================== */
function attachFormListeners() {
  const form = document.getElementById('orientation-form');
  form.addEventListener('submit', async (e) => {
    e.preventDefault();

    // 1. Validation des champs
    const validation = validerProfilFormulaire();
    if (!validation.valide) {
      alert(`⚠️ Attention :\n${validation.message}`);
      return;
    }

    const profil = validation.profil;
    currentStudentProfile = profil;

    // Affichage loader
    const btnSubmit = document.getElementById('btn-submit');
    const spinner = btnSubmit.querySelector('.btn-spinner');
    const btnText = btnSubmit.querySelector('.btn-text-main');
    spinner.hidden = false;
    btnText.textContent = "Inférence en cours...";
    btnSubmit.disabled = true;

    try {
      let resultats;
      if (isBackendConnected) {
        // Requête REST vers serveur_Hiyab_Saloumy.pl
        const res = await fetch(`${API_BASE_URL}/api/orienter`, {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify(profil)
        });
        if (!res.ok) throw new Error("Erreur de réponse du serveur Prolog");
        resultats = await res.json();
      } else {
        // Exécution du moteur miroir embarqué JS
        resultats = evaluerProfilClient(profil);
      }

      currentResults = resultats;
      afficherResultats(resultats);

    } catch (error) {
      alert('Le moteur ne répond pas.\nLancez lancer_serveur_Hiyab_Saloumy.bat puis ouvrez http://localhost:8080');
    } finally {
      spinner.hidden = true;
      btnText.textContent = "Découvrir mon Top 5";
      btnSubmit.disabled = false;
    }
  });
}

function validerProfilFormulaire() {
  const form = document.getElementById('orientation-form');

  const typeBac = form.type_bac.value;
  if (!typeBac) {
    return { valide: false, message: "Veuillez sélectionner votre série de baccalauréat." };
  }

  const moyenne = parseFloat(document.getElementById('moyenne').value);
  if (isNaN(moyenne) || moyenne < 0 || moyenne > 20) {
    return { valide: false, message: "La moyenne générale doit être un nombre compris entre 0 et 20." };
  }

  const notes = {
    maths: parseFloat(document.getElementById('note_maths').value) || 10,
    physique: parseFloat(document.getElementById('note_physique').value) || 10,
    svt: parseFloat(document.getElementById('note_svt').value) || 10,
    francais: parseFloat(document.getElementById('note_francais').value) || 10,
    anglais: parseFloat(document.getElementById('note_anglais').value) || 10,
    economie: parseFloat(document.getElementById('note_economie').value) || 10,
  };

  for (const [mat, note] of Object.entries(notes)) {
    if (isNaN(note) || note < 0 || note > 20) {
      return { valide: false, message: `La note de ${mat} doit être comprise entre 0 et 20.` };
    }
  }

  const interets = Array.from(document.querySelectorAll('#interests-container input[type="checkbox"]:checked'))
    .map(cb => cb.value);
  if (interets.length === 0) {
    return { valide: false, message: "Veuillez cocher au moins un centre d'intérêt professionnel." };
  }

  const villes = Array.from(document.querySelectorAll('#cities-container input[type="checkbox"]:checked'))
    .map(cb => cb.value);
  if (villes.length === 0) {
    return { valide: false, message: "Veuillez sélectionner au moins une ville acceptée ou cocher la mobilité totale." };
  }

  const dureeMax = parseInt(form.duree_max.value, 10);
  const statut = form.statut.value;
  const budgetMax = parseFloat(document.getElementById('budget_max').value) || 0;

  return {
    valide: true,
    profil: {
      type_bac: typeBac,
      moyenne: moyenne,
      notes: notes,
      interets: interets,
      villes: villes,
      duree_max: dureeMax,
      statut: statut,
      budget_max: budgetMax
    }
  };
}

/* ==========================================================================
   8. AFFICHAGE DES RÉSULTATS (TOP 5, BADGES, RAISONS, RISQUES)
   ========================================================================== */
function afficherResultats(data) {
  const sectionResultats = document.getElementById('section-resultats');
  const top5Container = document.getElementById('top5-container');
  const discardedList = document.getElementById('discarded-list');

  // Mise à jour de la barre statistique
  document.getElementById('val-total-eval').textContent = data.nb_total || 35;
  document.getElementById('val-admissibles').textContent = data.nb_admissibles || data.top5.length;
  document.getElementById('val-ecartees').textContent = data.nb_ecartees || (data.formations_ecartees ? data.formations_ecartees.length : 0);
  
  if (data.top5 && data.top5.length > 0) {
    document.getElementById('val-top5-score').textContent = `${data.top5[0].score.toFixed(1)}%`;
  }

  // Construction du Top 5
  top5Container.innerHTML = '';
  data.top5.forEach((formation, index) => {
    const card = document.createElement('div');
    card.className = 'formation-card';

    // Badge catégorie
    const catClass = formation.categorie === 'ambitieux' 
      ? 'badge-ambitieux' 
      : (formation.categorie === 'realiste' ? 'badge-realiste' : 'badge-sur');
    const catLabel = formation.categorie === 'ambitieux' 
      ? 'Ambitieux' 
      : (formation.categorie === 'realiste' ? 'Réaliste' : 'Sûr');

    // Libellés métadonnées
    const typeLabel = formaterTypeEtablissement(formation.type);
    const villeLabel = formaterVille(formation.ville);
    const modeLabel = formaterModeSelection(formation.mode);

    // Raisons, Risques, Alternatives (3 premières)
    const raisonsHtml = formation.raisons.slice(0, 3).map(r => `<li>${r}</li>`).join('');
    const risquesHtml = formation.risques.length > 0
      ? formation.risques.slice(0, 2).map(r => `<li>${r}</li>`).join('')
      : '<li>Aucun risque majeur identifié pour ce profil.</li>';
    const altsHtml = formation.alternatives.length > 0
      ? formation.alternatives.slice(0, 3).map(a => `<li>${a}</li>`).join('')
      : '<li>Option de sécurité de premier plan.</li>';

    card.innerHTML = `
      <div class="formation-card-header">
        <div>
          <div class="formation-main-meta">
            <span class="rank-badge">#${index + 1}</span>
            <span class="type-pill">${typeLabel}</span>
            <span class="city-pill"> ${villeLabel}</span>
            <span class="mode-pill">${modeLabel}</span>
            <span class="mode-pill"> ${formation.duree} ans</span>
          </div>
          <h3 class="formation-title">${formation.nom}</h3>
        </div>
        <div class="score-badge-group">
          <span class="score-value">${formation.score.toFixed(1)}<span class="score-sub">/100</span></span>
          <span class="badge-cat ${catClass}">${catLabel}</span>
        </div>
      </div>

      <div class="score-progress-wrap">
        <div class="score-progress-bar" style="width: ${Math.min(formation.score, 100)}%"></div>
      </div>

      <div class="natural-explanation-box">
        <p class="natural-quote">« ${formation.explication_naturelle} »</p>
      </div>

      <div class="formation-columns-3">
        <div class="detail-block block-reasons">
          <h4> Pourquoi ce choix ?</h4>
          <ul class="detail-list">${raisonsHtml}</ul>
        </div>
        <div class="detail-block block-risks">
          <h4>⚠️ Risques & Vigilance</h4>
          <ul class="detail-list">${risquesHtml}</ul>
        </div>
        <div class="detail-block block-alts">
          <h4>Alternatives de repli</h4>
          <ul class="detail-list">${altsHtml}</ul>
        </div>
      </div>

      <div class="formation-card-actions">
        <div class="card-btns-left">
          <button type="button" class="btn btn-secondary btn-sm" onclick="ouvrirModaleExplication('${formation.id}')">
             Pourquoi cette formation ? (Explication complète)
          </button>
          <button type="button" class="btn btn-outline btn-sm" onclick="faireDefilerAlternatives('${formation.id}')">
             Voir les alternatives
          </button>
        </div>
        <span class="field-hint">Seuil indicatif : <strong>${formation.seuil > 0 ? formation.seuil.toFixed(1) + '/20' : 'Accès ouvert'}</strong></span>
      </div>
    `;

    top5Container.appendChild(card);
  });

  // Construction des formations écartées
  discardedList.innerHTML = '';
  if (data.formations_ecartees && data.formations_ecartees.length > 0) {
    data.formations_ecartees.forEach(item => {
      const row = document.createElement('div');
      row.className = 'discarded-item-card';
      row.innerHTML = `
        <span class="discarded-motif"> ${item.motif}</span>
      `;
      discardedList.appendChild(row);
    });
  } else {
    discardedList.innerHTML = '<p class="field-hint">Toutes les formations évaluées satisfont vos critères d\'éligibilité de base.</p>';
  }

  // Affichage de la section
  sectionResultats.hidden = false;
  sectionResultats.scrollIntoView({ behavior: 'smooth' });
}

/* ==========================================================================
   9. MODALE D'EXPLICATION DÉTAILLÉE (XAI / POURQUOI ?)
   ========================================================================== */
function ouvrirModaleExplication(formationId) {
  if (!currentResults) return;

  const formation = currentResults.tous_candidats 
    ? currentResults.tous_candidats.find(f => f.id === formationId)
    : currentResults.top5.find(f => f.id === formationId);

  if (!formation) return;

  const modal = document.getElementById('modal-explanation');
  document.getElementById('modal-formation-name').textContent = formation.nom;
  document.getElementById('modal-score-val').textContent = formation.score.toFixed(1);

  // Badge catégorie & explication
  const badgeCat = document.getElementById('modal-badge-cat');
  const catDesc = document.getElementById('modal-cat-desc');

  if (formation.categorie === 'ambitieux') {
    badgeCat.className = 'badge-cat badge-ambitieux';
    badgeCat.textContent = 'Ambitieux';
    catDesc.textContent = 'Votre moyenne est proche du seuil ou en dessous : à tenter, mais prévoyez un plan B.';
  } else if (formation.categorie === 'realiste') {
    badgeCat.className = 'badge-cat badge-realiste';
    badgeCat.textContent = 'Réaliste';
    catDesc.textContent = 'Votre moyenne dépasse le seuil avec une marge correcte : de bonnes chances d’admission.';
  } else {
    badgeCat.className = 'badge-cat badge-sur';
    badgeCat.textContent = 'Sûr';
    catDesc.textContent = 'Marge confortable ou accès ouvert : une très bonne option de sécurité.';
  }

  // Phrase naturelle
  document.getElementById('modal-natural-text').textContent = `« ${formation.explication_naturelle} »`;

  // Règles appliquées
  const rulesContainer = document.getElementById('modal-rules-list');
  rulesContainer.innerHTML = '';
  formation.regles_appliquees.forEach(rule => {
    const span = document.createElement('span');
    span.className = 'rule-badge';
    span.textContent = rule.replace(/^R\d+:\s*/, '');
    rulesContainer.appendChild(span);
  });

  // Tableau comparatif
  const compBody = document.getElementById('modal-comparison-body');
  compBody.innerHTML = `
    <tr>
      <td><strong>Série du Baccalauréat</strong></td>
      <td>Bac ${currentStudentProfile.type_bac.toUpperCase()}</td>
      <td>Domaines : [${formation.domaines ? formation.domaines.join(', ') : 'Général'}]</td>
      <td><span class="verdict-tag verdict-ok">Conforme</span></td>
    </tr>
    <tr>
      <td><strong>Moyenne vs Seuil Indicatif</strong></td>
      <td>${currentStudentProfile.moyenne.toFixed(2)} / 20</td>
      <td>Seuil : ${formation.seuil > 0 ? formation.seuil.toFixed(2) + '/20' : 'Accès ouvert'}</td>
      <td>
        <span class="verdict-tag ${currentStudentProfile.moyenne >= formation.seuil ? 'verdict-ok' : 'verdict-warn'}">
          ${currentStudentProfile.moyenne >= formation.seuil ? 'Supérieur au seuil' : 'Seuil disputé'}
        </span>
      </td>
    </tr>
    <tr>
      <td><strong>Localisation Géographique</strong></td>
      <td>Villes : ${currentStudentProfile.villes.join(', ')}</td>
      <td>Situé à : ${formaterVille(formation.ville)}</td>
      <td><span class="verdict-tag verdict-ok">Ville acceptée</span></td>
    </tr>
    <tr>
      <td><strong>Statut & Frais de Scolarité</strong></td>
      <td>Budget : ${currentStudentProfile.budget_max} DH/an</td>
      <td>Frais : ${formation.frais} DH/an (${formation.statut})</td>
      <td><span class="verdict-tag verdict-ok">Budget respecté</span></td>
    </tr>
    <tr>
      <td><strong>Durée du Cursus</strong></td>
      <td>Max souhaité : ${currentStudentProfile.duree_max} ans</td>
      <td>Cursus de : ${formation.duree} ans</td>
      <td><span class="verdict-tag ${formation.duree <= currentStudentProfile.duree_max ? 'verdict-ok' : 'verdict-warn'}">${formation.duree <= currentStudentProfile.duree_max ? 'Durée validée' : 'Plus long que prévu'}</span></td>
    </tr>
  `;

  // Colonnes Raisons, Risques, Alternatives
  const reasonsList = document.getElementById('modal-reasons-list');
  reasonsList.innerHTML = formation.raisons.map(r => `<li>${r}</li>`).join('');

  const risksList = document.getElementById('modal-risks-list');
  risksList.innerHTML = formation.risques.length > 0 
    ? formation.risques.map(r => `<li>${r}</li>`).join('')
    : '<li>Aucun risque académique majeur détecté.</li>';

  const altsList = document.getElementById('modal-alts-list');
  altsList.innerHTML = formation.alternatives.length > 0
    ? formation.alternatives.map(a => `<li>${a}</li>`).join('')
    : '<li>Formation déjà identifiée comme filière de base.</li>';

  modal.hidden = false;
}

function faireDefilerAlternatives(formationId) {
  ouvrirModaleExplication(formationId);
  setTimeout(() => {
    const altsBox = document.querySelector('.col-box.col-alts');
    if (altsBox) altsBox.scrollIntoView({ behavior: 'smooth' });
  }, 100);
}

/* ==========================================================================
   10. FORMATAGE DES TEXTES & CONSTANTES
   ========================================================================== */
function formaterTypeEtablissement(type) {
  const map = {
    ecole_ingenieur: "École d'Ingénieurs",
    ecole_commerce: "École de Commerce & Gestion",
    faculte_medecine: "Faculté de Médecine",
    classe_prepa: "Classes Préparatoires (CPGE)",
    faculte_sciences: "Faculté des Sciences & Techniques (FST)",
    ecole_technologique: "École de Technologie (EST / BTS)",
    ecole_privee: "Grande École Privée",
    universite_ouverte: "Faculté Universitaire"
  };
  return map[type] || "Établissement d'Enseignement Supérieur";
}

function formaterVille(ville) {
  const map = {
    marrakech: "Marrakech",
    casablanca: "Casablanca",
    rabat: "Rabat",
    agadir: "Agadir",
    fes: "Fès",
    tanger: "Tanger",
    settat: "Settat",
    meknes: "Meknès",
    safi: "Safi",
    benguerir: "Benguerir",
    oujda: "Oujda",
    kenitra: "Kénitra",
    tetouan: "Tétouan",
    el_jadida: "El Jadida",
    beni_mellal: "Béni Mellal",
    laayoune: "Laâyoune",
    khouribga: "Khouribga",
    mohammedia: "Mohammedia",
    ouarzazate: "Ouarzazate",
    dakhla: "Dakhla",
    al_hoceima: "Al Hoceïma",
    essaouira: "Essaouira",
    nador: "Nador",
    errachidia: "Errachidia",
    ifrane: "Ifrane",
    guelmim: "Guelmim"
  };
  return map[ville] || ville;
}

function formaterModeSelection(mode) {
  const map = {
    concours: "Concours écrit/oral",
    dossier: "Sélection sur dossier",
    dossier_entretien: "Dossier + Entretien",
    acces_ouvert: "Accès Ouvert"
  };
  return map[mode] || mode;
}

function evaluerProfilClient() { throw new Error("moteur hors ligne"); }

window.addEventListener('beforeprint', () => {
  const d = document.getElementById('print-date');
  if (d) d.textContent = new Date().toLocaleDateString('fr-FR', {day:'numeric', month:'long', year:'numeric'});
  document.title = 'BaWSala - Mes résultats';
});

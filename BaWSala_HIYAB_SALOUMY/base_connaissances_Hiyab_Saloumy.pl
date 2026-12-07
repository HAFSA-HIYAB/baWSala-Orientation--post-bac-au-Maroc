:- encoding(utf8).
/* ==========================================================================
   PROJET : Système Expert d'Orientation Universitaire des Bacheliers au Maroc
   NOM DE CODE : BaWSala (بوصلة)
   MODULE : Base de Connaissances (Faits & Prédicats Associés)
   DATE : 2026-2027
   SWI-PROLOG : Version 9.x / 10.x compatible
   ========================================================================== */

:- module(base_connaissances, [
    formation/12,
    debouches/2,
    alternatives_formation/2,
    liste_formations/1,
    obtenir_formation/2,
    bac_valide/1,
    matiere_valide/1,
    domaine_valide/1,
    ville_valide/1
]).

/* --------------------------------------------------------------------------
   1. TYPES DE BACCALAURÉATS MAROCAINS VALIDES
   -------------------------------------------------------------------------- */
bac_valide(sm).        % Sciences Mathématiques (A ou B)
bac_valide(spc).       % Sciences Physiques et Chimiques
bac_valide(svt).       % Sciences de la Vie et de la Terre
bac_valide(eco).       % Sciences Économiques
bac_valide(tgc).       % Techniques de Gestion et Comptabilité
bac_valide(stm).       % Sciences et Technologies Mécaniques
bac_valide(ste).       % Sciences et Technologies Électriques
bac_valide(lettres).   % Lettres et Sciences Humaines

/* --------------------------------------------------------------------------
   2. MATIÈRES SCOLAIRES CLÉS DU SECONDAIRE
   -------------------------------------------------------------------------- */
matiere_valide(maths).
matiere_valide(physique).
matiere_valide(svt).
matiere_valide(francais).
matiere_valide(anglais).
matiere_valide(economie).
matiere_valide(comptabilite).
matiere_valide(philosophie).

/* --------------------------------------------------------------------------
   3. DOMAINES D'INTÉRÊT ET CENTRES D'AFFINITÉ
   -------------------------------------------------------------------------- */
domaine_valide(informatique).
domaine_valide(ingenierie).
domaine_valide(technologie).
domaine_valide(gestion).
domaine_valide(commerce).
domaine_valide(finance).
domaine_valide(sante).
domaine_valide(medecine).
domaine_valide(biologie).
domaine_valide(chimie).
domaine_valide(mecanique).
domaine_valide(electronique).
domaine_valide(telecoms).
domaine_valide(industrie).
domaine_valide(genie_civil).
domaine_valide(aeronautique).
domaine_valide(droit).
domaine_valide(recherche).

/* --------------------------------------------------------------------------
   4. PRINCIPALES VILLES UNIVERSITAIRES MAROCAINES
   -------------------------------------------------------------------------- */
ville_valide(marrakech).
ville_valide(casablanca).
ville_valide(rabat).
ville_valide(agadir).
ville_valide(fes).
ville_valide(tanger).
ville_valide(settat).
ville_valide(meknes).
ville_valide(safi).
ville_valide(benguerir).
ville_valide(oujda).
ville_valide(kenitra).
ville_valide(tetouan).
ville_valide(el_jadida).
ville_valide(beni_mellal).
ville_valide(laayoune).
ville_valide(khouribga).
ville_valide(mohammedia).
ville_valide(ouarzazate).
ville_valide(dakhla).
ville_valide(al_hoceima).
ville_valide(essaouira).
ville_valide(nador).
ville_valide(errachidia).
ville_valide(ifrane).
ville_valide(guelmim).

/* ==========================================================================
   5. BASE DE FAITS : 56 FORMATIONS POST-BAC MAROCAINES
   Structure du prédicat formation/12 :
   formation(
       ID,                 % Identifiant atomique unique
       Nom,                % Nom complet et intitulé du programme
       TypeEtablissement,  % ecole_ingenieur, ecole_commerce, faculte_medecine,
                           % classe_prepa, faculte_sciences, ecole_technologique,
                           % ecole_privee, universite_ouverte
       Ville,              % Ville principale de l'établissement
       BacsAcceptes,       % Liste des types de bac admissibles
       SeuilIndicatif,     % Seuil indicatif de présélection sur 20 (0.0 = libre)
       MatieresCles,       % Matières déterminantes pour réussir / présélection
       ModeSelection,      % concours, dossier, acces_ouvert, dossier_entretien
       Duree,              % Durée standard en années d'études
       Statut,             % public ou prive
       Frais,              % Frais annuels de scolarité en Dirhams (0 si public)
       Domaines            % Domaines clés de formation et d'intérêt
   ).
   ========================================================================== */

% --- A. ÉCOLES D'INGÉNIEURS PUBLIQUES (ENSA, ENSAM) ---

formation(
    ensa_kech,
    'ENSA Marrakech - Génie Informatique & Réseaux',
    ecole_ingenieur,
    marrakech,
    [sm, spc, stm, ste],
    14.5,
    [maths, physique],
    concours,
    5,
    public,
    0,
    [informatique, ingenierie, technologie]
).

formation(
    ensa_agadir,
    'ENSA Agadir - Génie Informatique & BTP',
    ecole_ingenieur,
    agadir,
    [sm, spc, stm, ste],
    14.0,
    [maths, physique],
    concours,
    5,
    public,
    0,
    [informatique, genie_civil, ingenierie]
).

formation(
    ensa_tanger,
    'ENSA Tanger - Systèmes Électroniques & Télécoms',
    ecole_ingenieur,
    tanger,
    [sm, spc, stm, ste],
    14.7,
    [maths, physique],
    concours,
    5,
    public,
    0,
    [telecoms, electronique, ingenierie]
).

formation(
    ensa_casa,
    'ENSA Casablanca - Génie Industriel & Informatique',
    ecole_ingenieur,
    casablanca,
    [sm, spc, stm, ste],
    15.2,
    [maths, physique],
    concours,
    5,
    public,
    0,
    [industrie, informatique, ingenierie]
).

formation(
    ensam_meknes,
    'ENSAM Meknès - Arts & Métiers / Mécatronique',
    ecole_ingenieur,
    meknes,
    [sm, spc, stm, ste],
    15.0,
    [maths, physique],
    concours,
    5,
    public,
    0,
    [mecanique, electronique, industrie]
).

formation(
    ensam_casa,
    'ENSAM Casablanca - Génie Industriel & Aéronautique',
    ecole_ingenieur,
    casablanca,
    [sm, spc, stm, ste],
    15.4,
    [maths, physique],
    concours,
    5,
    public,
    0,
    [industrie, aeronautique, mecanique]
).

% --- B. ÉCOLES NATIONALES DE COMMERCE ET GESTION (ENCG) ---

formation(
    encg_kech,
    'ENCG Marrakech - Commerce & Gestion',
    ecole_commerce,
    marrakech,
    [sm, spc, svt, eco, tgc],
    13.8,
    [maths, francais, economie],
    concours,
    5,
    public,
    0,
    [gestion, commerce, finance]
).

formation(
    encg_settat,
    'ENCG Settat - Audit, Finance & Management',
    ecole_commerce,
    settat,
    [sm, spc, svt, eco, tgc],
    14.5,
    [maths, francais, economie],
    concours,
    5,
    public,
    0,
    [finance, gestion, commerce]
).

formation(
    encg_casa,
    'ENCG Casablanca - Marketing & Commerce International',
    ecole_commerce,
    casablanca,
    [sm, spc, svt, eco, tgc],
    14.8,
    [maths, francais, economie],
    concours,
    5,
    public,
    0,
    [commerce, gestion, finance]
).

formation(
    encg_agadir,
    'ENCG Agadir - Logistique & Management International',
    ecole_commerce,
    agadir,
    [sm, spc, svt, eco, tgc],
    13.4,
    [maths, francais, economie],
    concours,
    5,
    public,
    0,
    [gestion, commerce, industrie]
).

% --- C. FACULTÉS DE MÉDECINE, PHARMACIE & DENTAIRE ---

formation(
    fmp_kech,
    'FMP Marrakech - Faculté de Médecine et Pharmacie',
    faculte_medecine,
    marrakech,
    [sm, spc, svt],
    14.0,
    [svt, physique, maths],
    concours,
    6,
    public,
    0,
    [sante, medecine, biologie]
).

formation(
    fmp_casa,
    'FMP Casablanca - Faculté de Médecine et Pharmacie',
    faculte_medecine,
    casablanca,
    [sm, spc, svt],
    14.5,
    [svt, physique, maths],
    concours,
    6,
    public,
    0,
    [sante, medecine, biologie]
).

formation(
    fmp_rabat,
    'FMP Rabat - Faculté de Médecine et Pharmacie',
    faculte_medecine,
    rabat,
    [sm, spc, svt],
    14.6,
    [svt, physique, maths],
    concours,
    6,
    public,
    0,
    [sante, medecine, biologie]
).

formation(
    fmd_casa,
    'FMD Casablanca - Faculté de Médecine Dentaire',
    faculte_medecine,
    casablanca,
    [sm, spc, svt],
    14.2,
    [svt, physique, maths],
    concours,
    6,
    public,
    0,
    [sante, medecine, biologie]
).

% --- D. CLASSES PRÉPARATOIRES AUX GRANDES ÉCOLES (CPGE) ---

formation(
    cpge_kech_mpsi,
    'CPGE Ibn Timiya Marrakech - MPSI / MP',
    classe_prepa,
    marrakech,
    [sm],
    15.5,
    [maths, physique],
    dossier,
    2,
    public,
    0,
    [ingenierie, technologie, recherche]
).

formation(
    cpge_rabat_mpsi,
    'CPGE Moulay Youssef Rabat - MPSI / MP',
    classe_prepa,
    rabat,
    [sm],
    16.5,
    [maths, physique],
    dossier,
    2,
    public,
    0,
    [ingenierie, technologie, recherche]
).

formation(
    cpge_kech_pcsi,
    'CPGE Ibn Timiya Marrakech - PCSI / PSI',
    classe_prepa,
    marrakech,
    [sm, spc],
    14.8,
    [physique, maths, chimie],
    dossier,
    2,
    public,
    0,
    [ingenierie, chimie, physique]
).

formation(
    cpge_casa_ect,
    'CPGE Omar Al-Khayyam Casablanca - Voie Économique ECT',
    classe_prepa,
    casablanca,
    [eco, tgc],
    14.0,
    [economie, maths, francais],
    dossier,
    2,
    public,
    0,
    [economie, commerce, finance]
).

% --- E. FACULTÉS DES SCIENCES ET TECHNIQUES (FST) ---

formation(
    fst_kech_mip,
    'FST Marrakech Guéliz - Tronc Commun MIP (Maths-Info-Physique)',
    faculte_sciences,
    marrakech,
    [sm, spc, stm],
    12.5,
    [maths, physique],
    dossier,
    3,
    public,
    0,
    [informatique, ingenierie, technologie]
).

formation(
    fst_kech_bcg,
    'FST Marrakech Guéliz - Tronc Commun BCG (Biologie-Chimie-Géologie)',
    faculte_sciences,
    marrakech,
    [spc, svt],
    12.0,
    [svt, physique, chimie],
    dossier,
    3,
    public,
    0,
    [biologie, chimie, sante]
).

formation(
    fst_fes_mip,
    'FST Fès Saïss - Tronc Commun MIP (Ingénierie & Informatique)',
    faculte_sciences,
    fes,
    [sm, spc, stm],
    12.8,
    [maths, physique],
    dossier,
    3,
    public,
    0,
    [informatique, ingenierie, technologie]
).

formation(
    fst_set_mip,
    'FST Settat - Tronc Commun MIP & Systèmes Réseaux',
    faculte_sciences,
    settat,
    [sm, spc, stm],
    12.2,
    [maths, physique],
    dossier,
    3,
    public,
    0,
    [informatique, telecoms, technologie]
).

% --- F. ÉCOLES SUPÉRIEURES DE TECHNOLOGIE (EST - DUT) ---

formation(
    est_kech_gi,
    'EST Marrakech/Essaouira - DUT Génie Informatique',
    ecole_technologique,
    marrakech,
    [sm, spc, stm, ste],
    13.0,
    [maths, physique],
    dossier,
    2,
    public,
    0,
    [informatique, technologie]
).

formation(
    est_kech_tm,
    'EST Marrakech/Essaouira - DUT Techniques de Management',
    ecole_technologique,
    marrakech,
    [sm, spc, svt, eco, tgc, lettres],
    12.5,
    [francais, maths, economie],
    dossier,
    2,
    public,
    0,
    [gestion, commerce]
).

formation(
    est_casa_gi,
    'EST Casablanca - DUT Génie Informatique',
    ecole_technologique,
    casablanca,
    [sm, spc, stm, ste],
    13.8,
    [maths, physique],
    dossier,
    2,
    public,
    0,
    [informatique, technologie]
).

formation(
    est_sale_grt,
    'EST Salé - DUT Génie Réseaux & Télécommunications',
    ecole_technologique,
    rabat,
    [sm, spc, stm, ste],
    13.2,
    [maths, physique, anglais],
    dossier,
    2,
    public,
    0,
    [telecoms, informatique, technologie]
).

formation(
    est_safi_gim,
    'EST Safi - DUT Génie Industriel et Maintenance',
    ecole_technologique,
    safi,
    [sm, spc, stm, ste],
    12.0,
    [physique, maths],
    dossier,
    2,
    public,
    0,
    [mecanique, industrie, technologie]
).

% --- G. BREVET DE TECHNICIEN SUPÉRIEUR (BTS) ---

formation(
    bts_kech_dsi,
    'BTS Marrakech - Développeur Systèmes d’Information (DSI)',
    ecole_technologique,
    marrakech,
    [sm, spc, stm, ste, eco],
    11.5,
    [maths, francais],
    dossier,
    2,
    public,
    0,
    [informatique, technologie]
).

formation(
    bts_casa_cgo,
    'BTS Casablanca - Comptabilité et Gestion des Organisations',
    ecole_technologique,
    casablanca,
    [eco, tgc, sm],
    11.2,
    [economie, maths, francais],
    dossier,
    2,
    public,
    0,
    [comptabilite, gestion, finance]
).

% --- H. FACULTÉS UNIVERSITAIRES À ACCÈS OUVERT ---

formation(
    fs_kech_smi,
    'Faculté des Sciences Semlalia Marrakech - Licence SMI (Informatique)',
    faculte_sciences,
    marrakech,
    [sm, spc],
    10.0,
    [maths, physique],
    acces_ouvert,
    3,
    public,
    0,
    [informatique, technologie, recherche]
).

formation(
    fs_kech_svi,
    'Faculté des Sciences Semlalia Marrakech - Licence SVI (Biologie)',
    faculte_sciences,
    marrakech,
    [spc, svt],
    10.0,
    [svt, physique],
    acces_ouvert,
    3,
    public,
    0,
    [biologie, sante, recherche]
).

formation(
    fsjes_kech_eco,
    'FSJES Marrakech - Licence Économie et Gestion',
    universite_ouverte,
    marrakech,
    [eco, tgc, sm, spc, svt, lettres],
    10.0,
    [economie, francais, maths],
    acces_ouvert,
    3,
    public,
    0,
    [economie, gestion, commerce]
).

% --- I. GRANDES ÉCOLES PRIVÉES ET RECONNUES PAR L'ÉTAT ---

formation(
    um6p_benguerir_cs,
    'UM6P Benguerir - College of Computing / Data Science & AI',
    ecole_privee,
    benguerir,
    [sm, spc],
    16.0,
    [maths, physique, anglais],
    dossier_entretien,
    5,
    prive,
    85000,
    [informatique, technologie, recherche]
).

formation(
    uir_rabat_aero,
    'UIR Rabat - École d’Ingénierie Aérospatiale & Automobile',
    ecole_privee,
    rabat,
    [sm, spc, stm],
    13.5,
    [maths, physique, anglais],
    concours,
    5,
    prive,
    78000,
    [aeronautique, mecanique, ingenierie]
).

formation(
    emsi_kech_ing,
    'EMSI Marrakech - École Marocaine des Sciences de l’Ingénieur',
    ecole_privee,
    marrakech,
    [sm, spc, stm, ste],
    11.5,
    [maths, physique],
    dossier_entretien,
    5,
    prive,
    45000,
    [informatique, genie_civil, electronique]
).

formation(
    ensa_oujda,
    'ENSA Oujda - Génie Informatique',
    ecole_ingenieur,
    oujda,
    [sm, spc, stm, ste],
    13.5,
    [maths, physique],
    concours,
    5,
    public,
    0,
    [informatique, ingenierie, technologie]
).

formation(
    ensa_kenitra,
    'ENSA Kénitra - Génie Industriel & Réseaux',
    ecole_ingenieur,
    kenitra,
    [sm, spc, stm, ste],
    13.5,
    [maths, physique],
    concours,
    5,
    public,
    0,
    [industrie, telecoms, ingenierie]
).

formation(
    ensa_tetouan,
    'ENSA Tétouan - Systèmes Embarqués & Télécoms',
    ecole_ingenieur,
    tetouan,
    [sm, spc, stm, ste],
    13.8,
    [maths, physique],
    concours,
    5,
    public,
    0,
    [electronique, telecoms, informatique]
).

formation(
    ensa_el_jadida,
    'ENSA El Jadida - Génie Informatique',
    ecole_ingenieur,
    el_jadida,
    [sm, spc, stm, ste],
    13.5,
    [maths, physique],
    concours,
    5,
    public,
    0,
    [informatique, ingenierie, technologie]
).

formation(
    ensa_al_hoceima,
    'ENSA Al Hoceima - Génie Civil & Énergies',
    ecole_ingenieur,
    al_hoceima,
    [sm, spc, stm, ste],
    13.0,
    [maths, physique],
    concours,
    5,
    public,
    0,
    [genie_civil, ingenierie, industrie]
).

formation(
    enset_mohammedia,
    'ENSET Mohammedia - Génie Électrique',
    ecole_ingenieur,
    mohammedia,
    [sm, spc, stm, ste],
    13.0,
    [maths, physique],
    concours,
    5,
    public,
    0,
    [electronique, industrie, ingenierie]
).

formation(
    fst_beni_mellal,
    'FST Béni Mellal - Tronc Commun MIP',
    faculte_sciences,
    beni_mellal,
    [sm, spc, stm, ste],
    12.0,
    [maths, physique],
    dossier,
    3,
    public,
    0,
    [informatique, technologie, recherche]
).

formation(
    est_oujda_gi,
    'EST Oujda - DUT Génie Informatique',
    ecole_technologique,
    oujda,
    [sm, spc, stm, ste],
    12.5,
    [maths],
    dossier,
    2,
    public,
    0,
    [informatique, technologie]
).

formation(
    est_khouribga_ge,
    'EST Khouribga - DUT Génie Électrique',
    ecole_technologique,
    khouribga,
    [sm, spc, stm, ste],
    12.0,
    [physique, maths],
    dossier,
    2,
    public,
    0,
    [electronique, industrie, technologie]
).

formation(
    est_ouarzazate_er,
    'EST Ouarzazate - DUT Énergies Renouvelables',
    ecole_technologique,
    ouarzazate,
    [sm, spc, stm, ste],
    11.5,
    [physique],
    dossier,
    2,
    public,
    0,
    [technologie, industrie, ingenierie]
).

formation(
    est_laayoune_tm,
    'EST Laâyoune - DUT Techniques de Management',
    ecole_technologique,
    laayoune,
    [sm, spc, svt, eco, tgc],
    11.5,
    [economie, francais],
    dossier,
    2,
    public,
    0,
    [gestion, commerce, finance]
).

formation(
    est_essaouira_tm,
    'EST Essaouira - DUT Techniques de Management',
    ecole_technologique,
    essaouira,
    [sm, spc, svt, eco, tgc],
    11.5,
    [economie, francais],
    dossier,
    2,
    public,
    0,
    [gestion, commerce, economie]
).

formation(
    encg_oujda,
    'ENCG Oujda - Commerce & Gestion',
    ecole_commerce,
    oujda,
    [sm, spc, svt, eco, tgc],
    13.0,
    [economie, francais],
    concours,
    5,
    public,
    0,
    [gestion, commerce, finance]
).

formation(
    encg_dakhla,
    'ENCG Dakhla - Commerce & Gestion',
    ecole_commerce,
    dakhla,
    [sm, spc, svt, eco, tgc],
    12.5,
    [economie, francais],
    concours,
    5,
    public,
    0,
    [gestion, commerce, finance]
).

formation(
    fs_oujda_smi,
    'Faculté des Sciences Oujda - Licence SMI',
    faculte_sciences,
    oujda,
    [sm, spc],
    10.0,
    [maths],
    acces_ouvert,
    3,
    public,
    0,
    [informatique, technologie, recherche]
).

formation(
    fsjes_kenitra_eco,
    'FSJES Kénitra - Licence Économie & Gestion',
    universite_ouverte,
    kenitra,
    [sm, spc, svt, eco, tgc, lettres],
    10.0,
    [economie],
    acces_ouvert,
    3,
    public,
    0,
    [economie, gestion, finance]
).

formation(
    fmp_oujda,
    'FMP Oujda - Médecine et Pharmacie',
    faculte_medecine,
    oujda,
    [sm, spc, svt],
    13.5,
    [svt, physique],
    concours,
    7,
    public,
    0,
    [sante, medecine, biologie]
).

formation(
    fst_errachidia_mip,
    'FST Errachidia - Tronc Commun MIP',
    faculte_sciences,
    errachidia,
    [sm, spc],
    11.5,
    [maths, physique],
    dossier,
    3,
    public,
    0,
    [informatique, technologie, ingenierie]
).

formation(
    fp_nador_eco,
    'Faculté Pluridisciplinaire Nador - Licence Économie & Gestion',
    universite_ouverte,
    nador,
    [eco, tgc, sm, spc, svt, lettres],
    10.0,
    [economie, maths],
    acces_ouvert,
    3,
    public,
    0,
    [gestion, economie, finance, commerce]
).

formation(
    aui_ifrane_cs,
    'Al Akhawayn University Ifrane - School of Science & Engineering',
    ecole_privee,
    ifrane,
    [sm, spc],
    14.0,
    [maths, anglais],
    dossier_entretien,
    4,
    prive,
    95000,
    [informatique, ingenierie, technologie, recherche]
).

formation(
    est_guelmim_gi,
    'EST Guelmim - DUT Génie Informatique',
    ecole_technologique,
    guelmim,
    [sm, spc, stm, ste],
    12.0,
    [maths, physique],
    dossier,
    2,
    public,
    0,
    [informatique, technologie, electronique]
).

/* ==========================================================================
   6. BASE DE FAITS : DÉBOUCHÉS PROFESSIONNELS
   ========================================================================== */

debouches(ensa_oujda, ['Ingénieur logiciel', 'Ingénieur data', 'Administrateur systèmes']).
debouches(ensa_kenitra, ['Ingénieur industriel', 'Ingénieur réseaux', 'Responsable production']).
debouches(ensa_tetouan, ['Ingénieur systèmes embarqués', 'Ingénieur télécoms', 'Développeur IoT']).
debouches(ensa_el_jadida, ['Ingénieur logiciel', 'Ingénieur cybersécurité', 'Chef de projet IT']).
debouches(ensa_al_hoceima, ['Ingénieur génie civil', 'Ingénieur énergies', 'Chef de chantier']).
debouches(enset_mohammedia, ['Ingénieur électricien', 'Ingénieur automatisme', 'Enseignant technique']).
debouches(fst_beni_mellal, ['Licence informatique', 'Passerelle vers cycle ingénieur', 'Master data science']).
debouches(est_oujda_gi, ['Technicien développeur', 'Administrateur réseaux', 'Technicien support']).
debouches(est_khouribga_ge, ['Technicien électricien', 'Technicien automatisme', 'Chargé de maintenance']).
debouches(est_ouarzazate_er, ['Technicien solaire', 'Technicien en efficacité énergétique', 'Installateur photovoltaïque']).
debouches(est_laayoune_tm, ['Assistant de gestion', 'Technicien commercial', 'Gestionnaire administratif']).
debouches(est_essaouira_tm, ['Assistant de direction', 'Technicien commercial', 'Gestionnaire de PME']).
debouches(encg_oujda, ['Cadre commercial', 'Contrôleur de gestion', 'Auditeur junior']).
debouches(encg_dakhla, ['Cadre commercial', 'Responsable logistique', 'Entrepreneur']).
debouches(fs_oujda_smi, ['Licence informatique', 'Master IA ou data', 'Enseignement']).
debouches(fsjes_kenitra_eco, ['Analyste économique', 'Gestionnaire', 'Concours administratifs']).
debouches(fmp_oujda, ['Médecin généraliste', 'Pharmacien', 'Chercheur biomédical']).
debouches(ensa_kech, ['Ingénieur logiciel', 'Architecte Cloud & Devops', 'Chef de projet IT']).
debouches(ensa_agadir, ['Ingénieur génie civil', 'Ingénieur systèmes & réseaux', 'Chef de chantier BTP']).
debouches(ensa_tanger, ['Ingénieur télécoms 5G', 'Concepteur systèmes embarqués IoT', 'Ingénieur hardware']).
debouches(ensa_casa, ['Ingénieur Supply Chain', 'Consultant informatique', 'Directeur de production']).
debouches(ensam_meknes, ['Ingénieur mécatronique', 'Ingénieur automobile & ferroviaire', 'Expert robotique']).
debouches(ensam_casa, ['Ingénieur aéronautique', 'Ingénieur méthodes & qualité', 'Chef de projet industriel']).

debouches(encg_kech, ['Auditeur financier junior', 'Responsable marketing opérationnel', 'Analyste d’affaires']).
debouches(encg_settat, ['Directeur financier (CFO)', 'Consultant en stratégie Big 4', 'Analyste M&A']).
debouches(encg_casa, ['Chef de produit international', 'Key Account Manager', 'Consultant marketing digital']).
debouches(encg_agadir, ['Responsable Supply Chain & Logistique', 'Manager d’agence bancaire', 'Acheteur international']).

debouches(fmp_kech, ['Médecin généraliste', 'Médecin spécialiste hospitalier', 'Médecin urgentiste']).
debouches(fmp_casa, ['Médecin hospitalo-universitaire', 'Directeur de clinique privée', 'Chirurgien']).
debouches(fmp_rabat, ['Professeur agrégé en médecine', 'Praticien chercheur', 'Spécialiste cardiologie/oncologie']).
debouches(fmd_casa, ['Chirurgien-dentiste libéral', 'Spécialiste orthodontie', 'Chirurgien maxillo-facial']).

debouches(cpge_kech_mpsi, ['Intégration Grandes Écoles (EHTP, EMI, ENSIAS, Centrale Casablanca)', 'Concours X/Mines']).
debouches(cpge_rabat_mpsi, ['Grandes Écoles d’élite (Polytechnique, Mines Paris, CNC Top 100)', 'Enseignement supérieur']).
debouches(cpge_kech_pcsi, ['Intégration écoles d’ingénieurs CNC (ENSEM, AIAC, ESITH)', 'Génie des matériaux']).
debouches(cpge_casa_ect, ['Intégration Grandes Écoles de Commerce (ISCAE, HEC, ESSEC, Top Écoles)'] ).

debouches(fst_kech_mip, ['Poursuite Cycle d’Ingénieur FST/ENSA', 'Développeur Full-Stack', 'Data Analyst']).
debouches(fst_kech_bcg, ['Ingénieur agronome / agroalimentaire', 'Biologiste de laboratoire', 'Technicien contrôle qualité']).
debouches(fst_fes_mip, ['Ingénieur logiciel', 'Chef de projet systèmes industriels', 'Chercheur en sciences appliquées']).
debouches(fst_set_mip, ['Administrateur systèmes & cloud', 'Développeur d’applications mobiles', 'Technicien télécoms']).

debouches(est_kech_gi, ['Développeur web & applications', 'Technicien réseaux', 'Passerelle Licence Professionnelle']).
debouches(est_kech_tm, ['Assistant chef de produit', 'Conseiller clientèle bancaire', 'Gestionnaire PME-PMI']).
debouches(est_casa_gi, ['Développeur Frontend/Backend', 'Support technique informatique', 'Poursuite vers LP/Master']).
debouches(est_sale_grt, ['Technicien déploiement fibre & 5G', 'Administrateur réseau', 'Technicien sécurité IT']).
debouches(est_safi_gim, ['Technicien supérieur maintenance', 'Superviseur électromécanique', 'Technicien de diagnostic']).

debouches(bts_kech_dsi, ['Programmeur applicatif', 'Technicien intégrateur web', 'Gestionnaire de parc informatique']).
debouches(bts_casa_cgo, ['Comptable d’entreprise', 'Collaborateur de cabinet comptable', 'Gestionnaire de paie']).

debouches(fs_kech_smi, ['Développeur logiciel', 'Analyste données', 'Accès Master Intelligence Artificielle']).
debouches(fs_kech_svi, ['Biochimiste en laboratoire d’analyse', 'Technicien environnement', 'Enseignant SVT']).
debouches(fsjes_kech_eco, ['Gestionnaire comptable & administratif', 'Chargé d’accueil bancaire', 'Poursuite Master CCA']).

debouches(um6p_benguerir_cs, ['Ingénieur Chercheur en IA', 'Architecte Big Data & LLM', 'Fondateur DeepTech Startup']).
debouches(uir_rabat_aero, ['Ingénieur conception aéronautique', 'Ingénieur calcul de structures', 'Ingénieur R&D transport']).
debouches(fst_errachidia_mip, ['Ingénieur d’État après cycle', 'Développeur logiciel', 'Enseignant-chercheur']).
debouches(fp_nador_eco, ['Cadre administratif', 'Analyste financier junior', 'Gestionnaire commercial']).
debouches(aui_ifrane_cs, ['Ingénieur logiciel', 'Data scientist', 'Chercheur en IA']).
debouches(est_guelmim_gi, ['Technicien supérieur en informatique', 'Administrateur systèmes et réseaux', 'Développeur web']).
debouches(emsi_kech_ing, ['Ingénieur études & développement', 'Ingénieur BTP', 'Chef de projet systèmes d’information']).

/* ==========================================================================
   7. BASE DE FAITS : FORMATIONS ALTERNATIVES DE REPLI
   Définition de formations de sécurité ou de repli direct pour chaque filière
   ========================================================================== */

alternatives_formation(ensa_kech, [fst_kech_mip, est_kech_gi, bts_kech_dsi]).
alternatives_formation(ensa_agadir, [est_kech_gi, fst_kech_mip, bts_kech_dsi]).
alternatives_formation(ensa_tanger, [fst_fes_mip, est_sale_grt, fst_kech_mip]).
alternatives_formation(ensa_casa, [fst_set_mip, est_casa_gi, emsi_kech_ing]).
alternatives_formation(ensam_meknes, [est_safi_gim, fst_fes_mip, bts_kech_dsi]).
alternatives_formation(ensam_casa, [est_safi_gim, fst_set_mip, emsi_kech_ing]).

alternatives_formation(encg_kech, [est_kech_tm, fsjes_kech_eco, bts_casa_cgo]).
alternatives_formation(encg_settat, [encg_kech, est_kech_tm, fsjes_kech_eco]).
alternatives_formation(encg_casa, [encg_kech, est_casa_gi, fsjes_kech_eco]).
alternatives_formation(encg_agadir, [est_kech_tm, fsjes_kech_eco, bts_casa_cgo]).

alternatives_formation(fmp_kech, [fst_kech_bcg, fs_kech_svi]).
alternatives_formation(fmp_casa, [fmp_kech, fst_kech_bcg, fs_kech_svi]).
alternatives_formation(fmp_rabat, [fmp_kech, fst_kech_bcg, fs_kech_svi]).
alternatives_formation(fmd_casa, [fst_kech_bcg, fs_kech_svi, fmp_kech]).

alternatives_formation(cpge_kech_mpsi, [ensa_kech, fst_kech_mip, fs_kech_smi]).
alternatives_formation(cpge_rabat_mpsi, [cpge_kech_mpsi, ensa_kech, fst_kech_mip]).
alternatives_formation(cpge_kech_pcsi, [ensa_kech, fst_kech_mip, fst_kech_bcg]).
alternatives_formation(cpge_casa_ect, [encg_kech, encg_settat, fsjes_kech_eco]).

alternatives_formation(fst_kech_mip, [est_kech_gi, bts_kech_dsi, fs_kech_smi]).
alternatives_formation(fst_kech_bcg, [fs_kech_svi]).
alternatives_formation(fst_fes_mip, [fst_kech_mip, est_kech_gi, fs_kech_smi]).
alternatives_formation(fst_set_mip, [fst_kech_mip, est_casa_gi, fs_kech_smi]).

alternatives_formation(est_kech_gi, [bts_kech_dsi, fs_kech_smi]).
alternatives_formation(est_kech_tm, [fsjes_kech_eco, bts_casa_cgo]).
alternatives_formation(est_casa_gi, [bts_kech_dsi, fs_kech_smi]).
alternatives_formation(est_sale_grt, [est_kech_gi, bts_kech_dsi]).
alternatives_formation(est_safi_gim, [bts_kech_dsi, fst_kech_mip]).

alternatives_formation(bts_kech_dsi, [fs_kech_smi]).
alternatives_formation(bts_casa_cgo, [fsjes_kech_eco]).

alternatives_formation(fs_kech_smi, [fsjes_kech_eco]).
alternatives_formation(fs_kech_svi, [fsjes_kech_eco]).
alternatives_formation(fsjes_kech_eco, []).

alternatives_formation(um6p_benguerir_cs, [ensa_kech, cpge_kech_mpsi, fst_kech_mip]).
alternatives_formation(uir_rabat_aero, [ensam_casa, fst_fes_mip, emsi_kech_ing]).
alternatives_formation(emsi_kech_ing, [est_kech_gi, fst_kech_mip, fs_kech_smi]).
alternatives_formation(ensa_oujda, [fs_kech_smi]).
alternatives_formation(ensa_kenitra, [fs_kech_smi]).
alternatives_formation(ensa_tetouan, [fs_kech_smi]).
alternatives_formation(ensa_el_jadida, [fs_kech_smi]).
alternatives_formation(ensa_al_hoceima, [fs_kech_smi]).
alternatives_formation(enset_mohammedia, [fs_kech_smi]).
alternatives_formation(fst_beni_mellal, [fs_kech_smi]).
alternatives_formation(est_oujda_gi, [bts_kech_dsi]).
alternatives_formation(est_khouribga_ge, [bts_kech_dsi]).
alternatives_formation(est_ouarzazate_er, [bts_kech_dsi]).
alternatives_formation(est_laayoune_tm, [fsjes_kech_eco]).
alternatives_formation(est_essaouira_tm, [fsjes_kech_eco]).
alternatives_formation(encg_oujda, [fsjes_kech_eco]).
alternatives_formation(encg_dakhla, [fsjes_kech_eco]).
alternatives_formation(fs_oujda_smi, [fsjes_kech_eco]).
alternatives_formation(fsjes_kenitra_eco, [fsjes_kech_eco]).
alternatives_formation(fst_errachidia_mip, [fs_kech_smi, est_kech_gi, bts_kech_dsi]).
alternatives_formation(fp_nador_eco, [fs_kech_smi, bts_kech_dsi]).
alternatives_formation(aui_ifrane_cs, [fst_kech_mip, est_kech_gi, fs_kech_smi]).
alternatives_formation(est_guelmim_gi, [fs_kech_smi, bts_kech_dsi, est_kech_gi]).
alternatives_formation(fmp_oujda, [fs_kech_svi]).

/* ==========================================================================
   8. PRÉDICATS UTILITAIRES D'INTERROGATION
   ========================================================================== */

% liste_formations(-ListeIDs) : Récupère la liste de tous les identifiants
liste_formations(ListeIDs) :-
    findall(ID, formation(ID, _, _, _, _, _, _, _, _, _, _, _), ListeIDs).

% obtenir_formation(+ID, -FormationDict)
obtenir_formation(ID, Formation) :-
    formation(ID, Nom, Type, Ville, Bacs, Seuil, Matieres, Mode, Duree, Statut, Frais, Domaines),
    debouches(ID, Deb),
    alternatives_formation(ID, Alts),
    Formation = formation_data{
        id: ID,
        nom: Nom,
        type: Type,
        ville: Ville,
        bacs: Bacs,
        seuil: Seuil,
        matieres: Matieres,
        mode: Mode,
        duree: Duree,
        statut: Statut,
        frais: Frais,
        domaines: Domaines,
        debouches: Deb,
        alternatives: Alts
    }.

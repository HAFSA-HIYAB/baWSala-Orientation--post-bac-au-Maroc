:- encoding(utf8).
/* ==========================================================================
   PROJET : Système Expert d'Orientation Universitaire des Bacheliers au Maroc
   NOM DE CODE : BaWSala (بوصلة)
   MODULE : Moteur d'Inférence, Règles d'Orientation & Module d'Explication
   DATE : 2026-2027
   SWI-PROLOG : Version 9.x / 10.x compatible
   ========================================================================== */

:- module(moteur_orientation, [
    % Prédicats dynamiques et gestion du profil élève
    profil_eleve/8,
    enregistrer_profil/8,
    effacer_profil/0,
    consulter_profil/8,

    % Moteur d'orientation principal
    evaluer_profil/4,
    orienter_eleve/9,

    % Module d'explication pédagogique
    pourquoi_recommande/2,
    pourquoi_ecartee/2,
    quels_risques/2,
    quelles_alternatives/2,

    % Règles d'orientation individuelles (traçabilité)
    regle_bac_accepte/3,
    regle_ville_acceptee/4,
    regle_statut_respecte/3,
    regle_budget_respecte/3,
    regle_duree_respectee/4,
    regle_seuil_admissible/5,
    regle_matieres_cles_satisfaisantes/5,
    regle_interet_correspondant/4,
    regle_risque_seuil_proche/3,
    regle_risque_matiere_faible/3,
    regle_selection_concours/4,
    regle_alternatives_repli/2
]).

:- use_module(base_connaissances).

/* --------------------------------------------------------------------------
   1. MÉMOIRE DYNAMIQUE : PROFIL DE L'ÉLÈVE
   profil_eleve(
       TypeBac,          % sm, spc, svt, eco, tgc, stm, ste, lettres
       MoyenneGenerale,  % float entre 0.0 et 20.0
       NotesMatieres,    % [maths-16.5, physique-14.0, ...]
       CentresInteret,   % [informatique, sante, gestion, ...]
       VillesAcceptees,  % [marrakech, casablanca, ...] ou [toutes]
       DureeMax,         % 2, 3, 5, 7
       StatutPref,       % indifferent, public, prive
       BudgetMax         % montant annuel max en DH
   ).
   -------------------------------------------------------------------------- */

:- thread_local profil_eleve/8.

% Enregistrement dynamique avec assertz/1 après nettoyage par retractall/1
enregistrer_profil(TypeBac, Moyenne, Notes, Interets, Villes, DureeMax, StatutPref, BudgetMax) :-
    retractall(profil_eleve(_, _, _, _, _, _, _, _)),
    assertz(profil_eleve(TypeBac, Moyenne, Notes, Interets, Villes, DureeMax, StatutPref, BudgetMax)).

% Effacement complet du profil
effacer_profil :-
    retractall(profil_eleve(_, _, _, _, _, _, _, _)).

% Consultation du profil actuel
consulter_profil(TypeBac, Moyenne, Notes, Interets, Villes, DureeMax, StatutPref, BudgetMax) :-
    profil_eleve(TypeBac, Moyenne, Notes, Interets, Villes, DureeMax, StatutPref, BudgetMax).

/* ==========================================================================
   2. LES RÈGLES D'ORIENTATION EXPERTES
   Chaque règle produit des justifications traçables, des scores partiels
   et des avertissements de risques.
   ========================================================================== */

% --- RÈGLE 1 : BAC ACCEPTÉ ---
% Vérifie si le bac de l'élève est admissible pour la filière
regle_bac_accepte(ID, TypeBac, Raison) :-
    formation(ID, _, _, _, BacsAcceptes, _, _, _, _, _, _, _),
    member(TypeBac, BacsAcceptes), !,
    nom_bac(TypeBac, LibelleBac),
    format(atom(Raison), "Votre filière de baccalauréat (~w) est pleinement admise pour cette formation.", [LibelleBac]).

% --- RÈGLE 2 : VILLE ACCEPTÉE ---
% Vérifie si la ville de l'établissement convient au bachelier
regle_ville_acceptee(ID, VillesAcceptees, Raison, PointsVille) :-
    formation(ID, _, _, VilleFormation, _, _, _, _, _, _, _, _),
    (   (member(toutes, VillesAcceptees) ; member(tous, VillesAcceptees))
    ->  PointsVille = 10.0,
        nom_ville(VilleFormation, LibVille),
        format(atom(Raison), "Établissement situé à ~w (vous êtes mobile sur tout le Maroc).", [LibVille])
    ;   VillesAcceptees = [VillePref|_], VilleFormation == VillePref
    ->  PointsVille = 10.0,
        nom_ville(VilleFormation, LibVille),
        format(atom(Raison), "Établissement situé à ~w, votre premier choix géographique.", [LibVille])
    ;   member(VilleFormation, VillesAcceptees)
    ->  PointsVille = 8.0,
        nom_ville(VilleFormation, LibVille),
        format(atom(Raison), "Établissement situé à ~w, ville figurant dans votre liste acceptée.", [LibVille])
    ;   % Non rejeté si flexibilité partielle mais pénalité
        PointsVille = 2.0,
        nom_ville(VilleFormation, LibVille),
        format(atom(Raison), "Établissement situé à ~w (en dehors de vos villes de prédilection).", [LibVille])
    ), !.

% --- RÈGLE 3 : STATUT PUBLIC / PRIVÉ ---
% Filtre selon la préférence d'établissement
regle_statut_respecte(ID, indifferent, Raison) :-
    formation(ID, _, _, _, _, _, _, _, _, _, _, _),
    Raison = 'Le statut de l''établissement convient à votre choix d''orientation (public ou privé indifférent).'.
regle_statut_respecte(ID, public, Raison) :-
    formation(ID, _, _, _, _, _, _, _, _, public, _, _),
    Raison = 'Établissement public conforme à votre préférence exclusive.'.
regle_statut_respecte(ID, prive, Raison) :-
    formation(ID, _, _, _, _, _, _, _, _, prive, _, _),
    Raison = 'Établissement privé conforme à votre préférence exclusive.'.

% --- RÈGLE 4 : BUDGET RESPECTÉ ---
% Vérifie que les frais annuels n'excèdent pas la capacité financière de l'élève
regle_budget_respecte(ID, BudgetMax, Raison) :-
    formation(ID, _, _, _, _, _, _, _, _, public, Frais, _),
    Frais =< BudgetMax,
    Raison = 'Formation publique sans frais de scolarité (gratuité totale de l''enseignement supérieur public).'.
regle_budget_respecte(ID, BudgetMax, Raison) :-
    formation(ID, _, _, _, _, _, _, _, _, prive, Frais, _),
    Frais =< BudgetMax,
    format(atom(Raison), 'Frais annuels de ~w DH compatibles avec votre budget maximal de ~w DH.', [Frais, BudgetMax]).

% --- RÈGLE 5 : DURÉE D'ÉTUDES RESPECTÉE ---
% Compare la durée de la formation à la durée maximale envisagée
regle_duree_respectee(ID, DureeMax, Raison, PointsDuree) :-
    formation(ID, _, _, _, _, _, _, _, Duree, _, _, _),
    (   Duree =< DureeMax
    ->  PointsDuree = 5.0,
        format(atom(Raison), "Cursus de ~w ans respectant votre durée d'études maximale souhaitée (~w ans).", [Duree, DureeMax])
    ;   % Léger dépassement toléré (ex: 5 ans alors que l'élève a mis 3 ans)
        PointsDuree = 1.0,
        format(atom(Raison), "Cursus de ~w ans (dépasse légèrement votre préférence initiale de ~w ans).", [Duree, DureeMax])
    ).

% --- RÈGLE 6 : SEUIL INDICATIF & MOYENNE GÉNÉRALE ---
% Calcule la composante seuil (max 40 points) et signale les risques
regle_seuil_admissible(ID, Moyenne, Raison, Risque, PointsSeuil) :-
    formation(ID, _, _, _, _, Seuil, _, Mode, _, _, _, _),
    (   Mode == acces_ouvert
    ->  PointsSeuil = 38.0,
        Risque = aucun,
        Raison = "Filière universitaire à accès ouvert sans seuil éliminatoire."
    ;   Moyenne >= Seuil + 1.5
    ->  Diff is Moyenne - Seuil,
        PointsSeuil is min(40.0, 32.0 + (Diff * 2.0)),
        Risque = aucun,
        format(atom(Raison), "Votre moyenne générale (~2f) est nettement supérieure au seuil indicatif de présélection (~2f).", [Moyenne, Seuil])
    ;   Moyenne >= Seuil
    ->  Diff is Moyenne - Seuil,
        PointsSeuil is 28.0 + (Diff * 2.5),
        format(atom(Risque), "Attention : Votre moyenne (~2f) est proche du seuil indicatif (~2f). La sélection finale peut fluctuer selon la cohorte.", [Moyenne, Seuil]),
        format(atom(Raison), "Votre moyenne (~2f) dépasse le seuil indicatif (~2f).", [Moyenne, Seuil])
    ;   Moyenne >= Seuil - 1.0
    ->  Diff is Seuil - Moyenne,
        PointsSeuil is max(10.0, 24.0 - (Diff * 10.0)),
        format(atom(Risque), "Alerte seuil : Votre moyenne (~2f) est inférieure au seuil indicatif (~2f). Admission très disputée ou incertaine.", [Moyenne, Seuil]),
        format(atom(Raison), "Moyenne (~2f) proche du seuil indicatif (~2f).", [Moyenne, Seuil])
    ;   PointsSeuil = 5.0,
        format(atom(Risque), "Écart important : Votre moyenne (~2f) est nettement en deçà du seuil indicatif (~2f).", [Moyenne, Seuil]),
        format(atom(Raison), "Seuil indicatif élevé (~2f) par rapport à votre moyenne (~2f).", [Moyenne, Seuil])
    ).

% --- RÈGLE 7 : MATIÈRES CLÉS DU CURSUS ---
% Évalue les compétences dans les matières déterminantes (max 25 points)
regle_matieres_cles_satisfaisantes(ID, NotesMatieres, Raisons, Risques, PointsMatieres) :-
    formation(ID, _, _, _, _, _, MatieresCles, _, _, _, _, _),
    evaluer_liste_matieres(MatieresCles, NotesMatieres, TotalNotes, NbMatieres, Raisons, Risques),
    (   NbMatieres > 0
    ->  MoyenneCles is TotalNotes / NbMatieres,
        PointsMatieres is min(25.0, (MoyenneCles / 20.0) * 25.0)
    ;   PointsMatieres = 15.0
    ).

evaluer_liste_matieres([], _, 0.0, 0, [], []).
evaluer_liste_matieres([Mat|Reste], Notes, Total, Nb, [Raison|RaisonsReste], Risques) :-
    recuperer_note(Mat, Notes, Note),
    nom_matiere(Mat, LibMat),
    Note >= 13.5,
    !,
    format(atom(Raison), "Excellente note en ~w (~2f/20), atout majeur pour cette formation.", [LibMat, Note]),
    evaluer_liste_matieres(Reste, Notes, TotalReste, NbReste, RaisonsReste, Risques),
    Total is TotalReste + Note,
    Nb is NbReste + 1.
evaluer_liste_matieres([Mat|Reste], Notes, Total, Nb, Raisons, [Risque|RisquesReste]) :-
    recuperer_note(Mat, Notes, Note),
    nom_matiere(Mat, LibMat),
    Note < 12.0,
    !,
    format(atom(Risque), "Attention, votre note en ~w (~2f/20) est faible pour une matière clé de cette formation.", [LibMat, Note]),
    evaluer_liste_matieres(Reste, Notes, TotalReste, NbReste, Raisons, RisquesReste),
    Total is TotalReste + Note,
    Nb is NbReste + 1.
evaluer_liste_matieres([Mat|Reste], Notes, Total, Nb, [Raison|RaisonsReste], Risques) :-
    recuperer_note(Mat, Notes, Note),
    nom_matiere(Mat, LibMat),
    format(atom(Raison), "Note convenable en ~w (~2f/20).", [LibMat, Note]),
    evaluer_liste_matieres(Reste, Notes, TotalReste, NbReste, RaisonsReste, Risques),
    Total is TotalReste + Note,
    Nb is NbReste + 1.

% --- RÈGLE 8 : AFFINITÉ AVEC LES CENTRES D'INTÉRÊT ---
% Calcule l'adéquation vocationnelle (max 20 points)
regle_interet_correspondant(ID, CentresInteret, Raisons, PointsInteret) :-
    formation(ID, _, _, _, _, _, _, _, _, _, _, Domaines),
    debouches(ID, Debouches),
    intersection_interets(CentresInteret, Domaines, Matches),
    length(Matches, NbMatches),
    (   NbMatches > 0
    ->  format_matches(Matches, LibMatches),
        format(atom(R), "Forte adéquation avec vos centres d'intérêt pour : ~w.", [LibMatches]),
        Raisons = [R],
        PointsInteret is min(20.0, 10.0 + (NbMatches * 5.0))
    ;   % Regarder dans les débouchés
        intersection_textuelle(CentresInteret, Debouches, DebMatches),
        length(DebMatches, NbDebMatches),
        NbDebMatches > 0
    ->  format_matches(DebMatches, LibDeb),
        format(atom(R), "Les débouchés professionnels ciblent vos aspirations : ~w.", [LibDeb]),
        Raisons = [R],
        PointsInteret = 12.0
    ;   Raisons = ["Formation généraliste ouvrant des perspectives diversifiées."],
        PointsInteret = 4.0
    ).

% --- RÈGLE 9 : RISQUE DE SEUIL PROCHE ---
regle_risque_seuil_proche(Moyenne, SeuilIndicatif, Risque) :-
    Moyenne >= SeuilIndicatif,
    Marge is Moyenne - SeuilIndicatif,
    Marge =< 0.8,
    format(atom(Risque), "Moyenne (~2f) très proche du seuil indicatif (~2f) : la marge de sécurité est faible.", [Moyenne, SeuilIndicatif]).

% --- RÈGLE 10 : RISQUE DE MATIÈRE CLÉ FAIBLE ---
regle_risque_matiere_faible(NotesMatieres, MatieresCles, Risques) :-
    findall(Alerte, (
        member(Matiere, MatieresCles),
        recuperer_note(Matiere, NotesMatieres, Note),
        Note < 12.0,
        nom_matiere(Matiere, LibMatiere),
        format(atom(Alerte), "Fragilité académique en ~w (~2f/20), composante essentielle du cursus.", [LibMatiere, Note])
    ), Risques).

% --- RÈGLE 11 : MODE DE SÉLECTION & RISQUE CONCOURS ---
regle_selection_concours(ID, ModeSelection, Raison, Risque) :-
    formation(ID, _, _, _, _, _, _, ModeSelection, _, _, _, _),
    (   ModeSelection == concours
    ->  Raison = "Admission conditionnée par un concours écrit et/ou oral.",
        Risque = "Présélection sur seuil suivie d'un concours sélectif (préparation intensive requise)."
    ;   ModeSelection == dossier
    ->  Raison = "Sélection sur étude approfondie du dossier scolaire et des notes du bac.",
        Risque = aucun
    ;   ModeSelection == dossier_entretien
    ->  Raison = "Sélection sur dossier académique suivie d'un entretien de motivation.",
        Risque = "L'entretien d'évaluation personnelle est décisif dans l'admission finale."
    ;   ModeSelection == acces_ouvert
    ->  Raison = "Accès direct sans concours ni épreuve éliminatoire.",
        Risque = aucun
    ).

% --- RÈGLE 12 : ALTERNATIVES DE REPLI ---
regle_alternatives_repli(ID, AlternativesNoms) :-
    alternatives_formation(ID, ListeIDs),
    findall(NomAlt, (
        member(AltID, ListeIDs),
        formation(AltID, NomAlt, _, _, _, _, _, _, _, _, _, _)
    ), AlternativesNoms).

/* ==========================================================================
   3. MOTEUR D'INFÉRENCE & ÉVALUATION D'UNE FORMATION
   ========================================================================== */

% Teste si la formation est éliminée d'office (filtre dur)
formation_ecartee(ID, TypeBac, BudgetMax, StatutPref, Motif) :-
    formation(ID, Nom, _, _, BacsAcceptes, _, _, _, _, Statut, Frais, _),
    (   \+ member(TypeBac, BacsAcceptes)
    ->  nom_bac(TypeBac, LibBac),
        format(atom(Motif), "Formation ~w écartée : Le baccalauréat ~w n'est pas admissible pour cette filière.", [Nom, LibBac])
    ;   StatutPref \== indifferent, StatutPref \== Statut
    ->  format(atom(Motif), "Formation ~w écartée : Établissement ~w non conforme à votre exigence exclusive.", [Nom, Statut])
    ;   Frais > BudgetMax
    ->  format(atom(Motif), "Formation ~w écartée : Frais annuels (~w DH) excédant votre budget maximal (~w DH).", [Nom, Frais, BudgetMax])
    ).

% Évaluation complète d'une formation admissible
evaluer_formation(ID, TypeBac, Moyenne, Notes, Interets, Villes, DureeMax, StatutPref, BudgetMax, Resultat) :-
    % 1. Filtres éliminatoires
    \+ formation_ecartee(ID, TypeBac, BudgetMax, StatutPref, _),

    % 2. Déclenchement des règles et calculs partiels
    formation(ID, Nom, TypeEtablissement, Ville, _, Seuil, _, Mode, Duree, Statut, Frais, Domaines),
    debouches(ID, Debouches),
    alternatives_formation(ID, AlternativesIDs),

    regle_bac_accepte(ID, TypeBac, RaisonBac),
    regle_ville_acceptee(ID, Villes, RaisonVille, PointsVille),
    regle_statut_respecte(ID, StatutPref, RaisonStatut),
    regle_budget_respecte(ID, BudgetMax, RaisonBudget),
    regle_duree_respectee(ID, DureeMax, RaisonDuree, PointsDuree),
    regle_seuil_admissible(ID, Moyenne, RaisonSeuil, RisqueSeuil, PointsSeuil),
    regle_matieres_cles_satisfaisantes(ID, Notes, RaisonsMatieres, RisquesMatieres, PointsMatieres),
    regle_interet_correspondant(ID, Interets, RaisonsInteret, PointsInteret),
    regle_selection_concours(ID, Mode, RaisonMode, RisqueConcours),

    % 3. Calcul du score brut sur 100
    ScoreBrut is PointsSeuil + PointsMatieres + PointsInteret + PointsVille + PointsDuree,
    ScoreFinal is min(100.0, max(0.0, ScoreBrut)),
    round_decimal(ScoreFinal, 1, ScoreAffiche),

    % 4. Classification selon les contraintes demandées :
    %    - ambitieux : score >= 90
    %    - réaliste  : score entre 70 et 89
    %    - sûr       : score < 70
    % Catégorie = chances d'admission (marge moyenne - seuil), pas le score
    Marge is Moyenne - Seuil,
    (   Mode == acces_ouvert -> Categorie = sur
    ;   Marge >= 2.0 -> Categorie = sur
    ;   Marge >= 0.8 -> Categorie = realiste
    ;   Categorie = ambitieux
    ),

    % 5. Agrégation des raisons et des risques
    findall(R, (
        member(R, [RaisonBac, RaisonSeuil, RaisonVille, RaisonStatut, RaisonBudget, RaisonDuree, RaisonMode]),
        R \== aucun
    ), RaisonsBase),
    append(RaisonsBase, RaisonsMatieres, RaisonsTemp),
    append(RaisonsTemp, RaisonsInteret, RaisonsToutes),

    findall(Rk, (
        (Rk = RisqueSeuil ; Rk = RisqueConcours),
        Rk \== aucun
    ), RisquesBase),
    append(RisquesBase, RisquesMatieres, RisquesTous),

    % 6. Alternatives avec noms complets
    regle_alternatives_repli(ID, AlternativesNoms),

    % 7. Génération de l'explication naturelle
    generer_explication_naturelle(TypeBac, Moyenne, Seuil, Interets, Domaines, Notes, ID, RisquesTous, ExplicationNaturelle),

    % 8. Construction de l'objet résultat
    Resultat = reponse_formation{
        id: ID,
        nom: Nom,
        type: TypeEtablissement,
        ville: Ville,
        seuil: Seuil,
        score: ScoreAffiche,
        categorie: Categorie,
        mode: Mode,
        duree: Duree,
        statut: Statut,
        frais: Frais,
        domaines: Domaines,
        debouches: Debouches,
        raisons: RaisonsToutes,
        risques: RisquesTous,
        alternatives: AlternativesNoms,
        alternatives_ids: AlternativesIDs,
        explication_naturelle: ExplicationNaturelle,
        composantes: composantes{seuil: PointsSeuil, matieres: PointsMatieres, interets: PointsInteret, ville: PointsVille, duree: PointsDuree},
        regles_appliquees: [
            'R1: Baccalauréat admissible',
            'R2: Localisation géographique',
            'R3: Type de statut institutionnel',
            'R4: Respect des frais et budget',
            'R5: Cursus et durée des études',
            'R6: Seuil indicatif de présélection',
            'R7: Profil de notes en matières clés',
            'R8: Affinité vocationnelle et débouchés',
            'R11: Modalités de sélection (concours/dossier)'
        ]
    }.

/* ==========================================================================
   4. GÉNÉRATEUR D'EXPLICATIONS EN LANGAGE NATUREL
   Produit une synthèse claire et personnalisée du type :
   "Recommandé car vous avez un bac SM, une moyenne de 16,2 supérieure au seuil
    indicatif de 14,5 et un intérêt pour l'informatique. Attention, votre note
    en physique est faible pour une matière clé de cette formation."
   ========================================================================== */

generer_explication_naturelle(TypeBac, Moyenne, Seuil, Interets, Domaines, Notes, ID, Risques, Explication) :-
    nom_bac(TypeBac, LibBac),
    intersection_interets(Interets, Domaines, Matches),
    (   Matches = [PremierInteret|_]
    ->  nom_interet(PremierInteret, LibInteret)
    ;   LibInteret = "les sciences appliquées et la technologie"
    ),
    (   \+ formation(ID, _, _, _, _, _, _, acces_ouvert, _, _, _, _)
    ->  (   Moyenne >= Seuil
        ->  format(atom(PartieSeuil), "une moyenne de ~2f supérieure au seuil indicatif de ~2f", [Moyenne, Seuil])
        ;   format(atom(PartieSeuil), "une moyenne de ~2f proche du seuil indicatif (~2f)", [Moyenne, Seuil])
        )
    ;   format(atom(PartieSeuil), "une moyenne de ~2f (accès ouvert, sans seuil de sélection)", [Moyenne])
    ),
    format(atom(PhraseBase), "Recommandé car vous avez un bac ~w, ~w et un intérêt pour ~w.", [LibBac, PartieSeuil, LibInteret]),

    % Recherche de mise en garde spécifique sur matière clé faible
    formation(ID, _, _, _, _, _, MatieresCles, _, _, _, _, _),
    (   trouver_matiere_faible(MatieresCles, Notes, MatFaible, NoteFaible)
    ->  nom_matiere(MatFaible, LibMatFaible),
        format(atom(PhraseAlerte), " Attention, votre note en ~w (~2f/20) est faible pour une matière clé de cette formation.", [LibMatFaible, NoteFaible])
    ;   Risques = [PremierRisque|_]
    ->  format(atom(PhraseAlerte), " Attention : ~w", [PremierRisque])
    ;   PhraseAlerte = " Le profil académique est très bien aligné avec les exigences d'admission."
    ),
    atom_concat(PhraseBase, PhraseAlerte, Explication).

trouver_matiere_faible([Mat|_], Notes, Mat, Note) :-
    recuperer_note(Mat, Notes, Note),
    Note < 12.0, !.
trouver_matiere_faible([_|Reste], Notes, MatFaible, NoteFaible) :-
    trouver_matiere_faible(Reste, Notes, MatFaible, NoteFaible).

/* ==========================================================================
   5. INTERROGATION GLOBALE DU MOTEUR (API D'ORIENTATION)
   ========================================================================== */

orienter_eleve(TypeBac, Moyenne, Notes, Interets, Villes, DureeMax, StatutPref, BudgetMax, ResultatGlobal) :-
    % 1. Enregistrement dynamique
    enregistrer_profil(TypeBac, Moyenne, Notes, Interets, Villes, DureeMax, StatutPref, BudgetMax),

    % 2. Évaluation de toutes les formations admissibles
    liste_formations(TousIDs),
    findall(Res, (
        member(ID, TousIDs),
        evaluer_formation(ID, TypeBac, Moyenne, Notes, Interets, Villes, DureeMax, StatutPref, BudgetMax, Res)
    ), CandidatsAdmissibles),

    % 3. Identification des formations écartées avec motif
    findall(item_ecarte{id: EID, motif: MotifEcart}, (
        member(EID, TousIDs),
        formation_ecartee(EID, TypeBac, BudgetMax, StatutPref, MotifEcart)
    ), FormationsEcartees),

    % 4. Tri par score décroissant
    sort_par_score_decroissant(CandidatsAdmissibles, CandidatsTries),

    % 5. Sélection du Top 5 équilibré (ambitieux / réalistes / sûrs)
    selectionner_top5(CandidatsTries, Top5),

    length(TousIDs, NbTotal),
    length(CandidatsAdmissibles, NbAdm),
    length(FormationsEcartees, NbEcart),

    % 6. Structure finale retournée
    ResultatGlobal = resultat_orientation{
        nb_total_formations: NbTotal,
        nb_admissibles: NbAdm,
        nb_ecartees: NbEcart,
        top5: Top5,
        tous_candidats: CandidatsTries,
        formations_ecartees: FormationsEcartees
    }.

% Wrapper prenant le profil stocké en mémoire
evaluer_profil(Top5, TousCandidats, Ecartees, NbAdmissibles) :-
    consulter_profil(TypeBac, Moyenne, Notes, Interets, Villes, DureeMax, StatutPref, BudgetMax),
    orienter_eleve(TypeBac, Moyenne, Notes, Interets, Villes, DureeMax, StatutPref, BudgetMax, Res),
    Top5 = Res.top5,
    TousCandidats = Res.tous_candidats,
    Ecartees = Res.formations_ecartees,
    length(Res.tous_candidats, NbAdmissibles).

/* ==========================================================================
   6. MODULE D'EXPLICATION INTERACTIF
   Répond aux questions :
   - Pourquoi cette formation est recommandée ?
   - Pourquoi cette formation a été écartée ?
   - Quels sont les risques ?
   - Quelles sont les alternatives ?
   ========================================================================== */

pourquoi_recommande(ID, ExplicationComplete) :-
    consulter_profil(TypeBac, Moyenne, Notes, Interets, Villes, DureeMax, StatutPref, BudgetMax),
    (   evaluer_formation(ID, TypeBac, Moyenne, Notes, Interets, Villes, DureeMax, StatutPref, BudgetMax, Res)
    ->  ExplicationComplete = explication_detaillee{
            formation_id: ID,
            nom: Res.nom,
            score: Res.score,
            categorie: Res.categorie,
            explication_naturelle: Res.explication_naturelle,
            raisons: Res.raisons,
            risques: Res.risques,
            alternatives: Res.alternatives,
            regles_appliquees: Res.regles_appliquees
        }
    ;   ExplicationComplete = "Cette formation ne figure pas parmi les choix admissibles pour votre profil."
    ).

pourquoi_ecartee(ID, Motif) :-
    consulter_profil(TypeBac, _, _, _, _, _, StatutPref, BudgetMax),
    (   formation_ecartee(ID, TypeBac, BudgetMax, StatutPref, Motif)
    ->  true
    ;   Motif = "Cette formation n'est pas écartée par les critères éliminatoires. Elle est admissible."
    ).

quels_risques(ID, ListeRisques) :-
    consulter_profil(TypeBac, Moyenne, Notes, Interets, Villes, DureeMax, StatutPref, BudgetMax),
    (   evaluer_formation(ID, TypeBac, Moyenne, Notes, Interets, Villes, DureeMax, StatutPref, BudgetMax, Res)
    ->  ListeRisques = Res.risques
    ;   ListeRisques = ["Formation non admissible."]
    ).

quelles_alternatives(ID, AlternativesNoms) :-
    regle_alternatives_repli(ID, AlternativesNoms).

/* ==========================================================================
   7. UTILITAIRES & FONCTIONS AUXILIAIRES
   ========================================================================== */

recuperer_note(chimie, Notes, Note) :- !, recuperer_note(physique, Notes, Note).
recuperer_note(comptabilite, Notes, Note) :- !, recuperer_note(economie, Notes, Note).
recuperer_note(Matiere, Notes, Note) :-
    (   member(Matiere-Val, Notes) -> Note = Val
    ;   member(Matiere:Val, Notes) -> Note = Val
    ;   Note = 10.0  % Valeur par défaut si non renseignée
    ).

intersection_interets([], _, []).
intersection_interets([I|Rest], Domaines, [I|Matches]) :-
    member(I, Domaines), !,
    intersection_interets(Rest, Domaines, Matches).
intersection_interets([_|Rest], Domaines, Matches) :-
    intersection_interets(Rest, Domaines, Matches).

intersection_textuelle([], _, []).
intersection_textuelle([Interet|Reste], Debouches, [Interet|Matches]) :-
    member(Deb, Debouches),
    sub_atom_icase(Deb, Interet),
    !,
    intersection_textuelle(Reste, Debouches, Matches).
intersection_textuelle([_|Reste], Debouches, Matches) :-
    intersection_textuelle(Reste, Debouches, Matches).

sub_atom_icase(GrandAtome, PetitAtome) :-
    downcase_atom(GrandAtome, G),
    downcase_atom(PetitAtome, P),
    sub_atom(G, _, _, _, P).

format_matches([], '').
format_matches([M], Lib) :- nom_interet(M, Lib), !.
format_matches([M1, M2], Lib) :-
    nom_interet(M1, L1), nom_interet(M2, L2),
    format(atom(Lib), "~w et ~w", [L1, L2]), !.
format_matches([M|R], Lib) :-
    nom_interet(M, L),
    format_matches(R, LibR),
    format(atom(Lib), "~w, ~w", [L, LibR]).

sort_par_score_decroissant(Liste, Trie) :-
    predsort(comparer_scores, Liste, Trie).

comparer_scores(Delta, Form1, Form2) :-
    Score1 = Form1.score,
    Score2 = Form2.score,
    Id1 = Form1.id,
    Id2 = Form2.id,
    (   Score1 < Score2 -> Delta = (>)
    ;   Score1 > Score2 -> Delta = (<)
    ;   compare(Delta, Id1, Id2)   % evite que predsort supprime les ex aequo
    ).

% Top 5 équilibré : jusqu'à 2 choix ambitieux (score >= 60), jusqu'à 2 réalistes,
% puis on complète avec les meilleurs restants. L'affichage final reste trié par score.
selectionner_top5(Tries, Top5) :-
    include(a_categorie(ambitieux), Tries, A0),
    include(score_min(60.0), A0, A1),
    recuperer_n_premiers(2, A1, A),
    include(a_categorie(realiste), Tries, R0),
    recuperer_n_premiers(2, R0, R),
    append(A, R, AR),
    exclude(est_dans(AR), Tries, Reste),
    length(AR, NbAR),
    NbReste is 5 - NbAR,
    recuperer_n_premiers(NbReste, Reste, Z),
    append(AR, Z, Sel),
    sort_par_score_decroissant(Sel, Top5).

a_categorie(Cat, D) :- get_dict(categorie, D, Cat).
score_min(Min, D) :- get_dict(score, D, S), S >= Min.
est_dans(Liste, X) :- memberchk(X, Liste).

recuperer_n_premiers(0, _, []) :- !.
recuperer_n_premiers(_, [], []) :- !.
recuperer_n_premiers(N, [X|Xs], [X|Ys]) :-
    N > 0,
    N1 is N - 1,
    recuperer_n_premiers(N1, Xs, Ys).

round_decimal(Val, Decimals, Rounded) :-
    Factor is 10 ^ Decimals,
    Rounded is round(Val * Factor) / Factor.

nom_bac(sm, 'Sciences Mathématiques (SM)') :- !.
nom_bac(spc, 'Sciences Physiques & Chimiques (PC)') :- !.
nom_bac(svt, 'Sciences de la Vie et de la Terre (SVT)') :- !.
nom_bac(eco, 'Sciences Économiques (Éco)') :- !.
nom_bac(tgc, 'Techniques de Gestion et Comptabilité (TGC)') :- !.
nom_bac(stm, 'Sciences & Technologies Mécaniques (STM)') :- !.
nom_bac(ste, 'Sciences & Technologies Électriques (STE)') :- !.
nom_bac(lettres, 'Lettres et Sciences Humaines') :- !.
nom_bac(Autre, Autre).

nom_matiere(maths, 'Mathématiques') :- !.
nom_matiere(physique, 'Physique-Chimie') :- !.
nom_matiere(svt, 'SVT (Biologie/Géologie)') :- !.
nom_matiere(francais, 'Français') :- !.
nom_matiere(anglais, 'Anglais') :- !.
nom_matiere(economie, 'Économie Générale') :- !.
nom_matiere(comptabilite, 'Comptabilité') :- !.
nom_matiere(philosophie, 'Philosophie') :- !.
nom_matiere(chimie, 'Chimie') :- !.
nom_matiere(Autre, Autre).

nom_interet(informatique, 'l’Informatique & le Développement') :- !.
nom_interet(ingenierie, 'l’Ingénierie & les Sciences Appliquées') :- !.
nom_interet(technologie, 'les Nouvelles Technologies') :- !.
nom_interet(sante, 'la Santé & le Médical') :- !.
nom_interet(medecine, 'la Médecine & les Soins') :- !.
nom_interet(gestion, 'la Gestion & le Management') :- !.
nom_interet(commerce, 'le Commerce International') :- !.
nom_interet(finance, 'la Finance & la Banque') :- !.
nom_interet(biologie, 'les Sciences Biologiques') :- !.
nom_interet(industrie, 'l’Industrie & la Production') :- !.
nom_interet(mecanique, 'la Mécanique & Robotique') :- !.
nom_interet(genie_civil, 'le Génie Civil & BTP') :- !.
nom_interet(aeronautique, 'l’Aéronautique') :- !.
nom_interet(droit, 'le Droit & les Sciences Juridiques') :- !.
nom_interet(recherche, 'la Recherche & l’Innovation') :- !.
nom_interet(telecoms, 'les Télécoms & Réseaux') :- !.
nom_interet(electronique, 'l’Électronique & les Systèmes embarqués') :- !.
nom_interet(chimie, 'la Chimie & les Matériaux') :- !.
nom_interet(economie, 'l’Économie') :- !.
nom_interet(Autre, Autre).

nom_ville(marrakech, 'Marrakech') :- !.
nom_ville(casablanca, 'Casablanca') :- !.
nom_ville(rabat, 'Rabat') :- !.
nom_ville(agadir, 'Agadir') :- !.
nom_ville(fes, 'Fès') :- !.
nom_ville(tanger, 'Tanger') :- !.
nom_ville(settat, 'Settat') :- !.
nom_ville(meknes, 'Meknès') :- !.
nom_ville(safi, 'Safi') :- !.
nom_ville(benguerir, 'Benguerir') :- !.
nom_ville(oujda, 'Oujda') :- !.
nom_ville(kenitra, 'Kénitra') :- !.
nom_ville(tetouan, 'Tétouan') :- !.
nom_ville(el_jadida, 'El Jadida') :- !.
nom_ville(beni_mellal, 'Béni Mellal') :- !.
nom_ville(laayoune, 'Laâyoune') :- !.
nom_ville(khouribga, 'Khouribga') :- !.
nom_ville(mohammedia, 'Mohammedia') :- !.
nom_ville(ouarzazate, 'Ouarzazate') :- !.
nom_ville(dakhla, 'Dakhla') :- !.
nom_ville(al_hoceima, 'Al Hoceima') :- !.
nom_ville(essaouira, 'Essaouira') :- !.
nom_ville(Autre, Autre).

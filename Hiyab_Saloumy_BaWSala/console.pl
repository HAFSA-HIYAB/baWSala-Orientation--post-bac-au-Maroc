:- encoding(utf8).
/* ==========================================================================
   BaWSala - Version CONSOLE en Prolog pur
   Dialogue questions/réponses, cycle assert/retract, mémorisation des règles
   déclenchées pour répondre aux questions "Pourquoi ?" et "Comment ?".

   Lancer :  swipl -s console.pl -g lancer -t halt
   Test rapide sans saisie :  ?- demo.
   ========================================================================== */

:- use_module(library(readutil)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(moteur_orientation).

% Mémoire de travail (assert / retract)
:- dynamic reponse/2, stats/2, reco/3, trace_regle/2, trace_raison/2,
           trace_risque/2, trace_ecartee/2.

/* --------------------------------------------------------------------------
   Explications "Pourquoi cette question ?"
   -------------------------------------------------------------------------- */
expl(bac,       'Le type de bac décide des formations auxquelles tu peux accéder (règle R1, filtre éliminatoire).').
expl(moyenne,   'Ta moyenne est comparée au seuil indicatif de chaque formation (règle R6, 40 points sur 100).').
expl(note,      'Les notes dans les matières clés montrent si tu as le niveau attendu (règles R7 et R10).').
expl(interets,  'Tes centres d''intérêt sont comparés aux débouchés de chaque formation (règle R8, 20 points).').
expl(villes,    'La ville compte pour 10 points. La première citée est ton premier choix (règle R2).').
expl(duree,     'Les formations plus longues que ta durée maximale perdent des points (règle R5).').
expl(statut,    'Le statut public ou privé peut écarter une formation (règle R3).').
expl(budget,    'Les formations dont les frais dépassent ton budget sont écartées (règle R4).').
expl(menu,      'Utilise : pourquoi N, comment N, risques N, alternatives N, pourquoi_pas ID, ecartees, profil, top5, recommencer, quitter.').

expliquer_question(Cle) :-
    (   expl(Cle, W) -> format("  → ~w~n", [W]) ; true ).

/* --------------------------------------------------------------------------
   Lecture des réponses
   -------------------------------------------------------------------------- */
normalise(S, A) :-
    string_lower(S, L),
    normalize_space(string(T), L),
    atom_string(A, T).

% Tape "pourquoi" ou "?" à n'importe quelle question pour savoir pourquoi elle est posée.
lire(Prompt, Cle, Atome) :-
    repeat,
      format("~w", [Prompt]), flush_output(user_output),
      read_line_to_string(user_input, S),
      (   S == end_of_file -> halt
      ;   normalise(S, A),
          (   A == quitter -> writeln('À bientôt !'), halt
          ;   memberchk(A, [pourquoi, '?']) -> expliquer_question(Cle), fail
          ;   Atome = A, !
          )
      ).

choisir(Cle, Texte, Options, Choix) :-
    nl, format("~w~n", [Texte]),
    forall(nth1(I, Options, _-L), format("  ~d) ~w~n", [I, L])),
    repeat,
      lire('> ', Cle, Rep),
      (   atom_number(Rep, N), integer(N), nth1(N, Options, K-_) -> Choix = K, !
      ;   memberchk(Rep-_, Options) -> Choix = Rep, !
      ;   writeln('  Réponse non reconnue, essaie encore (ou tape pourquoi).'), fail
      ).

multi(Cle, Texte, Options, Choix) :-
    nl, format("~w~n", [Texte]),
    forall(nth1(I, Options, _-L), format("  ~d) ~w~n", [I, L])),
    repeat,
      lire('> ', Cle, Rep),
      split_string(Rep, " ,", " ", P0),
      exclude(==(""), P0, Parts),
      (   Parts \== [],
          maplist(indice(Options), Parts, Ks0)
      ->  dedupe(Ks0, Choix), !
      ;   writeln('  Donne un ou plusieurs numéros séparés par des espaces (ex : 1 3 4).'), fail
      ).

indice(Options, S, K) :- number_string(N, S), integer(N), nth1(N, Options, K-_).

dedupe([], []).
dedupe([X|T], [X|R]) :- exclude(==(X), T, T1), dedupe(T1, R).

nombre(Cle, Texte, Min, Max, N) :-
    nl, format("~w~n", [Texte]),
    repeat,
      lire('> ', Cle, Rep),
      atomic_list_concat(Ps, ',', Rep),
      atomic_list_concat(Ps, '.', Rep2),
      (   atom_number(Rep2, N0), N0 >= Min, N0 =< Max
      ->  N is float(N0), !
      ;   format("  Entre un nombre entre ~w et ~w.~n", [Min, Max]), fail
      ).

/* --------------------------------------------------------------------------
   Listes de choix
   -------------------------------------------------------------------------- */
bacs([sm-'Sciences Mathématiques', spc-'Sciences Physiques', svt-'SVT', eco-'Sciences Économiques',
      tgc-'Techniques de Gestion et Comptabilité', stm-'Sciences et Technologies Mécaniques',
      ste-'Sciences et Technologies Électriques', lettres-'Lettres']).
interets([informatique-'Informatique & IA', ingenierie-'Ingénierie', technologie-'Technologies',
          electronique-'Électronique', telecoms-'Télécoms', industrie-'Industrie', mecanique-'Mécanique',
          genie_civil-'Génie civil', aeronautique-'Aéronautique', sante-'Santé & médecine',
          biologie-'Biologie', chimie-'Chimie', gestion-'Gestion', commerce-'Commerce',
          finance-'Finance', economie-'Économie', recherche-'Recherche']).
villes([marrakech-'Marrakech', casablanca-'Casablanca', rabat-'Rabat', agadir-'Agadir', fes-'Fès',
        tanger-'Tanger', settat-'Settat', meknes-'Meknès', safi-'Safi', benguerir-'Benguerir']).
statuts([indifferent-'Peu importe', (public)-'Public uniquement', prive-'Privé uniquement']).
matieres([maths-'Mathématiques', physique-'Physique-Chimie', svt-'SVT',
          francais-'Français', anglais-'Anglais', economie-'Économie']).

/* --------------------------------------------------------------------------
   Session : questions -> inférence -> mémorisation -> affichage
   -------------------------------------------------------------------------- */
lancer :-
    banniere,
    session,
    menu.

banniere :-
    nl,
    writeln('=============================================='),
    writeln('  BaWSala (بوصلة) - Orientation après le bac'),
    writeln('=============================================='),
    writeln('Réponds aux questions. Tape "pourquoi" pour savoir pourquoi une question est posée,'),
    writeln('et "quitter" pour sortir.').

session :-
    nettoyer,
    collecter(Bac, Moy, Notes, Int, Vil, Duree, Statut, Budget),
    traiter(Bac, Moy, Notes, Int, Vil, Duree, Statut, Budget),
    afficher_top5.

collecter(Bac, Moy, Notes, Int, Vil, Duree, Statut, Budget) :-
    bacs(Bs),       choisir(bac, 'Quel est ton baccalauréat ?', Bs, Bac),
    nombre(moyenne, 'Ta moyenne générale au bac (sur 20) ?', 0, 20, Moy),
    matieres(Ms),
    nl, writeln('Tes notes par matière (sur 20) :'),
    findall(M-N,
            ( member(M-L, Ms),
              format(atom(T), "  ~w ?", [L]),
              nombre(note, T, 0, 20, N) ),
            Notes),
    interets(Is),   multi(interets, 'Quels domaines t''attirent ? (plusieurs numéros possibles)', Is, Int),
    villes(Vs),     multi(villes, 'Dans quelles villes pourrais-tu étudier ? (la première est ton premier choix)', Vs, Vil),
    nombre(duree, 'Durée maximale des études, en années après le bac (2 à 7) ?', 2, 7, D0),
    Duree is round(D0),
    statuts(Ss),    choisir(statut, 'Type d''établissement ?', Ss, Statut),
    (   est_public(Statut)
    ->  Budget = 0.0
    ;   nombre(budget, 'Budget annuel maximal en DH (0 si aucun) ?', 0, 1000000, Budget)
    ).

est_public(Statut) :- Statut == 'public'.

% Cycle assert/retract : on mémorise le profil et les résultats
traiter(Bac, Moy, Notes, Int, Vil, Duree, Statut, Budget) :-
    nettoyer,
    assertz(reponse(bac, Bac)),       assertz(reponse(moyenne, Moy)),
    assertz(reponse(notes, Notes)),   assertz(reponse(interets, Int)),
    assertz(reponse(villes, Vil)),    assertz(reponse(duree, Duree)),
    assertz(reponse(statut, Statut)), assertz(reponse(budget, Budget)),
    enregistrer_profil(Bac, Moy, Notes, Int, Vil, Duree, Statut, Budget),
    orienter_eleve(Bac, Moy, Notes, Int, Vil, Duree, Statut, Budget, Res),
    memoriser(Res).

nettoyer :-
    retractall(reponse(_, _)), retractall(stats(_, _)), retractall(reco(_, _, _)),
    retractall(trace_regle(_, _)), retractall(trace_raison(_, _)),
    retractall(trace_risque(_, _)), retractall(trace_ecartee(_, _)),
    effacer_profil.

% Mémorisation des règles déclenchées (base des réponses "Pourquoi ?" / "Comment ?")
memoriser(Res) :-
    get_dict(top5, Res, Top5),
    get_dict(nb_admissibles, Res, NbAdm),
    get_dict(nb_total_formations, Res, NbTot),
    assertz(stats(NbAdm, NbTot)),
    forall(nth1(R, Top5, F),
           ( get_dict(id, F, ID),
             assertz(reco(R, ID, F)),
             get_dict(regles_appliquees, F, Rg), forall(member(X, Rg), assertz(trace_regle(ID, X))),
             get_dict(raisons, F, Rs),           forall(member(X, Rs), assertz(trace_raison(ID, X))),
             get_dict(risques, F, Rk),           forall(member(X, Rk), assertz(trace_risque(ID, X))) )),
    get_dict(formations_ecartees, Res, Ec),
    forall(member(E, Ec),
           ( get_dict(id, E, I), get_dict(motif, E, M), assertz(trace_ecartee(I, M)) )).

/* --------------------------------------------------------------------------
   Affichage
   -------------------------------------------------------------------------- */
etiquette(ambitieux, 'Ambitieux (à tenter)').
etiquette(realiste,  'Réaliste').
etiquette(sur,       'Sûr').

afficher_top5 :-
    (   stats(Adm, Tot)
    ->  nl, format("~w formation(s) possible(s) sur ~w. Les mieux adaptées :~n", [Adm, Tot]),
        (   reco(_, _, _)
        ->  forall(reco(R, _, F), afficher_carte(R, F))
        ;   writeln('Aucune formation ne correspond à ton profil. Essaie d''élargir tes critères.')
        )
    ;   writeln('Aucun résultat en mémoire.')
    ).

afficher_carte(R, F) :-
    get_dict(nom, F, Nom), get_dict(ville, F, V), get_dict(score, F, S),
    get_dict(categorie, F, C), get_dict(explication_naturelle, F, E),
    etiquette(C, L),
    format("~n~d. ~w~n   ~w · score ~w/100 · ~w~n   ~w~n", [R, Nom, V, S, L, E]).

aide :-
    writeln('Commandes :'),
    writeln('  pourquoi N        pourquoi la formation N est recommandée'),
    writeln('  comment N         comment le système y est arrivé (règles déclenchées)'),
    writeln('  risques N         points de vigilance'),
    writeln('  alternatives N    formations de repli'),
    writeln('  ecartees          formations éliminées, puis pourquoi_pas ID pour un motif'),
    writeln('  top5 | profil | recommencer | quitter').

/* --------------------------------------------------------------------------
   Menu : questions "Pourquoi ?" et "Comment ?"
   -------------------------------------------------------------------------- */
menu :-
    nl, writeln('Tape "aide" pour voir les commandes.'),
    repeat,
      lire('bawsala> ', menu, Ligne),
      split_string(Ligne, " ", "", P0),
      exclude(==(""), P0, Parts),
      Parts = [_|_],
      maplist(vers_atome, Parts, [Cmd|Args]),
      once(commande(Cmd, Args, Suite)),
      Suite == stop,
    !.

vers_atome(S, A) :- atom_string(A, S).

commande(aide, _, continuer) :- !, aide.
commande(pourquoi, [N], continuer) :- !, avec_reco(N, cmd_pourquoi).
commande(comment, [N], continuer) :- !, avec_reco(N, cmd_comment).
commande(risques, [N], continuer) :- !, avec_reco(N, cmd_risques).
commande(alternatives, [N], continuer) :- !, avec_reco(N, cmd_alternatives).
commande(C, [], continuer) :-
    memberchk(C, [pourquoi, comment, risques, alternatives]), !,
    format("Précise le numéro, par exemple : ~w 1~n", [C]).
commande(pourquoi_pas, [Id], continuer) :- !, cmd_pourquoi_pas(Id).
commande(ecartees, _, continuer) :- !, cmd_ecartees.
commande(top5, _, continuer) :- !, afficher_top5.
commande(profil, _, continuer) :- !, afficher_profil.
commande(recommencer, _, continuer) :- !, session.
commande(quitter, _, stop) :- !, effacer_profil, writeln('À bientôt !').
commande(Autre, _, continuer) :-
    format("Commande inconnue : ~w (tape aide).~n", [Autre]).

avec_reco(N, Goal) :-
    (   atom_number(N, I), reco(I, ID, F)
    ->  call(Goal, I, ID, F)
    ;   writeln('Numéro invalide : choisis un numéro de la liste.')
    ).

cmd_pourquoi(_, ID, F) :-
    get_dict(nom, F, Nom), get_dict(explication_naturelle, F, E),
    nl, format("Pourquoi « ~w » ?~n  ~w~n", [Nom, E]),
    writeln('Raisons :'),
    forall(trace_raison(ID, R), format("  + ~w~n", [R])).

cmd_comment(_, ID, F) :-
    get_dict(nom, F, Nom), get_dict(seuil, F, Seuil), get_dict(score, F, Score),
    get_dict(categorie, F, Cat), get_dict(mode, F, Mode),
    reponse(moyenne, Moy),
    nl, format("Comment « ~w » a été déduite ?~n", [Nom]),
    writeln('1. Faits de départ : ton profil (commande "profil").'),
    writeln('2. Règles déclenchées, dans l''ordre :'),
    forall(trace_regle(ID, R), format("   - ~w~n", [R])),
    Marge is Moy - Seuil,
    format("3. Conclusion : score ~w/100. Marge moyenne - seuil = ~2f (~w, ~w).~n",
           [Score, Marge, Seuil, Mode]),
    etiquette(Cat, L),
    format("   Catégorie : ~w.~n", [L]),
    (   trace_risque(ID, _)
    ->  writeln('4. Règles de risque activées :'),
        forall(trace_risque(ID, Rk), format("   ! ~w~n", [Rk]))
    ;   true
    ).

cmd_risques(_, ID, F) :-
    get_dict(nom, F, Nom),
    nl, format("Risques pour « ~w » :~n", [Nom]),
    (   trace_risque(ID, _)
    ->  forall(trace_risque(ID, Rk), format("  ! ~w~n", [Rk]))
    ;   writeln('  Aucun risque majeur repéré.')
    ).

cmd_alternatives(_, _, F) :-
    get_dict(nom, F, Nom), get_dict(alternatives, F, Alts),
    nl, format("Si « ~w » ne marche pas :~n", [Nom]),
    (   Alts == []
    ->  writeln('  Cette formation est déjà une option de repli.')
    ;   forall(member(A, Alts), format("  > ~w~n", [A]))
    ).

cmd_ecartees :-
    nl,
    (   trace_ecartee(_, _)
    ->  writeln('Formations écartées (utilise pourquoi_pas ID) :'),
        forall(trace_ecartee(I, M), format("  [~w] ~w~n", [I, M]))
    ;   writeln('Aucune formation écartée.')
    ).

cmd_pourquoi_pas(Id) :-
    (   trace_ecartee(Id, M)
    ->  format("~w~n", [M])
    ;   format("Pas de formation écartée avec l'identifiant ~w (tape ecartees).~n", [Id])
    ).

afficher_profil :-
    nl, writeln('Ton profil :'),
    forall(reponse(K, V), format("  ~w : ~w~n", [K, V])).

/* --------------------------------------------------------------------------
   Démonstration sans saisie : ?- demo.
   -------------------------------------------------------------------------- */
demo :-
    traiter(sm, 16.8,
            [maths-17.5, physique-16.0, svt-14.0, francais-14.5, anglais-16.0, economie-10.0],
            [informatique, ingenierie], [marrakech, casablanca, rabat], 5, public, 0.0),
    afficher_top5,
    reco(1, ID, F),
    cmd_pourquoi(1, ID, F),
    cmd_comment(1, ID, F).

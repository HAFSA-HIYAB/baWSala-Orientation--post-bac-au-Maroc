:- encoding(utf8).
/* ==========================================================================
   PROJET : Système Expert d'Orientation Universitaire des Bacheliers au Maroc
   NOM DE CODE : BaWSala (بوصلة)
   MODULE : Serveur HTTP & API REST SWI-Prolog
   DATE : 2026-2027
   SWI-PROLOG : Version 9.x / 10.x compatible
   ========================================================================== */

:- module(serveur, [
    demarrer/0,
    demarrer_serveur/1,
    arreter_serveur/0,
    demarrer_prod/0
]).

:- use_module(library(http/thread_httpd)).
:- use_module(library(http/http_dispatch)).
:- use_module(library(http/http_json)).
:- use_module(library(http/http_cors)).
:- use_module(library(http/http_files)).
:- use_module(library(http/http_parameters)).

:- use_module(base_connaissances).
:- use_module(moteur_orientation).

% Activation globale de CORS pour faciliter l'intégration IHM
:- set_setting(http:cors, [*]).

/* --------------------------------------------------------------------------
   DÉCLARATION DES ROUTES HTTP
   -------------------------------------------------------------------------- */

% 1. Routes API REST
:- http_handler(root(api/status), api_status_handler, [methods([get, options])]).
:- http_handler(root(api/formations), api_formations_handler, [methods([get, options])]).
:- http_handler(root(api/orienter), api_orienter_handler, [methods([post, options])]).
:- http_handler(root(api/expliquer), api_expliquer_handler, [methods([get, post, options])]).

% 2. Fichiers Statiques (IHM Web)
:- dynamic dossier_web/1.
:- prolog_load_context(directory, D), directory_file_path(D, web, W), assertz(dossier_web(W)).
serve_web(Request) :-
    dossier_web(W),
    http_reply_from_files(W, [indexes(['index.html'])], Request).
:- http_handler(root(.), serve_web, [prefix]).

/* --------------------------------------------------------------------------
   GESTION DES REQUÊTES OPTIONS (CORS PRE-FLIGHT)
   -------------------------------------------------------------------------- */
gerer_cors(Request) :-
    http_cors:cors_enable(Request, [methods([get, post, options])]).

/* --------------------------------------------------------------------------
   HANDLERS API REST
   -------------------------------------------------------------------------- */

% --- GET /api/status ---
api_status_handler(Request) :-
    option(method(options), Request), !,
    gerer_cors(Request),
    format('Content-type: text/plain~n~n', []).
api_status_handler(Request) :-
    gerer_cors(Request),
    liste_formations(Liste),
    length(Liste, NbFormations),
    reply_json_dict(json{
        status: "actif",
        application: "BaWSala",
        version: "2.0.0 (SWI-Prolog Engine)",
        formations_chargees: NbFormations,
        moteur: "Logique d'ordre 1 & inference a base de regles"
    }).

% --- GET /api/formations ---
api_formations_handler(Request) :-
    option(method(options), Request), !,
    gerer_cors(Request),
    format('Content-type: text/plain~n~n', []).
api_formations_handler(Request) :-
    gerer_cors(Request),
    liste_formations(TousIDs),
    length(TousIDs, NbTot),
    findall(FDict, (
        member(ID, TousIDs),
        obtenir_formation(ID, FDict)
    ), Formations),
    reply_json_dict(json{
        succes: true,
        total: NbTot,
        formations: Formations
    }).

% --- POST /api/orienter ---
api_orienter_handler(Request) :-
    option(method(options), Request), !,
    gerer_cors(Request),
    format('Content-type: text/plain~n~n', []).
api_orienter_handler(Request) :-
    gerer_cors(Request),
    http_read_json_dict(Request, ProfilJson),

    % Extraction sécurisée des données du profil bachelier
    extraire_champ(ProfilJson, type_bac, sm, TypeBac),
    extraire_champ(ProfilJson, moyenne, 14.0, Moyenne),
    extraire_notes(ProfilJson, NotesMatieres),
    extraire_liste(ProfilJson, interets, [informatique], Interets),
    extraire_liste(ProfilJson, villes, [toutes], Villes),
    extraire_champ(ProfilJson, duree_max, 5, DureeMax),
    extraire_champ(ProfilJson, statut, indifferent, StatutPref),
    extraire_champ(ProfilJson, budget_max, 0, BudgetMax),

    % Exécution du moteur d'inférence
    orienter_eleve(TypeBac, Moyenne, NotesMatieres, Interets, Villes, DureeMax, StatutPref, BudgetMax, Resultats),

    % Nettoyage dynamique
    effacer_profil,

    reply_json_dict(json{
        succes: true,
        nb_total: Resultats.nb_total_formations,
        nb_admissibles: Resultats.nb_admissibles,
        nb_ecartees: Resultats.nb_ecartees,
        top5: Resultats.top5,
        tous_candidats: Resultats.tous_candidats,
        formations_ecartees: Resultats.formations_ecartees
    }).

% --- POST /api/expliquer (profil + id de la formation) ---
api_expliquer_handler(Request) :-
    option(method(options), Request), !,
    gerer_cors(Request),
    format('Content-type: text/plain~n~n', []).
api_expliquer_handler(Request) :-
    gerer_cors(Request),
    http_read_json_dict(Request, Body),
    extraire_champ(Body, id, ensa_kech, ID),
    profil_depuis_json(Body),
    (   pourquoi_recommande(ID, Expl), is_dict(Expl)
    ->  Rep = json{succes: true, id: ID, explication: Expl}
    ;   pourquoi_ecartee(ID, Motif)
    ->  Rep = json{succes: false, id: ID, motif_ecart: Motif}
    ),
    effacer_profil,
    reply_json_dict(Rep).

profil_depuis_json(J) :-
    extraire_champ(J, type_bac, sm, Bac),
    extraire_champ(J, moyenne, 14.0, Moy),
    extraire_notes(J, Notes),
    extraire_liste(J, interets, [informatique], Int),
    extraire_liste(J, villes, [toutes], Vil),
    extraire_champ(J, duree_max, 5, Dur),
    extraire_champ(J, statut, indifferent, St),
    extraire_champ(J, budget_max, 0, Bud),
    enregistrer_profil(Bac, Moy, Notes, Int, Vil, Dur, St, Bud).

/* --------------------------------------------------------------------------
   FONCTIONS AUXILIAIRES D'EXTRACTION JSON
   -------------------------------------------------------------------------- */

vers_atome(Val, Atom) :-
    (   string(Val) -> atom_string(Atom, Val)
    ;   atom(Val)   -> Atom = Val
    ;   Atom = Val
    ).

extraire_champ(Dict, Cle, Defaut, Valeur) :-
    (   get_dict(Cle, Dict, Val)
    ->  vers_atome(Val, Valeur)
    ;   Valeur = Defaut
    ).

extraire_liste(Dict, Cle, Defaut, Liste) :-
    (   get_dict(Cle, Dict, RawList), is_list(RawList)
    ->  findall(ElemAtom, (
            member(RawElem, RawList),
            vers_atome(RawElem, ElemAtom)
        ), Liste)
    ;   Liste = Defaut
    ).

extraire_notes(Dict, NotesPaires) :-
    (   get_dict(notes, Dict, NotesDict), is_dict(NotesDict)
    ->  dict_pairs(NotesDict, _, Paires),
        findall(MatiereAtom-NoteFloat, (
            member(MatRaw-NoteVal, Paires),
            vers_atome(MatRaw, MatiereAtom),
            NoteFloat is float(NoteVal)
        ), NotesPaires)
    ;   NotesPaires = [maths-14.0, physique-14.0, svt-14.0, francais-14.0, anglais-14.0]
    ).

/* --------------------------------------------------------------------------
   DÉMARRAGE ET ARRÊT DU SERVEUR
   -------------------------------------------------------------------------- */

:- dynamic port_serveur_actif/1.

demarrer :-
    demarrer_serveur(8080).

demarrer_serveur(Port) :-
    (   port_serveur_actif(AncienPort)
    ->  format('Le serveur est déjà en cours d''exécution sur le port ~w.~n', [AncienPort])
    ;   catch(
            (
                http_server(http_dispatch, [port(Port)]),
                assertz(port_serveur_actif(Port)),
                afficher_banniere(Port)
            ),
            error(socket_error(_, _), _),
            (
                NouveauPort is Port + 1,
                format('Port ~w occupé, tentative sur le port ~w...~n', [Port, NouveauPort]),
                demarrer_serveur(NouveauPort)
            )
        )
    ).

% Mode hébergement en ligne (Docker, Render, Railway...) : port donné par la variable PORT
demarrer_prod :-
    (   getenv('PORT', P0), atom_number(P0, Port) -> true ; Port = 8080 ),
    http_server(http_dispatch, [port(Port)]),
    format('BaWSala en ligne sur le port ~w~n', [Port]),
    thread_get_message(_).

arreter_serveur :-
    (   retract(port_serveur_actif(Port))
    ->  http_stop_server(Port, []),
        format('Serveur arrêté avec succès (port ~w).~n', [Port])
    ;   format('Aucun serveur actif n''a été trouvé.~n', [])
    ).

afficher_banniere(Port) :-
    format('~n====================================================================~n', []),
    format('  * BaWSala (بوصلة) - Système Expert d''Orientation Post-Bac *        ~n', []),
    format('====================================================================~n', []),
    format('  >> Serveur Web & API démarré avec succès !                        ~n', []),
    format('  >> Interface Utilisateur : http://localhost:~w/                   ~n', [Port]),
    format('  >> API Status           : http://localhost:~w/api/status           ~n', [Port]),
    format('  >> API Formations       : http://localhost:~w/api/formations       ~n', [Port]),
    format('  >> API Orientation      : POST http://localhost:~w/api/orienter    ~n', [Port]),
    format('====================================================================~n~n', []).

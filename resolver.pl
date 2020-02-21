% resolver.pl -- Prolog release-train resolver with constraint backtracking.
:- use_module(library(lists)).
:- use_module(library(pairs)).
:- dynamic release/3.
:- include('catalog.pl').

% --- versions and constraints ------------------------------------------------

version_tuple(Version, [Major, Minor, Patch]) :-
    atom(Version),
    atom_string(Version, VersionText),
    split_string(VersionText, '.', '', [SMajor, SMinor, SPatch]),
    number_string(Major, SMajor),
    number_string(Minor, SMinor),
    number_string(Patch, SPatch).

satisfies(_, any).
satisfies(Version, major(Major)) :-
    version_tuple(Version, [Maj | _]),
    Maj =:= Major.
satisfies(Version, min(Major, Minor)) :-
    version_tuple(Version, [Maj, Min | _]),
    ( Maj > Major -> true ; Maj =:= Major, Min >= Minor ).
satisfies(Version, exact(Wanted)) :-
    version_tuple(Version, Tuple),
    version_tuple(Wanted, Tuple).

satisfies_all(_, []).
satisfies_all(Version, [Constraint | Rest]) :-
    satisfies(Version, Constraint),
    satisfies_all(Version, Rest).

sort_versions(Versions, Sorted) :-
    findall(Key-Version, (member(Version, Versions), version_tuple(Version, Key)), Pairs),
    sort(0, @>=, Pairs, SortedPairs),
    pairs_values(SortedPairs, Sorted).

valid_version(Version) :-
    catch(version_tuple(Version, _), _, fail).

valid_constraint(any).
valid_constraint(major(Major)) :-
    integer(Major), Major >= 0.
valid_constraint(min(Major, Minor)) :-
    integer(Major), integer(Minor), Major >= 0, Minor >= 0.
valid_constraint(exact(Version)) :-
    valid_version(Version).

% --- input validation and demand accumulation --------------------------------

validate_roots(Roots) :-
    ( is_list(Roots) ->
        forall(member(Root, Roots),
               ( atom(Root) ->
                   true
               ; throw(error(resolver_input(non_atom_root(Root)), context(validate_roots/1, _)))
               ))
    ; throw(error(resolver_input(not_a_list), context(validate_roots/1, _)))
    ).

roots_to_reqs([], []).
roots_to_reqs([Package | Rest], [req(Package, any) | Reqs]) :-
    roots_to_reqs(Rest, Reqs).

add_demand(Package, Constraint, Demands0, Demands) :-
    ( selectchk(Package=Constraints, Demands0, Rest) ->
        ( memberchk(Constraint, Constraints) ->
            Demands = Demands0
        ; append(Constraints, [Constraint], Constraints1),
          Demands = [Package=Constraints1 | Rest]
        )
    ; Demands = [Package=[Constraint] | Demands0]
    ).

add_constraints([], Demands, Demands, []).
add_constraints([dep(Package, Constraint) | Rest], Demands0, Demands, [Package | Packages]) :-
    add_demand(Package, Constraint, Demands0, Demands1),
    add_constraints(Rest, Demands1, Demands, Packages).

init_demands([], []).
init_demands([req(Package, Constraint) | Rest], Demands) :-
    init_demands(Rest, Demands1),
    add_demand(Package, Constraint, Demands1, Demands).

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

% --- backtracking solver -----------------------------------------------------

assigned_ok([], _).
assigned_ok([dep(Package, Constraint) | Rest], Assigned) :-
    ( memberchk(Package=Version, Assigned) ->
        satisfies(Version, Constraint)
    ; true
    ),
    assigned_ok(Rest, Assigned).

solve([], Assigned, _, Assigned).
solve([Package | Rest], Assigned, Demands, Plan) :-
    ( memberchk(Package=_, Assigned) ->
        solve(Rest, Assigned, Demands, Plan)
    ; memberchk(Package=Constraints, Demands),
      findall(Version,
              ( release(Package, Version, _), satisfies_all(Version, Constraints) ),
              RawCandidates),
      sort_versions(RawCandidates, Candidates),
      member(Version, Candidates),
      release(Package, Version, Deps),
      add_constraints(Deps, Demands, Demands1, NewPackages),
      assigned_ok(Deps, Assigned),
      append(Rest, NewPackages, Queue1),
      solve(Queue1, [Package=Version | Assigned], Demands1, Plan)
    ).

resolve_plan(Roots, Plan) :-
    validate_roots(Roots),
    roots_to_reqs(Roots, Reqs),
    init_demands(Reqs, Demands0),
    solve(Roots, [], Demands0, Plan0),
    sort(Plan0, Plan).

% --- install ordering --------------------------------------------------------

all_in([], _).
all_in([Item | Rest], Set) :-
    memberchk(Item, Set),
    all_in(Rest, Set).

ready_pkg(Plan, Done, Package) :-
    member(Package=Version, Plan),
    release(Package, Version, Deps),
    findall(Dep, (member(dep(Dep, _), Deps), member(Dep=_, Plan)), Deps0),
    sort(Deps0, Deps),
    all_in(Deps, Done).

topo_step([], _, RevOrder, RevOrder) :- !.
topo_step(Remaining, Plan, Done, RevOrder) :-
    findall(Package, (member(Package, Remaining), ready_pkg(Plan, Done, Package)), Ready0),
    sort(Ready0, Ready),
    ( Ready == [] ->
        throw(error(resolver_cycle(Remaining), context(install_order/2, _)))
    ; Ready = [Pick | _],
      select(Pick, Remaining, Rest),
      topo_step(Rest, Plan, [Pick | Done], [Pick | RevOrder])
    ).

plan_complete(Plan) :-
    forall(member(Package=Version, Plan),
           ( release(Package, Version, Deps),
             forall(member(dep(Dep, _), Deps), member(Dep=_, Plan))
           )).

check_plan_complete(Plan) :-
    ( plan_complete(Plan) ->
        true
    ; findall(Package-Dep,
              ( member(Package=Version, Plan),
                release(Package, Version, Deps),
                member(dep(Dep, _), Deps),
                \+ member(Dep=_, Plan)
              ),
              Missing),
      throw(error(resolver_incomplete_plan(Missing), context(install_order/2, _)))
    ).

install_order(Plan, Order) :-
    check_plan_complete(Plan),
    findall(Package, member(Package=_, Plan), Packages),
    topo_step(Packages, Plan, [], RevOrder),
    reverse(RevOrder, Order).

resolve_bundle(Roots, Plan, Order) :-
    resolve_plan(Roots, Plan),
    install_order(Plan, Order).

print_resolution(Plan, Order) :-
    length(Plan, Count),
    format("Resolved ~w packages.~n", [Count]),
    forall(member(Package=Version, Plan), format("  ~w ~w~n", [Package, Version])),
    ( Order == [] ->
        format("Install order: (empty)~n", [])
    ; atomic_list_concat(Order, ' -> ', Chain),
      format("Install order: ~w~n", [Chain])
    ).

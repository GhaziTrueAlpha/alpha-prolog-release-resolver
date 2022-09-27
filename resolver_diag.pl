% resolver_diag.pl -- explain why a release train cannot be resolved.

finding_kind(Package, Kind) :-
    ( release(Package, _, _) -> Kind = constraint_conflict ; Kind = missing_package ).

assigned_clash([dep(Package, Constraint) | _], Demands, Assigned, Package, Constraints) :-
    memberchk(Package=Version, Assigned),
    \+ satisfies(Version, Constraint),
    memberchk(Package=Constraints, Demands), !.
assigned_clash([_ | Rest], Demands, Assigned, Package, Constraints) :-
    assigned_clash(Rest, Demands, Assigned, Package, Constraints).

% Enumerate dead-end branches instead of stopping at the first failure.
diagnose_search([], _, _, _, _) :- fail.
diagnose_search([Package | Rest], Assigned, Demands, DeadPackage, DeadConstraints) :-
    ( memberchk(Package=_, Assigned) ->
        diagnose_search(Rest, Assigned, Demands, DeadPackage, DeadConstraints)
    ; memberchk(Package=Constraints, Demands),
      findall(Version,
              ( release(Package, Version, _), satisfies_all(Version, Constraints) ),
              RawCandidates),
      sort_versions(RawCandidates, Candidates),
      ( Candidates == [] ->
          DeadPackage = Package, DeadConstraints = Constraints
      ; member(Version, Candidates),
        release(Package, Version, Deps),
        add_constraints(Deps, Demands, Demands1, NewPackages),
        ( assigned_clash(Deps, Demands1, Assigned, ClashPackage, ClashConstraints) ->
            DeadPackage = ClashPackage, DeadConstraints = ClashConstraints
        ; append(Rest, NewPackages, Queue1),
          diagnose_search(Queue1, [Package=Version | Assigned], Demands1,
                          DeadPackage, DeadConstraints)
        )
      )
    ).

diagnose_roots(Roots, Findings) :-
    validate_roots(Roots),
    roots_to_reqs(Roots, Reqs),
    init_demands(Reqs, Demands0),
    findall(dead_end(Package, Sorted),
            ( diagnose_search(Roots, [], Demands0, Package, Constraints),
              sort(Constraints, Sorted)
            ),
            Raw),
    sort(Raw, Unique),
    findall(finding(Package, Kind, Constraints),
            ( member(dead_end(Package, Constraints), Unique),
              finding_kind(Package, Kind)
            ),
            Findings0),
    sort(Findings0, Findings).

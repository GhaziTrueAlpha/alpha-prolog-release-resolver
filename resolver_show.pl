% resolver_show.pl -- printable plans and failure explanations.

constraint_text(any, "*").
constraint_text(major(Major), Text) :-
    format(atom(Text), "~w.x", [Major]).
constraint_text(min(Major, Minor), Text) :-
    format(atom(Text), ">=~w.~w", [Major, Minor]).
constraint_text(exact(Version), Text) :-
    format(atom(Text), "=~w", [Version]).

print_constraints(Constraints, Text) :-
    maplist(constraint_text, Constraints, Parts),
    atomic_list_concat(Parts, ', ', Text).

print_finding(finding(Package, missing_package, _)) :- !,
    format("Missing package: ~w has no releases in the catalog.~n", [Package]).
print_finding(finding(Package, constraint_conflict, Constraints)) :-
    print_constraints(Constraints, Text),
    format("Constraint conflict on ~w: ~w~n", [Package, Text]).

print_findings(Findings) :-
    ( Findings == [] ->
        format("No plan found and no local dead-end could be isolated.~n", [])
    ; forall(member(Finding, Findings), print_finding(Finding))
    ).

show(Roots) :-
    catch(show_checked(Roots),
          error(Formal, Context),
          format("Resolver error: ~q (~q)~n", [Formal, Context])).

show_checked(Roots) :-
    ( resolve_bundle(Roots, Plan, Order) ->
        print_resolution(Plan, Order)
    ; diagnose_roots(Roots, Findings),
      print_findings(Findings)
    ).

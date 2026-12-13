:- prolog_load_context(directory, Dir),
   atomic_list_concat([Dir, '..', 'resolver.pl'], '/', ResolverPath),
   atomic_list_concat([Dir, '..', 'resolver_diag.pl'], '/', DiagPath),
   atomic_list_concat([Dir, '..', 'resolver_show.pl'], '/', ShowPath),
   atomic_list_concat([Dir, '..', 'resolver_catalog_check.pl'], '/', CheckPath),
   consult(ResolverPath), consult(DiagPath), consult(ShowPath), consult(CheckPath).

:- use_module(library(plunit)).

:- begin_tests(resolver).

test(latest_plan_selected, [true(memberchk(app='3.2.0', Plan)),
                            true(memberchk(http='2.4.0', Plan)),
                            true(memberchk(json='1.6.0', Plan))]) :-
    resolve_bundle([app], Plan, _).

test(transitive_dependencies_included, [true(memberchk(crypto='2.2.0', Plan)),
                                        true(memberchk(metrics='0.9.0', Plan)),
                                        true(memberchk(tls='1.4.0', Plan))]) :-
    resolve_bundle([app], Plan, _).

test(latest_install_order, [true(Order == [crypto, json, auth, metrics, tls, http, app])]) :-
    resolve_bundle([app], _, Order).

test(unknown_package_fails, [fail]) :-
    resolve_bundle([does_not_exist], _, _).

test(semver_sorting, [true(Sorted == ['1.10.0', '1.9.0', '1.2.0'])]) :-
    sort_versions(['1.9.0', '1.2.0', '1.10.0'], Sorted).

test(exact_pin_preferred_for_export_tool, [true(memberchk(json='1.4.0', Plan)),
                                           true(memberchk(http='2.4.0', Plan))]) :-
    resolve_bundle([export_tool], Plan, _).

test(conflict_fails, [fail]) :-
    resolve_bundle([app, reporting], _, _).

test(conflict_findings, [true(memberchk(exact('1.2.0'), Constraints))]) :-
    diagnose_roots([app, reporting], Findings),
    member(finding(json, constraint_conflict, Constraints), Findings),
    memberchk(exact('1.2.0'), Constraints).

test(cycle_detected, [cleanup((retractall(release(cyc_a, _, _)),
                               retractall(release(cyc_b, _, _))))]) :-
    assertz(release(cyc_a, '1.0.0', [dep(cyc_b, any)])),
    assertz(release(cyc_b, '1.0.0', [dep(cyc_a, any)])),
    catch(resolve_bundle([cyc_a], _, _), error(resolver_cycle(Cycle), _), true),
    sort(Cycle, Sorted),
    Sorted == [cyc_a, cyc_b].

test(missing_package_reported, [cleanup(retractall(release(broken_app, _, _)))]) :-
    assertz(release(broken_app, '1.0.0', [dep(ghost, any)])),
    \+ resolve_bundle([broken_app], _, _),
    diagnose_roots([broken_app], Findings),
    memberchk(finding(ghost, missing_package, _), Findings).

test(duplicate_roots_are_idempotent) :-
    resolve_bundle([app, app], Plan1, Order1),
    resolve_bundle([app], Plan2, Order2),
    Plan1 == Plan2, Order1 == Order2.

test(empty_roots_give_empty_plan, [true(Plan == []), true(Order == [])]) :-
    resolve_bundle([], Plan, Order).

test(reporting_alone_uses_exact_json, [true(memberchk(json='1.2.0', Plan)),
                                       true(Order == [json, metrics, reporting])]) :-
    resolve_bundle([reporting], Plan, Order).

test(catalog_clean, [true(Issues == [])]) :-
    catalog_issues(Issues).

test(catalog_validator_catches_problems, [cleanup(retractall(release(bad_pkg, _, _)))]) :-
    assertz(release(bad_pkg, '1.2', [dep(ghost, major(1))])),
    catalog_issues(Issues),
    memberchk(issue(bad_pkg, '1.2', invalid_version), Issues),
    memberchk(issue(bad_pkg, '1.2', missing_dependency(ghost)), Issues).

test(rejects_non_atom_root) :-
    catch((resolve_bundle([42], _, _), fail), error(resolver_input(non_atom_root(42)), _), true).

test(incomplete_plan_rejected, [cleanup(retractall(release(orphan_parent, _, _)))]) :-
    assertz(release(orphan_parent, '1.0.0', [dep(ghost, any)])),
    catch(install_order([orphan_parent='1.0.0'], _),
          error(resolver_incomplete_plan(Missing), _), true),
    Missing == [orphan_parent-ghost].

:- end_tests(resolver).

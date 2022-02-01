:- prolog_load_context(directory, Dir),
   atomic_list_concat([Dir, '..', 'resolver.pl'], '/', ResolverPath),
   consult(ResolverPath).

:- use_module(library(plunit)).

:- begin_tests(resolver_basics).

test(latest_plan_selected, [true(memberchk(app='3.2.0', Plan)),
                            true(memberchk(http='2.4.0', Plan)),
                            true(memberchk(json='1.6.0', Plan))]) :-
    resolve_bundle([app], Plan, _).

test(transitive_dependencies_included, [true(memberchk(crypto='2.2.0', Plan)),
                                        true(memberchk(metrics='0.9.0', Plan)),
                                        true(memberchk(tls='1.4.0', Plan))]) :-
    resolve_bundle([app], Plan, _).

test(unknown_package_fails, [fail]) :-
    resolve_bundle([does_not_exist], _, _).

test(semver_sorting, [true(Sorted == ['1.10.0', '1.9.0', '1.2.0'])]) :-
    sort_versions(['1.9.0', '1.2.0', '1.10.0'], Sorted).

:- end_tests(resolver_basics).

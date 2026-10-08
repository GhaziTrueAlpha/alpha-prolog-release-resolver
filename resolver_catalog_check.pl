% resolver_catalog_check.pl -- static checks for release/3 facts.

catalog_issues(Issues) :-
    findall(issue(Package, Version, invalid_version),
            ( release(Package, Version, _), \+ valid_version(Version) ),
            BadVersions),
    findall(issue(Package, Version, invalid_constraint(Constraint)),
            ( release(Package, Version, Deps),
              member(dep(_, Constraint), Deps),
              \+ valid_constraint(Constraint)
            ),
            BadConstraints),
    findall(issue(Package, Version, missing_dependency(Dep)),
            ( release(Package, Version, Deps),
              member(dep(Dep, _), Deps),
              \+ (release(Dep, _, _))
            ),
            MissingDeps),
    append(BadVersions, BadConstraints, Part1),
    append(Part1, MissingDeps, Issues).

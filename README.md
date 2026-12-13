# Prolog Release Train Resolver

Platform teams waste hours untangling transitive version conflicts when cutting a release train. This SWI-Prolog resolver picks the newest mutually compatible package set, emits a dependency-safe install order, and explains dead-end constraints when no plan exists.

**Stack:** Prolog  
**Edition:** Public  
**Maintainer:** Alpha Insiders

## Features
- Latest-first backtracking solver for major, minimum and exact version pins
- Topological install order with explicit cycle detection
- Dead-end diagnosis naming conflicting constraints or missing packages
- Catalog integrity audit and PLUnit regression suite

## Quick start
```bash
Run swipl -q -s resolver.pl -s resolver_diag.pl -s resolver_show.pl -g "show([app])" -t halt from the project root to resolve the sample train, or pass [app,reporting] to see the conflict report. Run swipl -q -s tests/test_resolver.pl -g run_tests -t halt for tests.
```

## Project layout
- `CHANGELOG.md`
- `LICENSE`
- `README.md`
- `VERSION`
- `catalog.pl`
- `docs/DEVLOG.md`
- `resolver.pl`
- `resolver_catalog_check.pl`
- `resolver_diag.pl`
- `resolver_show.pl`
- `tests/test_resolver.pl`

## Versioning
This repository follows a versioned commit timeline: each commit in the history records a concrete milestone, starting from 0.1.0 up to v1.0.0. See `CHANGELOG.md` for the full release timeline.

## License
MIT © 2026 Alpha Insiders

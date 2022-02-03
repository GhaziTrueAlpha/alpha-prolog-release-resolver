# Prolog Release Train Resolver

> Platform teams waste hours untangling transitive version conflicts when cutting a release train. This SWI-Prolog resolver picks the newest mutually compatible package set, emits a dependency-safe install order, and explains dead-end constraints when no plan exists.

**Stack:** Prolog

**Status:** v0.7.0 development checkpoint (2022-02-03)

## Recent checkpoints
- v0.2.0 (2020-01-27): document Add semantic version parsing, constraint satisfaction and demand bookkeeping implementation notes...
- v0.3.0 (2020-02-21): Add semantic version parsing, constraint satisfaction and demand bookkeeping
- v0.4.0 (2020-02-24): document Add backtracking constraint solver and latest-first plan selection implementation notes in DEVLOG
- v0.5.0 (2020-08-27): Add backtracking constraint solver and latest-first plan selection
- v0.6.0 (2022-02-01): Add first resolver tests for latest plan and version ordering
- v0.7.0 (2022-02-03): record Add topological install order with cycle detection implementation notes in DEVLOG

## Next milestone
- v0.9.0: Add topological install order with cycle detection

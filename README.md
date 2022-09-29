# Prolog Release Train Resolver

> Platform teams waste hours untangling transitive version conflicts when cutting a release train. This SWI-Prolog resolver picks the newest mutually compatible package set, emits a dependency-safe install order, and explains dead-end constraints when no plan exists.

**Stack:** Prolog

**Status:** v0.14.0 development checkpoint (2022-09-29)

## Recent checkpoints
- v0.9.0 (2022-06-21): Add topological install order with cycle detection
- v0.10.0 (2022-06-24): prepare Add reporting and export_tool fixtures for conflict and exact-pin scenarios implementation notes...
- v0.11.0 (2022-06-30): summarize Add reporting and export_tool fixtures for conflict and exact-pin scenarios implementation notes...
- v0.12.0 (2022-07-08): Add reporting and export_tool fixtures for conflict and exact-pin scenarios
- v0.13.0 (2022-09-27): Add dead-end search that isolates constraint conflicts and missing packages
- v0.14.0 (2022-09-29): tighten Add human-readable resolution and conflict report printer implementation notes in DEVLOG

## Next milestone
- v0.15.0: Add human-readable resolution and conflict report printer

# Source import and layout

The complete original snapshots were imported in commit `5bdec8c18d50be37dfefe7a310ba92c1a4e1cf18` (0.3.1). Version 0.3.2 moves the OpenMW engine to the repository root while keeping Android at `platform/android/upstream`. Original metadata that would conflict with the mobile project is under `upstream-meta/openmw/`. The one-time migration script and workflow are archived, not active. No upstream commit history was merged. See THIRD_PARTY.md and AUTHORS.md.

Run `python3 scripts/verify_sources.py --baseline` to compare each original tracked file and mode with the imported snapshot. Future intentional upstream-source edits will be reported as differences. Normal validation checks the current source layout.

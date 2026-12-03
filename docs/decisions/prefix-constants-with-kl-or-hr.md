# 📋 Prefix new constants with KL_ or HR_

## 📌 Status

**Accepted**: 2026-11-28

## 🤔 Context

- OpenSCAD has one global namespace. Libraries from this repo get included into other people's models next to BOSL2 and other libraries.
- Unprefixed names like `BB_HEIGHT` or `TOLERANCE` collide easily outside this repo.

## 🔧 Decision

- Every new constant carries an owner prefix:
  - `HR_` for HomeRacker-specific values (core system, rack parts).
  - `KL_` for libraries generic to KellerLab (e.g. `essentials`, `gridfinity`), followed by the library name: `KL_GRIDFINITY_MAGNET_HOLE_SPACING`.
- Existing unprefixed constants keep working. A refactoring that renames one keeps the old name as an alias with a deprecation comment that names the replacement and announces removal in the next major version.
- Rejected: renaming everything at once, it breaks every downstream model in one go.

## 📊 Consequences

- Names are longer, collisions outside the repo become unlikely.
- Old and new naming coexist until the next major version drops the aliases.
- Reviewers check new constants for a prefix.

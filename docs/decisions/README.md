# 📋 Decision Records

Lightweight records capturing the **why** behind architecture, tooling, and workflow decisions.

## Active Decisions

| Decision | Date | Summary |
|---|---|---|
| [protect-crates-with-snap-on-tpu-bumpers](protect-crates-with-snap-on-tpu-bumpers.md) | 2026-12-31 | A loose TPU bumper snaps over the bottom rim of the lowest crate, it grips by 0.2mm on each side and is printed larger by the shrinkage |
| [hold-crate-labels-in-slits](hold-crate-labels-in-slits.md) | 2026-12-31 | Crate label plates stand in a slit of the rib below, held by a springy loop that clicks in, no magnets; foot and height are the same on every plate |
| [build-gridfinity-grid-into-crate-bottom](build-gridfinity-grid-into-crate-bottom.md) | 2026-12-31 | Gridfinity crates have the grid built into a 3.8mm bottom that also holds the magnets, so it stiffens the crate and costs no inner height |
| [install-fonts-with-scadm](install-fonts-with-scadm.md) | 2026-12-29 | Models name their fonts, `scadm install` downloads them pinned from GitHub into `bin/openscad/fonts/`; no font files in the repos |
| [join-crates-with-tpu-latches-and-splice-bars](join-crates-with-tpu-latches-and-splice-bars.md) | 2026-12-29 | TPU 95A latches are consumables for transport; joints that stay closed get a rigid splice bar with a lock pin, because stretched TPU loses tension |
| [show-readme-examples-as-checked-scene-files](show-readme-examples-as-checked-scene-files.md) | 2026-12-09 | README pictures of a model in use are scene files under `examples/` with their snippet and render; the `check-examples` pre-commit hook keeps snippet and scene equal, `test-models.sh` renders every scene |
| [fast-library-internals-behind-attachable-interfaces](fast-library-internals-behind-attachable-interfaces.md) | 2026-11-29 | Shared library modules keep attachable interfaces with fast internals; `kl_rounded_stack` hulls stacked rounded rectangles and backs `kl_cuboid` and the gridfinity profiles; extreme model cases stay below 15s |
| [hold-detachable-bin-labels-on-pins](hold-detachable-bin-labels-on-pins.md) | 2026-11-29 | Detachable bin labels on vertical pins, held by label supports or back top magnet islands; top magnets 0.8mm below the wall top, back only by default |
| [prefix-constants-with-kl-or-hr](prefix-constants-with-kl-or-hr.md) | 2026-11-28 | New constants carry `HR_` (HomeRacker-specific) or `KL_` (generic KellerLab library) prefixes; renamed constants keep a deprecated alias until the next major version |
| [space-rackmount-adapter-holes-per-eia-310](space-rackmount-adapter-holes-per-eia-310.md) | 2026-11-22 | Rackmount adapter holes sit 0.344" in from the panel edge (EIA-310 465.1 mm spacing on 19"), and every width scales the 19" geometry; 23" Western Electric and ETSI aren't supported |
| [print-optimized-kl-cuboid](print-optimized-kl-cuboid.md) | 2026-11-21 | `kl_cuboid` in essentials is the preferred cuboid: roundings on the edges along one axis, chamfers on the faces across it, the axis follows from the edges, a chamfer covers every side joined by roundings |
| [refresh-lock-files-weekly](refresh-lock-files-weekly.md) | 2026-11-21 | Renovate regenerates the lock files every Saturday, so fixed transitive versions land within the five-day cooldown; weekly updates run on Saturday only |
| [print-bed-fit-library](print-bed-fit-library.md) | 2026-11-21 | Generic `print_bed.scad` in essentials returns the longest part per bed width, diagonal included; printer presets from OrcaSlicer profiles |
| [rebase-renovate-branches-only-on-conflict](rebase-renovate-branches-only-on-conflict.md) | 2026-10-31 | Renovate rebases only on conflict and `main` no longer requires up to date branches, so the scadfmt agent's commit survives merges to `main` |
| [gate-coverage-and-surviving-mutants-in-changed-functions](gate-coverage-and-surviving-mutants-in-changed-functions.md) | 2026-09-29 | `scadm` unit tests gate on 90% branch coverage; a mutant surviving in a function the PR changed fails it; weekly full run to Discord |
| [agent-adapts-scadfmt-to-openscad-nightly](agent-adapts-scadfmt-to-openscad-nightly.md) | 2026-09-28 | On the weekly OpenSCAD nightly PR, a Claude agent adapts scadfmt when the grammar changed; the workflow tests and pushes, a person approves |
| [build-own-openscad-formatter-scadfmt](build-own-openscad-formatter-scadfmt.md) | 2026-09-27 | Own token-based formatter `scadfmt` in `cmd/scadfmt`: keeps line breaks, never changes tokens; linting later on `openscad-parser` |
| [gate-prs-with-a-single-check-results-job](gate-prs-with-a-single-check-results-job.md) | 2026-09-27 | One `ci.yml` PR pipeline; `check-results` (plus `validate-title`) are the required checks, so path-filtered jobs are required when they run |
| [e2e-test-site-and-configurator-with-playwright](e2e-test-site-and-configurator-with-playwright.md) | 2026-09-27 | Playwright E2E suite runs against the built site in `web.yml`; control and page inventories fail CI when a feature ships without a test |
| [return-bracket-to-open-source-catalog](return-bracket-to-open-source-catalog.md) | 2026-09-20 | Bracket comes back into this repo as an open-source part, flexmount retired in its favor |
| [x-hole-supports-by-default](x-hole-supports-by-default.md) | 2026-09-13 | Supports carry lock pin holes on both axes, so panels have a hole to pin to on every edge |
| [astro-site-replaces-jekyll](astro-site-replaces-jekyll.md) | 2026-09-02 | homeracker.org is an Astro site rendering the repo READMEs in place; Jekyll removed |
| [web-configurator-on-github-pages](web-configurator-on-github-pages.md) | 2026-09-02 | Rack configurator + parts list as a Vite app at `/configurator/`, deployed via Pages Actions |
| [rackpanel-usable-frame-helpers](rackpanel-usable-frame-helpers.md) | 2026-06-19 | Expose usable-frame helpers + child passthrough on `rackpanel` |
| [stiffen-rack-panels-with-truss-grid](stiffen-rack-panels-with-truss-grid.md) | 2026-06-19 | Optional back-side truss stiffener via generic `truss_grid` |
| [unify-export-png-into-scadm](unify-export-png-into-scadm.md) | 2026-06-18 | Replace duplicate shell scripts with `scadm export-png` |
| [keystone-snap-fit-socket-and-labels](keystone-snap-fit-socket-and-labels.md) | 2026-06-18 | Measured keystone cutter + original label system + native/bosl2 backend toggle |
| [image-hosting-assets-repo](image-hosting-assets-repo.md) | 2026-04-13 | Host manually-created images in `kellerlabs/assets` repo |

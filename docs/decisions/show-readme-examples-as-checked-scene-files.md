# 📋 Show README examples as checked scene files

## 📌 Status

**Accepted**: 2026-12-09

## 🤔 Context

- Model READMEs showed usage as one long code block and pictures in a separate 📸 Catalog table, built from parts files with `-D` overrides. Readers had to match snippets to pictures themselves, and nothing kept the code in the README working.
- Pictures belong next to the text that explains them, and every snippet should be code that renders the picture beside it ([#635](https://github.com/kellerlabs/homeracker/issues/635)).

## 🔧 Decision

- Each picture of a model in use is a scene file `models/<name>/examples/<scene>.scad`, rendered by `scadm export-png` to `examples/renders/<scene>.png`.
- The README shows a sentence, a `<!-- example: examples/<scene>.scad -->` marker, the scene body as a code block and the render. The body is the scene file without its header comment, includes and quality settings (`$fn`, `$fs`, `$fa`); the README states the includes once.
- [`cmd/test/check_examples.py`](../../cmd/test/check_examples.py) runs as the `check-examples` pre-commit hook: a snippet must equal its scene body, and every scene needs a marker and a shown render.
- [`cmd/test/test-models.sh`](../../cmd/test/test-models.sh) renders every scene, so a broken example fails CI.
- A `hero` scene sits under the README title and on the model's card in [`models/README.md`](../../models/README.md) and the site catalog. Parts keep their default render in `parts/renders/`, shown with their description.
- Scenes that need their own camera or color scheme list the command in the README 📸 Renders section.

Alternatives rejected:

| Alternative | Reason |
|---|---|
| Scenes under `parts/` or `test/` | `parts/` holds printable Customizer files, `test/` holds checks nobody reads as docs |
| Generate the README snippets from the scene files | Needs a generator run before every commit; a check is simpler and leaves the README hand-written |
| Check in CI only | Drift shows up after the push; the pre-commit hook catches it while editing |
| Keep `-D` variant renders of parts files | The command lives apart from the snippet, so the picture and the code drift |

## 📊 Consequences

- Every README snippet renders, and its picture comes from exactly that code.
- More files per model: one scene and one PNG per example.
- Per-scene camera and color scheme can't live in the scene (`--camera` overrides `$vpr`), so those commands stay in the README.
- Models without `examples/` keep their 📸 Catalog until they move over.

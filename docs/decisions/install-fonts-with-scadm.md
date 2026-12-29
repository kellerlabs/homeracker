# 📋 Install fonts with scadm

## 📌 Status

**Accepted**: 2026-12-29

## 🤔 Context

- Labels use the typefaces of the [style guide](../styleguide.md#-type), Orbitron Black and Source Code Pro Medium. OpenSCAD ships only Liberation.
- OpenSCAD replaces a font it can't find without a warning, so a missing font ends up in the print.
- Several repos need the same fonts.

## 🔧 Decision

- `scadm.json` gets a `fonts` list: GitHub repository, pinned version, path of the font file and of its license.
- `scadm install` downloads each into `bin/openscad/fonts/<name>/`. OpenSCAD on Windows searches that folder itself. On Linux, `scadm render`, `scadm export-png` and [`openscad-wrapper.sh`](../../cmd/linux/openscad-wrapper.sh) set `OPENSCAD_FONT_PATH`.
- Models only name the font: `text(font = "Orbitron:style=Black")`.
- Rejected: font files in the repo, loaded with `use <font.ttf>`. Every repo would carry copies plus their licenses, and `scadm flatten` can't inline a font file.
- Rejected: a system-wide installation. It needs a manual step on every machine and in CI.

## 📊 Consequences

- One `scadm install` gives every machine and CI the same font versions, and [Renovate](../../renovate-dependencies.json) updates them.
- Flattened models contain no reference to a font file, so the platform they are uploaded to has to offer the font.
- Without `scadm`, users install the fonts themselves.
- Every repo lists the fonts it uses, also those of its dependencies.

## 📚 References

- [scadm configuration](../../cmd/scadm/README.md#configuration)
- [Orbitron](https://github.com/theleagueof/orbitron) and [Source Code Pro](https://github.com/adobe-fonts/source-code-pro), both under the SIL Open Font License 1.1 (checked 2026-12-29)
- [OpenSCAD text and fonts](https://en.wikibooks.org/wiki/OpenSCAD_User_Manual/Text)

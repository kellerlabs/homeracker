#!/usr/bin/env python3
"""Check that model README examples match their scene files under models/*/examples/.

Each ``<!-- example: examples/<name>.scad -->`` marker in a model README must be followed by a code block
equal to that scene file's body. Every scene file needs a marker and a render at ``examples/renders/<name>.png``
that the README shows.
"""

import re
import sys
from pathlib import Path

_MARKER_RE = re.compile(r"<!--\s*example:\s*(\S+\.scad)\s*-->\s*\n\s*```[a-z]*\n(.*?)\n\s*```", re.DOTALL)
_FENCE_RE = re.compile(r"^\s*```.*?^\s*```", re.DOTALL | re.MULTILINE)
_IMAGE_RE = re.compile(r"!\[[^\]]*\]\(\s*(?:\./)?([^)\s]+)")
_HEADER_LINE_RE = re.compile(r"^\s*(//.*|(include|use)\s*<[^>]*>;?|\$f[nsa]\s*=.*;)?\s*$")


def scene_body(source: str) -> str:
    """Strip a scene file's header: leading comments, includes, ``$fn``/``$fs``/``$fa`` settings and blank lines.

    Args:
        source: Full text of the scene file.

    Returns:
        The remaining body, without trailing whitespace.
    """
    lines = source.splitlines()
    start = 0
    while start < len(lines) and _HEADER_LINE_RE.match(lines[start]):
        start += 1
    return "\n".join(lines[start:]).rstrip()


def check_model(model_dir: Path) -> list[str]:
    """Check one model folder's README against its examples.

    Args:
        model_dir: The ``models/<name>`` folder.

    Returns:
        One message per problem found, empty when everything matches.
    """
    scenes = sorted((model_dir / "examples").glob("*.scad"))
    readme_path = model_dir / "README.md"
    if not readme_path.is_file():
        return [f"{model_dir}: has examples but no README.md"] if scenes else []

    readme = readme_path.read_text(encoding="utf-8")
    shown = set(_IMAGE_RE.findall(_FENCE_RE.sub("", readme)))
    errors = []
    referenced = set()
    for match in _MARKER_RE.finditer(readme):
        relative, snippet = match.group(1), match.group(2)
        scene = model_dir / relative
        referenced.add(scene.resolve())
        if not scene.is_file():
            errors.append(f"{readme_path}: marker points at missing {relative}")
            continue
        if scene_body(scene.read_text(encoding="utf-8")) != snippet.rstrip():
            errors.append(f"{readme_path}: snippet for {relative} differs from the scene file")

    for scene in scenes:
        relative = scene.relative_to(model_dir).as_posix()
        render = f"examples/renders/{scene.stem}.png"
        if scene.resolve() not in referenced:
            errors.append(f"{readme_path}: no example marker for {relative}")
        if not (model_dir / render).is_file():
            errors.append(f"{model_dir}: missing render {render}")
        if render not in shown:
            errors.append(f"{readme_path}: does not show {render}")
    return errors


def main(argv: list[str]) -> int:
    """Check every model under the given root.

    Args:
        argv: Optional models root as the only argument, ``models`` by default.

    Returns:
        Exit code, 1 when any README drifted from its examples.
    """
    root = Path(argv[0]) if argv else Path("models")
    errors = [error for model_dir in sorted(p for p in root.iterdir() if p.is_dir()) for error in check_model(model_dir)]
    for error in errors:
        print(error, file=sys.stderr)
    return 1 if errors else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))

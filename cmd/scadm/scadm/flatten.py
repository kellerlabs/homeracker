"""Flatten OpenSCAD include trees into single files.

Resolves and inlines all local include/use dependencies into a single .scad file.
BOSL2 includes are preserved as-is. JSON files read with import() are inlined as
OpenSCAD values. Useful for platforms that require single-file uploads (e.g. MakerWorld Customizer).

Only effectively used modules, functions, and variables from the dependency chain
are included in the output — unused definitions are omitted.
"""

import hashlib
import json
import logging
import re
from pathlib import Path
from typing import NamedTuple, Optional, Set

from scadm.installer import get_install_paths, get_workspace_root

logger = logging.getLogger(__name__)

# Pattern matching OpenSCAD Customizer section markers like /* [General] */
_SECTION_MARKER_RE = re.compile(r"/\*\s*\[(.+?)\]\s*\*/")
# Pattern matching include/use statements
_INCLUDE_RE = re.compile(r"^\s*(include|use)\s*<([^>]+)>\s*$", re.MULTILINE)
# Pattern matching module/function definitions (top-level)
_DEF_START_RE = re.compile(r"^(module|function)\s+(\w+)")
# Pattern matching top-level variable assignments (including $-variables)
_VAR_ASSIGN_RE = re.compile(r"^([\$\w]+)\s*=")
# Pattern matching a string literal or a comment
_STRING_OR_COMMENT = r'"(?:\\.|[^"\\])*"|/\*.*?\*/|//[^\n]*'
# Pattern matching an import() call with its arguments in group 1, e.g. import("a.json", type = "json"),
# or a string or comment, which leaves group 1 empty so imports inside one stay untouched
_IMPORT_CALL_RE = re.compile(
    rf"\bimport\s*\(((?:{_STRING_OR_COMMENT}|[^()\"/]|/(?![*/]))*)\)|{_STRING_OR_COMMENT}", re.DOTALL
)
# Pattern matching one import() argument, e.g. "a.json" or type = "json", with its name and string value
_IMPORT_ARG_RE = re.compile(r'^(?:(\w+)\s*=\s*)?"((?:\\.|[^"\\])*)"$')
# OpenSCAD string escapes for characters a JSON string may hold
_SCAD_STRING_ESCAPES = {"\\": "\\\\", '"': '\\"', "\n": "\\n", "\t": "\\t", "\r": "\\r"}


# ---------------------------------------------------------------------------
# Include resolution helpers
# ---------------------------------------------------------------------------


def _load_scadm_dependency_names(project_root: Path) -> Set[str]:
    """Load dependency names from scadm.json.

    Args:
        project_root: Repository root containing scadm.json.

    Returns:
        Set of dependency names declared in scadm.json.
    """
    scadm_path = project_root / "scadm.json"
    if not scadm_path.exists():
        return set()

    data = json.loads(scadm_path.read_text(encoding="utf-8"))
    return {
        dep["name"].strip()
        for dep in data.get("dependencies", [])
        if isinstance(dep.get("name"), str) and dep["name"].strip()
    }


def _split_library_include_path(include_path: str) -> Optional[tuple[str, str]]:
    """Split '<LibName>/rest' into ('LibName', 'rest')."""
    if "/" not in include_path:
        return None
    lib, rest = include_path.split("/", 1)
    if not lib or not rest:
        return None
    return lib, rest


def _is_bosl2(path: str) -> bool:
    """Check if an include path references the BOSL2 library."""
    return path.startswith("BOSL2/")


def _resolve_include_path(
    *,
    current_file: Path,
    include_path: str,
    libraries_dir: Path,
    scadm_dep_names: Set[str],
) -> Optional[Path]:
    """Resolve an OpenSCAD include path to an absolute file path.

    Resolution order:
      1. If prefixed with a scadm dependency name -> bin/openscad/libraries/<dep>/...
      2. Otherwise relative to current file.

    Args:
        current_file: File containing the include statement.
        include_path: The path inside <...>.
        libraries_dir: Absolute path to bin/openscad/libraries.
        scadm_dep_names: Dependency names from scadm.json.

    Returns:
        Absolute Path if resolvable, else None.
    """
    split = _split_library_include_path(include_path)
    if split is not None:
        lib_name, lib_rel = split
        if lib_name in scadm_dep_names and not _is_bosl2(include_path):
            return (libraries_dir / lib_name / lib_rel).resolve()

    return (current_file.parent / include_path).resolve()


# ---------------------------------------------------------------------------
# JSON inlining
# ---------------------------------------------------------------------------


def _scad_string(text: str) -> str:
    """Quote *text* as an OpenSCAD string literal; other control characters become \\x escapes."""
    escaped = "".join(
        _SCAD_STRING_ESCAPES.get(char, f"\\x{ord(char):02x}" if ord(char) < 0x20 else char) for char in text
    )
    return f'"{escaped}"'


def _json_to_scad(value) -> str:
    """Convert a parsed JSON value to an OpenSCAD expression that import() would return.

    Args:
        value: Parsed JSON value.

    Returns:
        OpenSCAD expression: objects become object([[key, value], ...]), null becomes undef.
    """
    if value is None:
        return "undef"
    if isinstance(value, bool):
        return "true" if value else "false"
    if isinstance(value, str):
        return _scad_string(value)
    if isinstance(value, list):
        return "[" + ", ".join(_json_to_scad(item) for item in value) + "]"
    if isinstance(value, dict):
        return (
            "object([" + ", ".join(f"[{_scad_string(key)}, {_json_to_scad(item)}]" for key, item in value.items()) + "])"
        )
    return json.dumps(value)


def _json_import_file(arguments: Optional[str]) -> Optional[str]:
    """Return the file an import() call reads as JSON, or None for other imports.

    Args:
        arguments: Text between the call's parentheses; None for a string or comment match.

    Returns:
        The file path when it is a string literal and the call reads JSON: a "json" type, named or second
        positional, or no type and a .json file.
    """
    if arguments is None:
        return None
    # Comments drop out; strings stay whole, so their commas don't split arguments
    text = re.sub(
        _STRING_OR_COMMENT, lambda m: m.group(0) if m.group(0).startswith('"') else " ", arguments, flags=re.DOTALL
    )
    parsed = [_IMPORT_ARG_RE.match(argument.strip()) for argument in re.findall(r'(?:"(?:\\.|[^"\\])*"|[^,"])+', text)]
    if not parsed or None in parsed:
        return None
    positional = [match.group(2) for match in parsed if match.group(1) is None]
    named = {match.group(1): match.group(2) for match in parsed}
    file = named.get("file", positional[0] if positional else None)
    if file is None:
        return None
    file_type = named.get("type", positional[1] if len(positional) > 1 else None)
    reads_json = file_type == "json" if file_type is not None else file.endswith(".json")
    return file if reads_json else None


def _json_import_paths(content: str, base_dir: Path) -> list[Path]:
    """Return the JSON files *content* reads with import(), resolved against *base_dir*."""
    files = [_json_import_file(match.group(1)) for match in _IMPORT_CALL_RE.finditer(content)]
    return [(base_dir / file).resolve() for file in files if file is not None]


def _reject_constant(name: str):
    """Fail on NaN and Infinity, which json.loads accepts but JSON does not allow."""
    raise ValueError(f"{name} is not valid JSON")


def _inline_json_imports(content: str, base_dir: Path) -> str:
    """Replace every import() of a JSON file in *content* with the file's value; strings and comments stay untouched.

    Args:
        content: SCAD source.
        base_dir: Directory of the file holding *content*; import() paths resolve against it.

    Returns:
        *content* with each JSON import replaced by an OpenSCAD expression.

    Raises:
        FileNotFoundError: If an imported JSON file does not exist.
        ValueError: If an imported JSON file is not valid JSON.
    """

    def _replace(match: re.Match) -> str:
        file = _json_import_file(match.group(1))
        if file is None:
            return match.group(0)
        path = (base_dir / file).resolve()
        if not path.exists():
            raise FileNotFoundError(f"JSON import not found: {path}")
        text = path.read_text(encoding="utf-8")  # pragma: no mutate  (case-insensitive)
        try:
            value = json.loads(text, parse_constant=_reject_constant)
        except ValueError as exc:
            raise ValueError(f"Invalid JSON in {path}: {exc}") from exc
        return _json_to_scad(value)

    return _IMPORT_CALL_RE.sub(_replace, content)


# ---------------------------------------------------------------------------
# Content parsing helpers
# ---------------------------------------------------------------------------


def _get_includes(content: str) -> list[tuple[str, str]]:
    """Extract all include/use statements as (directive, path) tuples."""
    # e.g. include <BOSL2/std.scad>, use <lib/helper.scad>
    return _INCLUDE_RE.findall(content)


def _strip_comments(content: str) -> str:
    """Remove single-line and multi-line comments from SCAD content.

    Preserves Customizer section markers /* [Name] */ so callers can
    detect and handle them.
    """
    # Temporarily protect section markers
    markers: list[str] = []

    def _protect_marker(m: re.Match) -> str:
        markers.append(m.group(0))
        return f"__SECTION_MARKER_{len(markers) - 1}__"

    content = _SECTION_MARKER_RE.sub(_protect_marker, content)
    # e.g. /* multi\nline */
    content = re.sub(r"/\*.*?\*/", "", content, flags=re.DOTALL)
    # e.g. // this is a comment
    content = re.sub(r"//.*?$", "", content, flags=re.MULTILINE)
    # Restore markers
    for i, marker in enumerate(markers):
        content = content.replace(f"__SECTION_MARKER_{i}__", marker)
    return content


def _extract_parameters(content: str) -> str:
    """Extract parameter sections from root file, stopping at /* [Hidden] */."""
    sections = []
    current_pos = 0

    while True:
        # e.g. /* [General] */, /* [Parameters] */
        match = _SECTION_MARKER_RE.search(content[current_pos:])
        if not match:
            break

        if match.group(1).lower() == "hidden":
            break

        section_start = current_pos + match.start()
        current_pos += match.end()

        # Next section marker or structural keyword
        # e.g. /* [Hidden] */, \nmodule foo(...), \nfunction bar(...)
        next_section = re.search(
            r"/\*\s*\[.+?\]\s*\*/|\n\s*(?:include|use|module|function)\s+",
            content[current_pos:],
        )
        section_end = current_pos + next_section.start() if next_section else len(content)
        sections.append(content[section_start:section_end])

    return "\n".join(sections).strip() if sections else ""


def _extract_hidden_section(content: str) -> str:
    """Extract /* [Hidden] */ section via line-by-line parser.

    Keeps assignments (including $-variables), blank lines and comments, and stops
    at the first other statement (module/function/include/use or geometry call).
    """
    lines = content.splitlines()
    hidden_start = None
    for idx, line in enumerate(lines):
        # e.g. /* [Hidden] */
        if re.search(r"/\*\s*\[Hidden\]\s*\*/", line):
            hidden_start = idx
            break

    if hidden_start is None:
        return ""

    kept: list[str] = [lines[hidden_start]]
    in_multiline_assignment = False

    for line in lines[hidden_start + 1 :]:
        stripped = line.strip()

        if in_multiline_assignment:
            kept.append(line)
            if _has_terminator(stripped):
                in_multiline_assignment = False
            continue

        if not stripped or stripped.startswith("//"):
            kept.append(line)
            continue

        # e.g. $fn = 100;, EPSILON = 0.01;, BASE_UNIT =\n    15;
        if _VAR_ASSIGN_RE.match(stripped):
            kept.append(line)
            if not _has_terminator(stripped):
                in_multiline_assignment = True
            continue

        break

    return "\n".join(kept).strip()


# ---------------------------------------------------------------------------
# Parsed definition types for dependency analysis
# ---------------------------------------------------------------------------


class _Definition(NamedTuple):
    """A single variable, module, or function definition extracted from SCAD content."""

    kind: str  # "variable", "module", or "function"
    name: str
    lines: list[str]
    origin: str = ""


# pylint: disable-next=too-many-branches  # Stateful line-by-line parser for 3 def types; splitting would scatter the state machine
def _parse_definitions(content: str, origin: str = "") -> list[_Definition]:
    """Parse all top-level definitions (modules, functions, variables) from SCAD content.

    Args:
        content: SCAD source with comments stripped.
        origin: Label for the source file (used in origin comments).

    Returns:
        List of _Definition objects in source order.
    """
    # Include lines never match a definition, so only section markers need stripping
    clean = _SECTION_MARKER_RE.sub("", content)

    lines = clean.split("\n")
    defs: list[_Definition] = []
    i = 0
    while i < len(lines):
        stripped = lines[i].strip()

        # Module or function definition
        m = _DEF_START_RE.match(stripped)
        if m:
            kind = m.group(1)
            name = m.group(2)
            def_lines = [lines[i]]
            brace_count = lines[i].count("{") - lines[i].count("}")
            seen_brace = "{" in lines[i]

            # Function definitions: single-expression functions end with ;
            if kind == "function" and not seen_brace:
                # Collect until the terminating ; (ignoring ; inside strings/comments).
                while i + 1 < len(lines) and not _has_terminator(lines[i]):
                    i += 1
                    def_lines.append(lines[i])
                defs.append(_Definition(kind, name, def_lines, origin))
                i += 1
                continue

            # Module/function with braces
            while seen_brace and brace_count > 0 and i + 1 < len(lines):
                i += 1
                def_lines.append(lines[i])
                brace_count += lines[i].count("{") - lines[i].count("}")
            if not seen_brace:
                # Multi-line signature before opening brace
                while i + 1 < len(lines):
                    i += 1
                    def_lines.append(lines[i])
                    if "{" in lines[i]:
                        seen_brace = True
                        brace_count = lines[i].count("{") - lines[i].count("}")
                        break
                while seen_brace and brace_count > 0 and i + 1 < len(lines):
                    i += 1
                    def_lines.append(lines[i])
                    brace_count += lines[i].count("{") - lines[i].count("}")

            defs.append(_Definition(kind, name, def_lines, origin))
            i += 1
            continue

        # Top-level variable assignment (not inside a module/function)
        vm = _VAR_ASSIGN_RE.match(stripped)
        if vm and stripped:
            name = vm.group(1)
            var_lines = [lines[i]]
            if not _has_terminator(stripped):
                while i + 1 < len(lines) and not _has_terminator(lines[i]):
                    i += 1
                    var_lines.append(lines[i])
            defs.append(_Definition("variable", name, var_lines, origin))
            i += 1
            continue

        i += 1

    return defs


def _strip_comments_and_strings(text: str) -> str:
    """Replace SCAD comments and string literals with spaces.

    Prevents identifiers mentioned only in comments or strings from being
    treated as "used" during dependency resolution.
    """
    pattern = re.compile(
        r'"(?:\\.|[^"\\])*"'  # Double-quoted strings
        r"|/\*.*?\*/"  # Block comments
        r"|//[^\n]*",  # Line comments
        re.DOTALL,
    )
    return pattern.sub(lambda m: " " * len(m.group(0)), text)


def _has_terminator(line: str) -> bool:
    """True if *line* contains a statement-terminating ';' outside strings/comments.

    A naive ``";" in line`` check is fooled by semicolons inside string literals
    (e.g. an ``echo("a; b")`` warning), which would truncate a multi-line function
    or variable definition mid-body. Masking strings/comments first avoids that.
    """
    return ";" in _strip_comments_and_strings(line)


def _find_used_names(text: str) -> Set[str]:
    """Find all identifier-like names used in SCAD code (excluding comments and strings)."""
    sanitized = _strip_comments_and_strings(text)
    # Match regular identifiers and $-prefixed special variables (e.g. $fn, $custom_var)
    return set(re.findall(r"(?:\$[A-Za-z_]\w*|\b[A-Za-z_]\w*)\b", sanitized))


def _resolve_dependencies(
    needed: Set[str],
    all_defs: list[_Definition],
) -> list[_Definition]:
    """Resolve the transitive closure of definitions needed by *needed* names.

    Starting from the set of names used in the root file's main code and
    parameter/hidden sections, walks the dependency graph of all collected
    definitions and returns only those that are transitively required.

    Args:
        needed: Initial set of identifier names to resolve.
        all_defs: All available definitions from library files.

    Returns:
        Ordered list of definitions that are transitively required.
    """
    by_name: dict[str, _Definition] = {}
    for d in all_defs:
        if d.name not in by_name:
            by_name[d.name] = d

    resolved_names: Set[str] = set()
    queue = list(needed)
    while queue:
        name = queue.pop()
        if name in resolved_names:
            continue
        resolved_names.add(name)
        if name in by_name:
            body = "\n".join(by_name[name].lines)
            for ref in _find_used_names(body):
                if ref not in resolved_names:
                    queue.append(ref)

    # Return in original source order, only those resolved
    return [d for d in all_defs if d.name in resolved_names]


def _extract_main_code(content: str) -> str:
    """Extract main code after parameter/hidden sections.

    Skips leading standalone assignments (already emitted via hidden section)
    but preserves assignments inside modules/calls (keyword args etc.).
    Comments within the main code body are preserved.
    """
    # Find last section marker on original content (markers are /* [Name] */ block comments)
    # e.g. /* [General] */, /* [Hidden] */
    last_section = None
    for match in _SECTION_MARKER_RE.finditer(content):
        last_section = match
    if last_section:
        content = content[last_section.end() :]

    # e.g. include <BOSL2/std.scad>, use <lib/helper.scad>
    content = re.sub(r"^\s*(include|use)\s*<[^>]+>\s*$", "", content, flags=re.MULTILINE)

    lines = content.split("\n")
    result: list[str] = []
    skipping_leading = True
    in_multiline_assignment = False

    for line in lines:
        stripped = line.strip()
        if skipping_leading:
            if in_multiline_assignment:
                if _has_terminator(stripped):
                    in_multiline_assignment = False
                continue
            if not stripped:
                continue
            # e.g. $fn = 100;  or  BASE_UNIT=15; // mm
            if re.match(r"^[\$\w]+\s*=.*;\s*(//.*)?$", stripped):
                continue
            # e.g. pusher_length =\n    BASE_UNIT + BASE_STRENGTH * 2 + TOLERANCE;
            if _VAR_ASSIGN_RE.match(stripped) and not _has_terminator(stripped):
                in_multiline_assignment = True
                continue
            # e.g. // Debug, // Example usage
            if stripped.startswith("//"):
                continue
            skipping_leading = False
        result.append(line)

    return "\n".join(result).strip()


# ---------------------------------------------------------------------------
# Recursive file processing (collects definitions for dependency analysis)
# ---------------------------------------------------------------------------


class _CollectContext(NamedTuple):
    """Shared state for recursive definition collection."""

    processed: Set[Path]
    bosl2_includes: Set[str]
    all_defs: list[_Definition]
    libraries_dir: Path
    scadm_dep_names: Set[str]


def _collect_all_definitions(file_path: Path, ctx: _CollectContext) -> None:
    """Recursively collect definitions from a library file and its includes.

    Section markers in library files are silently ignored (no error raised).

    Args:
        file_path: Absolute path to library file.
        ctx: Shared collection context (accumulators + config).
    """
    if file_path in ctx.processed:
        return

    ctx.processed.add(file_path)
    content = file_path.read_text(encoding="utf-8")  # pragma: no mutate  (case-insensitive)

    # Section markers in library files are silently ignored
    if _SECTION_MARKER_RE.search(content):
        logger.debug("Ignoring section markers in library file: %s", file_path)

    # Process includes first (depth-first) so dependencies appear before dependents
    for directive, path in _get_includes(content):
        if _is_bosl2(path):
            ctx.bosl2_includes.add(f"{directive} <{path}>")
        else:
            resolved = _resolve_include_path(
                current_file=file_path,
                include_path=path,
                libraries_dir=ctx.libraries_dir,
                scadm_dep_names=ctx.scadm_dep_names,
            )
            if resolved is not None and resolved.exists():
                _collect_all_definitions(resolved, ctx)

    clean_content = _strip_comments(content)
    origin = file_path.name
    # Inline after parsing, so braces inside JSON strings never count as module braces
    defs = [
        d._replace(lines=_inline_json_imports("\n".join(d.lines), file_path.parent).splitlines())
        for d in _parse_definitions(clean_content, origin=origin)
    ]
    ctx.all_defs.extend(defs)


# ---------------------------------------------------------------------------
# Checksum
# ---------------------------------------------------------------------------


def _collect_local_deps(
    file_path: Path,
    visited: Set[Path],
    *,
    libraries_dir: Path,
    scadm_dep_names: Set[str],
) -> Set[Path]:
    """Recursively collect all local (non-BOSL2) include dependencies and the JSON files they import."""
    if file_path in visited or not file_path.exists():
        return set()

    visited.add(file_path)
    content = file_path.read_text(encoding="utf-8")  # pragma: no mutate  (case-insensitive)
    deps = {file_path, *(path for path in _json_import_paths(content, file_path.parent) if path.exists())}

    for _, path in _get_includes(content):
        if not _is_bosl2(path):
            resolved = _resolve_include_path(
                current_file=file_path,
                include_path=path,
                libraries_dir=libraries_dir,
                scadm_dep_names=scadm_dep_names,
            )
            if resolved is not None:
                deps |= _collect_local_deps(
                    resolved, visited, libraries_dir=libraries_dir, scadm_dep_names=scadm_dep_names
                )

    return deps


def compute_checksum(input_file: Path, workspace_root: Optional[Path] = None) -> str:
    """Compute SHA256 checksum of all transitive local dependencies.

    Args:
        input_file: Absolute path to root .scad file.
        workspace_root: Project root (auto-detected if None).

    Returns:
        Hex SHA256 digest.
    """
    if workspace_root is None:
        workspace_root = get_workspace_root(input_file.parent)

    _, libraries_dir = get_install_paths(workspace_root)
    scadm_dep_names = _load_scadm_dependency_names(workspace_root)

    deps = _collect_local_deps(
        input_file.resolve(),
        set(),
        libraries_dir=libraries_dir,
        scadm_dep_names=scadm_dep_names,
    )
    resolved_root = workspace_root.resolve()

    # Filter out any deps that resolved outside the workspace (shouldn't
    # happen, but avoids a ValueError from relative_to).
    workspace_deps = {d for d in deps if d.is_relative_to(resolved_root)}

    # Hash flatten.py first (always at a fixed position) so its install
    # location (.venv inside workspace on Windows vs system site-packages
    # on Linux CI) never affects the sort order of other dependencies.
    hasher = hashlib.sha256()
    hasher.update(Path(__file__).resolve().read_bytes())

    for dep in sorted(workspace_deps, key=lambda d: d.relative_to(resolved_root).as_posix()):
        hasher.update(dep.read_bytes())
    return hasher.hexdigest()


# ---------------------------------------------------------------------------
# Main flatten operation
# ---------------------------------------------------------------------------


def _assemble_output(
    bosl2_includes: Set[str],
    params: str,
    hidden: str,
    used_defs: list[_Definition],
    main_code: str,
) -> str:
    """Assemble the flattened output from its constituent parts.

    Args:
        bosl2_includes: BOSL2 include/use statements.
        params: Extracted parameter sections.
        hidden: Extracted hidden section content.
        used_defs: Transitively required library definitions.
        main_code: Root file main code.

    Returns:
        Complete flattened file content.
    """
    lib_vars = [d for d in used_defs if d.kind == "variable"]
    lib_code = [d for d in used_defs if d.kind != "variable"]

    output_parts: list[str] = []

    if bosl2_includes:
        output_parts.extend(sorted(bosl2_includes))
        output_parts.append("")

    if params:
        output_parts.append(params.strip())
        output_parts.append("")

    output_parts.append("/* [Hidden] */")

    # Library variables (with origin comments), grouped by origin
    if lib_vars:
        current_origin = None
        var_lines: list[str] = []
        for d in lib_vars:
            if d.origin and d.origin != current_origin:
                var_lines.append(f"// --- from {d.origin} ---")
                current_origin = d.origin
            var_lines.extend(d.lines)
        output_parts.append("\n".join(var_lines))

    # Root hidden variables
    if hidden:
        hc = re.sub(r"/\*\s*\[Hidden\]\s*\*/", "", hidden).strip()
        if hc:
            output_parts.append(hc)

    # Library modules/functions
    if lib_code:
        code_lines: list[str] = []
        for d in lib_code:
            code_lines.extend(d.lines)
        output_parts.append("\n".join(code_lines))

    output_parts.append("")
    output_parts.append(main_code)

    output_text = "\n".join(output_parts)
    output_text = "\n".join(line.rstrip() for line in output_text.split("\n"))
    output_text = re.sub(r"\n{3,}", "\n\n", output_text)
    if not output_text.endswith("\n"):
        output_text += "\n"
    return output_text


def flatten_file(input_file: Path, output_file: Path, workspace_root: Optional[Path] = None) -> None:
    """Flatten a .scad file by inlining only effectively used dependencies.

    Produces a single-file output with structure:
      BOSL2 includes -> Parameters -> /* [Hidden] */ (used lib defs + root hidden) -> Main code

    Section markers in library files are silently ignored (only root file
    sections matter). Variables from library files land in the Hidden section
    with an origin comment.

    Args:
        input_file: Absolute path to root .scad file.
        output_file: Absolute path for flattened output.
        workspace_root: Project root (auto-detected if None).
    """
    if workspace_root is None:
        workspace_root = get_workspace_root(input_file.parent)

    _, libraries_dir = get_install_paths(workspace_root)
    scadm_dep_names = _load_scadm_dependency_names(workspace_root)

    if scadm_dep_names and not libraries_dir.exists():
        raise FileNotFoundError(
            f"scadm libraries directory not found. Run `scadm install` first. Expected: {libraries_dir}"
        )

    root_content = input_file.read_text(encoding="utf-8")  # pragma: no mutate  (case-insensitive)
    params = _inline_json_imports(_extract_parameters(root_content), input_file.parent)
    hidden = _inline_json_imports(_extract_hidden_section(root_content), input_file.parent)
    main_code = _inline_json_imports(_extract_main_code(root_content), input_file.parent)

    # Collect all definitions from library dependency chain
    ctx = _CollectContext(
        processed={input_file},
        bosl2_includes=set(),
        all_defs=[],
        libraries_dir=libraries_dir,
        scadm_dep_names=scadm_dep_names,
    )

    for directive, path in _get_includes(root_content):
        if _is_bosl2(path):
            ctx.bosl2_includes.add(f"{directive} <{path}>")
        else:
            resolved = _resolve_include_path(
                current_file=input_file,
                include_path=path,
                libraries_dir=libraries_dir,
                scadm_dep_names=scadm_dep_names,
            )
            if resolved is not None and resolved.exists():
                _collect_all_definitions(resolved, ctx)

    # Determine which definitions are actually needed
    needed_names = _find_used_names(params) | _find_used_names(hidden) | _find_used_names(main_code)
    used_defs = _resolve_dependencies(needed_names, ctx.all_defs)

    output_text = _assemble_output(ctx.bosl2_includes, params, hidden, used_defs, main_code)

    output_file.parent.mkdir(parents=True, exist_ok=True)
    output_file.write_text(output_text, encoding="utf-8", newline="\n")  # pragma: no mutate  (same on Linux)
    logger.info("Flattened: %s -> %s", input_file, output_file)


# ---------------------------------------------------------------------------
# Batch flatten (reads "flatten" key from scadm.json)
# ---------------------------------------------------------------------------


def load_flatten_config(workspace_root: Path) -> list[dict]:
    """Load flatten config entries from scadm.json.

    Args:
        workspace_root: Project root containing scadm.json.

    Returns:
        List of {"src": "...", "dest": "..."} dicts.

    Raises:
        FileNotFoundError: If scadm.json not found.
        ValueError: If JSON is malformed, no flatten config, or entries are invalid.
    """
    scadm_path = workspace_root / "scadm.json"
    if not scadm_path.exists():
        raise FileNotFoundError(f"scadm.json not found at {workspace_root}")

    try:
        data = json.loads(scadm_path.read_text(encoding="utf-8"))
    except json.JSONDecodeError as e:
        raise ValueError(f"Invalid JSON in {scadm_path}: {e}") from e

    entries = data.get("flatten", [])
    if not entries:
        raise ValueError('No "flatten" entries in scadm.json. Add a "flatten" key with src/dest pairs.')

    for i, entry in enumerate(entries):
        if not isinstance(entry, dict) or not entry.get("src") or not entry.get("dest"):
            raise ValueError(
                f'Invalid flatten entry at index {i} in scadm.json: expected {{"src": "...", "dest": "..."}}'
            )

    return entries


def discover_scad_files(src_dir: Path, dest_dir: Path) -> list[Path]:
    """Discover .scad files in src_dir, excluding dest_dir subtree."""
    files = []
    for scad in sorted(src_dir.rglob("*.scad")):
        try:
            scad.relative_to(dest_dir)
        except ValueError:
            files.append(scad)
    return files


def _resolve_output_path(input_file: Path, src_dir: Path, dest_dir: Path) -> Path:
    """Map an input file under src_dir to its output path under dest_dir."""
    rel = input_file.relative_to(src_dir)
    return dest_dir / rel


def flatten_all(
    workspace_root: Optional[Path] = None,
    checksums_file: Optional[Path] = None,
) -> bool:
    """Batch-flatten all files configured in scadm.json.

    Args:
        workspace_root: Project root (auto-detected if None).
        checksums_file: Path to checksums file for caching. Defaults to
            <workspace_root>/models/.flatten-checksums.

    Returns:
        True if all files flattened successfully.
    """
    if workspace_root is None:
        workspace_root = get_workspace_root()

    if checksums_file is None:
        checksums_file = workspace_root / "models" / ".flatten-checksums"

    entries = load_flatten_config(workspace_root)

    # Load existing checksums
    stored: dict[str, str] = {}
    if checksums_file.exists():
        for line in checksums_file.read_text(encoding="utf-8").splitlines():
            parts = line.split(None, 1)
            if len(parts) == 2:
                stored[parts[1]] = parts[0]

    all_files: list[tuple[Path, Path]] = []
    for entry in entries:
        src_dir = (workspace_root / entry["src"]).resolve()
        dest_dir = (workspace_root / entry["dest"]).resolve()
        if not src_dir.is_dir():
            logger.error("Source directory not found: %s", src_dir)
            return False
        for scad in discover_scad_files(src_dir, dest_dir):
            all_files.append((scad, _resolve_output_path(scad, src_dir, dest_dir)))

    if not all_files:
        logger.error("No .scad files found to flatten")
        return False

    logger.info("Found %d file(s) to flatten", len(all_files))

    failed = 0
    skipped = 0
    flattened = 0
    new_checksums: list[str] = []

    for input_file, output_file in all_files:
        rel_path = input_file.relative_to(workspace_root).as_posix()
        current_checksum = compute_checksum(input_file, workspace_root)

        if stored.get(rel_path) == current_checksum:
            logger.info("Skipping (unchanged): %s", rel_path)
            skipped += 1
            new_checksums.append(f"{current_checksum}  {rel_path}")
            continue

        try:
            flatten_file(input_file, output_file, workspace_root)
            flattened += 1
            new_checksums.append(f"{current_checksum}  {rel_path}")
        except (ValueError, FileNotFoundError) as exc:
            logger.error("Failed to flatten %s: %s", rel_path, exc)
            failed += 1

    # Write checksums
    checksums_file.parent.mkdir(parents=True, exist_ok=True)
    checksums_file.write_text(
        "\n".join(sorted(new_checksums, key=lambda l: l.split(None, 1)[1])) + "\n",
        encoding="utf-8",
        newline="\n",
    )

    logger.info("Summary: %d skipped, %d flattened, %d failed", skipped, flattened, failed)
    return failed == 0

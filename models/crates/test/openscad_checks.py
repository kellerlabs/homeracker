"""Shared by the crate checks: finds OpenSCAD, runs it and reports the results."""

import json
import os
import subprocess
import sys
import tempfile
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

from scadm.installer import find_openscad_exe, get_install_paths, get_openscad_env, get_workspace_root

PARTS = Path(__file__).resolve().parents[1] / "parts"
_INSTALL_DIR = get_install_paths(get_workspace_root(PARTS))[0]
_OPENSCAD = find_openscad_exe(_INSTALL_DIR)


def run_openscad(source, output, params, *options):
    """Export a file with OpenSCAD.

    Args:
        source: The .scad file.
        output: File to write, its suffix sets the format.
        params: Variables of the .scad file to override.
        *options: More command line options.

    Returns:
        Whether OpenSCAD succeeded and wrote the file, and its log.
    """
    # JSON writes strings, numbers, booleans and lists the way OpenSCAD reads them
    defines = [f"-D{key}={json.dumps(value)}" for key, value in params.items()]
    run = subprocess.run(
        [str(_OPENSCAD), str(source), "-o", str(output), *options, *defines],
        env=get_openscad_env(_INSTALL_DIR),
        capture_output=True,
        encoding="utf-8",
        check=False,
    )
    written = output.exists() and output.stat().st_size > 0
    return run.returncode == 0 and written, run.stdout + run.stderr


def run_checks(checks, check, prepare=None):
    """Run all checks in parallel and print one line each. Exits with 1 when one fails.

    Args:
        checks: The table of checks.
        check: Called with a temporary folder and an index into the table, returns whether the check passed and its line.
        prepare: Called once with the temporary folder before the checks.
    """
    if _OPENSCAD is None:
        sys.exit(f"OpenSCAD not found in {_INSTALL_DIR}, run scadm install")
    with tempfile.TemporaryDirectory() as folder, ThreadPoolExecutor(min(8, os.cpu_count() or 1)) as pool:
        if prepare:
            prepare(Path(folder))
        failed = 0
        for passed, line in pool.map(lambda index: check(Path(folder), index), range(len(checks))):
            failed += not passed
            print(f"{'ok  ' if passed else 'FAIL'} {line}")
    sys.exit(1 if failed else 0)

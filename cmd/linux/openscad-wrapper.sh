#!/bin/bash
# OpenSCAD wrapper to fix Qt Wayland issues and set library and font paths
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORKSPACE_ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"
OPENSCAD_DIR="${WORKSPACE_ROOT}/bin/openscad"

export QT_QPA_PLATFORM=xcb
export OPENSCADPATH="${OPENSCAD_DIR}/libraries"
export OPENSCAD_FONT_PATH="${OPENSCAD_DIR}/fonts"
exec "${OPENSCAD_DIR}/OpenSCAD.AppImage" "$@"

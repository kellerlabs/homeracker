"""Check that slicers accept every crate part: python models/crates/test/check_mesh.py

Exports the parts in several sizes as 3MF. Each has to have the expected number of bodies, and each edge has to join
exactly two triangles. Slicers report anything else as non-manifold edges.
Exits with 1 when a part fails.
"""

import collections
import re
import zipfile

from openscad_checks import PARTS, run_checks, run_openscad

TRIANGLE = re.compile(r'<triangle v1="(\d+)" v2="(\d+)" v3="(\d+)"')

# part, parameters, number of bodies when it isn't one
CHECKS = [
    ("latch", {}),
    ("splice_bar", {}),
    ("label_plate", {}),
    ("label_plate", {"width": 106.6, "text": ""}),
    ("label_plate", {"custom_width": 19}),
    ("crates", {}),
    ("crates", {"width_inner": 42, "depth_inner": 42, "height_inner": 40}),
    ("crates", {"width_inner": 100, "depth_inner": 137, "height_inner": 150, "mid_ribs": 3}),
    ("crates", {"width_inner": 210, "depth_inner": 168, "bottom_strength": 4}),
    ("crates", {"bottom_strength": 0}),
    ("crates", {"label_slits": False}),
    ("lid", {}),
    ("lid", {"width_inner": 210, "depth_inner": 137}),
    ("bumper", {}),
    ("bumper", {"width_inner": 210, "depth_inner": 137}),
    ("gridfinity_crate", {"part": "print", "units_x": 1, "units_y": 1}),
    ("gridfinity_crate", {"part": "print"}, 2),
    ("gridfinity_crate", {"part": "print", "units_x": 2, "units_y": 6}, 4),
    ("gridfinity_crate", {"part": "print", "units_x": 6, "units_y": 4}, 5),
    ("gridfinity_extension", {"part": "print"}, 2),
    ("gridfinity_extension", {"part": "print", "units_x": 2, "units_y": 6}, 4),
    *(
        (part, {"units_x": x, "units_y": y, **height})
        for part, height in (
            ("gridfinity_crate", {"labels": False}),
            ("gridfinity_crate", {"labels": False, "units_z": 12}),
            ("gridfinity_extension", {"labels": False}),
            ("gridfinity_extension", {"labels": False, "units_z": 24}),
            ("gridfinity_lid", {"magnet_holes": True}),
            ("gridfinity_bumper", {}),
        )
        for x, y in ((1, 1), (2, 3), (4, 5), (7, 6))
    ),
]


def count_defects(path):
    """Count what slicers would complain about in a 3MF file.

    Args:
        path: The 3MF file.

    Returns:
        The number of edges that don't join exactly two triangles, and the number of bodies.
    """
    with zipfile.ZipFile(path) as archive:
        model = archive.read("3D/3dmodel.model").decode()
    edges, parent = collections.Counter(), {}

    def find(node):
        while parent.setdefault(node, node) != node:
            parent[node] = parent[parent[node]]
            node = parent[node]
        return node

    for match in TRIANGLE.finditer(model):
        a, b, c = map(int, match.groups())
        for start, end in ((a, b), (b, c), (c, a)):
            edges[min(start, end), max(start, end)] += 1
            parent[find(start)] = find(end)
    return sum(count != 2 for count in edges.values()), len({find(node) for node in list(parent)})


def check_mesh(folder, index):
    """Export one part, count the edges without exactly two triangles and the bodies."""
    part, params, *expected = CHECKS[index]
    output = folder / f"{index}.3mf"
    succeeded, log = run_openscad(PARTS / f"{part}.scad", output, params)
    if not succeeded or re.search(r"WARNING|ERROR:", log):
        raise RuntimeError(f"{part} {params}: {log}")
    bad_edges, bodies = count_defects(output)
    return bad_edges == 0 and bodies == (expected or [1])[0], f"{part} {params}: {bad_edges} bad edges, {bodies} bodies"


if __name__ == "__main__":
    run_checks(CHECKS, check_mesh)

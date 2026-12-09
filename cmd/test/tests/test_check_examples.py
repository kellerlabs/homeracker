"""Tests for cmd/test/check_examples.py."""

import sys
from pathlib import Path

import pytest

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

import check_examples as ce  # noqa: E402  pylint: disable=wrong-import-position

SCENE = """\
// Example: a bin
include <../lib/bin.scad>
use <../lib/label.scad>

$fs = 0.4;
$fa = 2;

bin(units_x = 2)
  position("label_0") label_plate();
"""

BODY = 'bin(units_x = 2)\n  position("label_0") label_plate();'


def _readme(snippet: str = BODY, render: str = "examples/renders/bin.png") -> str:
    return f"# Model\n\n<!-- example: examples/bin.scad -->\n\n```openscad\n{snippet}\n```\n\n![Bin]({render})\n"


@pytest.fixture(name="model")
def fixture_model(tmp_path: Path) -> Path:
    model_dir = tmp_path / "models" / "demo"
    (model_dir / "examples" / "renders").mkdir(parents=True)
    (model_dir / "examples" / "bin.scad").write_text(SCENE, encoding="utf-8")
    (model_dir / "examples" / "renders" / "bin.png").write_bytes(b"png")
    (model_dir / "README.md").write_text(_readme(), encoding="utf-8")
    return model_dir


def test_scene_body_strips_header():
    assert ce.scene_body(SCENE) == BODY


def test_scene_body_keeps_comments_after_code():
    assert ce.scene_body("include <a.scad>\n\ncube(1);\n// tail\n") == "cube(1);\n// tail"


def test_scene_body_keeps_other_special_variables():
    assert ce.scene_body("$fn = 100;\n$size = 10;\ncube($size);\n") == "$size = 10;\ncube($size);"


def test_matching_model_passes(model: Path):
    assert not ce.check_model(model)


def test_model_without_examples_passes(tmp_path: Path):
    assert not ce.check_model(tmp_path)


def test_marker_without_scenes(model: Path):
    (model / "examples" / "bin.scad").unlink()
    assert ce.check_model(model) == [f"{model / 'README.md'}: marker points at missing examples/bin.scad"]


def test_missing_readme(model: Path):
    (model / "README.md").unlink()
    assert ce.check_model(model) == [f"{model}: has examples but no README.md"]


def test_drifted_snippet(model: Path):
    (model / "README.md").write_text(_readme(snippet="bin(units_x = 3);"), encoding="utf-8")
    assert ce.check_model(model) == [f"{model / 'README.md'}: snippet for examples/bin.scad differs from the scene file"]


def test_marker_for_missing_scene(model: Path):
    readme = _readme() + "\n<!-- example: examples/gone.scad -->\n```openscad\ncube(1);\n```\n"
    (model / "README.md").write_text(readme, encoding="utf-8")
    assert ce.check_model(model) == [f"{model / 'README.md'}: marker points at missing examples/gone.scad"]


def test_scene_without_marker(model: Path):
    (model / "README.md").write_text("# Model\n\n![Bin](examples/renders/bin.png)\n", encoding="utf-8")
    assert ce.check_model(model) == [f"{model / 'README.md'}: no example marker for examples/bin.scad"]


def test_missing_render(model: Path):
    (model / "examples" / "renders" / "bin.png").unlink()
    assert ce.check_model(model) == [f"{model}: missing render examples/renders/bin.png"]


def test_render_not_shown(model: Path):
    (model / "README.md").write_text(_readme(render="parts/renders/bin.png"), encoding="utf-8")
    assert ce.check_model(model) == [f"{model / 'README.md'}: does not show examples/renders/bin.png"]


def test_render_linked_not_shown(model: Path):
    (model / "README.md").write_text(_readme().replace("![Bin]", "[Bin]"), encoding="utf-8")
    assert ce.check_model(model) == [f"{model / 'README.md'}: does not show examples/renders/bin.png"]


def test_render_only_in_code_block(model: Path):
    readme = _readme(render="parts/renders/bin.png") + "\n```markdown\n![Bin](examples/renders/bin.png)\n```\n"
    (model / "README.md").write_text(readme, encoding="utf-8")
    assert ce.check_model(model) == [f"{model / 'README.md'}: does not show examples/renders/bin.png"]


def test_render_shown_with_dot_prefix(model: Path):
    (model / "README.md").write_text(_readme(render="./examples/renders/bin.png"), encoding="utf-8")
    assert not ce.check_model(model)


def test_main_reports_errors(model: Path, capsys: pytest.CaptureFixture[str]):
    (model / "examples" / "renders" / "bin.png").unlink()
    assert ce.main([str(model.parent)]) == 1
    assert "missing render" in capsys.readouterr().err


def test_main_passes(model: Path):
    (model.parent / "README.md").write_text("# Models\n", encoding="utf-8")
    assert ce.main([str(model.parent)]) == 0

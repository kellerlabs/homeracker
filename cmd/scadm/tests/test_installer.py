"""Tests for the installer module."""

import io
import json
import os
import subprocess
import tarfile
import tempfile
import unittest
import urllib.error
import zipfile
from pathlib import Path
from unittest.mock import MagicMock, call, patch

from scadm.installer import (
    _show_version_info,
    download_file,
    find_openscad_exe,
    get_install_paths,
    get_installed_font_version,
    get_installed_lib_version,
    get_openscad_config,
    get_openscad_env,
    get_openscad_version,
    get_installed_openscad_version,
    get_system_platform,
    get_workspace_root,
    install_font,
    install_fonts,
    install_libraries,
    install_library,
    install_openscad,
    install_openscad_linux,
    install_openscad_windows,
    _write_installed_version,
)


def _fake_download(content: bytes):
    """Return a urlretrieve stand-in that writes content to the destination."""

    def _retrieve(_url, dest):
        Path(dest).write_bytes(content)

    return _retrieve


def _zip_bytes(files: dict) -> bytes:
    """Build an in-memory zip archive from {name: text}."""
    buf = io.BytesIO()
    with zipfile.ZipFile(buf, "w") as zf:
        for name, text in files.items():
            zf.writestr(name, text)
    return buf.getvalue()


def _tar_gz_bytes(files: dict) -> bytes:
    """Build an in-memory .tar.gz archive from {name: text}."""
    buf = io.BytesIO()
    with tarfile.open(fileobj=buf, mode="w:gz") as tar:
        for name, text in files.items():
            data = text.encode("utf-8")
            info = tarfile.TarInfo(name)
            info.size = len(data)
            tar.addfile(info, io.BytesIO(data))
    return buf.getvalue()


class GetOpenscadConfigTests(unittest.TestCase):
    """Tests for get_openscad_config."""

    def test_defaults_when_no_openscad_section(self):
        with tempfile.TemporaryDirectory() as tmpdir:
            config_file = Path(tmpdir) / "scadm.json"
            config_file.write_text(json.dumps({"dependencies": []}), encoding="utf-8")

            result = get_openscad_config(Path(tmpdir))
            self.assertEqual(result, {"type": "nightly", "version": "latest"})

    def test_reads_openscad_section(self):
        with tempfile.TemporaryDirectory() as tmpdir:
            config_file = Path(tmpdir) / "scadm.json"
            data = {"openscad": {"type": "stable", "version": "2021.01"}, "dependencies": []}
            config_file.write_text(json.dumps(data), encoding="utf-8")

            result = get_openscad_config(Path(tmpdir))
            self.assertEqual(result, {"type": "stable", "version": "2021.01"})

    def test_partial_openscad_section(self):
        with tempfile.TemporaryDirectory() as tmpdir:
            config_file = Path(tmpdir) / "scadm.json"
            data = {"openscad": {"type": "nightly"}, "dependencies": []}
            config_file.write_text(json.dumps(data), encoding="utf-8")

            result = get_openscad_config(Path(tmpdir))
            self.assertEqual(result, {"type": "nightly", "version": "latest"})

    def test_defaults_when_no_scadm_json(self):
        with tempfile.TemporaryDirectory() as tmpdir:
            result = get_openscad_config(Path(tmpdir))
            self.assertEqual(result, {"type": "nightly", "version": "latest"})

    def test_defaults_when_invalid_json(self):
        with tempfile.TemporaryDirectory() as tmpdir:
            config_file = Path(tmpdir) / "scadm.json"
            config_file.write_text("not valid json", encoding="utf-8")

            result = get_openscad_config(Path(tmpdir))
            self.assertEqual(result, {"type": "nightly", "version": "latest"})

    def test_nightly_latest_config(self):
        with tempfile.TemporaryDirectory() as tmpdir:
            config_file = Path(tmpdir) / "scadm.json"
            data = {"openscad": {"type": "nightly", "version": "latest"}, "dependencies": []}
            config_file.write_text(json.dumps(data), encoding="utf-8")

            result = get_openscad_config(Path(tmpdir))
            self.assertEqual(result, {"type": "nightly", "version": "latest"})

    def test_invalid_type_raises(self):
        with tempfile.TemporaryDirectory() as tmpdir:
            config_file = Path(tmpdir) / "scadm.json"
            data = {"openscad": {"type": "nigthly", "version": "latest"}, "dependencies": []}
            config_file.write_text(json.dumps(data), encoding="utf-8")

            with self.assertRaises(ValueError):
                get_openscad_config(Path(tmpdir))


class GetOpenscadVersionTests(unittest.TestCase):
    """Tests for get_openscad_version (config-driven)."""

    @patch("scadm.installer.resolve_version")
    def test_pinned_version(self, mock_resolve):
        mock_resolve.return_value = "2026.03.28"
        with tempfile.TemporaryDirectory() as tmpdir:
            config_file = Path(tmpdir) / "scadm.json"
            data = {"openscad": {"type": "nightly", "version": "2026.03.28"}, "dependencies": []}
            config_file.write_text(json.dumps(data), encoding="utf-8")

            result = get_openscad_version(os_name="linux", workspace_root=Path(tmpdir))
            self.assertEqual(result, "2026.03.28")

    @patch("scadm.installer.resolve_version")
    def test_latest_version(self, mock_resolve):
        mock_resolve.return_value = "2026.03.28"
        with tempfile.TemporaryDirectory() as tmpdir:
            config_file = Path(tmpdir) / "scadm.json"
            data = {"openscad": {"type": "nightly", "version": "latest"}, "dependencies": []}
            config_file.write_text(json.dumps(data), encoding="utf-8")

            result = get_openscad_version(os_name="linux", workspace_root=Path(tmpdir))
            self.assertEqual(result, "2026.03.28")
            mock_resolve.assert_called_once()


class GetInstalledOpenscadVersionTests(unittest.TestCase):
    """Tests for get_installed_openscad_version."""

    def test_reads_marker_file(self):
        with tempfile.TemporaryDirectory() as tmpdir:
            install_dir = Path(tmpdir)
            (install_dir / ".installed-version").write_text("2026.04.16", encoding="utf-8")

            result = get_installed_openscad_version(install_dir, "linux")
            self.assertEqual(result, "2026.04.16")

    def test_empty_marker_returns_none(self):
        with tempfile.TemporaryDirectory() as tmpdir:
            install_dir = Path(tmpdir)
            (install_dir / ".installed-version").write_text("", encoding="utf-8")

            result = get_installed_openscad_version(install_dir, "linux")
            self.assertIsNone(result)

    def test_no_marker_no_binary_returns_none(self):
        with tempfile.TemporaryDirectory() as tmpdir:
            result = get_installed_openscad_version(Path(tmpdir), "linux")
            self.assertIsNone(result)

    def test_marker_takes_precedence_over_binary(self):
        with tempfile.TemporaryDirectory() as tmpdir:
            install_dir = Path(tmpdir)
            (install_dir / ".installed-version").write_text("2026.04.16", encoding="utf-8")
            (install_dir / "openscad").write_text("fake", encoding="utf-8")

            result = get_installed_openscad_version(install_dir, "linux")
            self.assertEqual(result, "2026.04.16")


class WriteInstalledVersionTests(unittest.TestCase):
    """Tests for _write_installed_version."""

    def test_writes_marker(self):
        with tempfile.TemporaryDirectory() as tmpdir:
            install_dir = Path(tmpdir)
            _write_installed_version(install_dir, "2026.04.16")

            marker = install_dir / ".installed-version"
            self.assertTrue(marker.exists())
            self.assertEqual(marker.read_text(encoding="utf-8"), "2026.04.16")


class WorkspaceRootTests(unittest.TestCase):
    """Tests for get_workspace_root and get_install_paths."""

    def test_finds_scadm_json_in_parent(self):
        with tempfile.TemporaryDirectory() as tmpdir:
            root = Path(tmpdir).resolve()
            (root / "scadm.json").write_text("{}", encoding="utf-8")
            nested = root / "a" / "b"
            nested.mkdir(parents=True)
            self.assertEqual(get_workspace_root(nested), root)

    def test_defaults_to_cwd(self):
        with tempfile.TemporaryDirectory() as tmpdir:
            root = Path(tmpdir).resolve()
            (root / "scadm.json").write_text("{}", encoding="utf-8")
            with patch("scadm.installer.Path.cwd", return_value=root):
                self.assertEqual(get_workspace_root(), root)

    def test_raises_when_missing(self):
        with tempfile.TemporaryDirectory() as tmpdir:
            with self.assertRaises(FileNotFoundError):
                get_workspace_root(Path(tmpdir))

    def test_install_paths(self):
        root = Path("/ws")
        install_dir, libraries_dir = get_install_paths(root)
        self.assertEqual(install_dir, root / "bin" / "openscad")
        self.assertEqual(libraries_dir, root / "bin" / "openscad" / "libraries")

    @patch("scadm.installer.get_workspace_root", return_value=Path("/auto"))
    def test_install_paths_auto_detects_root(self, _):
        install_dir, _ = get_install_paths()
        self.assertEqual(install_dir, Path("/auto/bin/openscad"))


class DownloadFileTests(unittest.TestCase):
    """Tests for download_file."""

    @patch("scadm.installer.urllib.request.urlretrieve")
    def test_success(self, mock_retrieve):
        self.assertTrue(download_file("https://x/y", Path("dest")))
        mock_retrieve.assert_called_once_with("https://x/y", Path("dest"))

    @patch("scadm.installer.urllib.request.urlretrieve", side_effect=urllib.error.URLError("offline"))
    def test_failure(self, _):
        self.assertFalse(download_file("https://x/y", Path("dest")))


class GetSystemPlatformTests(unittest.TestCase):
    """Tests for get_system_platform."""

    def test_platform_mapping(self):
        cases = {"Windows": "windows", "Linux": "linux", "Darwin": "linux", "SunOS": "unknown"}
        for system, expected in cases.items():
            with self.subTest(system=system), patch("scadm.installer.platform.system", return_value=system):
                self.assertEqual(get_system_platform(), expected)


class FindOpenscadExeTests(unittest.TestCase):
    """Tests for find_openscad_exe."""

    def _find(self, os_name, files):
        with tempfile.TemporaryDirectory() as tmpdir:
            install_dir = Path(tmpdir)
            for name in files:
                (install_dir / name).write_text("", encoding="utf-8")
            with patch("scadm.installer.get_system_platform", return_value=os_name):
                exe = find_openscad_exe(install_dir)
            return exe.name if exe else None

    def test_windows_prefers_com(self):
        self.assertEqual(self._find("windows", ["openscad.com", "openscad.exe"]), "openscad.com")

    def test_windows_falls_back_to_exe(self):
        self.assertEqual(self._find("windows", ["openscad.exe"]), "openscad.exe")

    def test_linux_prefers_symlink(self):
        self.assertEqual(self._find("linux", ["openscad", "OpenSCAD.AppImage"]), "openscad")

    def test_linux_appimage(self):
        self.assertEqual(self._find("linux", ["OpenSCAD.AppImage"]), "OpenSCAD.AppImage")

    def test_linux_versioned_appimage(self):
        files = ["OpenSCAD-2026.02.AppImage", "OpenSCAD-2026.01.AppImage"]
        self.assertEqual(self._find("linux", files), "OpenSCAD-2026.01.AppImage")

    def test_not_found(self):
        self.assertIsNone(self._find("linux", []))
        self.assertIsNone(self._find("windows", []))


class GetOpenscadConfigAutoRootTests(unittest.TestCase):
    """Tests for get_openscad_config without an explicit root."""

    @patch("scadm.installer.get_workspace_root", side_effect=FileNotFoundError)
    def test_defaults_without_workspace(self, _):
        self.assertEqual(get_openscad_config(), {"type": "nightly", "version": "latest"})

    @patch("scadm.installer.resolve_version", return_value="2026.01.01")
    @patch("scadm.installer.get_workspace_root", side_effect=FileNotFoundError)
    def test_version_without_workspace_has_no_cache_dir(self, _, mock_resolve):
        self.assertEqual(get_openscad_version(os_name="windows"), "2026.01.01")
        mock_resolve.assert_called_once_with("nightly", "latest", "windows", install_dir=None, force=False)


class GetOpenscadVersionAutoRootTests(unittest.TestCase):
    """get_openscad_version reads config and cache location from the detected workspace."""

    @patch("scadm.installer.resolve_version", autospec=True, return_value="2021.01")
    def test_uses_detected_workspace(self, mock_resolve):
        with tempfile.TemporaryDirectory() as tmpdir:
            root = Path(tmpdir)
            data = {"openscad": {"type": "stable", "version": "latest"}}
            (root / "scadm.json").write_text(json.dumps(data), encoding="utf-8")
            with patch("scadm.installer.get_workspace_root", return_value=root):
                self.assertEqual(get_openscad_version(os_name="windows", force=True), "2021.01")
        mock_resolve.assert_called_once_with(
            "stable", "latest", "windows", install_dir=root / "bin" / "openscad", force=True
        )


class GetInstalledVersionFromBinaryTests(unittest.TestCase):
    """Tests for the legacy binary fallback of get_installed_openscad_version."""

    def _run(self, os_name, exe_name, output=None, side_effect=None):
        with tempfile.TemporaryDirectory() as tmpdir:
            install_dir = Path(tmpdir)
            (install_dir / exe_name).write_text("", encoding="utf-8")
            result = MagicMock(stdout="", stderr=output or "")
            with patch("scadm.installer.subprocess.run", return_value=result, side_effect=side_effect) as mock_run:
                version = get_installed_openscad_version(install_dir, os_name)
            return version, mock_run

    def test_parses_linux_binary(self):
        version, mock_run = self._run("linux", "openscad", "OpenSCAD version 2026.04.16.ai123\n")
        self.assertEqual(version, "2026.04.16.ai123")
        (cmd,), kwargs = mock_run.call_args
        self.assertEqual(cmd[1:], ["--version"])
        self.assertTrue(cmd[0].endswith("openscad"))
        self.assertEqual(kwargs, {"capture_output": True, "text": True, "check": False})

    def test_parses_linux_appimage(self):
        version, _ = self._run("linux", "OpenSCAD.AppImage", "OpenSCAD version 2021.01.01")
        self.assertEqual(version, "2021.01.01")

    def test_parses_windows_exe(self):
        version, _ = self._run("windows", "openscad.exe", "OpenSCAD version 2026.04.16")
        self.assertEqual(version, "2026.04.16")

    def test_unparseable_output(self):
        version, _ = self._run("linux", "openscad", "garbage")
        self.assertIsNone(version)

    def test_exec_error(self):
        version, _ = self._run("linux", "openscad", side_effect=OSError("exec format error"))
        self.assertIsNone(version)


class InstallOpenscadWindowsTests(unittest.TestCase):
    """Tests for install_openscad_windows."""

    def test_extracts_nested_zip(self):
        archive = _zip_bytes({"openscad-2026/openscad.exe": "exe", "openscad-2026/libraries/x.scad": "x"})
        with tempfile.TemporaryDirectory() as tmpdir:
            install_dir = Path(tmpdir)
            with patch("scadm.installer.urllib.request.urlretrieve", side_effect=_fake_download(archive)) as dl:
                self.assertTrue(install_openscad_windows(install_dir, "2026.01.01", nightly=True))
            self.assertIn("/snapshots/OpenSCAD-2026.01.01-x86-64.zip", dl.call_args.args[0])
            self.assertTrue((install_dir / "openscad.exe").exists())
            self.assertTrue((install_dir / "libraries" / "x.scad").exists())
            self.assertFalse((install_dir / "temp_extract").exists())
            self.assertFalse((install_dir / "openscad-2026.01.01.zip").exists())

    def test_extracts_flat_zip_stable_url(self):
        archive = _zip_bytes({"openscad.exe": "exe", "README.txt": "r"})
        with tempfile.TemporaryDirectory() as tmpdir:
            install_dir = Path(tmpdir)
            with patch("scadm.installer.urllib.request.urlretrieve", side_effect=_fake_download(archive)) as dl:
                self.assertTrue(install_openscad_windows(install_dir, "2021.01", nightly=False))
            self.assertEqual(dl.call_args.args[0], "https://files.openscad.org/OpenSCAD-2021.01-x86-64.zip")
            self.assertTrue((install_dir / "openscad.exe").exists())

    def test_extracts_zip_with_single_top_level_file(self):
        archive = _zip_bytes({"openscad.exe": "exe"})
        with tempfile.TemporaryDirectory() as tmpdir:
            install_dir = Path(tmpdir)
            with patch("scadm.installer.urllib.request.urlretrieve", side_effect=_fake_download(archive)):
                self.assertTrue(install_openscad_windows(install_dir, "2021.01", nightly=False))
            self.assertEqual((install_dir / "openscad.exe").read_text(encoding="utf-8"), "exe")

    @patch("scadm.installer.download_file", return_value=False)
    def test_download_failure(self, _):
        with tempfile.TemporaryDirectory() as tmpdir:
            self.assertFalse(install_openscad_windows(Path(tmpdir), "2021.01", nightly=False))

    def test_bad_zip(self):
        with tempfile.TemporaryDirectory() as tmpdir:
            with patch("scadm.installer.urllib.request.urlretrieve", side_effect=_fake_download(b"not a zip")):
                self.assertFalse(install_openscad_windows(Path(tmpdir), "2021.01", nightly=False))


class InstallOpenscadLinuxTests(unittest.TestCase):
    """Tests for install_openscad_linux."""

    @unittest.skipIf(os.name == "nt", "POSIX exec bit and symlinks")
    def test_installs_executable_appimage_and_symlink(self):
        with tempfile.TemporaryDirectory() as tmpdir:
            install_dir = Path(tmpdir)
            (install_dir / "openscad").write_text("stale", encoding="utf-8")
            with patch("scadm.installer.urllib.request.urlretrieve", side_effect=_fake_download(b"elf")) as dl:
                self.assertTrue(install_openscad_linux(install_dir, "2026.01.01", nightly=True))
            self.assertEqual(
                dl.call_args.args[0], "https://files.openscad.org/snapshots/OpenSCAD-2026.01.01-x86_64.AppImage"
            )
            appimage = install_dir / "OpenSCAD.AppImage"
            self.assertTrue(os.access(appimage, os.X_OK))
            self.assertTrue((install_dir / "openscad").is_symlink())
            self.assertEqual(os.readlink(install_dir / "openscad"), "OpenSCAD.AppImage")

    def test_stable_url_and_symlink_failure_is_not_fatal(self):
        with tempfile.TemporaryDirectory() as tmpdir:
            install_dir = Path(tmpdir)
            with (
                patch("scadm.installer.urllib.request.urlretrieve", side_effect=_fake_download(b"elf")) as dl,
                patch("scadm.installer.os.symlink", side_effect=OSError("no symlinks")),
            ):
                self.assertTrue(install_openscad_linux(install_dir, "2021.01", nightly=False))
            self.assertEqual(dl.call_args.args[0], "https://files.openscad.org/OpenSCAD-2021.01-x86_64.AppImage")

    @patch("scadm.installer.download_file", return_value=False)
    def test_download_failure(self, _):
        with tempfile.TemporaryDirectory() as tmpdir:
            self.assertFalse(install_openscad_linux(Path(tmpdir), "2021.01", nightly=False))


class InstallOpenscadTests(unittest.TestCase):
    """Tests for the install_openscad orchestration."""

    def setUp(self):
        self._tmp = tempfile.TemporaryDirectory()  # pylint: disable=consider-using-with
        self.root = Path(self._tmp.name)
        config = {"openscad": {"type": "nightly", "version": "latest"}, "dependencies": []}
        (self.root / "scadm.json").write_text(json.dumps(config), encoding="utf-8")
        self.install_dir = self.root / "bin" / "openscad"
        patches = {
            "platform": patch("scadm.installer.get_system_platform", return_value="linux"),
            "resolve": patch("scadm.installer.resolve_version", autospec=True, return_value="2026.02.02"),
            "linux": patch("scadm.installer.install_openscad_linux", autospec=True, return_value=True),
            "windows": patch("scadm.installer.install_openscad_windows", autospec=True, return_value=True),
        }
        self.mocks = {name: p.start() for name, p in patches.items()}
        self.addCleanup(patch.stopall)
        self.addCleanup(self._tmp.cleanup)

    def _set_installed(self, version):
        self.install_dir.mkdir(parents=True, exist_ok=True)
        _write_installed_version(self.install_dir, version)

    def test_unsupported_platform(self):
        self.mocks["platform"].return_value = "unknown"
        self.assertFalse(install_openscad(workspace_root=self.root))

    def test_fresh_install_writes_marker(self):
        self.assertTrue(install_openscad(workspace_root=self.root))
        self.mocks["resolve"].assert_called_once_with(
            "nightly", "latest", "linux", install_dir=self.install_dir, force=False
        )
        self.mocks["linux"].assert_called_once_with(self.install_dir, "2026.02.02", True)
        self.assertEqual(get_installed_openscad_version(self.install_dir, "linux"), "2026.02.02")

    def test_windows_install(self):
        self.mocks["platform"].return_value = "windows"
        self.assertTrue(install_openscad(workspace_root=self.root))
        self.mocks["resolve"].assert_called_once_with(
            "nightly", "latest", "windows", install_dir=self.install_dir, force=False
        )
        self.mocks["windows"].assert_called_once_with(self.install_dir, "2026.02.02", True)
        self.mocks["linux"].assert_not_called()

    def test_failed_install_writes_no_marker(self):
        self.mocks["linux"].return_value = False
        self.assertFalse(install_openscad(workspace_root=self.root))
        self.assertFalse((self.install_dir / ".installed-version").exists())

    def test_up_to_date_skips_install(self):
        self._set_installed("2026.02.02")
        self.assertTrue(install_openscad(workspace_root=self.root))
        self.mocks["linux"].assert_not_called()

    def test_force_reinstalls_and_cleans(self):
        self._set_installed("2026.02.02")
        (self.install_dir / "stale.txt").write_text("x", encoding="utf-8")
        self.assertTrue(install_openscad(force=True, workspace_root=self.root))
        self.mocks["linux"].assert_called_once()
        self.assertFalse((self.install_dir / "stale.txt").exists())

    def test_check_only_up_to_date(self):
        self._set_installed("2026.02.02")
        self.assertTrue(install_openscad(check_only=True, workspace_root=self.root))
        self.mocks["linux"].assert_not_called()

    def test_windows_checks_installed_windows_binary(self):
        self.mocks["platform"].return_value = "windows"
        with patch("scadm.installer.get_installed_openscad_version", return_value="2026.02.02") as installed:
            self.assertTrue(install_openscad(check_only=True, workspace_root=self.root))
        installed.assert_called_once_with(self.install_dir, "windows")

    def test_check_only_outdated(self):
        self._set_installed("2026.01.01")
        self.assertFalse(install_openscad(check_only=True, workspace_root=self.root))
        self.mocks["linux"].assert_not_called()

    def test_check_only_not_installed(self):
        self.assertFalse(install_openscad(check_only=True, workspace_root=self.root))

    def test_info_does_not_install(self):
        with patch("scadm.installer._show_version_info", autospec=True) as show:
            self.assertTrue(install_openscad(info=True, force=True, workspace_root=self.root))
        show.assert_called_once_with({"type": "nightly", "version": "latest"}, self.install_dir, "linux", True)
        self.mocks["linux"].assert_not_called()

    def test_auto_detects_workspace(self):
        (self.root / "scadm.json").write_text(
            json.dumps({"openscad": {"type": "stable", "version": "2021.01"}}), encoding="utf-8"
        )
        with patch("scadm.installer.get_workspace_root", return_value=self.root):
            self.assertTrue(install_openscad())
        self.mocks["resolve"].assert_called_once_with(
            "stable", "2021.01", "linux", install_dir=self.install_dir, force=False
        )
        self.mocks["linux"].assert_called_once_with(self.install_dir, "2026.02.02", False)


class ShowVersionInfoTests(unittest.TestCase):
    """Tests for _show_version_info."""

    def _logged(self, config, resolve_side_effect=None, installed=None):
        with (
            tempfile.TemporaryDirectory() as tmpdir,
            patch(
                "scadm.installer.resolve_version",
                autospec=True,
                return_value="2026.03.03",
                side_effect=resolve_side_effect,
            ) as resolve,
            self.assertLogs("scadm.installer", level="INFO") as logs,
        ):
            if installed:
                _write_installed_version(Path(tmpdir), installed)
            _show_version_info(config, Path(tmpdir), "windows", force=True)
            self.resolve_call = resolve.call_args
            self.install_dir = Path(tmpdir)
        return "\n".join(logs.output)

    def test_latest_shows_resolved(self):
        output = self._logged({"type": "nightly", "version": "latest"})
        self.assertIn("Resolved version:   2026.03.03", output)
        self.assertIn("Installed version:  not installed", output)
        self.assertEqual(
            self.resolve_call, (("nightly", "latest", "windows"), {"install_dir": self.install_dir, "force": True})
        )

    def test_shows_installed_version(self):
        output = self._logged({"type": "stable", "version": "2021.01"}, installed="2021.01")
        self.assertIn("Installed version:  2021.01", output)

    def test_resolve_error_is_reported(self):
        output = self._logged({"type": "nightly", "version": "latest"}, RuntimeError("offline"))
        self.assertIn("unavailable: offline", output)

    def test_pinned_skips_resolution(self):
        output = self._logged({"type": "stable", "version": "2021.01"})
        self.assertNotIn("Resolved version", output)


class InstallLibraryTests(unittest.TestCase):
    """Tests for get_installed_lib_version and install_library."""

    DEP = {"name": "BOSL2", "repository": "BelfrySCAD/BOSL2", "version": "v2.0.1"}

    def setUp(self):
        self._tmp = tempfile.TemporaryDirectory()  # pylint: disable=consider-using-with
        self.addCleanup(self._tmp.cleanup)
        self.libs = Path(self._tmp.name) / "libraries"
        self.libs.mkdir()
        cwd = patch("scadm.installer.Path.cwd", return_value=Path(self._tmp.name))
        cwd.start()
        self.addCleanup(cwd.stop)

    def test_version_none_when_missing(self):
        self.assertIsNone(get_installed_lib_version(self.libs / "BOSL2"))

    def test_installs_and_strips_top_dir(self):
        archive = _tar_gz_bytes({"BOSL2-2.0.1/std.scad": "std", "BOSL2-2.0.1/sub/a.scad": "a", "top.txt": "t"})
        with patch("scadm.installer.urllib.request.urlretrieve", side_effect=_fake_download(archive)) as dl:
            self.assertTrue(install_library(self.DEP, self.libs))
        self.assertEqual(dl.call_args.args[0], "https://github.com/BelfrySCAD/BOSL2/archive/v2.0.1.tar.gz")
        lib = self.libs / "BOSL2"
        self.assertEqual((lib / "std.scad").read_text(encoding="utf-8"), "std")
        self.assertTrue((lib / "sub" / "a.scad").exists())
        self.assertEqual((lib / "top.txt").read_text(encoding="utf-8"), "t")
        self.assertEqual(get_installed_lib_version(lib), "v2.0.1")
        self.assertFalse((Path(self._tmp.name) / "BOSL2-v2.0.1.tar.gz").exists())

    def test_up_to_date_skips_download(self):
        (self.libs / "BOSL2").mkdir()
        (self.libs / "BOSL2" / ".version").write_text("v2.0.1\n", encoding="utf-8")
        with patch("scadm.installer.urllib.request.urlretrieve") as dl:
            self.assertTrue(install_library(self.DEP, self.libs))
        dl.assert_not_called()

    def test_update_replaces_old_files(self):
        old = self.libs / "BOSL2"
        old.mkdir()
        (old / ".version").write_text("v1.0.0", encoding="utf-8")
        (old / "removed.scad").write_text("", encoding="utf-8")
        archive = _tar_gz_bytes({"BOSL2/std.scad": "std"})
        with patch("scadm.installer.urllib.request.urlretrieve", side_effect=_fake_download(archive)):
            self.assertTrue(install_library(self.DEP, self.libs))
        self.assertFalse((old / "removed.scad").exists())
        self.assertEqual(get_installed_lib_version(old), "v2.0.1")

    def test_unknown_source(self):
        with patch("scadm.installer.urllib.request.urlretrieve") as dl:
            self.assertFalse(install_library({**self.DEP, "source": "gitlab"}, self.libs))
        dl.assert_not_called()

    def test_explicit_github_source(self):
        archive = _tar_gz_bytes({"BOSL2/std.scad": "std"})
        with patch("scadm.installer.urllib.request.urlretrieve", side_effect=_fake_download(archive)):
            self.assertTrue(install_library({**self.DEP, "source": "github"}, self.libs))

    def test_rejects_path_traversal(self):
        archive = _tar_gz_bytes({"BOSL2/../../evil.scad": "x"})
        with patch("scadm.installer.urllib.request.urlretrieve", side_effect=_fake_download(archive)):
            self.assertFalse(install_library(self.DEP, self.libs))
        self.assertFalse((Path(self._tmp.name) / "evil.scad").exists())

    def test_download_error_cleans_up(self):
        def _partial(_url, dest):
            Path(dest).write_bytes(b"partial")
            raise urllib.error.URLError("reset")

        with patch("scadm.installer.urllib.request.urlretrieve", side_effect=_partial):
            self.assertFalse(install_library(self.DEP, self.libs))
        self.assertFalse((Path(self._tmp.name) / "BOSL2-v2.0.1.tar.gz").exists())

    def test_bad_archive(self):
        with patch("scadm.installer.urllib.request.urlretrieve", side_effect=_fake_download(b"not a tarball")):
            self.assertFalse(install_library(self.DEP, self.libs))


class InstallLibrariesTests(unittest.TestCase):
    """Tests for install_libraries."""

    def _workspace(self, tmpdir, content):
        root = Path(tmpdir)
        text = content if isinstance(content, str) else json.dumps(content)
        (root / "scadm.json").write_text(text, encoding="utf-8")
        return root

    def test_missing_file(self):
        with tempfile.TemporaryDirectory() as tmpdir:
            self.assertFalse(install_libraries(workspace_root=Path(tmpdir)))

    def test_invalid_json(self):
        with tempfile.TemporaryDirectory() as tmpdir:
            self.assertFalse(install_libraries(workspace_root=self._workspace(tmpdir, "{nope")))

    @patch("scadm.installer.install_library")
    def test_missing_required_fields(self, mock_install):
        with tempfile.TemporaryDirectory() as tmpdir:
            root = self._workspace(tmpdir, {"dependencies": [{"name": "x", "version": "1"}]})
            self.assertFalse(install_libraries(workspace_root=root))
        mock_install.assert_not_called()

    @patch("scadm.installer.install_library", side_effect=[True, False])
    def test_installs_each_and_reports_failure(self, mock_install):
        deps = [
            {"name": "a", "repository": "o/a", "version": "1"},
            {"name": "b", "repository": "o/b", "version": "2"},
        ]
        with tempfile.TemporaryDirectory() as tmpdir:
            root = self._workspace(tmpdir, {"dependencies": deps})
            self.assertFalse(install_libraries(force=True, workspace_root=root))
            self.assertTrue((root / "bin" / "openscad" / "libraries").is_dir())
        libraries_dir = Path(tmpdir) / "bin" / "openscad" / "libraries"
        self.assertEqual(
            mock_install.call_args_list,
            [call(deps[0], libraries_dir, force=True), call(deps[1], libraries_dir, force=True)],
        )

    @patch("scadm.installer.install_library")
    def test_check_only(self, mock_install):
        deps = [
            {"name": "a", "repository": "o/a", "version": "1"},
            {"name": "b", "repository": "o/b", "version": "2"},
        ]
        with tempfile.TemporaryDirectory() as tmpdir:
            root = self._workspace(tmpdir, {"dependencies": deps})
            lib_a = root / "bin" / "openscad" / "libraries" / "a"
            lib_a.mkdir(parents=True)
            (lib_a / ".version").write_text("1", encoding="utf-8")
            self.assertFalse(install_libraries(check_only=True, workspace_root=root))
            (root / "bin" / "openscad" / "libraries" / "b").mkdir()
            (root / "bin" / "openscad" / "libraries" / "b" / ".version").write_text("2", encoding="utf-8")
            self.assertTrue(install_libraries(check_only=True, workspace_root=root))
        mock_install.assert_not_called()

    @patch("scadm.installer.install_library", return_value=True)
    def test_all_succeed_and_missing_key_means_none(self, mock_install):
        dep = {"name": "a", "repository": "o/a", "version": "1"}
        with tempfile.TemporaryDirectory() as tmpdir:
            self.assertTrue(install_libraries(workspace_root=self._workspace(tmpdir, {"dependencies": [dep]})))
        with tempfile.TemporaryDirectory() as tmpdir:
            self.assertTrue(install_libraries(workspace_root=self._workspace(tmpdir, {})))
        mock_install.assert_called_once()

    def test_auto_detects_workspace(self):
        with tempfile.TemporaryDirectory() as tmpdir:
            root = self._workspace(tmpdir, {"dependencies": []})
            with patch("scadm.installer.get_workspace_root", return_value=root):
                self.assertTrue(install_libraries())

    @patch("scadm.installer.install_library", return_value=True)
    def test_repeated_install_is_not_forced(self, mock_install):
        dep = {"name": "a", "repository": "o/a", "version": "1"}
        with tempfile.TemporaryDirectory() as tmpdir:
            root = self._workspace(tmpdir, {"dependencies": [dep]})
            libraries_dir = root / "bin" / "openscad" / "libraries"
            self.assertTrue(install_libraries(workspace_root=root))
            self.assertTrue(install_libraries(workspace_root=root))
        self.assertEqual(mock_install.call_args_list, [call(dep, libraries_dir, force=False)] * 2)

    def test_check_names_the_outdated_library(self):
        dep = {"name": "BOSL2", "repository": "o/a", "version": "1"}
        with tempfile.TemporaryDirectory() as tmpdir, self.assertLogs("scadm.installer", "WARNING") as logs:
            install_libraries(check_only=True, workspace_root=self._workspace(tmpdir, {"dependencies": [dep]}))
        self.assertIn("BOSL2", logs.output[0])


class GetOpenscadEnvTests(unittest.TestCase):
    """Tests for get_openscad_env."""

    def test_sets_paths_and_keeps_environment(self):
        with patch.dict(os.environ, {"KEEP": "me", "OPENSCADPATH": "old", "OPENSCAD_FONT_PATH": "old"}):
            env = get_openscad_env(Path("bin"))
        self.assertEqual(env["KEEP"], "me")
        self.assertEqual(env["OPENSCADPATH"], str(Path("bin") / "libraries"))
        self.assertEqual(env["OPENSCAD_FONT_PATH"], str(Path("bin") / "fonts"))


class InstallFontTests(unittest.TestCase):
    """Tests for get_installed_font_version and install_font."""

    FONT = {
        "name": "Orbitron Black",
        "repository": "theleagueof/orbitron",
        "version": "abc",
        "path": "ttf/Orbitron Black.ttf",
        "license": "Open Font License.markdown",
    }

    def setUp(self):
        tmp = tempfile.TemporaryDirectory()  # pylint: disable=consider-using-with  # closed by addCleanup
        self.addCleanup(tmp.cleanup)
        self.fonts = Path(tmp.name) / "openscad" / "fonts"
        self.dir = self.fonts / "Orbitron Black"

    def _install(self, font=None, force=False):
        with patch("scadm.installer.urllib.request.urlretrieve", side_effect=_fake_download(b"font")) as retrieve:
            result = install_font(font or self.FONT, self.fonts, force=force)
        return result, [args[0][0] for args in retrieve.call_args_list]

    def test_downloads_font_and_license(self):
        base = "https://raw.githubusercontent.com/theleagueof/orbitron/abc/"
        self.assertEqual(
            self._install(), (True, [base + "ttf/Orbitron%20Black.ttf", base + "Open%20Font%20License.markdown"])
        )
        self.assertEqual(
            sorted(path.name for path in self.dir.iterdir()),
            [".version", "Open Font License.markdown", "Orbitron Black.ttf"],
        )
        self.assertEqual(get_installed_font_version(self.FONT, self.fonts), "abc")

    def test_license_and_source_are_optional(self):
        font = {key: value for key, value in self.FONT.items() if key != "license"}
        self.assertTrue(self._install(font)[0])
        self.assertTrue(self._install({**font, "name": "other", "source": "github"})[0])
        self.assertEqual(sorted(path.name for path in self.dir.iterdir()), [".version", "Orbitron Black.ttf"])

    def test_up_to_date_skips_download(self):
        self._install()
        self.assertEqual(self._install(), (True, []))
        with patch("scadm.installer.urllib.request.urlretrieve") as retrieve:
            self.assertTrue(install_font(self.FONT, self.fonts))
        retrieve.assert_not_called()
        self.assertEqual(len(self._install(force=True)[1]), 2)

    def test_missing_file_reinstalls(self):
        for name in ("Orbitron Black.ttf", "Open Font License.markdown"):
            self._install()
            (self.dir / name).unlink()
            self.assertIsNone(get_installed_font_version(self.FONT, self.fonts), name)

    def test_downloads_next_to_the_installed_fonts(self):
        """A rename from the system's temp directory fails across drives."""
        with patch("scadm.installer.download_file", return_value=True) as download:
            self.assertTrue(install_font(self.FONT, self.fonts))
        for args in download.call_args_list:
            self.assertIn(self.fonts, args[0][1].parents)

    def test_changed_path_or_version_replaces_old_files(self):
        self._install()
        self.assertTrue(self._install({**self.FONT, "path": "Orbitron Bold.ttf"})[0])
        self.assertFalse((self.dir / "Orbitron Black.ttf").exists())
        self.assertTrue((self.dir / "Orbitron Bold.ttf").exists())
        self.assertEqual(len(self._install({**self.FONT, "path": "Orbitron Bold.ttf", "version": "def"})[1]), 2)

    def test_same_file_name_from_elsewhere_reinstalls(self):
        self._install()
        for change in ({"path": "otf/Orbitron Black.ttf"}, {"repository": "fork/orbitron"}):
            font = {**self.FONT, **change}
            self.assertIsNone(get_installed_font_version(font, self.fonts))
            self.assertEqual(len(self._install(font)[1]), 2)
            self.assertEqual(get_installed_font_version(font, self.fonts), "abc")

    def test_outdated_font_reports_its_version(self):
        self._install()
        self.assertEqual(get_installed_font_version({**self.FONT, "version": "def"}, self.fonts), "abc")

    def test_name_must_be_a_folder_name(self):
        outside = self.fonts.parent / "keep"
        outside.mkdir(parents=True)
        for name in ("", ".", "..", "../keep", "a/b", str(outside)):
            self.assertEqual(self._install({**self.FONT, "name": name}, force=True), (False, []), name)
        self.assertTrue(outside.exists())

    def test_unknown_source_keeps_installed_font(self):
        self._install()
        self.assertEqual(self._install({**self.FONT, "source": "gitlab", "version": "def"}), (False, []))
        self.assertTrue((self.dir / "Orbitron Black.ttf").exists())

    def test_failed_download_is_not_installed(self):
        with patch("scadm.installer.urllib.request.urlretrieve", side_effect=urllib.error.URLError("offline")):
            self.assertFalse(install_font(self.FONT, self.fonts))
        self.assertIsNone(get_installed_font_version(self.FONT, self.fonts))

    def test_failed_update_keeps_installed_font(self):
        self._install()
        update = {**self.FONT, "version": "def"}
        with patch("scadm.installer.download_file", side_effect=[True, False]):
            self.assertFalse(install_font(update, self.fonts))
        with patch("scadm.installer.download_file", side_effect=OSError("disk full")):
            self.assertFalse(install_font(update, self.fonts))
        self.assertEqual((self.dir / "Orbitron Black.ttf").read_bytes(), b"font")
        self.assertEqual(get_installed_font_version(self.FONT, self.fonts), "abc")
        self.assertEqual([path.name for path in self.fonts.iterdir()], ["Orbitron Black"])


class InstallFontsTests(unittest.TestCase):
    """Tests for install_fonts."""

    FONTS = [{"name": name, "repository": "o/r", "version": "1", "path": f"{name}.ttf"} for name in ("a", "b")]

    def setUp(self):
        tmp = tempfile.TemporaryDirectory()  # pylint: disable=consider-using-with  # closed by addCleanup
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        self.fonts_dir = self.root / "bin" / "openscad" / "fonts"
        patcher = patch("scadm.installer.install_font", return_value=True)
        self.mock_install = patcher.start()
        self.addCleanup(patcher.stop)

    def _write(self, config):
        (self.root / "scadm.json").write_text(json.dumps(config), encoding="utf-8")

    def test_missing_file(self):
        self.assertFalse(install_fonts(workspace_root=self.root))

    def test_no_fonts(self):
        self._write({"dependencies": []})
        self.assertTrue(install_fonts(workspace_root=self.root))
        self.mock_install.assert_not_called()

    def test_missing_required_fields(self):
        for field in ("name", "repository", "version", "path"):
            self._write({"fonts": [{key: value for key, value in self.FONTS[0].items() if key != field}]})
            self.assertFalse(install_fonts(workspace_root=self.root), field)
        self.mock_install.assert_not_called()

    def test_installs_each_and_reports_failure(self):
        self.mock_install.side_effect = [False, True]
        self._write({"fonts": self.FONTS})
        self.assertFalse(install_fonts(force=True, workspace_root=self.root))
        self.assertEqual(
            self.mock_install.call_args_list, [call(font, self.fonts_dir, force=True) for font in self.FONTS]
        )

    def test_check_only(self):
        self._write({"fonts": self.FONTS})
        for font in self.FONTS:
            with self.assertLogs("scadm.installer", "WARNING") as logs:
                self.assertFalse(install_fonts(check_only=True, workspace_root=self.root))
            self.assertIn(f"{font['name']}: ", logs.output[0])
            directory = self.fonts_dir / font["name"]
            directory.mkdir(parents=True)
            url = f"https://raw.githubusercontent.com/o/r/1/{font['path']}"
            (directory / ".version").write_text(f"1\n{url}", encoding="utf-8")
            (directory / font["path"]).touch()
        self.assertTrue(install_fonts(check_only=True, workspace_root=self.root))
        self.mock_install.assert_not_called()

    def test_auto_detects_workspace(self):
        self._write({"fonts": self.FONTS})
        with patch("scadm.installer.get_workspace_root", return_value=self.root):
            self.assertTrue(install_fonts())
        self.mock_install.assert_called_with(self.FONTS[1], self.fonts_dir, force=False)


if __name__ == "__main__":
    unittest.main()

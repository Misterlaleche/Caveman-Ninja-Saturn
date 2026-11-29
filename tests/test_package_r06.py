from copy import deepcopy
from pathlib import Path
import sys
import tempfile
import unittest

from PIL import Image

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))
import package_r06 as package


class ReleaseGateTests(unittest.TestCase):
    def test_oracle_requires_current_guest_dependencies_even_if_audio_changed(self):
        guest = {"board.c": "board", "board.h": "header", "deco104_table.inc": "table",
                 "cadence.h": "cadence", "core/ops.c": "core", "native_sprite.inc": "sprite"}
        current = {"src/" + name: digest for name, digest in guest.items()}
        current["src/sound.c"] = "new sound"
        recorded = {**guest, "sound.c": "old sound"}
        package.cpu_sources(current, recorded)
        for name in ("native_sprite.inc", "core/ops.c", "cadence.h"):
            with self.subTest(name=name), self.assertRaisesRegex(ValueError, "Stale CPU"):
                package.cpu_sources(current, {**recorded, name: "stale"})
        del recorded["board.h"]
        with self.assertRaisesRegex(ValueError, "Stale CPU"):
            package.cpu_sources(current, recorded)

    def test_catalog_rejects_substituted_effect_command_and_preserved_payload(self):
        music = [4, 5, 6, 7, 9, 10, 11, 12, 13, 14, 15, 16]
        old_fx = [18, 19, 20, 24, 25, 26, 27, 28, 29, 30, 32, 36, 44, 45,
                  64, 68, 69, 72, 73, 97]
        new_fx = [23, 33, 34, 35, 39, 42, 46, 52, 54, 55, 56, 58, 59, 62, 63,
                  70, 74, 76, 78, 81, 86, 88]
        old = [self.asset(i, "music") for i in music] + [self.asset(i) for i in old_fx]
        new = old + [self.asset(i) for i in new_fx]
        package.audio_catalog(new, old, self.payload(new))
        wrong_effect = new[:-1] + [self.asset(89)]
        with self.assertRaisesRegex(ValueError, "effect command set"):
            package.audio_catalog(wrong_effect, old, self.payload(wrong_effect))
        changed = deepcopy(new)
        changed[0]["sha256"] = "f" * 64
        with self.assertRaisesRegex(ValueError, "R05 payload changed"):
            package.audio_catalog(changed, old, self.payload(changed))
        changed_payload = self.payload(new)
        changed_payload["F58.PCM"]["bytes"] += 1
        with self.assertRaisesRegex(ValueError, "Audio catalog mismatch"):
            package.audio_catalog(new, old, changed_payload)

    def test_retail_requires_all_cache_and_launch_checks(self):
        keys = ("process_exited_cleanly", "application_running_without_load_error",
                "requested_tick_reached", "native_320x240_noninterlaced",
                "video_without_reported_losses", "assets_without_reported_losses",
                "stream_cache_without_failures", "stream_disc_without_failures",
                "audio_backend_ready", "audio_transport_without_losses", "audio_commands_have_assets",
                "audio_music_and_effects_exercised", "launched_inputs_unchanged",
                "fx_cache_versioned_telemetry", "fx_cache_within_main_ram_budget",
                "fx_cache_loaded_without_failures", "fx_copied_pool_has_music_reservation")
        package.native_checks(dict.fromkeys(keys, True), clean_audio=True)
        for name in keys:
            incomplete = dict.fromkeys(keys, True)
            del incomplete[name]
            with self.subTest(name=name), self.assertRaisesRegex(ValueError, "Failed or missing checks"):
                package.native_checks(incomplete, clean_audio=True)

    def test_ghidra_requires_acknowledged_superset_and_actual_instruction_mismatch(self):
        manifest = {"rom_sha256": "original", "processor": "68000:BE:32:default",
                    "language_binding": {"declared_cpu": "68040", "exact_mc68000": False},
                    "superset_analysis_acknowledged": True,
                    "analysis_scope": "acknowledged_68040_superset_rom_analysis"}
        comparison = {"exact_mc68000": False, "fixture_hex": "66ff4e714e75",
                      "ghidra_instruction_bytes": 6, "mc68000_instruction_bytes": 2,
                      "mc68000_execution": {"model": 0, "opcode": 0x66FF, "after_branch": 258,
                                            "after_nop": 260, "branch_exception": 0, "final_exception": 0}}
        package.ghidra_profile(manifest, comparison, "original")
        with self.assertRaisesRegex(ValueError, "68040 superset"):
            package.ghidra_profile({**manifest, "superset_analysis_acknowledged": False},
                                   comparison, "original")
        with self.assertRaisesRegex(ValueError, "66ff branch mismatch"):
            package.ghidra_profile(manifest, {**comparison, "mc68000_instruction_bytes": 6},
                                   "original")

    @staticmethod
    def asset(command, kind="fx"):
        name = f"F{command:02X}.PCM" if kind == "fx" else f"M{command:02X}.WAV"
        return {"command": command, "kind": kind, "filename": name, "bytes": command * 2,
                "sha256": f"{command:064x}"}

    @staticmethod
    def payload(assets):
        return {r["filename"]: {"bytes": r["bytes"], "sha256": r["sha256"]} for r in assets}


class BenchmarkReceiptTests(unittest.TestCase):
    def setUp(self):
        self.words = (
            0x434E4231, 600, 1500, 300, 2000, 0xF04EAD09, 0x1164, 0xFFFFFFF0, 0xFFF7, 0xFFF7, 22,
            0x434E4231, 1200, 2700, 900, 4400, 0x5F56553D, 0x1168, 0, 0xFFFF, 0xFFF7, 19,
        )
        self.events = {600: "f04ead09", 1200: "5f56553d"}
        self.report = {
            "checkpoints": [
                {"valid": 0x434E4231, "tick": 600, "logic_total_ms": 1500, "video_total_ms": 300,
                 "elapsed_ms": 2000, "state_fnv32": 0xF04EAD09, "pc": 0x1164,
                 "cycles_remaining": 0xFFFFFFF0, "pad": 0xFFF7, "system": 0xFFF7,
                 "capture_cost_ms": 22, "state_fnv32_hex": "f04ead09"},
                {"valid": 0x434E4231, "tick": 1200, "logic_total_ms": 2700, "video_total_ms": 900,
                 "elapsed_ms": 4400, "state_fnv32": 0x5F56553D, "pc": 0x1168,
                 "cycles_remaining": 0, "pad": 0xFFFF, "system": 0xFFF7,
                 "capture_cost_ms": 19, "state_fnv32_hex": "5f56553d"},
            ],
            "expected_host_digests": {"600": "f04ead09", "1200": "5f56553d"},
            "performance": {"first_tick": 600, "last_tick": 1200, "updates": 600,
                            "logic_ms": 1200, "video_ms": 600, "elapsed_ms": 2400,
                            "mean_logic_ms_per_update": 2.0, "mean_video_ms_per_update": 1.0,
                            "updates_per_emulated_second": 250.0,
                            "checkpoint_600_digest_overhead_ms_in_elapsed": 22},
        }

    def verify(self, report):
        self.assertTrue(hasattr(package, "verify_benchmark_report"), "Benchmark report verifier is missing")
        package.verify_benchmark_report(report, self.words, self.events, "integrated")

    def test_accepts_complete_benchmark_and_rejects_changed_raw_fields(self):
        self.verify(self.report)
        for index, original in enumerate(self.report["checkpoints"]):
            for field, value in original.items():
                changed = deepcopy(self.report)
                changed["checkpoints"][index][field] = value + 1 if isinstance(value, int) else "deadbeef"
                with self.subTest(record=index, field=field), self.assertRaisesRegex(ValueError, "checkpoint mismatch"):
                    self.verify(changed)
        changed = deepcopy(self.report)
        changed["checkpoints"].reverse()
        with self.assertRaisesRegex(ValueError, "checkpoint mismatch"):
            self.verify(changed)

    def test_rejects_changed_timing_breakdown_at_same_cadence(self):
        for name in ("logic_ms", "video_ms", "mean_logic_ms_per_update", "mean_video_ms_per_update",
                     "checkpoint_600_digest_overhead_ms_in_elapsed"):
            changed = deepcopy(self.report)
            changed["performance"][name] += 1
            with self.subTest(field=name), self.assertRaisesRegex(ValueError, "timing breakdown"):
                self.verify(changed)


class FrozenComparisonTests(unittest.TestCase):
    def test_uses_original_graphics_and_rejects_substituted_pngs(self):
        self.assertTrue(hasattr(package, "verify_frozen_images"), "Frozen image verifier is missing")
        snapshot = {"ctrl": [[0] * 8 for _ in range(2)], "map": [[0] * 2048 for _ in range(4)],
                    "row": [[0] * 1024 for _ in range(4)], "pal": [0] * 4096,
                    "display": [0] * 1024, "ticks": 40000}
        snapshot["ctrl"][0][5:7] = [0x80, 0x80]
        snapshot["map"][0][124] = 1
        snapshot["pal"][2:4] = [0x8A, 0x591B]
        snapshot["pal"][1024:1026] = [0xB5, 0x526D]
        graphics = {"chars": bytes(32) + b"\x11" * 32,
                    "tiles1": bytes(128), "tiles2": bytes(128), "sprites1": bytes(128)}

        # PF1 tile at column 60, row 1 appears at the 320-wide viewport origin.
        viewport = Image.new("RGB", (320, 240), (104, 80, 176))
        viewport.paste((24, 88, 136), (0, 0, 8, 8))
        screenshot = Image.new("RGB", (341, 240), (16, 24, 32))
        screenshot.paste(viewport, (11, 0))
        derived = {"reference_rgb555.png": viewport, "native_viewport.png": viewport,
                   "difference.png": Image.new("RGB", (320, 240))}
        with tempfile.TemporaryDirectory() as directory:
            comparison = Path(directory)
            actual_path = comparison / "capture.png"
            screenshot.save(actual_path)
            for name, img in derived.items():
                img.save(comparison / name)
            package.verify_frozen_images(snapshot, graphics, actual_path, comparison)
            screenshot_rgba = screenshot.convert("RGBA")
            screenshot_rgba.putpixel((0, 0), (16, 24, 32, 0))  # Outside the verified crop.
            screenshot_rgba.save(actual_path)
            for name, img in derived.items():
                img.convert("RGBA").save(comparison / name)
            package.verify_frozen_images(snapshot, graphics, actual_path, comparison)
            alpha_inputs = {"capture.png": (screenshot_rgba, (11, 0), "Native screenshot pixels differ"),
                            **{name: (img.convert("RGBA"), (0, 0), name) for name, img in derived.items()}}
            for name, (opaque, pixel, error) in alpha_inputs.items():
                for alpha in (0, 128):
                    changed = opaque.copy()
                    changed.putpixel(pixel, (*opaque.getpixel(pixel)[:3], alpha))
                    changed.save(comparison / name)
                    with self.subTest(image=name, alpha=alpha), self.assertRaisesRegex(ValueError, error):
                        package.verify_frozen_images(snapshot, graphics, actual_path, comparison)
                opaque.save(comparison / name)
            for name, original in derived.items():
                changed = original.copy()
                changed.putpixel((0, 0), (248, 0, 0))
                changed.save(comparison / name)
                with self.subTest(image=name), self.assertRaisesRegex(ValueError, name):
                    package.verify_frozen_images(snapshot, graphics, actual_path, comparison)
                original.save(comparison / name)
            screenshot.putpixel((11, 0), (248, 0, 0))
            screenshot.save(actual_path)
            screenshot.crop((11, 0, 331, 240)).save(comparison / "reference_rgb555.png")
            with self.assertRaisesRegex(ValueError, "Native screenshot pixels differ"):
                package.verify_frozen_images(snapshot, graphics, actual_path, comparison)

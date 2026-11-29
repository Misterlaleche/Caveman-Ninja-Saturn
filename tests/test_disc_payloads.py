"""Guard real disc payload selection against stale/missing/conflicting resources."""
from pathlib import Path
import sys
import tempfile
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))
from build_saturn import application_inputs_sha256, disc_inputs, stage_disc_files


class DiscPayloadTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)
        self.program = self.root / "maincpu.bin"
        self.program.write_bytes(bytes(0xc0000))
        self.bank = self.root / "bank.bin"
        self.bank.write_bytes(b"selected-bank")
        self.graph = self.root / "graphics.bin"
        self.graph.write_bytes(b"CNJGS01\0" + bytes(2048 - 8))
        self.audio = self.root / "audio"
        self.audio.mkdir()
        (self.audio / "F1E.PCM").write_bytes(b"effect-pcm")
        (self.audio / "M05.WAV").write_bytes(b"music-wav")
        (self.audio / "manifest.json").write_text("{}")

    def test_exact_classic_or_stream_payload_and_audio_selection(self):
        old = disc_inputs(self.program, self.bank, None, None)
        self.assertEqual(old, {"MAIN.BIN": self.program, "ASSET.BIN": self.bank})
        new = disc_inputs(self.program, None, self.graph, self.audio)
        self.assertEqual(set(new), {"MAIN.BIN", "GRAPH.BIN", "F1E.PCM", "M05.WAV"})
        for name in ("F1E.PCM", "M05.WAV"):
            self.assertEqual(new[name].read_bytes(), (self.audio / name).read_bytes())

    def test_reject_ambiguous_graphics_missing_audio_and_invalid_names(self):
        for bank, graph in ((None, None), (self.bank, self.graph)):
            with self.assertRaises(ValueError):
                disc_inputs(self.program, bank, graph, None)
        empty = self.root / "empty"
        empty.mkdir()
        with self.assertRaises(ValueError):
            disc_inputs(self.program, None, self.graph, empty)
        (self.audio / "main.bin").write_bytes(b"override")
        with self.assertRaises(ValueError):
            disc_inputs(self.program, None, self.graph, self.audio)

    def test_reject_wrong_program_or_truncated_stream(self):
        self.program.write_bytes(bytes(32))
        with self.assertRaises(ValueError):
            disc_inputs(self.program, self.bank, None, None)
        self.program.write_bytes(bytes(0xc0000))
        self.graph.write_bytes(b"CNJGS01\0" + bytes(2047 - 8))
        with self.assertRaises(ValueError):
            disc_inputs(self.program, None, self.graph, None)

    def test_staging_replaces_payload_bytes_and_removes_old_build_files(self):
        output = self.root / "cd"
        output.mkdir()
        (output / "ASSET.BIN").write_bytes(b"old-bank")
        (output / "M01.WAV").write_bytes(b"old-song")
        (output / "GRAPH.BIN").write_bytes(b"old-graphics")
        payload = disc_inputs(self.program, None, self.graph, self.audio)
        stage_disc_files(output, payload)
        self.assertEqual({p.name for p in output.iterdir()}, set(payload))
        for name, source in payload.items():
            self.assertEqual((output / name).read_bytes(), source.read_bytes())

    def test_staging_rejects_destination_symlink_without_touching_target(self):
        output = self.root / "cd"
        output.mkdir()
        protected = self.root / "protected"
        protected.write_bytes(b"keep-me")
        (output / "GRAPH.BIN").symlink_to(protected)
        with self.assertRaises(ValueError):
            stage_disc_files(output, {"GRAPH.BIN": self.graph})
        self.assertEqual(protected.read_bytes(), b"keep-me")

    def test_compiled_audio_catalog_mapping_is_bound_to_build_inputs(self):
        source = self.root / "src/sound.c"
        source.parent.mkdir()
        source.write_text('#include "../data/audio/catalog.inc"\n')
        catalog = self.root / "data/audio/catalog.inc"
        catalog.parent.mkdir(parents=True)
        catalog.write_text('/* command 05 -> M05.WAV, 22050 Hz */\n')
        manifest = catalog.with_name("manifest.json")
        manifest.write_text('{"rate":22050}\n')
        before = application_inputs_sha256(self.root)
        self.assertIn("data/audio/catalog.inc", before)
        self.assertIn("data/audio/manifest.json", before)
        # PCM/WAV bytes do not change when a compiled command mapping changes.
        catalog.write_text('/* command 06 -> M05.WAV, 22050 Hz */\n')
        after = application_inputs_sha256(self.root)
        self.assertNotEqual(before["data/audio/catalog.inc"], after["data/audio/catalog.inc"])
        self.assertEqual(before["src/sound.c"], after["src/sound.c"])
        catalog.unlink()
        with self.assertRaisesRegex(ValueError, "catalog"):
            application_inputs_sha256(self.root)


if __name__ == "__main__":
    unittest.main()

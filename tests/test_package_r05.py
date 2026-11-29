import json
from pathlib import Path
import sys
import tempfile
import unittest
import zipfile

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))
import package_r05 as package


class ReleaseArchiveTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)
        self.payload = self.root / "payload"
        self.payload.write_bytes(bytes(range(256)) * 8)
        self.members = package.Members()
        self.members.add("data/payload.bin", self.payload)

    def test_round_trip_is_reproducible_and_all_members_are_accounted_for(self):
        first = self.root / "first.zip"
        second = self.root / "second.zip"
        summary = package.archive(first, self.members, {"revision": "R05"})
        package.archive(second, self.members, {"revision": "R05"})
        self.assertEqual(first.read_bytes(), second.read_bytes())
        with zipfile.ZipFile(first) as z:
            self.assertEqual(set(z.namelist()), set(summary["members"]))
            manifest = json.loads(z.read("PACKAGE_MANIFEST.json"))
            self.assertEqual(manifest["members"], self.members.records)
            self.assertEqual(z.read("data/payload.bin"), self.payload.read_bytes())

    def test_reopen_rejects_valid_zip_with_altered_payload(self):
        original, altered = self.root/"original.zip", self.root/"altered.zip"
        summary = package.archive(original, self.members, {})
        with zipfile.ZipFile(original) as src, zipfile.ZipFile(altered, "w") as dst:
            for name in src.namelist():
                dst.writestr(name, b"changed" if name.endswith(".bin") else src.read(name))
        with self.assertRaisesRegex(ValueError, "verification failed"):
            package.verify(altered, summary["members"])

    def test_rejects_changes_after_inventory_and_preserves_existing_zip(self):
        self.payload.write_bytes(b"new")
        with self.assertRaisesRegex(ValueError, "Changed during packaging"):
            package.archive(self.root/"changed.zip", self.members, {})
        existing = self.root/"existing.zip"
        existing.write_bytes(b"user file")
        with self.assertRaises(FileExistsError):
            package.archive(existing, self.members, {})
        self.assertEqual(existing.read_bytes(), b"user file")

    def test_only_generated_main_and_tool_inventory_may_differ_in_diagnostic(self):
        current = {"src/main.c":"retail", "src/board.c":"board",
                   "data/audio/catalog.inc":"catalog", "tools/build.py":"current"}
        diagnostic = {"application_inputs_sha256": dict(current, **{"src/main.c":"probe"})}
        del diagnostic["application_inputs_sha256"]["tools/build.py"]
        package.runtime_inputs(current,diagnostic,"probe")
        diagnostic["application_inputs_sha256"]["src/board.c"] = "old board"
        with self.assertRaisesRegex(ValueError, "runtime differs"):
            package.runtime_inputs(current,diagnostic,"probe")

    def test_member_paths_reject_symlink_and_parent_traversal(self):
        link = self.root/"link"
        link.symlink_to(self.payload)
        with self.assertRaisesRegex(ValueError, "Symlink"):
            self.members.add("asset", link)
        with self.assertRaisesRegex(ValueError, "Unsafe"):
            self.members.add("../asset", self.payload)


if __name__ == "__main__":
    unittest.main()

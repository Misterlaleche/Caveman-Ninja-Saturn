"""A failed decompile must never inherit an older successful export."""
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest


class GhidraWorkflowTests(unittest.TestCase):
    def test_existing_exports_are_rejected_without_touching_them(self):
        script = Path(__file__).resolve().parents[1] / "tools/ghidra/run_analysis.py"
        with tempfile.TemporaryDirectory() as directory:
            out = Path(directory) / "previous-analysis"
            out.mkdir()
            sentinel = out / "function_000484.c"
            sentinel.write_bytes(b"previous decompilation; must not be reused\n")
            result = subprocess.run(
                [sys.executable, str(script), "--output", str(out),
                 "--ghidra-dir", str(Path(directory) / "unused-ghidra"),
                 "--jdk-dir", str(Path(directory) / "unused-jdk")],
                text=True, capture_output=True)
            self.assertNotEqual(result.returncode, 0)
            self.assertIn("Output directory already exists", result.stderr)
            self.assertEqual(list(out.iterdir()), [sentinel])
            self.assertEqual(sentinel.read_bytes(), b"previous decompilation; must not be reused\n")


if __name__ == "__main__":
    unittest.main()

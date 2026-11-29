"""Behavioral guards for acknowledged Ghidra 68040-superset analysis of MC68000 ROMs.

The small executable boundary records whether a rejected configuration reached
Ghidra. The opt-in integration test runs real Ghidra and the project's separate
MC68000 interpreter on the same bytes, without a ROM patch.
"""
from pathlib import Path
import json
import os
import subprocess
import sys
import tempfile
import unittest


ROOT = Path(__file__).resolve().parents[1]
RUNNER = ROOT / "tools/ghidra/run_analysis.py"


class GhidraAnalysisTests(unittest.TestCase):
    def fixture(self, directory, *, description="Motorola 32-bit 68040", sla="68040.sla"):
        base = Path(directory)
        ghidra = base / "ghidra"
        language = ghidra / "Ghidra/Processors/68000/data/languages"
        language.mkdir(parents=True)
        (language / "68000.ldefs").write_text(
            '<?xml version="1.0"?><language_definitions>'
            '<language processor="68000" endian="big" size="32" variant="default" '
            'version="1.1" slafile="' + sla + '" processorspec="68000.pspec" '
            'id="68000:BE:32:default"><description>' + description + '</description>'
            '<compiler name="default" spec="68000.cspec" id="default"/>'
            '</language></language_definitions>')
        (language / sla).write_bytes(b"fixture SLA; never executed by rejected configurations")
        (language / "68000.pspec").write_text("<processor_spec/>")
        (language / "68000.cspec").write_text("<compiler_spec/>")
        (ghidra / "Ghidra/application.properties").write_text("application.version=12.2\n")
        support = ghidra / "support"
        support.mkdir()
        invoked = base / "headless_was_invoked"
        headless = support / "analyzeHeadless"
        headless.write_text(
            "#!" + sys.executable + "\nfrom pathlib import Path\n"
            "Path(" + repr(str(invoked)) + ").write_text('invoked')\n"
            "print('Analysis succeeded for file: controlled-boundary')\n"
            "print('EXPORT_COMPLETE functions=0')\n")
        headless.chmod(0o755)
        jdk = base / "jdk"
        (jdk / "bin").mkdir(parents=True)
        java = jdk / "bin/java"
        java.write_text("#!" + sys.executable + "\nprint('fixture java version')\n")
        java.chmod(0o755)
        return ghidra, jdk, base / "analysis", invoked

    def invoke(self, ghidra, jdk, output, *extra):
        return subprocess.run(
            [sys.executable, str(RUNNER), "--ghidra-dir", str(ghidra),
             "--jdk-dir", str(jdk), "--output", str(output), *extra],
            text=True, capture_output=True, timeout=180)

    def test_unacknowledged_superset_never_launches_headless(self):
        # Break caught: accepting the default 68040 language as exact MC68000.
        with tempfile.TemporaryDirectory() as directory:
            ghidra, jdk, output, invoked = self.fixture(directory)
            result = self.invoke(ghidra, jdk, output)
            self.assertNotEqual(result.returncode, 0)
            self.assertFalse(invoked.exists(), result.stdout + result.stderr)
            self.assertFalse(output.exists())
            self.assertIn("--allow-superset-analysis", result.stderr)

    def test_acknowledgement_does_not_accept_mismatched_sla(self):
        # Break caught: trusting a familiar language ID despite a different SLA.
        with tempfile.TemporaryDirectory() as directory:
            ghidra, jdk, output, invoked = self.fixture(directory, sla="68020.sla")
            result = self.invoke(ghidra, jdk, output, "--allow-superset-analysis")
            self.assertNotEqual(result.returncode, 0)
            self.assertFalse(invoked.exists())
            self.assertFalse(output.exists())
            self.assertIn("language binding mismatch", result.stderr.lower())

    def test_acknowledgement_does_not_accept_falsely_named_cpu(self):
        # Break caught: describing the installed superset as an exact base CPU.
        with tempfile.TemporaryDirectory() as directory:
            ghidra, jdk, output, invoked = self.fixture(directory, description="Motorola MC68000")
            result = self.invoke(ghidra, jdk, output, "--allow-superset-analysis")
            self.assertNotEqual(result.returncode, 0)
            self.assertFalse(invoked.exists())
            self.assertFalse(output.exists())
            self.assertIn("language binding mismatch", result.stderr.lower())

    @unittest.skipUnless(os.environ.get("CN_GHIDRA_DIR") and os.environ.get("CN_GHIDRA_JDK"),
                         "Set CN_GHIDRA_DIR and CN_GHIDRA_JDK for real Ghidra/MC68000 probe")
    def test_real_superset_records_66ff_instruction_length_mismatch(self):
        # Break caught: omitting the real compatibility probe or hiding its mismatch.
        with tempfile.TemporaryDirectory() as directory:
            result = self.invoke(Path(os.environ["CN_GHIDRA_DIR"]),
                                 Path(os.environ["CN_GHIDRA_JDK"]),
                                 Path(directory) / "analysis",
                                 "--allow-superset-analysis", "--probe-only")
            self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
            manifest = json.loads((Path(directory) / "analysis/manifest.json").read_text())
            compatibility = manifest["processor_compatibility"]
            self.assertFalse(compatibility["exact_mc68000"])
            self.assertEqual(compatibility["fixture_hex"], "66ff4e714e75")
            self.assertEqual(compatibility["ghidra_instruction_bytes"], 6)
            self.assertEqual(compatibility["mc68000_instruction_bytes"], 2)
            self.assertEqual(compatibility["mc68000_after_next_instruction"], "0x000104")
            self.assertEqual(compatibility["mismatches"][0]["kind"], "branch_ff_instruction_length")
            self.assertEqual(manifest["language_binding"]["description"], "Motorola 32-bit 68040")
            self.assertEqual(len(manifest["language_binding"]["sla_sha256"]), 64)
            self.assertTrue(manifest["superset_analysis_acknowledged"])
            self.assertEqual(manifest["analysis_scope"], "superset_fixture_only")


if __name__ == "__main__":
    unittest.main()

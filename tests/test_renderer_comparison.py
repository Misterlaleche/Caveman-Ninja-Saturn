"""Evidence must reject Python modes that previously suppressed initialization."""
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest


ROOT = Path(__file__).resolve().parents[1]


class RendererComparisonModeTests(unittest.TestCase):
    def test_optimized_modes_fail_before_creating_output_or_reading_inputs(self):
        for flags, value in ((['-O'], ''), (['-OO'], ''), ([], '1'), ([], '2')):
            with self.subTest(flags=flags, env=value), tempfile.TemporaryDirectory() as directory:
                base = Path(directory)
                output = base / 'must_not_exist'
                env = dict(os.environ)
                env.pop('PYTHONOPTIMIZE', None)
                if value:
                    env['PYTHONOPTIMIZE'] = value
                command = [sys.executable, *flags, str(ROOT / 'tools/graphics/compare_renderers.py'),
                           '--baseline', str(base / 'absent-baseline'),
                           '--candidate', str(base / 'absent-candidate'),
                           '--program', str(base / 'absent-program'),
                           '--graph', str(base / 'absent-graph'),
                           '--out', str(output), '--ticks', '1']
                result = subprocess.run(command, capture_output=True, text=True, env=env)
                self.assertNotEqual(result.returncode, 0)
                self.assertIn('optimized python', result.stderr.lower())
                self.assertFalse(output.exists())


if __name__ == '__main__':
    unittest.main()

"""Original-ROM CFG and deterministic-build contract for native movement."""
import importlib.util
import json
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest

ROOT=Path(__file__).resolve().parents[1]
TOOLS=ROOT/'tools/native'
sys.path.insert(0,str(TOOLS))
import translate_movement as movement


class NativeMovementEmitterTests(unittest.TestCase):
    def test_complete_seven_function_cfg(self):
        manifest=json.loads((ROOT/'evidence/r11/native_movement/translation.json').read_text())
        decoded={i['pc']:i for i in manifest['instructions']}
        instructions,functions=movement.closure(decoded)
        self.assertEqual([len(functions[e]) for e in movement.ENTRIES],
                         [34,46,223,14,12,27,34])
        self.assertEqual(len(instructions),390)
        self.assertEqual(sum(i['len'] for i in instructions),1598)
        # A missing cold branch destination must reject generation, rather
        # than silently turn profile absence into unsupported coverage.
        del decoded[0x1114e]
        with self.assertRaisesRegex(ValueError,'CFG leaves'):
            movement.closure(decoded)

    def test_unsupported_reachable_instruction_rejects(self):
        manifest=json.loads((ROOT/'evidence/r11/native_movement/translation.json').read_text())
        decoded={i['pc']:i for i in manifest['instructions']}
        decoded[0x1114e]['op']='illegal'
        with self.assertRaisesRegex(ValueError,'Unsupported instruction'):
            movement.closure(decoded)

    @unittest.skipUnless((ROOT/'data/regions/maincpu.bin').exists(),'requires original World v4 ROM')
    def test_reproducible_rom_to_native_output(self):
        subprocess.run([sys.executable,str(TOOLS/'translate_movement.py'),'--check'],
                       cwd=ROOT,check=True,capture_output=True,text=True)

    @unittest.skipUnless((ROOT/'data/regions/maincpu.bin').exists(),'requires original World v4 ROM')
    def test_mutated_program_rejects_before_output(self):
        with tempfile.TemporaryDirectory() as tmp:
            program=Path(tmp)/'program.bin';output=Path(tmp)/'native.inc'
            rom=bytearray((ROOT/'data/regions/maincpu.bin').read_bytes());rom[0x1114e]^=1
            program.write_bytes(rom)
            result=subprocess.run([sys.executable,str(TOOLS/'translate_movement.py'),
                                   '--program',str(program),'--output',str(output)],
                                  cwd=ROOT,capture_output=True,text=True)
            self.assertNotEqual(result.returncode,0)
            self.assertIn('Require original World v4 program ROM',result.stderr)
            self.assertFalse(output.exists())


if __name__=='__main__':unittest.main()

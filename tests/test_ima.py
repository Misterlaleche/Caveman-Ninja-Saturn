"""Prove the shipping IMA bitstream against independent full-track R04 references."""
import hashlib
import json
from pathlib import Path
import struct
import sys
import unittest

import numpy as np

ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'tools/audio'))

class ImaTests(unittest.TestCase):
    def test_block_predictor_nibbles_and_clipping(self):
        from ima import decode_blocks
        # step 7 low code 7 adds 11, index 8 then step 16 high code 8 subtracts 2.
        self.assertEqual(decode_blocks(bytes.fromhex('6400000087000000'),8)[:3].tolist(),[100,111,109])
        self.assertEqual(decode_blocks(bytes.fromhex('fe7f000077000000'),8)[:3].tolist(),[32766,32767,32767])
        # Jo packs -61436 in a signed halfword, becoming +4100, for code F at step 32767.
        self.assertEqual(decode_blocks(bytes.fromhex('000058000f000000'),8)[:2].tolist(),[0,4100])

    def test_steep_transition_preserves_sign_in_packed_sdk_table(self):
        from ima import encode_wav, decode_blocks
        source=np.array([-32768,32767,-32768,32767],dtype='<i2')
        wav,align,_=encode_wav(source,22050)
        pcm=decode_blocks(wav[60:],align)
        # At index 88 the largest positive magnitude code whose delta fits
        # a signed halfword is 3 (+28669). Starting at -32768 yields -4099.
        self.assertEqual(pcm[:4].tolist(),[-32768,-4099,-30168,303])

    def test_shipping_decodes_match_preflight(self):
        for cue in json.loads((ROOT/'evidence/r05/audio/measured.json').read_text()):
            data=(ROOT/'data/audio/disc'/(cue['cue']+'.WAV')).read_bytes()
            self.assertEqual(struct.unpack_from('<H',data,20)[0],0x11)
            from ima import decode_blocks
            pcm=decode_blocks(data[60:],cue['align'])
            self.assertEqual(len(pcm),cue['frames']+cue['padding'])
            self.assertEqual(hashlib.sha256(pcm.astype('<i2').tobytes()).hexdigest(),cue['decoded_sha256'])

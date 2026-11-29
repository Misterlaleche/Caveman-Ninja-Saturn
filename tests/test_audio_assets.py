"""Shipping payload checks: provenance IDs, byte formats and physical SCSP limits."""
from pathlib import Path
import hashlib
import json
import re
import struct
import unittest
import wave

ROOT=Path(__file__).resolve().parents[1]

class AudioAssetsTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.manifest=json.loads((ROOT/'data/audio/manifest.json').read_text())

    def test_observed_route_effects_have_original_driver_payloads(self):
        required={0x17,0x21,0x22,0x23,0x27,0x2a,0x2e,0x34,0x36,0x37,0x38,
                  0x3a,0x3b,0x3e,0x3f,0x46,0x4a,0x4c,0x4e,0x51,0x56,0x58}
        effects={a['command'] for a in self.manifest['assets'] if a['kind']=='fx'}
        self.assertTrue(required<=effects,sorted(required-effects))

    def test_all_music_ids_and_rom_controls(self):
        music={a['command'] for a in self.manifest['assets'] if a['kind']=='music'}
        self.assertEqual(music,{4,5,6,7,9,10,11,12,13,14,15,16})
        controls={d['command']:d['label'] for d in self.manifest['descriptors']}
        self.assertEqual(controls[1],'ALL OFF')
        for code in (2,0x15,0x39,0x4b):self.assertEqual(controls[code],'SE OFF')
        for code in (3,8,0x11):self.assertEqual(controls[code],'MUSIC OFF')

    def test_payload_hashes_formats_and_memory(self):
        resident=0
        names=set()
        for asset in self.manifest['assets']:
            name=asset['filename'];self.assertRegex(name,r'^[A-Z0-9]{1,8}\.[A-Z0-9]{1,3}$')
            self.assertNotIn(name,names);names.add(name)
            path=ROOT/'data/audio/disc'/name
            data=path.read_bytes()
            self.assertEqual(len(data),asset['bytes'])
            self.assertEqual(hashlib.sha256(data).hexdigest(),asset['sha256'])
            self.assertEqual(asset['post_target_commands'],0)
            if asset['kind']=='fx':
                self.assertLessEqual(asset['frames'],65535)
                self.assertEqual(len(data),asset['frames']*asset['bits']//8)
                self.assertEqual(asset['voice_mask']&0x0fff,0)
                self.assertGreater(asset['voice_mask']&0xf000,0)
                self.assertTrue(any(data))
                self.assertEqual(asset['resident_bytes'],0)
                self.assertEqual(asset['aligned_bytes'],(len(data)+31)&~31)
                self.assertEqual(asset['cache_allocation_bytes'],asset['aligned_bytes']+8)
                self.assertEqual(asset['cache_heap_upper_bytes'],asset['aligned_bytes']+16)
                self.assertLessEqual(asset['cache_heap_upper_bytes'],131072)
            else:
                align=asset['block_align']
                per_block=2*align-7
                header=struct.unpack_from('<4sI4s4sIHHIIHHHH4sII4sI',data)
                self.assertEqual(header,(b'RIFF',len(data)-8,b'WAVE',b'fmt ',20,17,1,22050,
                    22050*align//per_block,align,4,2,per_block,b'fact',4,asset['frames'],b'data',len(data)-60))
                self.assertEqual((len(data)-60)%align,0)
                self.assertEqual((len(data)-60)//align*per_block,asset['frames']+asset['padding_frames'])
                self.assertLessEqual(asset['padding_frames'],2)
                self.assertEqual(asset['loop'],asset['command'] not in (0x0a,0x0b))
        self.assertEqual(resident,self.manifest['resident_fx_bytes'])
        self.assertEqual(resident+65568+4096+self.manifest['sound_ram_remaining'],524288)
        self.assertGreaterEqual(self.manifest['sound_ram_remaining'],0)

    def test_r05_payloads_preserved_against_frozen_manifest(self):
        raw=(ROOT/'evidence/r06/audio/r05_manifest.json').read_bytes()
        self.assertEqual(hashlib.sha256(raw).hexdigest(),'2bcbb4da4e80a7fcfe9e782b99c0577d6e8be45cbc3009b2dc24edabdd42f845')
        old=json.loads(raw)
        self.assertEqual(len(old['assets']),32)
        for asset in old['assets']:
            actual=(ROOT/'data/audio/disc'/asset['filename']).read_bytes()
            self.assertEqual(hashlib.sha256(actual).hexdigest(),asset['sha256'],asset['filename'])

    def test_new_payloads_match_independent_preflight_measurements(self):
        measured=json.loads((ROOT/'evidence/r06/audio/preflight_measurements.json').read_text())
        actual={a['command']:a for a in self.manifest['assets']}
        for source in measured['effects']:
            a=actual[source['command']]
            expected=next(f for f in source['formats'] if (f['rate'],f['bits'])==(a['rate'],a['bits']))
            self.assertEqual(a['sha256'],expected['payload_sha256'])
            self.assertEqual((a['frames'],a['bytes']),(expected['frames'],expected['bytes']))
            self.assertEqual(a['master_end_sample'],source['master_end_sample'])
            self.assertEqual(a['post_target_commands'],0)

    def test_generated_catalog_tracks_payload(self):
        catalog=(ROOT/'data/audio/catalog.inc').read_text()
        self.assertEqual(len(re.findall(r'^    \{',catalog,re.M)),len(self.manifest['assets']))
        for a in self.manifest['assets']:
            row='    {0x%02x, %s, 0x%04x, %u, %u, %u, %uu, %uu, "%s", %u},'%(
                a['command'],'SOUND_FX' if a['kind']=='fx' else 'SOUND_MUSIC',a['voice_mask'],int(a['loop']),
                a['bits'],a['rate'],a['frames'],a['bytes'],a['filename'],a.get('block_align',0))
            self.assertIn(row,catalog)

if __name__=='__main__':unittest.main()

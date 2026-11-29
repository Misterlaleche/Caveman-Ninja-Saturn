"""R06 evidence must reject truncated or unbounded copied-PCM cache telemetry."""
import struct
import sys
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / 'tools'))
import native_state
from run_mednafen import acceptance

# Public wire contract, deliberately explicit so a reordered producer cannot
# silently pass a reader that shares its mistaken field list.
CACHE = dict(magic=0x43465843, version=1, capacity_bytes=131072,
             current_bytes=32776, peak_bytes=98328, payload_bytes=32768,
             peak_payload_bytes=98304, allocator_bytes=8,
             peak_allocator_bytes=24, cached_assets=1, peak_cached_assets=3,
             hits=5, misses=4, evictions=3, loads=4, failures=0,
             read_bytes=144000, max_asset_bytes=104544,
             music_ring_primed=1, prime_failures=0)


def sample():
    return {'application_loaded': True, 'runtime': {'status': 4, 'error': 0, 'ticks': 1200},
            'sound': {'enabled': 1, 'ready': 1, 'error': 0, 'load_failures': 0,
                      'unknown': 0, 'underruns_total': 0, 'music_starts': 2,
                      'effects': 9, 'unsupported_controls': 0,
                      'duplicate_batches': 0, 'resident_bytes': 0},
            'fx_cache': dict(CACHE)}


class FxCacheDiagnostics(unittest.TestCase):
    def read_cache(self, *, size=80, magic=0x43465843, version=1,
                   offset=512, header_only=False):
        ram = bytearray(1048576)
        struct.pack_into('>II', ram, 32, 0x434e5231, 1)
        values = list(CACHE.values()); values[:2] = [magic, version]
        if header_only:
            struct.pack_into('>II', ram, offset, magic, version)
        else:
            struct.pack_into('>21I', ram, offset, *values, 0xdeadbeef)
        ram[0::2], ram[1::2] = ram[1::2], ram[0::2]
        key = b'WorkRAMH'
        section = bytes([len(key)]) + key + struct.pack('<I', len(ram)) + ram
        state = (b'MDFNSVST' + bytes(24) + b'HIGH_RAM'.ljust(32, b'\0')
                 + struct.pack('<I', len(section)) + section)
        listing = ('06000020 00000050 D _cn_stats\n'
                   '%08x %08x B _cn_fx_cache_stats\n') % (0x06000000 + offset, size)
        with tempfile.TemporaryDirectory() as temp:
            path = Path(temp) / 'checkpoint.mc0'; path.write_bytes(state)
            with patch.object(native_state.subprocess, 'check_output', return_value=listing):
                sym = native_state.symbols(Path(temp) / 'exact.elf')
            return native_state.inspect(path, sym)

    def test_exact_elf_extent_and_field_values(self):
        self.assertEqual(self.read_cache()['fx_cache'], CACHE)

    def test_wrong_extent_magic_or_version_is_rejected(self):
        for case in ({'size': 76}, {'size': 84}, {'magic': 0}, {'version': 2}):
            with self.subTest(case=case), self.assertRaisesRegex(ValueError, 'FX cache'):
                self.read_cache(**case)

    def test_unknown_header_is_rejected_before_reading_payload(self):
        # Only the two identity words fit in high RAM. An unknown identity must
        # fail on its header before the reader touches the inaccessible payload.
        for case in ({'magic': 0}, {'version': 2}):
            with self.subTest(case=case), self.assertRaisesRegex(ValueError, 'FX cache diagnostic magic or version'):
                self.read_cache(offset=1048576-8, header_only=True, **case)

    def test_valid_header_still_requires_readable_payload(self):
        with self.assertRaisesRegex(ValueError, 'Symbol outside high RAM'):
            self.read_cache(offset=1048576-8, header_only=True)

    def test_extent_is_checked_before_identity(self):
        with self.assertRaisesRegex(ValueError, 'FX cache diagnostic extent'):
            self.read_cache(size=76, magic=0, offset=1048576-8, header_only=True)

    def test_legacy_run_and_valid_copied_cache_pass(self):
        s = sample()
        self.assertTrue(acceptance([s], 0, 1200, False, True, True)['passed'])
        del s['fx_cache']; s['sound']['resident_bytes'] = 416768
        self.assertTrue(acceptance([s], 0, 1200, False, True)['passed'])
        self.assertFalse(acceptance([s], 0, 1200, False, True, True)['passed'])

    def test_bad_cache_accounting_or_transport_cannot_pass(self):
        changes = [('capacity_bytes', 262144), ('current_bytes', 131073),
                   ('peak_bytes', 131073), ('payload_bytes', 32769),
                   ('allocator_bytes', 0), ('peak_cached_assets', 43),
                   ('cached_assets', 4), ('loads', 0), ('failures', 1),
                   ('music_ring_primed', 0), ('prime_failures', 1),
                   ('version', 2), ('magic', 0), ('max_asset_bytes', 131073)]
        for field, value in changes:
            s = sample(); s['fx_cache'][field] = value
            with self.subTest(field=field):
                self.assertFalse(acceptance([s], 0, 1200, False, True, True)['passed'])
        s = sample(); s['sound']['resident_bytes'] = 32
        self.assertFalse(acceptance([s], 0, 1200, False, True, True)['passed'])

    def test_allocator_unsplittable_tails_also_fit_capacity(self):
        for assets, requested, allocator, fits in ((2, 131056, 16, True),
                                                   (3, 131064, 24, False)):
            s = sample()
            s['fx_cache'].update(current_bytes=requested, peak_bytes=requested,
                                 payload_bytes=131040, peak_payload_bytes=131040,
                                 allocator_bytes=allocator, peak_allocator_bytes=allocator,
                                 cached_assets=assets, peak_cached_assets=assets,
                                 loads=assets+3, misses=assets+3)
            # With two assets, headers plus possible tails exactly fill 131072.
            # Three assets still fit requested bytes, but their tails exceed it.
            with self.subTest(assets=assets):
                self.assertEqual(acceptance([s], 0, 1200, False, True, True)['passed'], fits)

    def test_payload_alignment_cannot_be_hidden_by_matching_sums(self):
        for changes in ({'payload_bytes': 32769, 'current_bytes': 32777},
                        {'peak_payload_bytes': 98305, 'peak_bytes': 98329}):
            s = sample(); s['fx_cache'].update(changes)
            result = acceptance([s], 0, 1200, False, True, True)
            with self.subTest(changes=changes):
                self.assertFalse(result['checks']['fx_cache_within_main_ram_budget'])
                self.assertFalse(result['passed'])
                self.assertTrue(all(ok for name, ok in result['checks'].items()
                                    if name != 'fx_cache_within_main_ram_budget'))

    def test_single_asset_cap_uses_rounded_payload_and_header_tail(self):
        # The largest fitting 32-byte payload is 131040, plus 16 reserved bytes.
        # A raw length of 131041 rounds to 131072 before either overhead term.
        for raw, fits in ((131039, True), (131040, True), (131041, False),
                          (131055, False), (131056, False), (131057, False)):
            s = sample(); s['fx_cache']['max_asset_bytes'] = raw
            with self.subTest(raw=raw):
                result = acceptance([s], 0, 1200, False, True, True)
                self.assertEqual(result['checks']['fx_cache_within_main_ram_budget'], fits)
                self.assertEqual(result['passed'], fits)

    def test_historical_peak_payload_and_allocator_need_not_coincide(self):
        s = sample()
        s['fx_cache'].update(peak_bytes=131048, peak_payload_bytes=131040,
                             peak_allocator_bytes=336, peak_cached_assets=42,
                             max_asset_bytes=131040, loads=44, misses=44, evictions=43,
                             read_bytes=262144)
        # One large asset and 42 small assets occurred at different times.
        # Adding these independent historical maxima would wrongly reject it.
        self.assertTrue(acceptance([s], 0, 1200, False, True, True)['passed'])


if __name__ == '__main__':
    unittest.main()

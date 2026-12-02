"""Exact diagnostic checkpoints must not be replaced by sampled or fixed-size windows."""
import argparse
import hashlib
import importlib.util
import json
from pathlib import Path
import struct
import subprocess
import sys
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
SCRIPT = ROOT / "tools/benchmark/fixed_input.py"
spec = importlib.util.spec_from_file_location("benchmark_windows", SCRIPT)
benchmark = importlib.util.module_from_spec(spec)
spec.loader.exec_module(benchmark)


def record(tick, logic, video, elapsed, cost, digest):
    return dict(valid=0x434e4231, tick=tick, logic_total_ms=logic,
                video_total_ms=video, elapsed_ms=elapsed, capture_cost_ms=cost,
                state_fnv32=digest, state_fnv32_hex=f"{digest:08x}", pc=tick * 2,
                cycles_remaining=0, pad=65535, system=65527)


class BenchmarkWindowTests(unittest.TestCase):
    def api(self, name):
        value = getattr(benchmark, name, None)
        self.assertTrue(callable(value), f"Missing checkpoint API: {name}")
        return value

    def records(self):
        return [record(300, 100, 20, 200, 7, 1), record(360, 160, 50, 320, 11, 2),
                record(600, 400, 170, 800, 13, 3), record(1200, 1000, 350, 2300, 17, 4)]

    def test_checkpoint_parser_accepts_only_bounded_increasing_uint32_ticks(self):
        parse = self.api("parse_checkpoints")
        self.assertEqual(parse("300, 360,600,1200"), (300, 360, 600, 1200))
        self.assertEqual(parse("1,4294967294"), (1, 4294967294))
        for value in ("", "600", "0,1200", "-1,1200", "600,600", "1200,600",
                      "600,,1200", "600,1200,", "600,abc", "600,1.2", "600,4294967295",
                      ",".join(str(i) for i in range(1, 18))):
            with self.subTest(value=value), self.assertRaises(argparse.ArgumentTypeError):
                parse(value)

    def test_invalid_cli_rejects_before_creating_output(self):
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp)
            for value in ("0,1200", "600,600", "1200,600", "600", "600,4294967295"):
                out = root / "must-not-exist"
                command = [sys.executable, str(SCRIPT), "--checkpoints", value, "--output", str(out)]
                for flag in ("source", "sdk", "sdk-zip", "iso-tool", "runtime", "bios"):
                    command.extend(["--" + flag, str(root / "absent")])
                result = subprocess.run(command, capture_output=True, text=True)
                with self.subTest(value=value):
                    self.assertEqual(result.returncode, 2)
                    self.assertIn("--checkpoints", result.stderr)
                    self.assertNotIn("unrecognized arguments", result.stderr)
                    self.assertFalse(out.exists())

    def test_consecutive_windows_use_actual_tick_deltas_and_capture_costs(self):
        analyze = self.api("analyze_records")
        result = analyze(self.records(), (300, 360, 600, 1200), {300: "00000001", 360: "00000002", 600: "00000003", 1200: "00000004"})
        self.assertTrue(all(result["checks"].values()))
        windows = result["windows"]
        self.assertEqual([(w["first_tick"], w["last_tick"], w["updates"]) for w in windows],
                         [(300, 360, 60), (360, 600, 240), (600, 1200, 600)])
        self.assertEqual([(w["logic_ms"], w["video_ms"], w["elapsed_ms"]) for w in windows],
                         [(60, 30, 120), (240, 120, 480), (600, 180, 1500)])
        self.assertEqual([w["updates_per_emulated_second"] for w in windows], [500.0, 500.0, 400.0])
        self.assertEqual([w["capture_overhead_ms_in_elapsed"] for w in windows], [7, 11, 13])
        self.assertEqual(result["performance"]["updates"], 900)
        self.assertEqual(result["performance"]["capture_overhead_ms_in_elapsed"], 31)
        self.assertEqual([c["tick"] for c in result["checkpoint_digest_checks"]], [300, 360, 600, 1200])
        self.assertTrue(all(c["matches"] for c in result["checkpoint_digest_checks"]))

    def test_default_pair_retains_existing_performance_values(self):
        analyze = self.api("analyze_records")
        result = analyze(self.records()[2:], (600, 1200))
        expected = dict(first_tick=600, last_tick=1200, updates=600, logic_ms=600,
                        video_ms=180, elapsed_ms=1500, mean_logic_ms_per_update=1.0,
                        mean_video_ms_per_update=0.3, updates_per_emulated_second=400.0,
                        checkpoint_600_digest_overhead_ms_in_elapsed=13)
        self.assertEqual({key: result["performance"][key] for key in expected}, expected)
        self.assertNotIn("matches_host_play_v1_digests", result["checks"])

    def test_zero_and_reversed_elapsed_are_not_accepted_rates(self):
        analyze = self.api("analyze_records")
        for elapsed in (800, 700):
            records = self.records()[2:]
            records[1]["elapsed_ms"] = elapsed
            with self.subTest(elapsed=elapsed):
                result = analyze(records, (600, 1200))
                self.assertFalse(all(result["checks"].values()))
                self.assertIsNone(result["performance"]["updates_per_emulated_second"])

    def test_reversed_logic_counter_fails_measurement_check(self):
        analyze = self.api("analyze_records")
        records = self.records()[2:]
        records[1]["logic_total_ms"] = 399
        self.assertFalse(all(analyze(records, (600, 1200))["checks"].values()))

    def test_every_requested_checkpoint_requires_its_host_digest(self):
        analyze = self.api("analyze_records")
        expected = {360: "00000002", 600: "00000003", 1200: "00000004"}
        result = analyze(self.records(), (300, 360, 600, 1200), expected)
        self.assertFalse(result["checks"]["matches_host_play_v1_digests"])
        self.assertFalse(result["checkpoint_digest_checks"][0]["matches"])

    def test_unpublished_or_wrong_tick_never_becomes_a_window(self):
        analyze = self.api("analyze_records")
        for field, value in (("valid", 0), ("tick", 601)):
            records = self.records()[2:]
            records[0][field] = value
            with self.subTest(field=field):
                result = analyze(records, (600, 1200))
                self.assertFalse(result["checks"]["exact_checkpoints_published"])
                self.assertEqual(result["windows"], [])
                self.assertIsNone(result["performance"])

    def test_record_reader_checks_extent_and_memory_bounds(self):
        read = self.api("read_records")
        records = self.records()
        packed = b"".join(struct.pack(">11I", *(r[k] for k in benchmark.FIELDS)) for r in records)
        memory = b"x" * 32 + packed + b"y" * 16
        result = read(memory, 32, (300, 360, 600, 1200), 176)
        self.assertEqual(result, records)
        for offset, extent, raw in ((32, 88, memory), (32, 177, memory), (-1, 176, memory), (32, 176, memory[:-17])):
            with self.subTest(offset=offset, extent=extent), self.assertRaises(ValueError):
                read(raw, offset, (300, 360, 600, 1200), extent)

    def test_generated_c_captures_requested_ticks_once_and_keeps_source_unchanged(self):
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp)
            source, out = root / "source", root / "out"
            (source / "src").mkdir(parents=True)
            (source / "tools").mkdir()
            (source / "data/regions").mkdir(parents=True)
            out.mkdir()
            original = r'''#include <stdint.h>
#include <stdio.h>
static struct { uint32_t ticks; uint16_t pad, system; } board;
static struct { uint32_t pc; int cycles_remaining; } cpu;
static struct { uint32_t logic_total_ms, video_total_ms, elapsed_ms, missed_slots; } cn_stats;
static struct { uint32_t missed; } cadence;
static uint32_t clock_ms;
static uint32_t jo_get_ticks(void) { return ++clock_ms; }
static void board_step(uint16_t pad,uint16_t system) { ++board.ticks; board.pad=pad; board.system=system; cpu.pc=board.ticks*2; }
static void frame(void)
{
    uint16_t pad=0xffff,system=0xfff7;
        uint32_t before = jo_get_ticks();
        board_step(pad, system);
    cn_stats.logic_total_ms+=jo_get_ticks()-before;
    cn_stats.elapsed_ms=jo_get_ticks();
    cn_stats.missed_slots = cadence.missed;
}
int main(void)
{
    for(unsigned i=0;i<1201;++i) frame();
    board.ticks=1200; cpu.pc=0; cn_stats.elapsed_ms=0;
    cn_benchmark_capture();
    return fwrite((const void *)cn_benchmark_records,1,sizeof(cn_benchmark_records),stdout)==sizeof(cn_benchmark_records)?0:1;
}
'''
            (source / "src/main.c").write_text(original)
            (source / "tools/host_runner.c").write_text('''static unsigned digest(void)
{
    return board.ticks ^ 0x1234;
}
static void inputs(unsigned frame, int tape, uint16_t *pad, uint16_t *system)
{
    (void)frame; (void)tape; *pad=0xffff; *system=0xfff7;
}
''')
            (source / "data/regions/maincpu.bin").write_bytes(b"program")
            assets = root / "GRAPH.BIN"
            assets.write_bytes(b"graphics")
            self.assertIn("checkpoints", __import__('inspect').signature(benchmark.prepare).parameters)
            tree = benchmark.prepare(source, out, assets, "stream", checkpoints=(300, 360, 600, 1200))
            executable = root / "capture"
            subprocess.run(["cc", "-std=c11", "-O2", str(tree / "src/main.c"), "-o", str(executable)], check=True, capture_output=True)
            data = subprocess.check_output([str(executable)])
            self.assertEqual(len(data), 176)
            rows = [struct.unpack_from("=11I", data, off) for off in range(0, len(data), 44)]
            self.assertEqual([(r[0], r[1], r[6]) for r in rows],
                             [(0x434e4231, 300, 600), (0x434e4231, 360, 720),
                              (0x434e4231, 600, 1200), (0x434e4231, 1200, 2400)])
            self.assertEqual((source / "src/main.c").read_text(), original)
            provenance = json.loads((out / "diagnostic_provenance.json").read_text())
            self.assertEqual(provenance["checkpoints"], [300, 360, 600, 1200])
            self.assertEqual(provenance["benchmark_script_sha256"], hashlib.sha256(SCRIPT.read_bytes()).hexdigest())


if __name__ == "__main__":
    unittest.main()

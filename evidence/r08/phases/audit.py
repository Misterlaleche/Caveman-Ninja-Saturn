#!/usr/bin/env python3
"""Read-only audit of retained campaign evidence; writes compact summaries only."""
import csv
import datetime as dt
import hashlib
import io
import json
from pathlib import Path


WORK = Path('/tmp/cninja_r06_20261129')
REPO = WORK / 'r07-irq-work'
OUT = WORK / 'r08-phase-evidence-audit'
TICKS = [60000, 76000, 84000, 90000, 106000, 115000, 124500, 128000, 129000]
SHA_TAPE = '365f96a4e61761c0630e2ca95cd639703aa3fc9415907a954f3b22ce4439d2cc'
SHA_ROM = 'b5653f72c96fab80e44f6b2c12eb93bed63b9a1386c32a4f7d732fbbaac578a1'
SHA_STREAM = '859125d91d45250f83e53dfff62f4c5201971a075aa757d7d4f94a1e500dd5b6'


def sha(path):
    h = hashlib.sha256()
    with Path(path).open('rb') as f:
        for block in iter(lambda: f.read(1048576), b''):
            h.update(block)
    return h.hexdigest()


def ident(path):
    return {'path': str(path), 'bytes': path.stat().st_size, 'sha256': sha(path)}


def read(path):
    return json.loads(path.read_text())


def log_rows(path, kind):
    return [dict(field.split('=', 1) for field in line.split(',')[1:])
            for line in path.read_text().splitlines() if line.startswith(kind + ',')]


def transitions_from_log(path):
    answer = []
    for row in log_rows(path, 'state'):
        item = {'tick': int(row['tick']), 'selector': int(row['selector'], 16),
                'round': int(row['round']), 'attract': int(row['attract']), 'demo': int(row['demo'])}
        if not answer or (item['selector'], item['round']) != (answer[-1]['selector'], answer[-1]['round']):
            answer.append(item)
    return answer


def main():
    OUT.mkdir(exist_ok=True)
    checks = {}
    tape_path = WORK / 'investigation-phases-progress/campaign_130000_pads.bin'
    prefix_path = REPO / 'evidence/r06/phases/campaign_round3_pads.bin'
    tape, prefix = tape_path.read_bytes(), prefix_path.read_bytes()
    checks['canonical_tape'] = len(tape) == 520000 and sha(tape_path) == SHA_TAPE
    checks['accepted_42000_tick_prefix'] = len(prefix) == 168000 and tape[:len(prefix)] == prefix and sha(prefix_path) == 'e700957c06c9f5f3f3ae64175ed8f436958cb6c029a9b8bc3842981815c28fd0'
    independently_extended = bytearray(prefix)
    for tick in range(42000, 130000):
        pad, system = 255, 0xfff7
        if (tick - 300) % 120 < 4:
            system &= ~3
        if (tick - 360) % 60 < 4:
            pad &= ~128
        pad &= ~8
        if tick % 18 < 9:
            pad &= ~16
        if tick % 31 < 5:
            pad &= ~32
        independently_extended.extend((pad, pad, system >> 8, system & 255))
    checks['independent_pure_tick_extension_matches'] = independently_extended == tape
    checks['root_generator_tape_matches'] = (WORK / 'r08-campaign-pads.bin').read_bytes() == tape
    rom_path = REPO / 'data/regions/maincpu.bin'
    rom = rom_path.read_bytes()
    checks['original_rom_identity'] = len(rom) == 786432 and sha(rom_path) == SHA_ROM

    oracle_dir, late_dir = WORK / 'r08-campaign-oracle', WORK / 'r08-late-snapshots'
    old_dir, bound_dir = WORK / 'r08-renderer-130k', WORK / 'r08-renderer-bound'
    oracle, late = read(oracle_dir / 'verified.json'), read(late_dir / 'verified.json')
    old, bound, binding = (read(old_dir / 'renderer.json'), read(bound_dir / 'verified.json'),
                           read(bound_dir / 'precompile_manifest.json'))
    current_renderer = read(bound_dir / 'renderer.json')
    checks['oracle_report_retained_identity'] = sha(oracle_dir / 'verified.json') == '379e15877b0a95f3a927f67c66800ead5999717dd256a712db813f9e13405b20'
    checks['three_full_state_streams_identical'] = oracle['equal'] and all(value == {'bytes': 7051720000, 'sha256': SHA_STREAM} for value in oracle['streams'].values())
    checks['full_state_record_size'] = 7051720000 == 130000 * 54244
    checks['all_reports_share_tape_and_rom'] = all(report['tape_sha256'] == SHA_TAPE and report['rom_sha256'] == SHA_ROM and report['ticks'] == 130000 for report in (oracle, late, old, current_renderer))
    checks['oracle_verifier_files_unchanged'] = all(sha(REPO / 'evidence/r06/phases' / filename) == digest for filename, digest in oracle['verifier_sha256'].items())
    checks['late_reference_report_identity'] = sha(late_dir / 'verified.json') == 'd1c40d3cbdea3dd5bf69a226d5f118af0e3e66ce291613f643870b051af0c3b8'
    checks['r05_late_source_set_matches_full_state_baseline'] = late['baseline_source_sha256'] == oracle['sources']['baseline']
    checks['r05_late_captured_sources_retained'] = all(sha(late_dir / 'source/src' / filename) == digest for filename, digest in late['baseline_source_sha256'].items())
    checks['r05_late_driver_helper_executable_retained'] = (sha(late_dir / 'observed_replay.c') == late['driver_sha256'] and sha(late_dir / 'snapshot.inc') == late['helper_sha256'] and sha(late_dir / 'r05_generic_observed') == late['executable_sha256'] and sha(late_dir / 'run_check.py') == late['driver_script_sha256'])
    checks['r05_late_generic_compile_flags'] = not any(flag.startswith('-DCN_') for flag in late['compile_command'])
    checks['r05_late_compiled_captured_sources'] = all(not arg.endswith('.c') or arg.startswith(str(late_dir)) for arg in late['compile_command'])
    r05_driver = (late_dir / 'observed_replay.c').read_text()
    original_driver = (late_dir / 'original_observed_replay.c').read_text()
    checks['r05_observer_only_include_changed'] = original_driver.replace('#include "' + str(REPO / 'evidence/r06/phases/snapshot.inc') + '"', '#include "snapshot.inc"') == r05_driver
    checks['r05_driver_has_no_emulated_write_callback_call'] = not any(token in r05_driver for token in ('write8_cb', 'write16_cb', 'write32_cb'))

    snapshots = []
    for tick in TICKS:
        ref = late_dir / f'r05_generic_tick{tick}_board.json'
        paths = {'r05_generic': ref, 'original_native_observed': WORK / f'investigation-phases-progress/observed_tick{tick}_board.json',
                 'renderer_previous': old_dir / f'tick{tick}_board.json',
                 'renderer_bound': bound_dir / f'tick{tick}_board.json'}
        original_bytes, values = ref.read_bytes(), read(ref)
        hashes = {label: sha(path) for label, path in paths.items()}
        bytes_equal = {label: path.read_bytes() == original_bytes for label, path in paths.items()}
        field_equal = {label: {key: read(path).get(key) == values.get(key) for key in sorted(set(read(path)) | set(values))}
                       for label, path in paths.items()}
        snapshots.append({'tick': tick, 'bytes': len(original_bytes), 'sha256': hashes,
                          'raw_json_equal': bytes_equal, 'fields_equal': field_equal})
    checks['nine_full_snapshots_equal_in_four_runs'] = all(all(s['raw_json_equal'].values()) and all(all(fields.values()) for fields in s['fields_equal'].values()) for s in snapshots)
    checks['nine_snapshot_identities_match_prior_reference_report'] = all(s['sha256']['r05_generic'] == late['reference_snapshot_sha256'][str(s['tick'])] for s in snapshots)

    checks['bound_renderer_acceptance_pass'] = bound['all_pass'] and all(bound['checks'].values())
    checks['bound_renderer_manifest_identity'] = sha(bound_dir / 'precompile_manifest.json') == bound['precompile_manifest']['sha256']
    checks['bound_renderer_executable_retained'] = sha(bound_dir / 'renderer') == bound['executable']['sha256']
    checks['bound_renderer_source_stubs_translations_retained'] = all(sha(bound_dir / filename) == digest for filename, digest in binding['captured_files_sha256'].items())
    checks['bound_renderer_project_dependencies_retained'] = all(sha(bound_dir / filename) == digest for filename, digest in binding['project_compilation_dependencies_sha256'].items())
    checks['bound_renderer_inputs_unchanged'] = all(ident(Path(value['path'])) == value for value in binding['inputs'].values())
    checks['bound_renderer_precompile_capture_precedes_run'] = binding['manifest_before_compile_utc'] < bound['timing']['run_started_utc']
    checks['bound_renderer_report_hash_retained'] = sha(bound_dir / 'renderer.json') == bound['renderer_report']['sha256']
    checks['bound_renderer_original_report_raw_retained'] = sha(bound_dir / 'renderer_raw.json') == bound['renderer_raw_report']['sha256']
    checks['previous_renderer_declared_source_hashes_match_capture'] = all(binding['source_sha256'].get(filename) == digest for filename, digest in old['source_sha256'].items())
    compiled_guest_comparison = {}
    for relative in binding['project_compilation_dependencies_sha256']:
        if relative.startswith('source/src/'):
            filename = relative.removeprefix('source/src/')
            if filename in oracle['sources']['current']:
                compiled_guest_comparison[filename] = binding['source_sha256']['src/' + filename] == oracle['sources']['current'][filename]
    checks['compiled_guest_video_assets_match_full_state_source_capture'] = all(compiled_guest_comparison.values())
    unlinked_changes = [filename for filename, digest in oracle['sources']['current'].items()
                       if 'src/' + filename in binding['source_sha256'] and binding['source_sha256']['src/' + filename] != digest]

    transition_rows = list(csv.DictReader((bound_dir / 'transitions.csv').open()))
    transitions = [{'tick': int(row['tick']), 'selector': int(row['scene_selector']), 'round': int(row['round_selector']),
                    'attract': int(row['attract_word']), 'demo': int(row['demo_index'])} for row in transition_rows]
    checks['all_three_oracle_transition_lists_match_renderer'] = all(transitions_from_log(oracle_dir / (label + '.log')) == transitions for label in oracle['streams'])
    checks['late_observer_transitions_match_renderer'] = transitions_from_log(late_dir / 'r05_generic.log') == transitions
    checks['all_reported_transitions_attract_demo_zero'] = all(row['attract'] == row['demo'] == 0 for row in transitions)
    state_rows = [[line for line in (oracle_dir / (label + '.log')).read_text().splitlines() if line.startswith('state,')] for label in oracle['streams']]
    checks['all_three_oracle_state_log_rows_identical'] = state_rows[0] == state_rows[1] == state_rows[2]
    ending_log, observed_log = late_dir / 'r05_generic.log', WORK / 'investigation-phases-progress/observed.log'
    checks['independent_r05_ending_log_byte_equal_native_observed'] = ending_log.read_bytes() == observed_log.read_bytes()
    checks['late_log_retained_identity'] = sha(ending_log) == '9f623cb88a162220861968ed3a83014bd0fffaf027b8274a7ed3ab60198e87d3'
    ending = [row for row in log_rows(ending_log, 'instruction') if int(row['tick']) >= 124243]
    required = [(124243, '033ada'), (124243, '033aec'), (124243, '033af4'), (124256, '001812'), (124257, '046732'), (128932, '044552')]
    checks['ending_original_instruction_sequence_observed'] = all(any(int(row['tick']) == tick and row['pc'] == pc for row in ending) for tick, pc in required)
    exit_row = next(row for row in ending if row['pc'] == '033ada')
    checks['ending_original_exit_operand_and_object'] = all(exit_row[key] == value for key, value in {'d5':'00060044', 'd2':'ffffffff', 'obj_type':'00b2', 'obj_variant':'0014', 'obj_x':'640', 'obj_y':'80', 'exit_timer':'288'}.items())
    tables_path = REPO / 'evidence/r06/phases/original_tables.json'
    tables = read(tables_path)
    checks['original_instruction_signatures_match_rom'] = all(rom[int(address, 16):int(address, 16) + len(bytes.fromhex(value))] == bytes.fromhex(value) for address, value in tables['instruction_signatures'].items())
    checks['original_round_table_matches_rom'] = all(int.from_bytes(rom[int(row['round_word_rom_address'],16):int(row['round_word_rom_address'],16)+2], 'big') == row['round'] for row in tables['selectors'])
    old_events = [line for line in (old_dir / 'sound_events.csv').read_text().splitlines() if line.startswith('sound,')]
    new_events = [line for line in (bound_dir / 'sound_events.csv').read_text().splitlines() if line.startswith('sound,')]
    exploratory_events = [line for line in (WORK / 'investigation-phases-progress/round5_try31.events').read_text().splitlines() if line.startswith('sound,') and int(line.split(',')[1]) <= 130000]
    checks['all_11719_sound_event_rows_match_two_renderers_and_original_generator'] = len(new_events) == 11719 and old_events == new_events == exploratory_events

    frozen_path = WORK / 'r08-frozen-late/acceptance.json'
    frozen = read(frozen_path)
    checks['frozen_native_reference_is_independent_r05_tick115000'] = frozen['passed'] and frozen['independent_snapshot']['sha256'] == sha(late_dir / 'r05_generic_tick115000_board.json')
    checks['frozen_native_zero_pixel_difference_and_no_guest_advance'] = frozen['viewport_differing_pixels'] == 0 and frozen['maximum_channel_difference'] == 0 and frozen['native_fused_iterations_all_zero']
    checks['frozen_native_original_rom_text_rodata_identity_passed'] = frozen['ram_identity_pass']
    error_keys = ('capacity_failures', 'read_failures', 'lifetime_errors', 'missing_resources', 'unsupported_seen', 'stale_views', 'command_drops', 'vram_bounds_errors')
    counts = {'ctrl': 16, 'map': 8192, 'row': 4096, 'pal': 4096, 'display': 1024, 'ram': 8192, 'ticks': 1}
    report = {
        'scope': 'Independent read-only audit of retained ordinary-input campaign, exact state/field/byte comparisons and source bindings; no ROM or snapshot array copied into audit output.',
        'created_utc': dt.datetime.now(dt.timezone.utc).isoformat(),
        'all_pass': all(checks.values()), 'checks': checks,
        'audit_script_sha256': sha(Path(__file__)),
        'evidence': {name: ident(path) for name, path in {
            'tape': tape_path, 'prefix': prefix_path, 'rom': rom_path,
            'oracle_report': oracle_dir / 'verified.json', 'late_snapshot_report': late_dir / 'verified.json',
            'ending_trace_r05': ending_log, 'ending_trace_current_observed': observed_log,
            'late_observer_driver': late_dir / 'observed_replay.c', 'late_observer_script': late_dir / 'run_check.py',
            'previous_renderer_report': old_dir / 'renderer.json', 'bound_renderer_report': bound_dir / 'renderer.json',
            'bound_renderer_verified': bound_dir / 'verified.json', 'bound_renderer_manifest': bound_dir / 'precompile_manifest.json',
            'bound_renderer_verifier': bound_dir / 'verify_renderer_bound.py', 'original_tables': tables_path,
            'frozen_native_acceptance': frozen_path}.items()},
        'full_state': {'ticks':130000, 'bytes_per_tick':54244, 'bytes_per_stream':7051720000, 'streams':oracle['streams'],
                       'serialization':oracle['serialization'], 'streams_retained':False,
                       'capture_note':'Oracle copied and hashed baseline/current src before compiling. Temporary copies/executables were discarded by the historical verifier; exact source hashes and its script remain. This audit does not retroactively claim binary capture.'},
        'snapshots': snapshots, 'each_snapshot_scalar_counts': counts,
        'snapshot_scope':'Six complete Board word arrays (25616 words) plus tick, not a whole CPU state; every-tick CPU/Board/devices equality is supplied separately by the full-state oracle.',
        'renderer': {'ticks':current_renderer['ticks'], 'frames_built':current_renderer['frames_built'],
                     'frames_presented':current_renderer['frames_presented'], 'display_lag':current_renderer['display_lag'],
                     'error_counters':{key:current_renderer[key] for key in error_keys},
                     'compiled_source_matches_oracle':compiled_guest_comparison,
                     'oracle_manifest_files_changed_but_not_linked_into_these_replays':unlinked_changes,
                     'historical_wrapper_limit':'Old render_tape.py hashed a partial dependency set after execution and discarded its generated translation/executable. Its hash list is corroboration only. The bound rerun now captures all compiled inputs before compiling and retains translations/executable, then verifies them after the run.',
                     'timing':bound['timing'], 'previous_host_cpu_seconds':old['host_cpu_seconds'],
                     'previous_wall_time':'Not recorded. mtimes give only 30.699457891 seconds from snapshot60000 to report closure, not total runtime.'},
        'transitions':transitions,
        'ending':{'instruction_ticks':[{ 'tick':tick, 'pc':'0x'+pc} for tick,pc in required],
                  'selector44_completed_tick':124244, 'reset_to_selector00_completed_tick':128989,
                  'next_round1_completed_tick':129242, 'exit_object':exit_row,
                  'interpretation':'Original proximity exit to selector0x44/round6, original ending routine and following original routine observed. The latter is called after the ending returns. Instruction-hook ticks precede completed board ticks. Does not identify a specific boss damage/kill instruction.'},
        'public_minimum':[
            'README with route milestones, exact claims, exclusions and reproduce commands.',
            'Tape metadata plus deterministic campaign_tape.py and existing accepted R06 prefix; optionally the 520000-byte ordinary-input tape with a narrow .gitignore exception.',
            'Full-state verified.json and the three small oracle logs; existing fixed_replay.c/snapshot.inc/verify_tape.py remain referenced by SHA256.',
            'Late R05 verified.json, captured-source hash manifest, portable observed_replay.c and its 74-line ending log; publish hashes/comparisons instead of raw Board dumps.',
            'Bound renderer verifier, precompile_manifest.json, prerun_executable.json, verified.json, renderer.json, raw renderer metrics, transitions.csv and sound_events.csv.',
            'Compact audit report and script; frozen-native acceptance/comparison/RAM-identity/provenance summaries under integration evidence if included.'
        ],
        'keep_private':[
            'ROM, BIOS, GRAPH.BIN, decoded graphics, audio ROM/PCM/WAV, SDK/archive.',
            'Raw Board snapshots and frozen_frame.inc, F5 native savestates, disc BIN/ISO/CUE, native ELF and private build payloads.',
            'Retained compiled host executable and full C preprocessed translations/system headers can stay in the private reproducibility archive; public manifest hashes bind them. All original project source remains public in its proper repository location.'
        ],
        'allowed_claims':[
            'One fixed ordinary two-player controller/coin route from reset reaches an original ending with unmodified original ROM; 130000 completed host ticks compare identically between independent R05 generic, observed R05 and current native-block execution.',
            'The actual production renderer/cache processed every completed host tick with display lag2 and zero reported resource/lifetime/capacity/VRAM/command errors; nine complete Board snapshots match independent R05 byte for byte.',
            'A separate frozen Saturn-emulator frame at original selector0x38/round5/tick115000 matches the independent 320x240 reference with zero differing pixels and retained program/text/rodata identity.'
        ],
        'unsupported_claims':[
            'All route branches or all player strategies are verified.',
            'A complete playable campaign was advanced on Saturn hardware or the Saturn emulator, or demonstrated full-speed/native timing.',
            'The renderer host counters prove exact pixel output for all 130000 ticks.',
            'The instruction trace identifies a specific boss kill instruction.',
            'These phase checks establish audio waveform or native audio transport equivalence.'
        ],
    }
    (OUT / 'report.json').write_text(json.dumps(report, indent=2) + '\n')
    print(json.dumps({'all_pass':report['all_pass'], 'checks':len(checks),
                      'failed':[key for key,value in checks.items() if not value],
                      'report_sha256':sha(OUT / 'report.json')}, indent=2))
    return 0 if report['all_pass'] else 1


if __name__ == '__main__':
    raise SystemExit(main())

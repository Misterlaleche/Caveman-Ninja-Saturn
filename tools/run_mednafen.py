#!/usr/bin/env python3
"""Cold-boot the built disc and capture ordinary F5/F9 evidence via SDL keys.

All state reads are observational. Fast-forward changes host throughput only;
the report measures application updates using the emulated Saturn clock.
"""
import argparse
import hashlib
import json
import os
from pathlib import Path
import re
import subprocess
import struct
import time
from native_state import FX_CACHE_FIELDS, inspect, symbols

def write(path, value):
    path.write_text(json.dumps(value, indent=2) + "\n")

def file_sha256(path):
    with Path(path).open("rb") as stream:
        return hashlib.file_digest(stream, "sha256").hexdigest()

def disc_identity(cue, elf):
    """Bind the actual single-file CUE target, not a guessed same-stem BIN."""
    cue, elf = Path(cue).resolve(), Path(elf).resolve()
    declarations = re.findall(r'^\s*FILE\s+(.+?)\s*$', cue.read_text(), re.M | re.I)
    if len(declarations) != 1:
        raise ValueError("CNinja evidence requires exactly one CUE FILE")
    match = re.fullmatch(r'"([^"\r\n]+)"\s+BINARY', declarations[0], re.I)
    if not match:
        raise ValueError("CNinja evidence requires a quoted BINARY CUE FILE")
    image = (cue.parent / match.group(1)).resolve()
    return {"cue_path": str(cue), "bin_path": str(image), "elf_path": str(elf),
            "cue_sha256": file_sha256(cue), "bin_sha256": file_sha256(image),
            "elf_sha256": file_sha256(elf)}

def verify_build_identity(identity, elf):
    """Reject independently chosen/stale disc and ELF when a receipt exists."""
    elf = Path(elf).resolve()
    receipt = elf.parent / "build_receipt.json"
    if not receipt.is_file():
        return False
    artifacts = json.loads(receipt.read_text()).get("artifacts", {})
    for suffix in ("cue", "bin", "elf"):
        expected = artifacts.get(elf.stem + "." + suffix, {}).get("sha256")
        if expected != identity[suffix + "_sha256"]:
            raise ValueError("Launched " + suffix.upper() + " does not match the ELF build receipt")
    return True

def launched_inputs_unchanged(identity, cue, elf):
    try:
        return disc_identity(cue, elf) == identity
    except (OSError, ValueError):
        return False

def acceptance(observations, returncode, stop_tick=None, require_clean_video=False,
               require_clean_audio=False, require_fx_cache=False):
    latest = observations[-1] if observations else {}
    runtime = latest.get("runtime", {})
    running = bool(latest.get("application_loaded")) and runtime.get("status") == 4 and runtime.get("error") == 0
    checks = {"process_exited_cleanly": returncode == 0,
              "application_running_without_load_error": running,
              "requested_tick_reached": stop_tick is None or (running and runtime.get("ticks", 0) >= stop_tick)}
    qualifications = {}
    if require_clean_video:
        video, assets = latest.get("video", {}), latest.get("assets", {})
        hardware = latest.get("hardware_video", {})
        checks["native_320x240_noninterlaced"] = (hardware.get("active_width") == 320 and
                                                  hardware.get("active_height") == 240 and
                                                  hardware.get("InterlaceMode") == 0)
        checks["video_without_reported_losses"] = (video.get("ready") == 1 and
            all(video.get(name) == 0 for name in ("command_drops", "missing_resources", "unsupported_seen", "stale_views")))
        checks["assets_without_reported_losses"] = (assets.get("ready") == 1 and
            assets.get("error") == 0 and assets.get("misses") == 0)
        stream = latest.get("asset_stream", {})
        if stream.get("streaming"):
            checks["stream_cache_without_failures"] = all(stream.get(name) == 0
                for name in ("capacity_failures", "read_failures", "lifetime_errors"))
            disc = latest.get("disc", {})
            checks["stream_disc_without_failures"] = (disc.get("ready") == 1 and
                disc.get("io_errors") == 0 and disc.get("bad_requests") == 0)
    if require_clean_audio or require_fx_cache:
        sound = latest.get("sound", {})
        checks["audio_backend_ready"] = (sound.get("enabled") == 1 and
            sound.get("ready") == 1 and sound.get("error") == 0)
        checks["audio_transport_without_losses"] = all(sound.get(name) == 0
            for name in ("load_failures", "underruns_total", "duplicate_batches"))
        checks["audio_commands_have_assets"] = sound.get("unknown") == 0
        checks["audio_music_and_effects_exercised"] = (sound.get("music_starts", 0) > 0
                                                       and sound.get("effects", 0) > 0)
        # A render-based backend does not emulate every HuC control. Keep that
        # limitation separate and explicit; clean transport is not full fidelity.
        qualifications["unsupported_audio_controls"] = sound.get("unsupported_controls")
        qualifications["all_audio_controls_implemented"] = False
    if require_fx_cache:
        cache = latest.get("fx_cache", {})
        complete = all(type(cache.get(name)) is int and cache[name] >= 0
                       for name in FX_CACHE_FIELDS)
        checks["fx_cache_versioned_telemetry"] = (complete and
            cache["magic"] == 0x43465843 and cache["version"] == 1)
        checks["fx_cache_within_main_ram_budget"] = (complete and
            cache["capacity_bytes"] == 131072 and
            cache["payload_bytes"] % 32 == 0 and cache["peak_payload_bytes"] % 32 == 0 and
            cache["current_bytes"] == cache["payload_bytes"] + cache["allocator_bytes"] and
            cache["current_bytes"] <= cache["peak_bytes"] <= cache["capacity_bytes"] and
            # A reused Jo block may retain an unsplittable tail of up to8 bytes.
            # Add that per-allocation bound; the two peak counters need not
            # have occurred together and must not be added as an exact peak.
            cache["current_bytes"] + cache["allocator_bytes"] <= cache["capacity_bytes"] and
            cache["payload_bytes"] <= cache["peak_payload_bytes"] <= cache["peak_bytes"] and
            cache["allocator_bytes"] == 8*cache["cached_assets"] and
            cache["allocator_bytes"] <= cache["peak_allocator_bytes"] and
            cache["peak_allocator_bytes"] == 8*cache["peak_cached_assets"] and
            cache["cached_assets"] <= cache["peak_cached_assets"] <= 42 and
            0 < cache["max_asset_bytes"] and
            ((cache["max_asset_bytes"] + 31) & ~31) + 16 <= cache["capacity_bytes"])
        checks["fx_cache_loaded_without_failures"] = (complete and
            cache["failures"] == cache["prime_failures"] == 0 and
            cache["misses"] >= cache["loads"] > 0 and
            cache["read_bytes"] > 0 and
            cache["loads"] - cache["evictions"] == cache["cached_assets"])
        checks["fx_copied_pool_has_music_reservation"] = (complete and
            cache["music_ring_primed"] == 1 and latest.get("sound", {}).get("resident_bytes") == 0)
    return {"passed": all(checks.values()), "checks": checks, "qualifications": qualifications}

def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--runtime", type=Path, required=True)
    p.add_argument("--bios", type=Path, required=True)
    p.add_argument("--cue", type=Path, required=True)
    p.add_argument("--elf", type=Path, required=True)
    p.add_argument("--output", type=Path, required=True)
    p.add_argument("--seconds", type=float, default=90)
    p.add_argument("--fast-forward", type=float, default=8)
    p.add_argument("--play", action="store_true")
    p.add_argument("--stop-tick", type=int, help="Stop after this observed original-game update")
    p.add_argument("--retain-every", type=int, default=1, help="Keep every Nth native state plus the latest; retain all observations and Board snapshots")
    p.add_argument("--require-clean-video", action="store_true", help="Fail acceptance on missing assets, dropped commands, unsupported modes or wrong active resolution")
    p.add_argument("--record-audio", action="store_true", help="Enable SCSP mixing and retain the native WAV recorder output")
    p.add_argument("--require-clean-audio", action="store_true", help="Require initialized music/FX playback with no load errors, unknown IDs or underruns")
    p.add_argument("--require-fx-cache", action="store_true", help="Also require the R06 copied-PCM cache, bounded RAM and an already-reserved music ring")
    args = p.parse_args()
    if args.require_fx_cache:
        args.require_clean_audio = True
    if args.retain_every < 1:
        p.error("--retain-every must be positive")
    out = args.output.resolve()
    out.mkdir(parents=True, exist_ok=False)
    (out / "checkpoints").mkdir()
    native = out / "native"
    native.mkdir()
    runtime, bios, cue, elf = (getattr(args, n).resolve() for n in ("runtime", "bios", "cue", "elf"))
    identity = disc_identity(cue, elf)
    build_identity_verified = verify_build_identity(identity, elf)
    sym = symbols(elf)
    if "cn_stats" not in sym or "board" not in sym: raise ValueError("Exact ELF required")
    hook = out / "native_keys.so"
    subprocess.run(["cc", "-O2", "-shared", "-fPIC", str(Path(__file__).with_name("native_keys.c")), "-ldl", "-o", str(hook)], check=True)
    pipe = out / "keys.pipe"
    os.mkfifo(pipe)
    fd = os.open(pipe, os.O_RDWR | os.O_NONBLOCK)
    command = [str(runtime / "bin/mednafen"), "-video.driver", "softfb", "-video.fs", "0",
               "-video.frameskip", "0", "-sound", "1" if args.record_audio else "0", "-ss.cart", "none",
               "-ss.region_autodetect", "0", "-ss.region_default", "na", "-ss.bios_na_eu", str(bios),
               "-ss.correct_aspect", "0", "-ss.h_overscan", "0", "-ss.h_blend", "0",
               "-ss.slstart", "0", "-ss.slend", "239", "-ss.xscale", "1", "-ss.yscale", "1",
               "-command.togglenetview", "", "-filesys.fname_state", "checkpoint.%X",
               "-ss.dbg_cem", "full", "-autosave", "0", "-filesys.state_comp_level", "6",
               "-ffspeed", str(args.fast_forward), "-command.fast_forward", "keyboard 0x0 43"]
    if args.record_audio:
        command += ["-sound.driver", "sdl", "-sound.rate", "44100", "-ffnosound", "0",
                    "-soundrecord", str(native / "output.wav")]
    for name, scan in (("a",89),("b",90),("c",91),("start",40),("left",80),("right",79),("up",82),("down",81)):
        command += ["-ss.input.port1.gamepad." + name, "keyboard 0x0 " + str(scan)]
    command.append(str(cue))
    env = dict(os.environ, SDL_VIDEODRIVER="dummy", SDL_AUDIODRIVER="dummy",
               MEDNAFEN_HOME=str(native), LD_LIBRARY_PATH=str(runtime / "lib"),
               LD_PRELOAD=str(hook), SHARUN_ALLOW_LD_PRELOAD="1", CN_INPUT_PIPE=str(pipe))
    plan = {"command": command, "physical_saturn_tested": False, "emulated_memory_writes": False,
            "state_loads": False, "inputs": "ordinary keyboard events", "host_seconds_limit": args.seconds,
            "native_state_retention_every": args.retain_every,
            "require_clean_video": args.require_clean_video,
            "require_clean_audio": args.require_clean_audio,
            "require_fx_cache": args.require_fx_cache,
            "audio_recording": str(native / "output.wav") if args.record_audio else None,
            "bios_sha256": hashlib.sha256(bios.read_bytes()).hexdigest(),
            "build_receipt_identity_verified": build_identity_verified,
            **identity}
    write(out / "plan.json", plan)
    observations, seen = [], set()
    counter = 0
    def key(scan, down):
        nonlocal counter
        counter += 1
        os.write(fd, f"{768 if down else 769} {scan} {counter}\n".encode())
    active_keys = set()
    def hold(scan, condition):
        if condition != (scan in active_keys):
            key(scan, condition)
            if condition: active_keys.add(scan)
            else: active_keys.discard(scan)
    started = time.monotonic()
    with (out / "run.log").open("w") as log:
        proc = subprocess.Popen(command, cwd=native, env=env, stdout=log, stderr=subprocess.STDOUT)
        print(f"Mednafen PID {proc.pid}; evidence {out}", flush=True)
        next_capture, release_at, capture_key, ff = 2.0, None, None, False
        latest = None
        coin_end = start_end = None
        try:
            while proc.poll() is None and time.monotonic()-started < args.seconds:
                elapsed = time.monotonic()-started
                if elapsed > 1.0 and not ff:
                    key(43, True); ff = True
                if capture_key is None and elapsed >= next_capture:
                    # Alternating native save-state and screenshot requests.
                    capture_key = 62 if int(next_capture) % 2 == 0 else 66
                    key(capture_key, True)
                    release_at = elapsed + 0.25
                if capture_key is not None and elapsed >= release_at:
                    key(capture_key, False)
                    capture_key = None
                    next_capture += 1.0
                for state in (native / "mcs").glob("checkpoint.mc*"):
                    try:
                        data = state.read_bytes()
                        sha = hashlib.sha256(data).hexdigest()
                        if sha in seen: continue
                        temporary = out / "checkpoints/pending.mc0"
                        temporary.write_bytes(data)
                        sample = inspect(temporary, sym, include_board=True)
                    except (OSError, ValueError, EOFError, struct.error):
                        continue
                    seen.add(sha)
                    destination = out / "checkpoints" / f"{len(observations):03d}.mc0"
                    temporary.replace(destination)
                    board = sample.pop("board", None)
                    sample.update(host_seconds=elapsed, file=str(destination), native_state_retained=True)
                    if observations and (len(observations)-1) % args.retain_every:
                        Path(observations[-1]["file"]).unlink(missing_ok=True)
                        observations[-1]["native_state_retained"] = False
                    observations.append(sample)
                    latest = sample
                    if board:
                        write(out / "checkpoints" / f"{len(observations)-1:03d}_board.json", board)
                    write(out / "observations.json", observations)
                    rt = sample["runtime"]
                    if sample["application_loaded"]:
                        print(f"host={elapsed:.1f}s status={rt['status']} tick={rt['ticks']} logic={rt['logic_last_ms']}ms video={rt['video_last_ms']}ms error={rt['error']}", flush=True)
                if args.stop_tick and latest and latest["application_loaded"] and latest["runtime"]["ticks"] >= args.stop_tick:
                    break
                if args.play and latest and latest["application_loaded"]:
                    tick = latest["runtime"]["ticks"]
                    # Trigger once after observing each threshold. Sparse F5
                    # observations must not jump over the entire key pulse.
                    if coin_end is None and tick >= 300:
                        coin_end = tick + 8
                    if start_end is None and coin_end is not None and tick >= max(360, coin_end + 20):
                        start_end = tick + 8
                    hold(91, coin_end is not None and tick < coin_end)
                    hold(40, start_end is not None and tick < start_end)
                    hold(79, 480 <= tick < 1400)
                    hold(89, tick >= 480)
                    hold(90, tick >= 480 and tick % 90 < 12)
                time.sleep(0.05)
        finally:
            for scan in active_keys: key(scan, False)
            os.write(fd, f"256 0 {counter+1}\n".encode())
            try: proc.wait(timeout=10)
            except subprocess.TimeoutExpired:
                proc.terminate()
                proc.wait(timeout=10)
            os.close(fd)
    images = [str(p) for p in sorted((native / "snaps").glob("*.png"))]
    report = {"observations": len(observations), "screenshots": images,
              "exit_code": proc.returncode, "physical_saturn_tested": False,
              "latest": observations[-1] if observations else None,
              "acceptance": acceptance(observations, proc.returncode, args.stop_tick,
                                       args.require_clean_video, args.require_clean_audio,
                                       args.require_fx_cache)}
    report["disc_inputs_unchanged"] = launched_inputs_unchanged(identity, cue, elf)
    report["acceptance"]["checks"]["launched_inputs_unchanged"] = report["disc_inputs_unchanged"]
    report["acceptance"]["passed"] = all(report["acceptance"]["checks"].values())
    valid = [s for s in observations if s["application_loaded"] and s["runtime"]["status"] == 4]
    if len(valid) >= 2:
        first, last = valid[0]["runtime"], valid[-1]["runtime"]
        dt = last["elapsed_ms"] - first["elapsed_ms"]
        dn = last["ticks"] - first["ticks"]
        report["cadence"] = {"updates": dn, "emulated_milliseconds": dt,
                             "updates_per_emulated_second": dn*1000/dt if dt else None,
                             "environment": "Mednafen 1.32.1 Saturn emulation, full CPU caches"}
    write(out / "report.json", report)
    print(json.dumps({k: v for k, v in report.items() if k != "screenshots"}, indent=2), flush=True)
    return 0 if report["acceptance"]["passed"] else 1

if __name__ == "__main__":
    raise SystemExit(main())

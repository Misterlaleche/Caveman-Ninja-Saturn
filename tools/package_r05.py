#!/usr/bin/env python3
"""Verify the R05 evidence and create separate playable and source ZIPs."""
import argparse
import hashlib
import io
import json
import os
from pathlib import Path
import subprocess
import tempfile
import zipfile

from build_saturn import SDK_SHA256, application_inputs_sha256, disc_inputs
from package_r04 import NATIVE_CHECKS, STAMP, regular, safe_name, stream_info

ROOT = Path(__file__).resolve().parents[1]
E = ROOT / "evidence/r05"
BASE = "89d101f0791b680ec1848b91407fbb0b62d492cb"
DIGESTS = {600: "f04ead09", 1200: "5f56553d"}
SCENE = {600: "0854c7ca", 1200: "b5f21832"}
OMITTED = ("R04 full recordings and original masters are separate historical evidence. "
           "The prepared MAIN, GRAPH and audio payloads support rebuilding the disc. Regenerating converted assets requires the original imports and saved R04 masters. SDK, BIOS, emulator, staging trees, ISO and duplicate disc images are excluded.")
BENCH_CHECKS = ("exact_checkpoints_published", "matches_host_play_v1_digests",
                "native_acceptance", "source_unchanged")


def require(condition, message):
    if not condition:
        raise ValueError(message)


def info(path):
    with regular(path).open("rb") as f:
        return stream_info(f)


def match(path, expected):
    require(info(path)["sha256"] == expected, f"SHA-256 mismatch: {path}")


def read(path):
    return json.loads(regular(path).read_bytes())


def checks(values, required):
    require(all(values.get(k) is True for k in required) and all(v is True for v in values.values()),
            f"Failed or missing checks: {values} (required {required})")


def git(*args):
    return subprocess.check_output(["git", *args], cwd=ROOT)


def dump(value):
    return (json.dumps(value, indent=2, sort_keys=True, allow_nan=False) + "\n").encode()


class Members:
    def __init__(self):
        self.paths = {}
        self.records = {}

    def add(self, name, path, expected=None):
        name = safe_name(name)
        record = info(path)
        require(expected is None or record["sha256"] == expected, f"Stale input: {name}")
        require(name not in self.records or self.records[name] == record, f"Conflicting input: {name}")
        self.paths[name] = path
        self.records[name] = record


def verify(path, records):
    with zipfile.ZipFile(path) as z:
        require(z.namelist() == sorted(records), f"Wrong archive inventory: {path}")
        for name, record in records.items():
            with z.open(name) as source:
                require(stream_info(source) == record, f"Archive verification failed: {name}")


def archive(path, group, meta):
    manifest = "PACKAGE_MANIFEST.json"
    require(manifest not in group.paths, "Manifest name collision")
    content = dump(dict(meta, members=group.records))
    records = {**group.records, manifest: stream_info(io.BytesIO(content))}
    with zipfile.ZipFile(path, "x", compression=zipfile.ZIP_DEFLATED) as z:
        for name in sorted(records):
            zi = zipfile.ZipInfo(name, STAMP)
            zi.compress_type = zipfile.ZIP_DEFLATED
            zi.create_system = 3
            zi.external_attr = 0o100644 << 16
            source = io.BytesIO(content) if name == manifest else regular(group.paths[name]).open("rb")
            with source, z.open(zi, "w") as target:
                require(stream_info(source, target) == records[name], f"Changed during packaging: {name}")
    verify(path, records)
    return {"archive": info(path), "members": records}


def launch(build, run, group, prefix, required, keep_state=False):
    receipt = read(build / "build_receipt.json")
    plan = read(run / "plan.json")
    report = read(run / "report.json")
    require(receipt["status"] == "compiled_and_disc_verified" and
            receipt["application_inputs_unchanged"] is True and receipt["disc_inputs_unchanged"] is True,
            f"Incomplete build receipt: {build}")
    require(plan["build_receipt_identity_verified"] is True and report["disc_inputs_unchanged"] is True and
            plan["state_loads"] is False and plan["emulated_memory_writes"] is False and
            plan["inputs"] == "ordinary keyboard events", f"Unexpected launch protocol: {run}")
    for ext in ("bin", "cue", "elf", "raw"):
        name = "CNINJA_" + receipt["revision"] + "." + ext
        record = info(build / name)
        expected = receipt["artifacts"][name]
        require(all(record[k] == expected[k] for k in ("bytes", "sha256")), f"Build artifact changed: {name}")
        if ext != "raw":
            require(record["sha256"] == plan[ext + "_sha256"], f"Launched {ext} differs: {run}")
    require(report["acceptance"]["passed"] is True, f"Native acceptance failed: {run}")
    checks(report["acceptance"]["checks"], required)
    latest = report["latest"]
    state = run / "checkpoints" / Path(latest["file"]).name
    match(state, latest["state_sha256"])
    if keep_state:
        group.add(prefix + "/checkpoints/" + state.name, state, latest["state_sha256"])
    group.add(prefix + "/build_receipt.json", build / "build_receipt.json")
    for name in ("plan.json", "report.json", "run.log", "observations.json"):
        group.add(prefix + "/" + name, run / name)
    shots = sorted((run / "native/snaps").glob("*.png"))
    for shot in (shots[-1:] if shots else []):
        group.add(prefix + "/" + shot.name, shot)
    return receipt, latest


def runtime_inputs(current, receipt, generated):
    compiled = receipt["application_inputs_sha256"]
    runtime = {k: v for k, v in current.items() if k.startswith(("src/", "data/audio/"))}
    runtime["src/main.c"] = generated
    require(runtime == {k:v for k,v in compiled.items() if k.startswith(("src/", "data/audio/"))},
            "Diagnostic runtime differs from current source/catalog")


def benchmark(kind, base, group, current, disc):
    prefix = "evidence/r05/" + kind
    full = kind != "cpu_isolated"
    receipt, latest = launch(base/"build", base/"native_run", group, prefix,
                             (*NATIVE_CHECKS[:{"integrated":12,"scene38":8,"cpu_isolated":6}[kind]],
                              "launched_inputs_unchanged"))
    report = read(base/"benchmark_report.json")
    prov = read(base/"diagnostic_provenance.json")
    require(report["passed"] is True and report["final_state_sha256"] == latest["state_sha256"],
            f"Benchmark state mismatch: {kind}")
    checks(report["checks"], BENCH_CHECKS)
    digests = SCENE if kind == "scene38" else DIGESTS
    require({r["tick"]:r["state_fnv32_hex"] for r in report["checkpoints"]} == digests and
            len(report["checkpoints"]) == 2, f"Checkpoint mismatch: {kind}")
    artifacts = receipt["artifacts"]
    for ext in ("elf", "raw"):
        require(report["exact_"+ext+"_sha256"] == artifacts["CNINJA_"+receipt["revision"]+"."+ext]["sha256"],
                f"Stale benchmark {ext}: {kind}")
    gen = prov["generated_main_sha256"]
    require(gen == receipt["application_inputs_sha256"]["src/main.c"], "Stale generated main")
    group.add(prefix+"/diagnostic_main.c", base/"generated_source/src/main.c", gen)
    if full:
        runtime_inputs(current, receipt, gen)
        expected_disc = disc if kind == "integrated" else {k:disc[k] for k in ("GRAPH.BIN","MAIN.BIN")}
        require(receipt["stream_assets"] is True and receipt["audio"] is (kind == "integrated") and
                receipt["disc_inputs_sha256"] == expected_disc and prov["original_main_sha256"] == current["src/main.c"],
                f"Stale diagnostic payload: {kind}")
    else:
        for k,v in current.items():
            if k.startswith("src/core/") or k == "src/native_sort.inc":
                require(receipt["application_inputs_sha256"].get(k) == v, "Stale isolated CPU: "+k)
    perf = report["performance"]
    require((perf["first_tick"], perf["last_tick"], perf["updates"]) == (600,1200,600), "Wrong timing window")
    if kind == "cpu_isolated":
        require(0 < perf["mean_logic_ms_per_update"] <= 343.651417, "Isolated CPU timing failed")
    if kind == "integrated":
        require(perf["updates_per_emulated_second"] >= 2.344336084, "Integrated cadence regressed")
    if kind == "scene38":
        scene = read(base/"scene38_acceptance.json")
        require(scene["passed"] is True and scene["checkpoint_hashes"] == list(SCENE.values()) and
                scene["native_fused_iterations"][4] > 0 and
                prov["selector_intervention"]["writes"] == {"0x1bc000":56,"0x1bc006":5}, "Scene38 failed")
        checks(scene["checks"], ("benchmark_and_host_checkpoints","exact_probe_pc_tick_round_writes","stage_copy_exercised"))
        group.add(prefix+"/scene38_acceptance.json", base/"scene38_acceptance.json")
    for name in ("benchmark_report.json","diagnostic_provenance.json","source_main.diff"):
        group.add(prefix+"/"+name, base/name)


def audio(a, group, current, disc):
    fixture = a.audio_fixture
    if fixture.is_dir():
        fixture = fixture/"fixture.json"
    base = fixture.parent.parent
    prefix = "evidence/r05/audio_probe"
    receipt, latest = launch(base/"build", base/"native_run", group, prefix, (*NATIVE_CHECKS,"launched_inputs_unchanged"))
    report, state, fx = map(read, (a.audio_report, a.audio_state, fixture))
    require(report["passed"] is True and report["scope"] == "isolated command diagnostic" and
            state["complete"] is True and report["transport"] and all(report["transport"].values()) and
            len(report["cues"]) == 12 and all(c["passed"] is True for c in report["cues"]), "Audio probe failed")
    for key,path in {"wav":base/"native_run/native/output.wav", "manifest":ROOT/"data/audio/manifest.json",
                     "state_json":a.audio_state,"fixture":fixture,"validator":ROOT/"tools/audio/validate_native.py",
                     "oracle":E/"audio/measured.json"}.items():
        match(path,report[key+"_sha256"])
    require(state["state_sha256"] == latest["state_sha256"] and state["binding"] == fx["binding"] and
            state["manifest_sha256"] == current["data/audio/manifest.json"] and
            state["elf_sha256"] == receipt["artifacts"]["CNINJA_R05.elf"]["sha256"] and
            state["disc_inputs"] == receipt["disc_inputs_sha256"] == disc and
            state["diagnostic_main_sha256"] == fx["diagnostic_main_sha256"] and
            fx["original_inputs"]["src/main.c"] == current["src/main.c"], "Audio state/fixture identity mismatch")
    match(ROOT/"tools/audio/probe_fixture.inc",fx["template_sha256"])
    runtime_inputs(current, receipt, fx["diagnostic_main_sha256"])
    group.add(prefix+"/diagnostic_main.c",fixture.parent/"src/main.c",fx["diagnostic_main_sha256"])
    for name,path in (("waveform.json",a.audio_report),("diagnostic_state.json",a.audio_state),("fixture.json",fixture)):
        group.add(prefix+"/"+name,path)


def oracle(current, disc):
    d = read(E/"phases/stage_oracle_final.json")
    require(d["original_commit"] == BASE and d["rom_sha256"] == disc["MAIN.BIN"], "Stale stage oracle")
    for key,h in d["sources"]["r05_native"].items():
        require(current.get(key) == h, "Stale stage oracle source: "+key)
    require("src/native_stage.inc" in d["sources"]["r05_native"], "Missing stage implementation identity")
    for key in ("natural","1c","38"):
        pair = d["streams"][key]
        for field in ("bytes","sha256"):
            require(pair["r05_native"][field] == pair["r04_generic"][field], "Stage stream mismatch: "+key)


def campaign(group):
    phases = E/"phases"
    verified = read(phases/"campaign_verified.json")
    tape = phases/"campaign_pads.bin"
    group.add(str(tape.relative_to(ROOT)),tape,verified["tape_sha256"])
    match(phases/"stage_oracle_final.json",verified["source_identity_sha256"])
    require(verified["streams"]["r04"] == verified["streams"]["r04_observed"] == verified["streams"]["r05"],
            "Natural campaign streams differ")
    fixture = phases/"round2_fixture"
    comparison = read(fixture/"comparison/comparison.json")
    require(comparison["passed"] is True and comparison["fixture_tick"] == 9750
            and comparison["viewport_differing_pixels"] == 0, "Round-two renderer mismatch")
    binding = read(fixture/"binding.json")
    for name,expected in binding["bound_files_sha256"].items():
        match(ROOT/safe_name(name), expected)
    for name in ("binding.json","comparison/comparison.json","expected_rgb555.png",
                 "comparison/native_viewport.png","comparison/difference.png","fixture/manifest.json",
                 "fixture/frozen_frame.inc","prepare.py","bind.py","compare_frozen_r05.py","build_fixture_r05.py"):
        path = fixture/name
        group.add(str(path.relative_to(ROOT)),path)


def committed(group, head):
    for entry in git("ls-tree","-rz",head).split(b"\0"):
        if not entry:
            continue
        meta, raw = entry.split(b"\t",1)
        name = safe_name(raw.decode())
        if name.startswith("evidence/") or name.startswith("data/audio/disc/"):
            continue
        require(meta.split()[0] in (b"100644",b"100755"), "Unexpected committed file mode: "+name)
        path = ROOT/name
        with regular(path).open("rb") as stream:
            object_id = hashlib.sha1(f"blob {path.stat().st_size}\0".encode()+stream.read()).hexdigest()
        require(object_id == meta.split()[2].decode(), "Uncommitted source: "+name)
        group.add(name,path)
    dirty = git("ls-files","--others","--exclude-standard","--","src","tests","tools","docs","experiments")
    require(not dirty, "Uncommitted source inputs: "+dirty.decode())


def release(a,tmp):
    source, play = Members(), Members()
    head = git("rev-parse","HEAD").decode().strip()
    git("merge-base","--is-ancestor",BASE,head)
    committed(source,head)
    current = application_inputs_sha256(ROOT)
    require(set(current) <= set(source.paths), "Build source missing from committed tree")
    payload = disc_inputs(ROOT/"data/regions/maincpu.bin", graphics=ROOT/"data/graphics/GRAPH.BIN",
                          audio_dir=ROOT/"data/audio/disc")
    disc = {name:info(p)["sha256"] for name,p in payload.items()}
    assets = read(ROOT/"data/audio/manifest.json")["assets"]
    require(len(assets)==32 and {r["filename"]:r["sha256"] for r in assets} ==
            {k:v for k,v in disc.items() if k not in ("GRAPH.BIN","MAIN.BIN")}, "Audio catalog mismatch")
    for name,path in payload.items():
        source.add(str(path.relative_to(ROOT)),path,disc[name])
    r, _ = launch(a.build,a.native,source,"evidence/r05/retail",(*NATIVE_CHECKS,"launched_inputs_unchanged"),True)
    require(r["revision"] == "R05" and r["resolution"] == [320,240] and r["music_work_buffer_bytes"] == 262144
            and all(r[k] is True for k in ("fast_polls","native_blocks","slice_exec","stream_assets","audio"))
            and r["sdk_provenance"]["effective_inputs_match_archive"] is True and
            r["sdk_provenance"]["archive_verified"] is True and r["sdk_provenance"]["archive_sha256"] == SDK_SHA256
            and r["application_inputs_sha256"] == current and r["disc_inputs_sha256"] == disc, "Stale retail build or flags")
    for ext in ("bin","cue","elf","raw","map"):
        name = "CNINJA_R05."+ext
        dest = play if ext in ("bin","cue") else source
        dest.add(name if dest is play else "build/r05_release/"+name, a.build/name,
                 None if ext=="map" else r["artifacts"][name]["sha256"])
    for kind,path in (("integrated",a.integrated),("cpu_isolated",a.cpu),("scene38",a.scene)):
        benchmark(kind,path,source,current,disc)
    audio(a,source,current,disc)
    oracle(current,disc)
    campaign(source)
    for folder in (E,E/"audio",E/"audio/verification",E/"integration",E/"phases",E/"cpu",E/"packaging"):
        if not folder.is_dir() or folder.is_symlink():
            continue
        for p in sorted(folder.iterdir()):
            if (not p.is_symlink() and p.is_file() and p.stat().st_size <= 2_000_000 and
                p.suffix in {".md",".json",".log",".py",".inc",".c",".csv",".png",".txt"}):
                source.add(str(p.relative_to(ROOT)),p)
    bundle = tmp/"SOURCE_HISTORY.bundle"
    git("-c","pack.threads=1","bundle","create",str(bundle),"HEAD")
    git("bundle","verify",str(bundle))
    require(git("bundle","list-heads",str(bundle)).decode().strip()==head+" HEAD","Bundle HEAD mismatch")
    source.add(bundle.name,bundle)
    leeme = tmp/"LEEME.txt"
    leeme.write_text("Caveman Ninja para Saturn — R05\nExtrae ambos archivos en la misma carpeta. "
                     "Abre CNINJA_R05.cue en el emulador de Saturn. Resolución 320×240. "
                     "Versión de desarrollo. La prueba integrada mide menos de tres actualizaciones de juego por segundo. "
                     "Verificado en Mednafen. La prueba en consola física queda pendiente.\n",encoding="utf-8")
    play.add(leeme.name,leeme)
    summary = {}
    for label,group in (("Jugable",play),("Fuentes",source)):
        name = "Caveman_Ninja_Saturn_R05_"+label+".zip"
        summary[name] = archive(tmp/name,group,{"commit":head,"baseline":BASE,"omissions":OMITTED,
            "scene38_scope":"The scene38 application writes two selector values. The emulator performs no external RAM writes or state loads."})
    report = "R05_package_verification.json"
    (tmp/report).write_bytes(dump(summary))
    names = [*summary,report]
    require(not any(os.path.lexists(a.output_dir/n) for n in names), "Output already exists")
    final_source = Members()
    committed(final_source,head)
    require(all(source.records.get(k) == v for k,v in final_source.records.items()) and
            git("rev-parse","HEAD").decode().strip() == head and
            application_inputs_sha256(ROOT) == current, "Source changed before publication")
    final_payload = disc_inputs(ROOT/"data/regions/maincpu.bin",graphics=ROOT/"data/graphics/GRAPH.BIN",
                                audio_dir=ROOT/"data/audio/disc")
    require({k:info(v)["sha256"] for k,v in final_payload.items()} == disc, "Payload changed before publication")
    created = []
    try:
        for n in names:
            os.link(tmp/n,a.output_dir/n)
            created.append(n)
    except OSError:
        for n in created:
            (a.output_dir/n).unlink()
        raise
    for name in summary:
        print(name,summary[name]["archive"])


def main():
    p = argparse.ArgumentParser(description=__doc__)
    defaults = {"build":ROOT/"build/r05_release","native":E/"native_release","integrated":E/"ab_integrated_release",
                "cpu":E/"ab_sort_prefix","scene":E/"native_scene38","audio-report":E/"audio/diagnostic_waveform.json",
                "audio-state":E/"audio/diagnostic_state.json","audio-fixture":E/"audio/native_probe/source/fixture.json",
                "output-dir":ROOT/"build/packages_r05"}
    for name,path in defaults.items():
        p.add_argument("--"+name,type=Path,default=path)
    p.add_argument("--list",action="store_true",help="List configured inputs without reading or writing them")
    a = p.parse_args()
    if a.list:
        print(dump({k:str(v) for k,v in vars(a).items() if k!="list"}).decode(),end="")
        return
    for name in defaults:
        key = name.replace("-","_")
        setattr(a,key,getattr(a,key).resolve())
    a.output_dir.mkdir(exist_ok=True,parents=True)
    with tempfile.TemporaryDirectory(dir=a.output_dir) as tmp:
        release(a,Path(tmp))


if __name__ == "__main__":
    main()

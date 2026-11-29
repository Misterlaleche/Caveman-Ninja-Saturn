#!/usr/bin/env python3
"""Reproduce CNinja original-driver audio captures with an explicit receipt."""
from __future__ import annotations
import argparse
import hashlib
import json
import os
from pathlib import Path
import subprocess
import time
import wave

ROOT=Path(__file__).resolve().parents[2]
SCRIPT=Path(__file__).with_name("trace.lua")

def sha(path):
    with Path(path).open("rb") as f:return hashlib.file_digest(f,"sha256").hexdigest()

def capture(args):
    output=args.output.resolve()
    output.mkdir(parents=True,exist_ok=False)
    for name in ("cfg","nvram","states","snaps","diff"):(output/name).mkdir()
    runtime=args.runtime.resolve()
    script=args.script.resolve()
    executable=runtime/"usr/games/mame"
    env=os.environ.copy()
    env.update(LD_LIBRARY_PATH=str(runtime/"usr/lib/x86_64-linux-gnu"),
               SDL_VIDEODRIVER="dummy",SDL_AUDIODRIVER="dummy",
               CN_AUDIO_OUTPUT=str(output),CN_AUDIO_FRAMES=str(args.frames),
               CN_AUDIO_SCENARIO=args.scenario)
    for option,name in ((args.park_command,"CN_AUDIO_PARK_COMMAND"),
                        (args.park_occurrence,"CN_AUDIO_PARK_OCCURRENCE"),
                        (args.inject_command,"CN_AUDIO_INJECT_COMMAND")):
        if option is not None:env[name]=str(option)
    command=[str(executable),"cninja","-rompath",str(args.rompath.resolve()),
             "-pluginspath",str(runtime/"usr/share/games/mame/plugins"),
             "-noreadconfig","-nowriteconfig","-skip_gameinfo","-video","none",
             "-sound","none","-nothrottle","-noautoframeskip","-frameskip","0",
             "-samplerate","44100","-wavwrite",str(output/"out.wav"),
             "-autoboot_delay","0","-autoboot_script",str(script)]
    for flag,name in (("cfg_directory","cfg"),("nvram_directory","nvram"),
                      ("state_directory","states"),("snapshot_directory","snaps"),
                      ("diff_directory","diff")):
        command.extend(("-"+flag,str(output/name)))
    version=subprocess.run([str(executable),"-help"],env=env,text=True,capture_output=True,check=True).stdout.splitlines()[0]
    receipt={"game":"cninja","version":version,"frames":args.frames,
             "scenario":args.scenario,"command":command,"mame_sha256":sha(executable),
             "script_sha256":sha(script),"rom_sha256":sha(args.rompath/"cninja.zip"),
             "park_command":args.park_command,"park_occurrence":args.park_occurrence,
             "inject_command":args.inject_command,
             "audio_cpu_modified":False,"guessed_noop_replacement":False,
             "isolation":"none" if args.park_command is None else "68000 SR=2700, PC=036dd8 (original 60fe); audio CPU and clocks continue"}
    (output/"source.lua").write_bytes(script.read_bytes())
    started=time.monotonic()
    with (output/"run.log").open("w") as log:
        result=subprocess.run(command,env=env,cwd=output,stdout=log,stderr=subprocess.STDOUT,timeout=600)
    receipt.update(exit_code=result.returncode,wall_seconds=time.monotonic()-started)
    if (output/"out.wav").exists():
        with wave.open(str(output/"out.wav"),"rb") as w:
            receipt["wave"]={"rate":w.getframerate(),"width":w.getsampwidth(),
                "channels":w.getnchannels(),"frames":w.getnframes(),"duration":w.getnframes()/w.getframerate()}
        receipt["wav_sha256"]=sha(output/"out.wav")
    (output/"receipt.json").write_text(json.dumps(receipt,indent=2)+"\n")
    print(json.dumps(receipt,indent=2),flush=True)
    if result.returncode:raise SystemExit(result.returncode)

if __name__=="__main__":
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument("--runtime",type=Path,default=ROOT.parent/"tools/cn_audio_runtime")
    p.add_argument("--rompath",type=Path,default=ROOT.parent/"recovered")
    p.add_argument("--script",type=Path,default=SCRIPT)
    p.add_argument("--output",type=Path,required=True)
    p.add_argument("--frames",type=int,default=1800)
    p.add_argument("--scenario",choices=("natural","coin"),default="natural")
    p.add_argument("--park-command",help="Original command byte, hexadecimal, at which to isolate")
    p.add_argument("--park-occurrence",type=int,default=1)
    p.add_argument("--inject-command",help="Optional diagnostic replacement of the selected single command")
    a=p.parse_args()
    if a.inject_command and not a.park_command:p.error("--inject-command requires --park-command")
    capture(a)

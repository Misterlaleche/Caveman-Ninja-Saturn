#!/usr/bin/env python3
"""Run the historic independent oracle with the exact accepted R08 input tape.

The child starts without -O and with -E, so PYTHONOPTIMIZE cannot disable the
historic verifier's assertions. Its original bytes and receipts stay intact.
"""
import argparse
import hashlib
from pathlib import Path
import subprocess
import sys

ROOT=Path(__file__).resolve().parents[2]
TAPE_BYTES=520000
TAPE_SHA256='365f96a4e61761c0630e2ca95cd639703aa3fc9415907a954f3b22ce4439d2cc'


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    for key in ('baseline','tape','out'):
        parser.add_argument('--'+key,type=Path,required=True)
    args=parser.parse_args()
    try:
        tape=args.tape.read_bytes()
        if len(tape)!=TAPE_BYTES or hashlib.sha256(tape).hexdigest()!=TAPE_SHA256:
            raise ValueError('Require the canonical 130000-tick R08 tape, with no trailing bytes')
    except (OSError,ValueError) as error:
        parser.error(str(error))
    result=subprocess.run([sys.executable,'-E',str(ROOT/'evidence/r06/phases/verify_tape.py'),
        '--baseline',str(args.baseline.resolve()),'--tape',str(args.tape.resolve()),
        '--out',str(args.out.resolve())])
    if result.returncode:
        raise SystemExit(f'Independent campaign oracle failed (exit {result.returncode})')
    return 0


if __name__=='__main__':
    raise SystemExit(main())

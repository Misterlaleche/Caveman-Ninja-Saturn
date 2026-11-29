#!/usr/bin/env python3
"""Extend the accepted R06 input prefix with ordinary two-player controls.

The extension depends only on the global tick. It neither executes the game
nor reads or writes emulated CPU, memory, selectors or device state.
"""
import argparse
import hashlib
import json
from pathlib import Path

PREFIX_TICKS = 42000
PREFIX_SHA256 = 'e700957c06c9f5f3f3ae64175ed8f436958cb6c029a9b8bc3842981815c28fd0'
MAX_TICKS = 1000000


def extend(prefix: bytes, ticks: int) -> bytes:
    if type(ticks) is not int or not PREFIX_TICKS <= ticks <= MAX_TICKS:
        raise ValueError('Expected an integer tick count from 42000 to 1000000')
    if len(prefix) != 4 * PREFIX_TICKS or hashlib.sha256(prefix).hexdigest() != PREFIX_SHA256:
        raise ValueError('Require the exact accepted 42000-tick R06 prefix')
    data = bytearray(prefix)
    for tick in range(PREFIX_TICKS, ticks):
        player, system = 0xff, 0xfff7
        if (tick - 300) % 120 < 4:
            system &= ~3
        if (tick - 360) % 60 < 4:
            player &= ~128
        player &= ~8
        if tick % 18 < 9:
            player &= ~16
        if tick % 31 < 5:
            player &= ~32
        data.extend((player, player, system >> 8, system & 255))
    return bytes(data)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--prefix', type=Path, required=True)
    parser.add_argument('--ticks', type=int, default=130000)
    parser.add_argument('--output', type=Path, required=True)
    args = parser.parse_args()
    try:
        data = extend(args.prefix.read_bytes(), args.ticks)
        metadata = args.output.with_suffix(args.output.suffix + '.json')
        if args.output.exists() or metadata.exists():
            raise ValueError('Output tape or metadata already exists')
        args.output.parent.mkdir(parents=True, exist_ok=True)
        with args.output.open('xb') as stream:
            stream.write(data)
        report = dict(ticks=args.ticks, bytes=len(data),
                      sha256=hashlib.sha256(data).hexdigest(),
                      prefix_ticks=PREFIX_TICKS, prefix_sha256=PREFIX_SHA256,
                      record_format='big-endian active-low pad16,system16',
                      extension_policy=dict(mode=3, jump_period=31, attack_period=18,
                                            coin_period=120, start_period=60),
                      generator_sha256=hashlib.sha256(Path(__file__).read_bytes()).hexdigest(),
                      scope='Fixed ordinary inputs only; no scene or saved-state injection')
        with metadata.open('x') as stream:
            json.dump(report, stream, indent=2)
            stream.write('\n')
    except (OSError, ValueError) as error:
        parser.error(str(error))
    print(json.dumps(report, indent=2))


if __name__ == '__main__':
    main()

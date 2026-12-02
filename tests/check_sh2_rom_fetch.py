#!/usr/bin/env python3
"""Check SH-2 register-spill cost on the checked direct-ROM fetch path.

Input is GCC -save-temps assembly from the exact final LTO link. This is a
performance regression assertion, complementary to CPU/bus-state tests: the
ordinary direct-ROM leaf must not inherit the generic fault path's six saved
registers. No timing is inferred from this static check.
"""
import argparse
import json
import re
from pathlib import Path


def inspect(paths):
    found = []
    for path in paths:
        text = path.read_text()
        for match in re.finditer(r"^(_m68k_fetch(?:[.][^:\n]+)?):$", text, re.M):
            end = text.find("\n\t.size", match.end())
            if end < 0:
                raise ValueError(f"missing function end in {path}")
            body = text[match.end():end]
            # Callee-saved spills before the first branch execute even when
            # the ROM word is admitted by every guard.
            prologue = re.split(r"^\s*(?:bt|bf|bra|braf|jmp|jsr|bsr|rts)(?:[.]s)?\b", body, maxsplit=1, flags=re.M)[0]
            spills = re.findall(r"^\s*mov[.]l\s+r(?:8|9|10|11|12|13|14),@-r15", prologue, re.M)
            found.append({"path":str(path),"function":match.group(1),"unconditional_callee_saved_spills":len(spills)})
    if not found:
        raise ValueError("no retained m68k_fetch symbol found; inspect inlined callers separately")
    return found


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("assembly", nargs="+", type=Path)
    args = parser.parse_args()
    result = inspect(args.assembly)
    print(json.dumps({"functions":result,"maximum_common_path_saved_registers":1},indent=2))
    return int(any(row["unconditional_callee_saved_spills"] > 1 for row in result))


if __name__ == "__main__":
    raise SystemExit(main())

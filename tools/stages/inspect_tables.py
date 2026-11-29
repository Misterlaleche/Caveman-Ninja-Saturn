#!/usr/bin/env python3
"""Read the original World ver4 selector/transition tables without modification."""
import argparse
import hashlib
import json
from pathlib import Path
import struct

ROOT = Path(__file__).resolve().parents[2]
ORIGINAL_SHA256 = "b5653f72c96fab80e44f6b2c12eb93bed63b9a1386c32a4f7d732fbbaac578a1"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--program", type=Path, default=ROOT / "data/regions/maincpu.bin")
    parser.add_argument("--out", type=Path, required=True)
    args = parser.parse_args()
    data = args.program.read_bytes()
    digest = hashlib.sha256(data).hexdigest()
    if digest != ORIGINAL_SHA256:
        parser.error("The checked addresses apply only to the supplied original World ver4 program")
    expected = {
        0x1812: "0c790006001bc08666000030",
        0x1824: "4eb9000467324eb900044552",
        0x33b52: "08f9000000184d7233f9001bc08000184d6c",
        0x33b64: "3039001bc080064000040c79003800184d6c6600000606400008",
        0x33c34: "70003039001bc080e28845fa000e4e7133f20000001bc0064e75",
    }
    for address, value in expected.items():
        wanted = bytes.fromhex(value)
        if data[address:address + len(wanted)] != wanted:
            parser.error(f"Instruction signature mismatch at0x{address:06x}")
    records = []
    for scene in range(0, 0x4c, 4):
        records.append({
            "selector": scene, "selector_hex": f"0x{scene:02x}",
            "round": struct.unpack_from(">H", data, 0x33c4e + scene // 2)[0],
            "round_word_rom_address": f"0x{0x33c4e + scene // 2:06x}",
            "intro_call": f"0x{struct.unpack_from('>I', data, 0x1ae0 + scene)[0]:06x}",
            "initialization_record": f"0x{struct.unpack_from('>I', data, 0x8d0 + scene)[0]:06x}",
            "normal_loader_probed": scene < 0x3c,
        })
    exits = []
    for offset in range(0x33b8c, 0x33c34, 8):
        dx, dy, round_id, scene = struct.unpack_from(">4H", data, offset)
        exits.append({"rom_address": f"0x{offset:06x}", "x_threshold": dx, "y_threshold": dy,
                      "round": round_id, "selector": scene})
    report = {
        "scope": "Read-only original table and exact instruction evidence; labels describe selectors, not independently verified level names",
        "program": str(args.program.resolve()), "sha256": digest,
        "instruction_signatures": {f"0x{k:06x}": v for k, v in expected.items()},
        "selector_device_write": "0x1bc000", "selector_device_read": "0x1bc080",
        "round_device_write": "0x1bc006", "round_device_read": "0x1bc086",
        "round_lookup_function": "0x033c34", "round_table": "0x033c4e",
        "selectors": records,
        "original_attract_table": {"rom_address": "0x002f52", "selectors": list(struct.unpack_from(">3H", data, 0x2f52)),
                                   "fourth_demo_assignment_pc": "0x04720c", "fourth_selector": 4},
        "exit_object_table": {"rom_address": "0x033b8c", "record_bytes": 8, "records": exits},
        "completion_dispatch": {"round_compare_pc": "0x001812", "round": 6,
                                "calls": ["0x046732", "0x044552"], "regular_loader_bypassed": "0x00184c",
                                "routine_selector_base": "0x3c", "routine_table_rom_address": "0x046726",
                                "routine_table_values": list(struct.unpack_from(">3I", data, 0x46726)),
                                "known_exit_selectors": [0x3c, 0x40, 0x44],
                                "selector_0x48_note": "Round table contains6, but no corresponding fourth entry precedes the completion routine; not claimed to be a playable scene"},
    }
    args.out.parent.mkdir(parents=True, exist_ok=True)
    args.out.write_text(json.dumps(report, indent=2) + "\n")
    print(args.out)


if __name__ == "__main__":
    main()

"""Read-only ELF/symbol helpers retained from the earlier profile analysis."""
import re
import struct
import subprocess

def sections(elf):
    data = elf.read_bytes()
    shoff = struct.unpack_from(">I", data, 32)[0]
    size, count, string_index = struct.unpack_from(">3H", data, 46)
    tables = [struct.unpack_from(">10I", data, shoff + size * i) for i in range(count)]
    strings = data[tables[string_index][4]:tables[string_index][4] + tables[string_index][5]]
    result = {}
    for row in tables:
        name = strings[row[0]:].split(b"\0")[0].decode()
        result[name] = {"address": row[3], "bytes": row[5], "file_offset": row[4],
                        "kind": row[1], "data": data[row[4]:row[4] + row[5]] if row[1] != 8 else b""}
    return result

def functions(elf):
    lines = subprocess.check_output(["nm", "-S", "-n", str(elf)], text=True)
    result = []
    for line in lines.splitlines():
        match = re.fullmatch(r"([0-9a-fA-F]+) ([0-9a-fA-F]+) ([tT]) (\S+)", line)
        if match:
            address, size = int(match[1], 16), int(match[2], 16)
            if size:
                result.append({"address": address, "end": address + size, "name": match[4]})
    return result

def resolve_lines(elf, addresses):
    # Caller-selected addresses are descriptive samples, not exact interrupted PCs.
    command = ["addr2line", "-e", str(elf), "-a", "-f", "-i", "-C"]
    result = subprocess.run(command, input="".join(f"{a:x}\n" for a in addresses),
                            text=True, stdout=subprocess.PIPE, stderr=subprocess.PIPE, check=True)
    current, pending = None, []
    mapping = {}
    for line in result.stdout.splitlines():
        if line.startswith("0x"):
            if current is not None:
                mapping[current] = [{"function": pending[i], "location": pending[i + 1]}
                                    for i in range(0, len(pending), 2)]
            current, pending = int(line, 16), []
        else:
            pending.append(line)
    if current is not None:
        mapping[current] = [{"function": pending[i], "location": pending[i + 1]}
                            for i in range(0, len(pending), 2)]
    return mapping

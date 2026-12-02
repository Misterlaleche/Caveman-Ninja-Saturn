"""Check exact entry admission and build gates against the source selectors."""
import importlib.util
import os
from pathlib import Path
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
SPEC = importlib.util.spec_from_file_location("generate_dispatch", ROOT / "tools/native/generate_dispatch.py")
GEN = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(GEN)


class NativeDispatchTableTests(unittest.TestCase):
    def test_table_is_current(self):
        self.assertEqual((ROOT / "src/native_dispatch.inc").read_text(), GEN.render(GEN.entries()))

    def test_nested_target_cases_are_not_resumable_entries(self):
        text = """switch(next_pc){
            case 0x100u: if(x){switch(target){case 0x222u:break;}} break;
            case 0x104u: {switch(target){case 0x333u:break;}} break;
            case 0x108u: break;
            default: return 0;
        }"""
        self.assertEqual(GEN.cases(text, "next_pc"), {0x100, 0x104, 0x108})

    def test_all_build_gates_all_pcs_and_aliases(self):
        groups = GEN.entries()
        flags = {}
        for gate, bit in (("R", 1), ("B", 2), ("P", 4)):
            for pc in groups[gate]:
                flags[pc] = flags.get(pc, 0) | bit
        rows = ",\n".join("{%du,%du}" % pair for pair in sorted(flags.items()))
        harness = r"""
            #include <stdint.h>
            #include <stdio.h>
            typedef uint8_t u8;
            typedef uint32_t u32;
            #include "native_dispatch.inc"
            static const struct {u32 pc;unsigned flags;} expected[]={ROWS};
            int main(void){
                const unsigned gates=CN_NATIVE_ROUTINES|CN_NATIVE_BLOCKS*2|CN_FAST_POLLS*4;
                unsigned index=0;
                for(u32 pc=0;pc<0x47000u;pc++){
                    int want=0;
                    if(index<sizeof(expected)/sizeof(*expected) && pc==expected[index].pc){
                        want=(expected[index++].flags&gates)!=0;
                    }
                    if(!!native_dispatch_entry(pc)!=want){
                        fprintf(stderr,"gate=%u pc=%x want=%d\n",gates,pc,want);return 1;
                    }
                }
                for(unsigned i=0;i<sizeof(expected)/sizeof(*expected);i++){
                    if(native_dispatch_entry(expected[i].pc|0x1000000u) ||
                       native_dispatch_entry(expected[i].pc|0xff000000u))return 2;
                }
                return native_dispatch_entry(0xffffffffu)?3:0;
            }
        """.replace("ROWS", rows)
        with tempfile.TemporaryDirectory() as tmp:
            source = Path(tmp) / "selector.c"
            executable = Path(tmp) / "selector"
            source.write_text(harness)
            for gates in range(8):
                defines = [f"-DCN_NATIVE_ROUTINES={gates & 1}",
                           f"-DCN_NATIVE_BLOCKS={(gates >> 1) & 1}",
                           f"-DCN_FAST_POLLS={(gates >> 2) & 1}"]
                with self.subTest(gates=gates):
                    subprocess.run([os.environ.get("CC", "cc"), "-std=c11", "-O2", "-Wall", "-Wextra",
                                    "-Werror", *defines, "-I", str(ROOT / "src"),
                                    str(source), "-o", str(executable)], check=True)
                    subprocess.run([str(executable)], check=True)


if __name__ == "__main__":
    unittest.main()

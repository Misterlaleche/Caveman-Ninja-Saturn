# Caveman Ninja: verified Ghidra headless analysis

## Result

Ghidra 12.2 PUBLIC, build 20261016, ran in the available Linux workspace with Eclipse Temurin OpenJDK 25.0.5.1+2-LTS. Both the 68000 and SH-2 synthetic checks imported a real binary, decoded instructions, and invoked the native decompiler successfully (exit 0). The synthetic function returned `0x2a` on both architectures.

The actual Caveman Ninja main CPU ROM was then imported and analyzed at base address zero. The final reproducible run exited **0** in **17.69 seconds**, reported successful automatic analysis and successful export, and left the input ROM unchanged. Ghidra identified **566 functions** and **21,522 instructions** under this analysis configuration. These are inferred analysis results, not a claim that all code or all routines were recovered.

## Exact input and configuration

- Input: `data/regions/maincpu.bin`, 786,432 bytes (`0xC0000`).
- SHA-256: `b5653f72c96fab80e44f6b2c12eb93bed63b9a1386c32a4f7d732fbbaac578a1`.
- Loader: `BinaryLoader`; base address: `0x000000`.
- Processor language: `68000:BE:32:default`; compiler specification: `default`.
- The ROM block is readable, executable, and not writable.
- Explicit entry seeds come only from the first 64 actual 68000 vector-table entries. No profiled hot PC was manually declared to be a function start.
- Automatic analysis was limited to 2 CPUs and 120 seconds per file; the run finished before that limit.
- Only ROM is mapped. Board RAM and MMIO are not mapped in this project, so inferred global names do not constitute a complete board memory map.

The actual initial stack pointer is `0x188000`; the reset entry is `0x166`; IRQ levels 3, 4 and 5 point to `0x25E34`, `0x25E0C` and `0x0FE4`, respectively. The shared exception handler is `0x100`. `vectors.tsv` preserves all 64 raw entries.

## Useful recovered routines

The addresses below were recovered by the vector-seeded analysis. The names describing their behavior are interpretations supported by the exported assembly, the corresponding pseudocode and the call sites, not original developer symbols.

| Entry | Observed behavior | Primary files |
|---|---|---|
| `0x000484` | Writes `0x01800000` at the current `A1`, advances `A1` by 8, and repeats until `A1 == 0x1A4800`. Direct calls include `0x046E` and `0x319A`. This supports the interpretation that the caller clears the remaining sprite entries. | `function_000484.asm`, `function_000484.c` |
| `0x025D0C` | Performs one adjacent compare/swap pass on the byte index list beginning at `0x18749A`, using the pointer table at ROM `0x36FE`. It orders by unsigned object byte `+0x1F`, then by the unsigned value formed from word `+0x1A` and word `+0x3A`; equal keys retain order. ROM byte `0x3117` is `0x4C`, so the pass performs 76 comparisons. | `function_025d0c.asm`, `function_025d0c.c` |
| `0x011E0A` | Stores a zero longword at `0x184E3A` and every 128 bytes thereafter, for 77 iterations (`D7` starts at `0x4C` and the loop uses `DBF`). | `function_011e0a.asm`, `function_011e0a.c` |
| `0x00313E` | Walks 77 index entries, processes objects whose first byte has bit 7 set, and calls `0x484` after the walk. This supplies caller context for the sprite-tail clearing loop. | `function_00313e.asm`, `function_00313e.c` |

`incoming_references.tsv` gives the call and other reference addresses known to this Ghidra project. It is not exhaustive: indirect dispatch and unreachable/unrecovered code may contain additional callers. `range_*.asm` files retain exact ROM instruction bytes and nearby context. Each exported `.c` file explicitly identifies itself as Ghidra pseudocode.

## Limitations that matter for a native rewrite

- Of the 11 selected inferred functions, 10 produced pseudocode. The transition function at `0x225BA` failed native decompilation with an invalid/unmapped inferred control-flow target (`r0x43fb268a`); the exact failure is retained in `decompilation.tsv` and `console.log`. Its assembly is preserved, but there is no `.c` export for it.
- The reset and IRQ5 functions completed decompilation but emitted unresolved instruction/control-flow warnings. Their C output must be treated as partial analysis. The run recorded 13 warnings; they are preserved in `manifest.json` and the logs.
- The nearby second polling loop at `0x115C` has decoded assembly but no containing function was inferred in this run.
- Function bodies, prototypes, variable types and calling conventions are inferred. In particular, a generated `void` signature does not describe all 68000 register or condition-code inputs/outputs.
- Pseudocode is evidence for a rewrite, not replacement source to paste directly into the Saturn port. Any optimization still has to preserve CPU-visible register state, flags, memory accesses, timing/interrupt boundaries and the existing test digest.
- The verification demonstrates headless analysis and native decompilation in this workspace. It does not verify a Ghidra GUI, a live hardware debugger, or execution on an iPhone.

## Reproduce

From the project root, with a supported Ghidra installation and JDK 25 available:

```sh
python tools/ghidra/run_analysis.py \
  --ghidra-dir /absolute/path/to/ghidra_12.2_PUBLIC \
  --jdk-dir /absolute/path/to/jdk-25.0.5.1+2 \
  --output evidence/new_ghidra_analysis
```

The output directory must not already exist; this prevents stale exports from entering a new manifest. The script checks the ROM hash, imports the ROM, seeds its real vectors with `PrepareCavemanNinja.java`, runs analysis, and exports evidence with `ExportCavemanNinja.java`. It records the exact argument vector, Java version, Ghidra application properties, script hashes, output hashes, process exit status, completion markers and ROM preservation in `manifest.json`. The final verified command and exact installed paths are already stored there.

The saved Ghidra project is `projects/cninja_world4.gpr` with its companion `projects/cninja_world4.rep` directory. Keep both together to reopen it. Runtime settings/cache are generated under `runtime_state`; they are not required to understand the text exports.

## Runtime provenance

A previously downloaded archive was available in the workspace, so no new binary download was required. The SHA-256 of the Ghidra archive was checked against the official Ghidra 12.2 release page:

- Official release: https://github.com/NationalSecurityAgency/ghidra/releases/tag/Ghidra_12.2_build
- Ghidra ZIP SHA-256: `2c2cd776db3c1f6a097ba418922378ac3649cadd5e844a6f5f088ae628a7be67`.
- Recovered JDK tarball SHA-256: `760f91b22c3efc9bd1b64ff950598231be82928cc807e30691a0e7a2995a62c0`, matching its recovered Adoptium metadata.

`runtime_checks/verification.json` and the accompanying console logs preserve the capability checks. An empty `analyzeHeadless` invocation prints usage and returns exit 1; both actual binary-import/decompiler checks returned exit 0.

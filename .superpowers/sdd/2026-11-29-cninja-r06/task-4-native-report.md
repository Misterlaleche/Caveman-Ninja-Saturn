# Root implementation report

Added R06discmetadata,7-counterELFparsing,80-bytecachetelemetryparser,strictoptionalnativeFXgate/CLI+R06benchmarkflag,Makefiletest-r06andmapartifacthash. DidnotmodifyoldsoundstatsABI,SDKororiginalROM.

Red/greenlogs evidence/r06/integration/native_counters_{red,green}.log showrequired28Bpreviouslyrejected+knownextentrejections. Current4tests green. evidence/r06/integration/fx_cache_diagnostics_{red,green}.log:missing80Bparser/gate red,5behavioraltestsnowgreen(includingbadidentity/budget/readfail/priming/allocator tail/oldbackendcompatibility). Newglobalcode writtenaudioagent independently; realSH2compilation/nativeacceptance remainpending. ReviewdoNOTrepeatgeneralsuites,theywillrunafterallsourcefreeze. No native speed/sound successclaimyet.


## Review round 1 — aligned budget and exact telemetry decoding

All three findings in `task-4-native-review.md` were reproduced and corrected within the reassigned four-file scope. The reviewed copies in `task-4-native-reviewed/` were confirmed byte-identical before changes. No audio implementation, packager, campaign or emulator changes were made.

### Changes

- `tools/run_mednafen.py`: the R06 FX budget gate requires current and historical peak payload bytes to be multiples of 32. The largest raw asset length is rounded up to 32 bytes before adding the 16-byte combined header/tail allowance and comparing against the 131,072-byte capacity. Historical payload and allocator peaks remain independent; they are not added as if simultaneous.
- `tools/native_state.py`: a native-counter address without an explicit ELF extent is rejected. Explicit historical extents 12/20 and current extent 28 remain supported. After validating the FX extent 80, the reader decodes and validates only the two magic/version words before reading the remaining eighteen fields.
- `tests/test_fx_cache_diagnostics.py`: coordinated current/payload and peak/payload mutations reproduce the alignment hole. Raw lengths 131039/131040 pass; 131041/131055/131056/131057 fail under the rounded single-allocation limit. Two cached allocations reach the exact 131072-byte reservation and pass; three allocations at the same aligned payload exceed it and fail. A separate positive case preserves independently timed historical peaks. Unknown magic/version with only the header readable is rejected before payload access; valid headers still require a readable payload; invalid extent wins before identity decoding.
- `tests/test_native_counters.py`: incomplete size metadata is rejected both when the array's size entry is missing and when the entire size mapping is absent.

### Red / green verification

The new tests were run before the implementation change. FX diagnostics produced seven failing subcases (two coordinated alignment records, three formerly accepted raw lengths, two header-order cases); native counters produced two failing subcases for absent extent metadata. Both suites were green after the production correction. The existing audio and build-acceptance tests were also run because the shared acceptance function changed; their files were not edited.

Exact commands, with full output and exit codes, are preserved in `evidence/r06/integration/native_gate_review1.log`:

```sh
python -m unittest discover -s tests -p test_fx_cache_diagnostics.py -v
python -m unittest discover -s tests -p test_native_counters.py -v
python -m unittest discover -s tests -p test_audio_acceptance.py -v
python -m unittest discover -s tests -p test_build_checks.py -v
```

Final focused results:

```text
test_fx_cache_diagnostics.py: Ran 11 tests — OK — exit_code=0
test_native_counters.py: Ran 5 tests — OK — exit_code=0
test_audio_acceptance.py: Ran 2 tests — OK — exit_code=0
test_build_checks.py: Ran 3 tests — OK — exit_code=0
```

Total: **21 focused tests passing**. No campaign, general suite, native build or Mednafen run was performed for this correction. Independent final review remains root's next step.

### Fixed source identities

| File | SHA256 |
|---|---|
| `tools/run_mednafen.py` | `1d064c7e043466a6e5247ab3f403d684c3987122a6bb6884d16216162aecdc70` |
| `tools/native_state.py` | `b7908b7d1953dd40f3bce7c5cd6a57de48548172934125378811cb51179b690c` |
| `tests/test_fx_cache_diagnostics.py` | `f5b3e8545c68348cfb5b6daab2461cbd33400ed804d084cbc6c2be57ae7b592a` |
| `tests/test_native_counters.py` | `f398a61515b2ad047ed3697967a4a7606242e2179af4a1da739bb11c654c2deb` |

Review log SHA256: `4be66647a32d3b34a590268e36f8c35ee1a79dfb1a40c9a7a4f10bd3781d18f4`.

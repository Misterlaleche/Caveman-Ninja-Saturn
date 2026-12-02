# Rejected private cache experiment

This diagnostic compares R14 with its usual mixed instruction/data cache policy
(`CCR=0x01`) against data replacement disabled (`CCR=0x05`). The application
disables and purges the cache, then enables the requested mode from a cache-through
function address. Source, original assets, SDK, guest clocks and emulator state
are unchanged. Both runs cold boot with full graphics, music and effects.

The paired executable text and layout are identical: the complete 278,136-byte
raw images differ at exactly one mode byte, address `0x06047d9f`. The final CCR
values were read from retained native states. All four canonical guest digests
and native acceptance checks pass in both runs.

The change is rejected. Gameplay takes 91,374 ms for 600 updates in the control
and 127,793 ms with data replacement disabled (6.5664 versus 4.6951 updates/s).
Title and transition windows regress as well. Keep the existing cache policy.

`run_cache.py` preserves the exact diagnostic wrapper, including the original
workspace paths used for its run; it is an experiment receipt rather than an
installed production tool. `comparison.json` records window counters and the
paired identity check. The provenance files contain exact input and output hashes.
No disc is a deliverable while the cadence goal remains unmet.

The mode interpretation follows the SH7604 hardware manual ADE-602-085C Rev4.0,
section8.2, available at https://antime.kapsi.fi/sega/files/sh7604.pdf. Disabling
data replacement does not turn existing data hits off; this experiment purges
first and measures the resulting policy instead of inferring performance.

# MOVE static rejection before the hot-runner frame

Source base: frozen975e5c9. Production scope: only native_hot_kind in src/native_hot_control.inc. No PC, tick, dynamic operand address, audio, video, SDK or original-ROM changes.

The private no-observer trace reproduces all23 canonical replay files and shows150,970 transition entries that retire zero because MOVE destination modes3(postincrement) or4(predecrement) are already excluded. The same cases are3,415 in title and2,254 in gameplay.

Add one unsigned two-value destination-mode range check in the MOVE major-opcode arm. Return HOT_NONE for modes3/4 before native_hot_run creates its frame. Keep the body preflight unchanged and every other opcode classification identical. The guard does not admit any new operation or inspect mutable guest memory.

RED: independent frozen-R14 complete-state comparison still passes, while an instrumented native_hot_run-entry counter must be zero for every size/source/destination register combination with modes3/4. Baseline currently enters the heavy function. A valid MOVE must still enter and retire once, proving the entry probe is active.

GREEN: focused entry test,609,561 existing data frozen states,85,181 control states, dispatch and existing affected native/slice cases,16flag gates, canonical23files. Private cumulative counters must show exact predicted decreases in entries and zero retirement, identical successful burst histogram and retired counts.

Expected transition:237,716→86,746 entries;161,984→11,014 zero-retire;207,329 retired and75,732 successful bursts unchanged. No speed claim until native full-audio A/B. Inspect final exact SH2 selector, frame and text growth before freezing.

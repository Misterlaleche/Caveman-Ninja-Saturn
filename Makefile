PYTHON ?= python3
CC ?= cc
BUILD ?= build

.PHONY: test test-fast test-native test-r04 test-r05 test-r06 test-r07 test-r09 test-r10 test-r11 test-r12 host import saturn clean

test:
	$(PYTHON) -m unittest discover -s tests -p 'test_*.py' -v
	mkdir -p $(BUILD)/tests
	$(CC) -std=c11 -Wall -Wextra -Werror -I src tests/test_cadence.c -o $(BUILD)/tests/cadence
	$(BUILD)/tests/cadence
	$(CC) -std=c11 -O2 -Wall -Wextra -Werror -I src tests/test_board.c src/board.c src/core/src/m68k/*.c -o $(BUILD)/tests/board
	$(BUILD)/tests/board

test-fast:
	mkdir -p $(BUILD)/tests
	$(CC) -std=c11 -O2 -Wall -Wextra -Werror -DCN_FAST_POLLS=1 -I src tests/test_board.c src/board.c src/core/src/m68k/*.c -o $(BUILD)/tests/board_fast
	$(BUILD)/tests/board_fast

test-native:
	mkdir -p $(BUILD)/tests
	$(CC) -std=c11 -O2 -Wall -Wextra -Werror -DCN_NATIVE_BLOCKS=1 -DCN_FAST_POLLS=1 -I src tests/test_native_blocks.c src/board.c src/core/src/m68k/*.c -o $(BUILD)/tests/native_blocks
	$(BUILD)/tests/native_blocks
	$(CC) -std=c11 -O2 -Wall -Wextra -Werror -DCN_NATIVE_BLOCKS=1 -DCN_FAST_POLLS=1 -I src tests/test_native_sort.c src/board.c src/core/src/m68k/*.c -o $(BUILD)/tests/native_sort
	$(BUILD)/tests/native_sort

test-r04:
	mkdir -p $(BUILD)/tests
	$(CC) -std=c11 -O2 -Wall -Wextra -Werror -I tests/disc_stub -I src tests/test_disc.c src/disc.c -o $(BUILD)/tests/disc
	$(BUILD)/tests/disc
	$(CC) -std=c11 -O2 -Wall -Wextra -Werror -DCN_SOUND_TEST=1 -I src tests/test_sound.c src/sound.c -o $(BUILD)/tests/sound
	$(BUILD)/tests/sound
	$(CC) -std=c11 -O2 -Wall -Wextra -Werror -DCN_SATURN=1 -DCN_AUDIO=1 -I tests/audio_stub -I src tests/test_sound_native.c src/sound.c -o $(BUILD)/tests/sound_native
	$(BUILD)/tests/sound_native
	$(CC) -std=c11 -O2 -flto -Wall -Wextra -Werror -Wclobbered -DCN_SLICE_EXEC=1 -DCN_NATIVE_BLOCKS=1 -DCN_FAST_POLLS=1 -I src tests/test_slice_exec.c src/board.c src/core/src/m68k/*.c -o $(BUILD)/tests/slice_exec
	$(BUILD)/tests/slice_exec

test-r05:
	mkdir -p $(BUILD)/tests
	$(CC) -std=c11 -O2 -flto -Wall -Wextra -Werror -Wclobbered -I src tests/test_rom_fetch.c src/board.c src/core/src/m68k/*.c -o $(BUILD)/tests/rom_fetch
	$(BUILD)/tests/rom_fetch
	$(CC) -std=c11 -O2 -Wall -Wextra -Werror -DCN_NATIVE_BLOCKS=1 -DCN_SLICE_EXEC=1 -I src tests/test_native_stage.c src/board.c src/core/src/m68k/*.c -o $(BUILD)/tests/native_stage
	$(BUILD)/tests/native_stage
	$(CC) -std=c11 -O2 -Wall -Wextra -Werror -DCN_FAST_POLLS=1 -DCN_NATIVE_BLOCKS=1 -DCN_SLICE_EXEC=1 -I src tests/test_sort_prefix.c src/board.c src/core/src/m68k/*.c -Wl,--wrap=m68k_exec_move -o $(BUILD)/tests/sort_prefix
	$(BUILD)/tests/sort_prefix

test-r06:
	mkdir -p $(BUILD)/tests
	$(CC) -std=c11 -O2 -Wall -Wextra -Werror -DCN_NATIVE_BLOCKS=1 -DCN_FAST_POLLS=1 -DCN_SLICE_EXEC=1 -I src tests/test_native_sprite.c src/board.c src/core/src/m68k/*.c -o $(BUILD)/tests/native_sprite
	$(BUILD)/tests/native_sprite

test-r07:
	mkdir -p $(BUILD)/tests
	$(CC) -std=c11 -O2 -Wall -Wextra -Werror -DCN_NATIVE_BLOCKS=1 -DCN_FAST_POLLS=1 -DCN_SLICE_EXEC=1 -I src tests/test_native_object_scan.c src/board.c src/core/src/m68k/*.c -o $(BUILD)/tests/native_object_scan
	$(BUILD)/tests/native_object_scan
	$(CC) -std=c11 -O2 -flto -Wall -Wextra -Werror -Wclobbered -I src tests/test_irq_execution.c src/core/src/m68k/*.c -o $(BUILD)/tests/irq_execution
	$(BUILD)/tests/irq_execution
	$(PYTHON) -m unittest discover -s tests -p 'test_native_counters.py' -v

test-r09:
	$(PYTHON) tools/native/translate.py --check
	mkdir -p $(BUILD)/tests
	$(CC) -std=c11 -O2 -Wall -Wextra -Werror -DCN_NATIVE_ROUTINES=1 -DCN_NATIVE_BLOCKS=1 -DCN_FAST_POLLS=1 -DCN_SLICE_EXEC=1 -I src tests/test_native_routines_smoke.c src/board.c src/core/src/m68k/*.c -o $(BUILD)/tests/native_smoke
	$(BUILD)/tests/native_smoke
	$(CC) -std=c11 -O2 -flto -Wall -Wextra -Werror -Wclobbered -DCN_NATIVE_ROUTINES=1 -DCN_NATIVE_BLOCKS=1 -DCN_FAST_POLLS=1 -DCN_SLICE_EXEC=1 -I src tests/test_native_routines.c src/board.c src/core/src/m68k/*.c -o $(BUILD)/tests/native_routines
	$(BUILD)/tests/native_routines

test-r10:
	mkdir -p $(BUILD)/tests
	$(CC) -std=c11 -O2 -flto -Wall -Wextra -Werror -Wclobbered -DCN_NATIVE_ROUTINES=1 -DCN_NATIVE_BLOCKS=1 -DCN_FAST_POLLS=1 -DCN_SLICE_EXEC=1 -I src tests/test_native_polls.c src/board.c src/core/src/m68k/*.c -o $(BUILD)/tests/native_polls
	$(BUILD)/tests/native_polls
	$(CC) -std=c11 -O2 -flto -Wall -Wextra -Werror -Wclobbered -DCN_NATIVE_ROUTINES=1 -DCN_NATIVE_BLOCKS=1 -DCN_FAST_POLLS=1 -DCN_SLICE_EXEC=1 -I src tests/test_native_kernels.c src/board.c src/core/src/m68k/*.c -o $(BUILD)/tests/native_kernels
	$(BUILD)/tests/native_kernels

test-r11:
	$(PYTHON) tools/native/translate_movement.py --check
	mkdir -p $(BUILD)/tests
	$(CC) -std=c11 -O2 -flto -Wall -Wextra -Werror -Wclobbered -DCN_NATIVE_ROUTINES=1 -DCN_NATIVE_BLOCKS=1 -DCN_FAST_POLLS=1 -DCN_SLICE_EXEC=1 -I src tests/test_native_movement.c src/core/src/m68k/*.c -o $(BUILD)/tests/native_movement
	$(BUILD)/tests/native_movement
	$(CC) -std=c11 -O2 -flto -Wall -Wextra -Werror -Wclobbered -DCN_NATIVE_ROUTINES=1 -DCN_NATIVE_BLOCKS=1 -DCN_FAST_POLLS=1 -DCN_SLICE_EXEC=1 -I src tests/test_native_collision.c src/core/src/m68k/*.c -o $(BUILD)/tests/native_collision
	$(BUILD)/tests/native_collision

test-r12:
	mkdir -p $(BUILD)/tests
	$(CC) -std=c11 -O2 -flto -Wall -Wextra -Werror -Wclobbered -DCN_SLICE_EXEC=1 -I src tests/test_rom_bus.c src/board.c src/core/src/m68k/*.c -o $(BUILD)/tests/rom_bus
	$(BUILD)/tests/rom_bus
	$(CC) -std=c11 -O2 -flto -Wall -Wextra -Werror -Wclobbered -DCN_NATIVE_BLOCKS=1 -DCN_FAST_POLLS=1 -DCN_SLICE_EXEC=1 -I src tests/test_native_sort_tail.c src/board.c src/core/src/m68k/*.c -o $(BUILD)/tests/native_sort_tail
	$(BUILD)/tests/native_sort_tail
	$(CC) -std=c11 -O2 -flto -Wall -Wextra -Werror -Wclobbered -DCN_NATIVE_BLOCKS=1 -DCN_FAST_POLLS=1 -DCN_SLICE_EXEC=1 -I src tests/test_native_sprite_tail.c src/board.c src/core/src/m68k/*.c -o $(BUILD)/tests/native_sprite_tail
	$(BUILD)/tests/native_sprite_tail
	$(PYTHON) -m unittest discover -s tests -p 'test_graphics_r12.py' -v
	$(PYTHON) -m unittest discover -s tests -p 'test_*counters.py' -v
	$(PYTHON) -m unittest discover -s tests -p 'test_renderer_comparison.py' -v

.PHONY: test-r13a
.PHONY: test-sprite-driver
test-sprite-driver:
	mkdir -p $(BUILD)/tests
	$(CC) -std=c11 -O2 -flto -Wall -Wextra -Werror -Wclobbered -DCN_NATIVE_ROUTINES=1 -DCN_NATIVE_BLOCKS=1 -DCN_FAST_POLLS=1 -DCN_SLICE_EXEC=1 -I src tests/test_native_sprite_driver.c src/board.c src/core/src/m68k/*.c -o $(BUILD)/tests/native_sprite_driver
	$(BUILD)/tests/native_sprite_driver

test-r13a:
	mkdir -p $(BUILD)/r13a-tests
	$(CC) -std=c11 -O2 -Wall -Wextra -Werror -I tests/disc_stub -I src tests/test_disc.c src/disc.c -o $(BUILD)/r13a-tests/test_disc
	$(BUILD)/r13a-tests/test_disc
	$(CC) -std=c11 -O2 -Wall -Wextra -Werror -I tests/disc_stub -I src tests/test_disc_recovery.c -o $(BUILD)/r13a-tests/test_disc_recovery
	$(BUILD)/r13a-tests/test_disc_recovery
	$(PYTHON) -m unittest discover -s tests -p 'test_graphics_stream.py' -v
	$(PYTHON) -m unittest discover -s tests -p 'test_graphics_video.py' -v
	$(PYTHON) -m unittest discover -s tests -p 'test_graphics_r12.py' -v

.PHONY: test-r14
test-r14: test-r10 test-sprite-driver
	mkdir -p $(BUILD)/r14-tests
	$(CC) -std=c11 -O2 -flto -Wall -Wextra -Werror -Wclobbered -DCN_NATIVE_ROUTINES=1 -DCN_NATIVE_BLOCKS=1 -DCN_FAST_POLLS=1 -DCN_SLICE_EXEC=1 -I src tests/test_native_title_wait.c src/board.c src/core/src/m68k/*.c -o $(BUILD)/r14-tests/native_title_wait
	$(BUILD)/r14-tests/native_title_wait
	$(CC) -std=c11 -O2 -flto -Wall -Wextra -Werror -Wclobbered -DCN_NATIVE_ROUTINES=1 -DCN_NATIVE_BLOCKS=1 -DCN_FAST_POLLS=1 -DCN_SLICE_EXEC=1 -I src tests/test_native_sprite_clear.c src/board.c src/core/src/m68k/*.c -o $(BUILD)/r14-tests/native_sprite_clear
	$(BUILD)/r14-tests/native_sprite_clear
	$(CC) -std=c11 -O2 -flto -Wall -Wextra -Werror -Wclobbered -DCN_NATIVE_ROUTINES=1 -DCN_NATIVE_BLOCKS=1 -DCN_FAST_POLLS=1 -DCN_SLICE_EXEC=1 -I src tests/test_native_blocks.c src/board.c src/core/src/m68k/*.c -o $(BUILD)/r14-tests/native_blocks
	$(BUILD)/r14-tests/native_blocks
	$(PYTHON) -m unittest discover -s tests -p 'test_benchmark_windows.py' -v

host:
	mkdir -p $(BUILD)/host
	$(CC) -std=c11 -O2 -Wall -Wextra -I src tools/host_runner.c src/board.c src/core/src/m68k/*.c -o $(BUILD)/host/cninja

import:
	$(PYTHON) tools/import_rom.py "$(ROM)"

saturn:
	$(PYTHON) tools/build_saturn.py $(ARGS)

clean:
	$(PYTHON) -c "import shutil; shutil.rmtree('build', ignore_errors=True)"

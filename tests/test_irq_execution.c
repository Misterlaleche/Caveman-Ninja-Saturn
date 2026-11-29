/* Use one fixture in separately linked baseline and candidate executables.
 * --emit writes CPU state, memory, and ordered callback events at each checkpoint. */
#include "core/include/m68k.h"

#include <stddef.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

enum { ENTRY = 0x400, STOP_PC = 0x480, SSP = 0x1e00, USP = 0x1f00 };
enum Route { STEP, STEP_NO_EXCEPTIONS, EXECUTE, SLICED, SLICED_ROM };
enum EventKind { FC, ACK, INSTRUCTION, READ16, READ32, WRITE16, WRITE32, PC, BEFORE };
enum Trigger { NONE, INSTRUCTION_IRQ, READ_IRQ, BEFORE_IRQ };

typedef struct {
    u32 kind;
    u32 address;
    u32 value;
} Event;

static M68kCpu cpu;
static u8 memory[8192];
static Event events[64];
static u32 event_count, snapshots;
static unsigned checks;
static bool emit;
static const char *scenario;
static enum Route route;
static int ack_response, ack_changes_level;
static enum Trigger trigger;

static void expect(const char *label, bool passed)
{
    ++checks;
    if (!passed) {
        fprintf(stderr, "FAIL %s (%s, route %d, checkpoint %u), PC=%06x SR=%04x IPL=%d remaining=%d\n",
                label, scenario, route, snapshots, cpu.pc, (unsigned)cpu.sr,
                cpu.irq_level, cpu.cycles_remaining);
        exit(EXIT_FAILURE);
    }
}

static void put16(u32 address, u16 value)
{
    memory[address] = (u8)(value >> 8);
    memory[address + 1] = (u8)value;
}

static void put32(u32 address, u32 value)
{
    put16(address, (u16)(value >> 16));
    put16(address + 2, (u16)value);
}

static u16 get16(u32 address)
{
    return (u16)(memory[address] << 8 | memory[address + 1]);
}

static u32 get32(u32 address)
{
    return (u32)get16(address) << 16 | get16(address + 2);
}

static u32 handler(unsigned vector)
{
    return 0x800 + 2 * vector;
}

static void log_event(enum EventKind kind, u32 address, u32 value)
{
    expect("callback record fits fixture", event_count < sizeof(events) / sizeof(*events));
    events[event_count++] = (Event){kind, address, value};
}

static void on_fc(M68kCpu *c, unsigned fc)
{
    log_event(FC, fc, c->sr);
}

static int on_ack(M68kCpu *c, int level)
{
    log_event(ACK, (u32)level, c->sr);
    if (ack_changes_level >= 0)
        m68k_set_irq(c, ack_changes_level);
    return ack_response;
}

static void on_instruction(M68kCpu *c, u32 address)
{
    log_event(INSTRUCTION, address, c->sr);
    if (trigger == INSTRUCTION_IRQ && address == ENTRY)
        m68k_set_irq(c, 4);
}

static u16 on_read16(M68kCpu *c, u32 address)
{
    expect("word read in fixture", address <= sizeof(memory) - 2);
    u16 value = get16(address);
    log_event(READ16, address, value);
    if (trigger == READ_IRQ && address == ENTRY)
        m68k_set_irq(c, 4);
    return value;
}

static u32 on_read32(M68kCpu *c, u32 address)
{
    (void)c;
    expect("long read in fixture", address <= sizeof(memory) - 4);
    u32 value = get32(address);
    log_event(READ32, address, value);
    return value;
}

static void on_write16(M68kCpu *c, u32 address, u16 value)
{
    (void)c;
    expect("word write in fixture", address <= sizeof(memory) - 2);
    log_event(WRITE16, address, value);
    put16(address, value);
}

static void on_write32(M68kCpu *c, u32 address, u32 value)
{
    (void)c;
    expect("long write in fixture", address <= sizeof(memory) - 4);
    log_event(WRITE32, address, value);
    put32(address, value);
}

static void on_pc(M68kCpu *c, u32 address)
{
    log_event(PC, address, c->sr);
}

static int before_instruction(M68kCpu *c)
{
    log_event(BEFORE, c->pc, (u32)c->irq_level);
    if (c->pc == ENTRY + 2)
        m68k_set_irq(c, 4);
    return 0;
}

static void setup(const char *name, enum Route entry, M68kModel model, u16 sr)
{
    scenario = name;
    route = entry;
    trigger = NONE;
    event_count = 0;
    ack_response = (int)M68K_INT_ACK_AUTOVECTOR;
    ack_changes_level = -1;

    memset(memory, 0xa5, sizeof(memory));
    for (unsigned vector = 2; vector <= 255; ++vector) {
        put32(4 * vector, handler(vector));
        put16(handler(vector), 0x4e73); /* RTE */
    }
    put16(ENTRY, 0x4e71);     /* NOP */
    put16(ENTRY + 2, 0x4e71); /* NOP */
    put16(ENTRY + 4, 0x60fe); /* BRA to self */
    put16(STOP_PC, 0x4e72);   /* STOP #$2400 */
    put16(STOP_PC + 2, 0x2400);
    put16(STOP_PC + 4, 0x4e71);

    m68k_init(&cpu, memory, sizeof(memory));
    m68k_set_model(&cpu, model);
    cpu.sr = sr;
    cpu.pc = ENTRY;
    cpu.ppc = ENTRY - 2;
    cpu.usp = USP;
    cpu.ssp = SSP;
    cpu.a_regs[7].l = sr & M68K_SR_S ? SSP : USP;
    cpu.d_regs[0].l = 0x12345678;
    if (route != SLICED_ROM) {
        m68k_set_fc_callback(&cpu, on_fc);
        m68k_set_instr_hook_callback(&cpu, on_instruction);
        m68k_set_read16_callback(&cpu, on_read16);
        m68k_set_read32_callback(&cpu, on_read32);
        m68k_set_write16_callback(&cpu, on_write16);
        m68k_set_write32_callback(&cpu, on_write32);
        m68k_set_pc_changed_callback(&cpu, on_pc);
    }
}

static int run(int budget)
{
    M68kSliceCallback before = trigger == BEFORE_IRQ ? before_instruction : NULL;
    switch (route) {
    case STEP:
    case STEP_NO_EXCEPTIONS: {
        int previous = cpu.cycles_remaining;
        m68k_step_ex(&cpu, route == STEP);
        return previous - cpu.cycles_remaining;
    }
    case EXECUTE:
        return m68k_execute(&cpu, budget);
    case SLICED:
        return m68k_execute_sliced(&cpu, budget, before);
    case SLICED_ROM:
        return m68k_execute_sliced_rom(&cpu, budget, before, memory, 0x1000);
    }
    abort();
}

static void write_snapshot(const void *data, size_t size)
{
    if (size && fwrite(data, 1, size, stdout) != size) {
        perror("writing IRQ fixture snapshot");
        exit(EXIT_FAILURE);
    }
}

static void checkpoint(int consumed)
{
    if (emit) {
        M68kCpu state;
        memcpy(&state, &cpu, sizeof(state));
        state.memory = NULL;
        memset(state.fault_trap, 0, sizeof(state.fault_trap));
        write_snapshot(&snapshots, sizeof(snapshots));
        write_snapshot(&consumed, sizeof(consumed));
        write_snapshot(&state, offsetof(M68kCpu, cycles_remaining) + sizeof(state.cycles_remaining));
        write_snapshot(memory, sizeof(memory));
        write_snapshot(&event_count, sizeof(event_count));
        write_snapshot(events, event_count * sizeof(*events));
    }
    ++snapshots;
    event_count = 0;
}

static void interrupt_frame(unsigned vector, u32 old_pc, u16 old_sr)
{
    bool model10 = cpu.model == M68K_MODEL_68010;
    u32 sp = model10 ? SSP - 8 : SSP - 6;
    expect("interrupt reaches the selected vector", cpu.pc == handler(vector));
    expect("interrupt switches to the supervisor stack", cpu.a_regs[7].l == sp);
    expect("frame saves interrupted SR and PC", get16(sp) == old_sr && get32(sp + 2) == old_pc);
    if (model10)
        expect("68010 format-zero frame carries vector offset", get16(sp + 6) == 4 * vector);
}

static void level_mask_matrix(void)
{
    /* Bit i states whether a level is accepted at SR mask i. The level-7
     * edge is tested separately from the maskable levels in the table. */
    const unsigned accepted_masks[] = {0x00, 0x01, 0x03, 0x07, 0x0f, 0x1f, 0x3f, 0x00};
    for (enum Route entry = STEP; entry <= SLICED_ROM; ++entry)
    for (int model10 = 0; model10 <= 1; ++model10)
    for (int supervisor = 0; supervisor <= 1; ++supervisor)
    for (int stopped = 0; stopped <= 1; ++stopped)
    for (int pending = 0; pending <= 1; ++pending)
    for (unsigned mask = 0; mask < 8; ++mask)
    for (unsigned level = 0; level < 8; ++level) {
        u16 sr = (u16)((supervisor ? M68K_SR_S : 0) | mask << 8 | 0x15);
        setup("level and mask matrix", entry, model10 ? M68K_MODEL_68010 : M68K_MODEL_68000, sr);
        cpu.stopped = stopped;
        m68k_set_irq(&cpu, (int)level);
        /* Cover snapshots in which a held level 7 has already been serviced,
         * and snapshots in which a latched edge has since been deasserted. */
        cpu.nmi_pending = pending;

        bool accepted = (accepted_masks[level] & (1u << mask)) != 0 || (level == 7 && pending);
        accepted = accepted && entry != STEP_NO_EXCEPTIONS;
        int consumed = run(1);
        expect("IRQ costs 44 cycles, an idle STOP or NOP costs 4", consumed == (accepted ? 44 : 4));
        expect("single boundary retains signed cycle debt",
               cpu.cycles_remaining == (entry < EXECUTE ? 0 : 1) - consumed);
        if (accepted) {
            interrupt_frame(24 + level, ENTRY, sr);
            expect("live SR receives interrupt mask", cpu.sr == ((sr & 0x1f) | M68K_SR_S | level << 8));
            expect("IRQ clears stopped and auto-clears line and latch", !cpu.stopped && !cpu.irq_level && !cpu.nmi_pending);
            expect("user stack pointer is preserved", cpu.usp == USP && get16(USP - 2) == 0xa5a5);
        } else {
            expect("rejected interrupt leaves SR, stack and latch unchanged",
                   cpu.sr == sr && cpu.a_regs[7].l == (supervisor ? SSP : USP) &&
                   cpu.irq_level == (int)level && cpu.nmi_pending == (pending != 0) &&
                   cpu.stopped == (stopped != 0) && get16(SSP - 2) == 0xa5a5);
            expect("idle STOP stays put, running PC executes a NOP", cpu.pc == (stopped ? ENTRY : ENTRY + 2));
        }
        checkpoint(consumed);
    }
}

static void acknowledge_and_return(void)
{
    const int response[] = {(int)M68K_INT_ACK_AUTOVECTOR, (int)M68K_INT_ACK_SPURIOUS, 0x40};
    const unsigned vectors[] = {28, 24, 64};
    for (enum Route entry = STEP; entry <= SLICED; ++entry) {
        if (entry == STEP_NO_EXCEPTIONS)
            continue;
        for (unsigned index = 0; index < sizeof(response) / sizeof(*response); ++index) {
            setup("acknowledge ordering and RTE", entry, M68K_MODEL_68000, 0x0015);
            ack_response = response[index];
            ack_changes_level = index == 2 ? 0 : -1;
            m68k_set_int_ack_callback(&cpu, on_ack);
            m68k_set_irq(&cpu, 4);
            int consumed = run(1);
            expect("accepted user IRQ costs 44 cycles", consumed == 44);
            unsigned vector = vectors[index];
            interrupt_frame(vector, ENTRY, 0x0015);
            const Event expected[] = {
                {FC, 7, 0x0015}, {ACK, 4, 0x0015},
                {FC, 5, 0x2015}, {WRITE32, SSP - 4, ENTRY},
                {FC, 5, 0x2015}, {WRITE16, SSP - 6, 0x0015},
                {FC, 5, 0x2015}, {READ32, 4 * vector, handler(vector)},
                {PC, handler(vector), 0x2015},
            };
            expect("FC7/IACK precede exception stack and vector events",
                   event_count == sizeof(expected) / sizeof(*expected) &&
                   !memcmp(events, expected, sizeof(expected)));
            expect("ACK holds or deasserts the line as directed", cpu.irq_level == (index == 2 ? 0 : 4));
            checkpoint(consumed);

            int rte_budget = entry == STEP ? 1 : 44;
            consumed = run(rte_budget);
            expect("RTE restores the user PC, SR and stack", consumed == 20 &&
                   cpu.pc == ENTRY && cpu.sr == 0x0015 && cpu.a_regs[7].l == USP && cpu.ssp == SSP);
            checkpoint(consumed);

            consumed = run(entry == STEP ? 1 : 20);
            expect("held IRQ can retrigger after RTE, deasserted IRQ allows NOP",
                   index == 2 ? consumed == 4 && cpu.pc == ENTRY + 2 :
                   consumed == 44 && cpu.pc == handler(vector));
            checkpoint(consumed);
        }
    }
}

static void stop_and_nmi(void)
{
    for (enum Route entry = EXECUTE; entry <= SLICED_ROM; ++entry) {
        setup("STOP, wake and carried debt", entry, M68K_MODEL_68010, 0x2700);
        cpu.pc = STOP_PC;
        const struct { int budget, consumed, remaining; } slices[] = {
            {1, 4, -3}, {3, 0, 0}, {1, 4, -3}, {4, 4, -3}, {0, 0, -3},
            {43, 44, -4}, {1, 0, -3}, {3, 0, 0}, {1, 20, -19}, {19, 0, 0}, {1, 4, -3},
        };
        for (unsigned index = 0; index < sizeof(slices) / sizeof(*slices); ++index) {
            if (index == 3)
                m68k_set_irq(&cpu, 4); /* STOP's new mask is 4. */
            if (index == 5)
                m68k_set_irq(&cpu, 5);
            int consumed = run(slices[index].budget);
            expect("split budget carries guest instruction and interrupt debt",
                   consumed == slices[index].consumed && cpu.cycles_remaining == slices[index].remaining);
            if (index < 5) {
                expect("STOP idle and masked IRQ stay at instruction after STOP",
                       cpu.stopped && cpu.pc == STOP_PC + 4);
            } else if (index < 8) {
                expect("eligible IRQ wakes STOP", !cpu.stopped);
                interrupt_frame(29, STOP_PC + 4, 0x2400);
            } else {
                expect("68010 RTE restores STOP return PC, mask and stack",
                       !cpu.stopped && cpu.sr == 0x2400 && cpu.a_regs[7].l == SSP &&
                       cpu.pc == (index == 10 ? STOP_PC + 6 : STOP_PC + 4));
            }
            checkpoint(consumed);
        }
    }

    setup("NMI held, dormant deassertion and rearm", STEP, M68K_MODEL_68000, 0x2700);
    m68k_set_int_ack_callback(&cpu, on_ack);
    m68k_set_irq(&cpu, 7);
    m68k_set_irq(&cpu, 0);
    int consumed = run(1);
    expect("characterization: deasserted latch survives without vectoring",
           consumed == 4 && cpu.pc == ENTRY + 2 && cpu.nmi_pending);
    checkpoint(consumed);

    m68k_set_irq(&cpu, 7);
    consumed = run(1);
    expect("level 7 is taken at mask 7", consumed == 44 && !cpu.nmi_pending && cpu.irq_level == 7);
    interrupt_frame(31, ENTRY + 2, 0x2700);
    checkpoint(consumed);
    consumed = run(1);
    expect("RTE while held 7 does not retrigger", consumed == 20 && cpu.pc == ENTRY + 2);
    checkpoint(consumed);
    m68k_set_irq(&cpu, 7);
    consumed = run(1);
    expect("assigning a held level 7 does not create another edge", consumed == 4 && cpu.pc == ENTRY + 4);
    checkpoint(consumed);
    m68k_set_irq(&cpu, 0);
    m68k_set_irq(&cpu, 7);
    consumed = run(1);
    expect("new level-7 edge vectors", consumed == 44 && cpu.pc == handler(31));
    checkpoint(consumed);
}

static void callback_and_exception_boundaries(void)
{
    for (enum Route entry = EXECUTE; entry <= SLICED_ROM; ++entry) {
        for (enum Trigger change = INSTRUCTION_IRQ; change <= BEFORE_IRQ; ++change) {
            if ((entry == EXECUTE && change == BEFORE_IRQ) || (entry == SLICED_ROM && change != BEFORE_IRQ))
                continue;
            setup("callback asserts IRQ during the same execution call", entry, M68K_MODEL_68000, 0x2000);
            trigger = change;
            int consumed = run(5);
            expect("one NOP executes before the new IRQ", consumed == 48 && cpu.ppc == ENTRY);
            interrupt_frame(28, ENTRY + 2, 0x2000);
            checkpoint(consumed);
        }

        setup("accepted IRQ precedes odd opcode fetch", entry, M68K_MODEL_68000, 0x2000);
        cpu.pc = ENTRY + 1;
        m68k_set_irq(&cpu, 4);
        int consumed = run(1);
        expect("eligible IRQ wins before a faulting fetch", consumed == 44 && cpu.exception_thrown == 28);
        interrupt_frame(28, ENTRY + 1, 0x2000);
        checkpoint(consumed);

        setup("masked IRQ leaves odd opcode fetch fault", entry, M68K_MODEL_68000, 0x2400);
        cpu.pc = ENTRY + 1;
        m68k_set_irq(&cpu, 4);
        consumed = run(1);
        expect("masked IRQ does not suppress address error", consumed == 54 &&
               cpu.pc == handler(3) && cpu.fault_address == ENTRY + 1 && cpu.a_regs[7].l == SSP - 14);
        checkpoint(consumed);

        setup("IRQ versus trace", entry, M68K_MODEL_68000, 0xa000);
        m68k_set_irq(&cpu, 4);
        consumed = run(1);
        expect("IRQ wins before instruction trace and clears live trace", consumed == 44 && cpu.sr == 0x2400);
        interrupt_frame(28, ENTRY, 0xa000);
        checkpoint(consumed);

        setup("trace with masked IRQ", entry, M68K_MODEL_68000, 0xa400);
        m68k_set_irq(&cpu, 4);
        consumed = run(1);
        expect("masked IRQ leaves post-NOP trace", consumed == 4 && cpu.exception_thrown == 9);
        interrupt_frame(9, ENTRY + 2, 0xa400);
        checkpoint(consumed);
    }

    setup("characterization of level-7 edge raised during lower IRQ acknowledgement", STEP, M68K_MODEL_68000, 0x2000);
    ack_changes_level = 7;
    m68k_set_int_ack_callback(&cpu, on_ack);
    m68k_set_irq(&cpu, 4);
    int consumed = run(1);
    expect("existing behavior clears the NMI latch raised by the acknowledge callback",
           consumed == 44 && cpu.pc == handler(28) && cpu.irq_level == 7 && !cpu.nmi_pending);
    checkpoint(consumed);
    consumed = run(1);
    expect("characterized lost edge allows RTE before another interrupt", consumed == 20 && cpu.pc == ENTRY);
    checkpoint(consumed);
}

int main(int argc, char **argv)
{
    if (argc == 2 && !strcmp(argv[1], "--emit")) {
        emit = true;
    } else if (argc != 1) {
        fprintf(stderr, "usage: %s [--emit]\n", argv[0]);
        return EXIT_FAILURE;
    }

    level_mask_matrix();
    acknowledge_and_return();
    stop_and_nmi();
    callback_and_exception_boundaries();
    if (emit) {
        if (fflush(stdout) != 0) {
            perror("flushing IRQ fixture snapshots");
            return EXIT_FAILURE;
        }
    } else {
        printf("IRQ execution: %u checks, %u checkpoints, 0 failures\n", checks, snapshots);
    }
    return EXIT_SUCCESS;
}

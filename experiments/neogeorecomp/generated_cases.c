/* Generated from synthetic fixtures by neogeorecomp at af96b2b4. */
#include <neogeorecomp/cpu.h>
#include <neogeorecomp/bus.h>
void spike_case0(void) {
{ NG_INSN(4); CPU.d[0] = ng_logic32(0xFFFFFFFFu); }
CPU.pc=0x000102u;
}
void spike_case1(void) {
{ NG_INSN(4); uint16_t d = (uint16_t)CPU.d[0]; uint16_t r = ng_add16((uint16_t)1, d); CPU.d[0] = (CPU.d[0] & 0xFFFF0000u) | (uint16_t)(r); }
CPU.pc=0x000102u;
}
void spike_case2(void) {
{ NG_INSN(8); uint32_t as = CPU.a[0]; CPU.a[0] += 2; uint16_t v = ng_r16(as); ng_logic16(v); CPU.d[0] = (CPU.d[0] & 0xFFFF0000u) | (uint16_t)(v); }
CPU.pc=0x000102u;
}
void spike_case3(void) {
{ NG_INSN(8); uint16_t v = (uint16_t)CPU.d[0]; ng_logic16(v); uint32_t ad = CPU.a[1]; ng_w16(ad, v); }
CPU.pc=0x000102u;
}
void spike_case4(void) {
{ NG_INSN(16); uint32_t as = 0x001BC000u; uint16_t v = ng_r16(as); ng_logic16(v); CPU.d[0] = (CPU.d[0] & 0xFFFF0000u) | (uint16_t)(v); }
CPU.pc=0x000106u;
}
void spike_case5(void) {
{ NG_INSN(16); uint16_t v = (uint16_t)CPU.d[0]; ng_logic16(v); uint32_t ad = 0x001BC0A8u; ng_w16(ad, v); }
CPU.pc=0x000106u;
}
void spike_case6(void) {
{ NG_INSN(10); if (CC_NE) { CPU.pc = 0x000104u; return; } ng_cycles += -2; }
CPU.pc=0x000102u;
}
void spike_case7(void) {
{ NG_INSN(12); if (!CC_F) { uint16_t cnt = (uint16_t)(CPU.d[0] - 1); CPU.d[0] = (CPU.d[0] & 0xFFFF0000u) | (uint16_t)(cnt); if (cnt != 0xFFFF) { ng_cycles -= 2; CPU.pc = 0x000100u; return; } } ng_cycles += 2; }
CPU.pc=0x000104u;
}
void (*const spike_cases[])(void)={spike_case0,spike_case1,spike_case2,spike_case3,spike_case4,spike_case5,spike_case6,spike_case7};

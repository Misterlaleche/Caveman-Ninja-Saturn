/* Ghidra pseudocode; boundaries, types and calling convention inferred. Not original source. */

void FUN_00000484(void)

{
  undefined4 *in_A1;
  
  do {
    *in_A1 = 0x1800000;
    in_A1 = in_A1 + 2;
  } while (in_A1 != (undefined4 *)0x1a4800);
  return;
}


/* Inferred Ghidra pseudocode, not original source. */

void FUN_0001d29e(void)

{
  byte bVar1;
  int extraout_A0;
  byte *extraout_A0_00;
  
  func_0x0001ce34();
  func_0x0001d5ec();
  (*(code *)(&UNK_0001d2c4 + (short)(*(short *)(extraout_A0 + 4) << 2)))();
  if (*(short *)(extraout_A0_00 + 0x34) == 0) {
    return;
  }
  bVar1 = extraout_A0_00[0x5f];
  extraout_A0_00[0x5f] = bVar1 | 1;
  if ((bVar1 & 1) == 0) {
    *(ushort *)(extraout_A0_00 + 6) =
         (ushort)(byte)(&UNK_0001d732)[*(short *)(extraout_A0_00 + 4)] +
         *(short *)(extraout_A0_00 + 6);
    *extraout_A0_00 = *extraout_A0_00 | 0x20;
    return;
  }
  return;
}


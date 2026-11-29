/* Inferred Ghidra pseudocode, not original source. */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

void FUN_0001d0ca(void)

{
  byte bVar1;
  short sVar2;
  int in_A0;
  int extraout_A0;
  byte *extraout_A0_00;
  int extraout_A0_01;
  int extraout_A0_02;
  int iVar3;
  int extraout_A1;
  int extraout_A1_00;
  
  bVar1 = *(byte *)(in_A0 + 0x5e);
  *(byte *)(in_A0 + 0x5e) = bVar1 | 1;
  if ((bVar1 & 1) == 0) {
    *(undefined2 *)(in_A0 + 0x1c) = 0x2380;
    sVar2 = FUN_000121e2();
    iVar3 = extraout_A0_01;
    if (sVar2 != -1) {
      *(int *)(extraout_A1 + 0x44) = extraout_A0_01;
      *(undefined2 *)(extraout_A0_01 + 0x1c) = 0x2390;
      sVar2 = FUN_000121e2();
      iVar3 = extraout_A0_02;
      if (sVar2 != -1) {
        *(int *)(extraout_A1_00 + 0x44) = extraout_A0_02;
      }
    }
    *(undefined4 *)(iVar3 + 0x5a) =
         *(undefined4 *)(&UNK_0001d186 + (short)((_DAT_00184d20 & 7) << 2));
  }
  func_0x0001ce34();
  func_0x0001d5ec();
  (*(code *)(&UNK_0001d0f6 + (short)(*(short *)(extraout_A0 + 4) << 2)))();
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


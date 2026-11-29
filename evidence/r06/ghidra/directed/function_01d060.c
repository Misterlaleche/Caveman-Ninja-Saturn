/* Inferred Ghidra pseudocode, not original source. */

/* WARNING: Control flow encountered bad instruction data */
/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

void FUN_0001d060(void)

{
  byte bVar1;
  uint uVar2;
  short sVar3;
  byte *in_A0;
  int extraout_A0;
  int extraout_A0_00;
  byte *extraout_A0_01;
  int extraout_A0_02;
  int extraout_A0_03;
  int iVar4;
  int extraout_A1;
  int extraout_A1_00;
  byte *unaff_A2;
  byte *unaff_A3;
  undefined8 uVar5;
  
  in_A0[0x50] = 0x14;
  in_A0[10] = 1;
  in_A0[0xb] = 0x60;
  if ((DAT_001bc772 & 0x10) != 0) {
                    /* WARNING: Bad instruction - Truncating control flow here */
    halt_baddata();
  }
  *unaff_A2 = *unaff_A2 | 0x79;
  *in_A0 = *in_A0 | 2;
  _DAT_00187804 = 0;
  FUN_00010450();
  if (DAT_001bc61b != -0x46) {
                    /* WARNING: Bad instruction - Truncating control flow here */
    halt_baddata();
  }
  func_0x000039be();
  uVar5 = FUN_000430ba();
  uVar2 = (uint)((ulonglong)uVar5 >> 0x20);
  iVar4 = (int)uVar5;
  if (DAT_001bc7fa != 'Q') {
                    /* WARNING: Bad instruction - Truncating control flow here */
    halt_baddata();
  }
  *(uint *)(unaff_A2 + 0x55) =
       *(uint *)(unaff_A2 + 0x55) & ~((1 << iVar4) + -1 << (0x20 - uVar2) - iVar4) |
       (uVar2 & (1 << iVar4) - 1U) << (0x20 - uVar2) - iVar4;
  bVar1 = *unaff_A3;
  *unaff_A3 = bVar1 | 0xb1;
  if ((bVar1 | 0xb1) != 0) {
                    /* WARNING: Bad instruction - Truncating control flow here */
    halt_baddata();
  }
  bVar1 = *(byte *)(extraout_A0 + 0x5e);
  *(byte *)(extraout_A0 + 0x5e) = bVar1 | 1;
  if ((bVar1 & 1) == 0) {
    *(undefined2 *)(extraout_A0 + 0x1c) = 0x2380;
    sVar3 = FUN_000121e2();
    iVar4 = extraout_A0_02;
    if (sVar3 != -1) {
      *(int *)(extraout_A1 + 0x44) = extraout_A0_02;
      *(undefined2 *)(extraout_A0_02 + 0x1c) = 0x2390;
      sVar3 = FUN_000121e2();
      iVar4 = extraout_A0_03;
      if (sVar3 != -1) {
        *(int *)(extraout_A1_00 + 0x44) = extraout_A0_03;
      }
    }
    *(undefined4 *)(iVar4 + 0x5a) =
         *(undefined4 *)(&UNK_0001d186 + (short)((_DAT_00184d20 & 7) << 2));
  }
  func_0x0001ce34();
  func_0x0001d5ec();
  (*(code *)(&UNK_0001d0f6 + (short)(*(short *)(extraout_A0_00 + 4) << 2)))();
  if (*(short *)(extraout_A0_01 + 0x34) == 0) {
    return;
  }
  bVar1 = extraout_A0_01[0x5f];
  extraout_A0_01[0x5f] = bVar1 | 1;
  if ((bVar1 & 1) == 0) {
    *(ushort *)(extraout_A0_01 + 6) =
         (ushort)(byte)(&UNK_0001d732)[*(short *)(extraout_A0_01 + 4)] +
         *(short *)(extraout_A0_01 + 6);
    *extraout_A0_01 = *extraout_A0_01 | 0x20;
    return;
  }
  return;
}


/* Inferred Ghidra pseudocode, not original source. */

/* WARNING: Control flow encountered bad instruction data */

void FUN_0001d52c(void)

{
  short sVar1;
  byte bVar2;
  uint unaff_D5;
  byte *in_A0;
  byte *extraout_A0;
  int extraout_A0_00;
  byte *unaff_A4;
  
  if ((in_A0[0x23] & 1) != 0) {
    if ((in_A0[0x5f] & 0x40) == 0) {
      sVar1 = *(short *)(in_A0 + 8);
      *(short *)(in_A0 + 8) = sVar1 + -1;
      if (sVar1 != 0) {
        return;
      }
      in_A0[8] = 0;
      in_A0[9] = 0x10;
      *(short *)(in_A0 + 6) = *(short *)(in_A0 + 6) + 1;
      *in_A0 = *in_A0 | 0x20;
      bVar2 = in_A0[0x5f];
      in_A0[0x5f] = bVar2 | 0x80;
      if ((bVar2 & 0x80) != 0) {
        if (*(short *)(in_A0 + 6) == 3) {
          in_A0[0x5f] = in_A0[0x5f] | 0x40;
        }
        return;
      }
      DAT_00184d76 = DAT_00184d76 | 1;
      FUN_00010d46();
      if (DAT_001bc581 != '\0') {
                    /* WARNING: Bad instruction - Truncating control flow here */
        halt_baddata();
      }
      *unaff_A4 = *unaff_A4 & ~('\x01' << (unaff_D5 & 7));
      *(undefined1 *)(extraout_A0_00 + 0x20) = 0;
    }
    return;
  }
  func_0x0001ce34();
  bVar2 = extraout_A0[0x4f];
  extraout_A0[0x4f] = bVar2 & 0xbf;
  if ((bVar2 & 0x40) == 0) {
    bVar2 = extraout_A0[0x4f];
    extraout_A0[0x4f] = bVar2 & 0x7f;
    if ((bVar2 & 0x80) == 0) {
      return;
    }
    *(short *)(extraout_A0 + 0x12) = *(short *)(extraout_A0 + 0x12) + 0x30;
    if ((DAT_001bc59b & 0x80) != 0) {
                    /* WARNING: Bad instruction - Truncating control flow here */
      halt_baddata();
    }
  }
  *extraout_A0 = *extraout_A0 | 0x20;
  return;
}


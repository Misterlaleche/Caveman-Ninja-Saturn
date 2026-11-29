/* Inferred Ghidra pseudocode, not original source. */

/* WARNING: Control flow encountered bad instruction data */

void FUN_0001d35a(void)

{
  short sVar1;
  int extraout_A0;
  
  func_0x0001ce34();
  func_0x0001d5ec();
  sVar1 = func_0x0001d706();
  if ((*(short *)(extraout_A0 + 10) < 0x180) && (-0x80 < *(short *)(extraout_A0 + 10))) {
    return;
  }
  if ((DAT_001bc555 & 0x20) == 0) {
                    /* WARNING: Bad instruction - Truncating control flow here */
    halt_baddata();
  }
  *(undefined1 *)(extraout_A0 + sVar1) = *(undefined1 *)(extraout_A0 + sVar1);
                    /* WARNING: Bad instruction - Truncating control flow here */
  halt_baddata();
}


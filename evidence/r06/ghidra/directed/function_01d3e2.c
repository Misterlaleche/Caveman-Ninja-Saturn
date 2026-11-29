/* Inferred Ghidra pseudocode, not original source. */

/* WARNING: Control flow encountered bad instruction data */

void FUN_0001d3e2(void)

{
  int extraout_A0;
  
  func_0x0001ce34();
  func_0x0001d5ec();
  func_0x0001d706();
  if ((*(short *)(extraout_A0 + 10) < 0x180) && (-0x80 < *(short *)(extraout_A0 + 10))) {
    return;
  }
  if ((DAT_001bc604 & 0x10) == 0) {
                    /* WARNING: Bad instruction - Truncating control flow here */
    halt_baddata();
  }
                    /* WARNING: Bad instruction - Truncating control flow here */
  halt_baddata();
}


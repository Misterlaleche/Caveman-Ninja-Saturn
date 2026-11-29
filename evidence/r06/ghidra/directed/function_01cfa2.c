/* Inferred Ghidra pseudocode, not original source. */

/* WARNING: Control flow encountered bad instruction data */

void FUN_0001cfa2(void)

{
  int in_A0;
  int extraout_A0;
  int extraout_A0_00;
  undefined *unaff_A6;
  
  if (*(short *)(in_A0 + 0x36) == 0) {
    func_0x0001d736();
    in_A0 = extraout_A0;
  }
  if (*(char *)(in_A0 + 0x26) != '\0') {
    FUN_000430ba();
    FUN_0001c0a4();
    *(undefined2 *)(extraout_A0_00 + 0x34) = 0x40;
    in_A0 = extraout_A0_00;
    if (*(short *)(extraout_A0_00 + 0x36) == 0) {
      *(undefined1 *)(extraout_A0_00 + 0x50) = 0x18;
      if ((DAT_001bc6de & 0x10) != 0) {
                    /* WARNING: Bad instruction - Truncating control flow here */
        halt_baddata();
      }
      goto code_r0x0001d032;
    }
    if ((*(byte *)(extraout_A0_00 + 0x24) & 8) != 0) {
                    /* WARNING: Subroutine does not return */
      FUN_00001274();
    }
  }
  unaff_A6 = &UNK_0001d03c;
code_r0x0001d032:
                    /* WARNING: Could not recover jumptable at 0x0001d038. Too many branches */
                    /* WARNING: Treating indirect jump as call */
  (*(code *)(unaff_A6 + (short)(ushort)*(byte *)(in_A0 + 0x50)))();
  return;
}


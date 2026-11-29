/* Inferred Ghidra pseudocode, not original source. */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

void FUN_0000313e(void)

{
  short sVar1;
  byte *pbVar2;
  
  DAT_00184d1c = DAT_00184d1c & 0xfe;
  _DAT_00184d92 = 0x1a4000;
  sVar1 = 0x4c;
  pbVar2 = &DAT_0018749a;
  do {
    if ((**(byte **)(&LAB_000036fe + (short)((ushort)*pbVar2 << 2)) & 0x80) != 0) {
      FUN_00003118();
      FUN_00003350();
      FUN_00003206();
      FUN_0000326a();
    }
    sVar1 = sVar1 + -1;
    pbVar2 = pbVar2 + 1;
  } while (sVar1 != -1);
  FUN_00000484();
  DAT_00184d1c = DAT_00184d1c | 1;
  return;
}


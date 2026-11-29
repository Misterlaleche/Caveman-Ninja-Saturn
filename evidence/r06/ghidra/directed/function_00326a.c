/* Inferred Ghidra pseudocode, not original source. */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

void FUN_0000326a(void)

{
  ushort uVar1;
  short sVar2;
  short in_D1w;
  byte bVar3;
  byte *in_A0;
  byte *pbVar4;
  
  uVar1 = _DAT_00187496;
  if (in_D1w != -1) {
    pbVar4 = (byte *)(*(short **)((int)&PTR_DAT_0007ad38 + *(int *)(in_A0 + 0x3c)) + 1);
    sVar2 = **(short **)((int)&PTR_DAT_0007ad38 + *(int *)(in_A0 + 0x3c));
    if ((*in_A0 & 0x40) == 0) {
      do {
        *_DAT_00184d92 = *(ushort *)(in_A0 + 0x32);
        *_DAT_00184d92 = *(short *)(pbVar4 + 6) + *_DAT_00184d92;
        *_DAT_00184d92 = *_DAT_00184d92 & 0x1ff;
        *(byte *)_DAT_00184d92 = *pbVar4 | *(byte *)_DAT_00184d92;
        _DAT_00184d92[1] = *(ushort *)(pbVar4 + 2);
        _DAT_00184d92[2] = *(ushort *)(in_A0 + 0x30);
        _DAT_00184d92[2] = *(short *)(pbVar4 + 4) + _DAT_00184d92[2];
        _DAT_00184d92[2] = _DAT_00184d92[2] & 0x1ff;
        bVar3 = in_A0[1];
        if (pbVar4[1] != 0) {
          bVar3 = pbVar4[1];
        }
        *(byte *)(_DAT_00184d92 + 2) = bVar3 | *(byte *)(_DAT_00184d92 + 2);
        _DAT_00184d92[2] = uVar1 | _DAT_00184d92[2];
        _DAT_00184d92 = _DAT_00184d92 + 4;
        pbVar4 = pbVar4 + 8;
        sVar2 = sVar2 + -1;
      } while (sVar2 != -1);
    }
    else {
      do {
        *_DAT_00184d92 = *(ushort *)(in_A0 + 0x32);
        *_DAT_00184d92 = *(short *)(pbVar4 + 6) + *_DAT_00184d92;
        *_DAT_00184d92 = *_DAT_00184d92 & 0x1ff;
        *(byte *)_DAT_00184d92 = *pbVar4 | *(byte *)_DAT_00184d92;
        *(byte *)_DAT_00184d92 = *(byte *)_DAT_00184d92 ^ 0x20;
        _DAT_00184d92[1] = *(ushort *)(pbVar4 + 2);
        _DAT_00184d92[2] = *(ushort *)(in_A0 + 0x30);
        _DAT_00184d92[2] = (-0x10 - *(short *)(pbVar4 + 4)) + _DAT_00184d92[2];
        _DAT_00184d92[2] = _DAT_00184d92[2] & 0x1ff;
        bVar3 = in_A0[1];
        if (pbVar4[1] != 0) {
          bVar3 = pbVar4[1];
        }
        *(byte *)(_DAT_00184d92 + 2) = bVar3 | *(byte *)(_DAT_00184d92 + 2);
        _DAT_00184d92[2] = uVar1 | _DAT_00184d92[2];
        _DAT_00184d92 = _DAT_00184d92 + 4;
        pbVar4 = pbVar4 + 8;
        sVar2 = sVar2 + -1;
      } while (sVar2 != -1);
    }
  }
  return;
}


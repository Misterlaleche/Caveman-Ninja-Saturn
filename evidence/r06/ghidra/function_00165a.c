/* Ghidra pseudocode; boundaries, types and calling convention inferred. Not original source. */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

void FUN_0000165a(void)

{
  byte bVar1;
  
  _DAT_001bc006 = 1;
  _DAT_001bc000 = 0;
  _DAT_00184d6c = 0;
  _DAT_00184d6a = 0;
  _DAT_00184d7a = 0;
  _DAT_00184e16 = 0;
  _DAT_00184d96 = 0;
  _DAT_00184e96 = 0;
  _DAT_00184dd6 = 0;
  _DAT_00184d76 = 0;
  FUN_00003b8c();
  FUN_00002faa();
  _DAT_001bc002 = 0;
  FUN_0000339a();
  FUN_00027c2e();
  FUN_0000075a();
  FUN_00026cea();
  FUN_000271f0();
  FUN_00027186();
  FUN_0002725e();
  FUN_00024e7a();
  FUN_00025cf4();
  FUN_00001148();
  FUN_000013d0();
  while( true ) {
    while( true ) {
      FUN_00001148();
      FUN_00000d9c();
      FUN_0002699a();
      FUN_000033ec();
      FUN_000120fa();
      FUN_0000fdee();
      FUN_0000fb5a();
      FUN_0000fb5a();
      FUN_00033588();
      FUN_00011e0a();
      FUN_00033540();
      FUN_00033662();
      FUN_0003361a();
      FUN_00010d6e();
      FUN_00025d0c();
      FUN_0000313e();
      FUN_0002c450();
      FUN_0002d7b4();
      FUN_0002d73e();
      FUN_0002d816();
      FUN_0002990e();
      FUN_0002a31c();
      FUN_00028e56();
      FUN_0002906c();
      FUN_00029d58();
      FUN_00044176();
      bVar1 = DAT_00184d72 & 1;
      DAT_00184d72 = DAT_00184d72 & 0xfe;
      if (bVar1 != 0) break;
      bVar1 = DAT_00184d74 & 0x80;
      DAT_00184d74 = DAT_00184d74 & 0x7f;
      if (bVar1 == 0) {
        FUN_00002b8c();
        bVar1 = DAT_00184d75 & 0x80;
        DAT_00184d75 = DAT_00184d75 & 0x7f;
        if (bVar1 != 0) {
          _DAT_00184d70 = 0;
          _DAT_00187520 = 0;
          FUN_00002faa();
          FUN_00000354();
          _DAT_001bc0a8 = 1;
          FUN_0000038c();
          FUN_0000339a();
          FUN_000220e6();
          FUN_0000162e();
          return;
        }
        FUN_0002a0ac();
      }
      else {
        FUN_00029636();
        FUN_00002faa();
        FUN_00000354();
        FUN_000026e0();
        FUN_00002faa();
        _DAT_00184d76 = 0;
        FUN_0000339a();
        FUN_00027c2e();
        FUN_0000f954();
        FUN_0000fd24();
        FUN_0000075a();
        FUN_00026cea();
        FUN_000271f0();
        FUN_00027186();
        FUN_0002725e();
        FUN_00024e7a();
        FUN_00025cf4();
        FUN_00001148();
        FUN_0000038c();
        FUN_000013d0();
      }
    }
    FUN_0002a1d8();
    FUN_000005b0();
    FUN_00000354();
    FUN_00000c50();
    FUN_00002faa();
    func_0x00028d7e();
    FUN_0000339a();
    FUN_00001a46();
    _DAT_00184d70 = 0;
    _DAT_00187520 = 0;
    FUN_00000354();
    if (_DAT_001bc086 == 6) break;
    FUN_00002faa();
    FUN_00000354();
    _DAT_001bc002 = 0;
    FUN_0000339a();
    FUN_00027c2e();
    FUN_00028da8();
    FUN_0000075a();
    FUN_00026cea();
    FUN_000271f0();
    FUN_00027186();
    FUN_0002725e();
    FUN_00024e7a();
    FUN_00025cf4();
    FUN_00001148();
    FUN_0000038c();
    FUN_000013d0();
  }
  FUN_0000038c();
  FUN_00046732();
  FUN_00044552();
  _DAT_001bc000 = 0;
  _DAT_001bc0a8 = 1;
  FUN_000220e6();
  FUN_0000162e();
  return;
}


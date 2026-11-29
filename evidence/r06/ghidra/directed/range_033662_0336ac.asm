; Directed 68040-superset Ghidra disassembly. MC68000 compatibility requires independent verification; raw bytes exact.
033662  41f900186516          lea (0x186516).l,A0
033668  303c001e              move.w #0x1e,D0w
03366c  08100007              btst.b #0x7,(A0)
033670  6700002c              beq.w 0x0003369e
033674  2f00                  move.l D0,-(SP)
033676  4eb900011e20          jsr 0x00011e20.l
03367c  4eb90003b536          jsr 0x0003b536.l
033682  43fa0028              lea (0x28,PC),A1
033686  4e71                  nop
033688  7200                  moveq 0x0,D1
03368a  32280002              move.w (0x2,A0),D1w
03368e  e589                  lsl.l #0x2,D1
033690  22711000              movea.l (0x0,A1,D1w*0x1),A1
033694  4e91                  jsr (A1)
033696  4eb900010e06          jsr 0x00010e06.l
03369c  201f                  move.l (SP)+,D0
03369e  d1fc00000080          adda.l #0x80,A0
0336a4  51c8ffc6              dbf D0w,0x0003366c
0336a8  4e75                  rts
0336aa  4e75                  rts

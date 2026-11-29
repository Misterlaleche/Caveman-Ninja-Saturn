; Directed 68040-superset Ghidra disassembly. MC68000 compatibility requires independent verification; raw bytes exact.
003102  33c0001876ca          move.w D0w,(0x001876ca).l
003108  33c0001874f4          move.w D0w,(0x001874f4).l
00310e  33c0001874f2          move.w D0w,(0x001874f2).l
003114  4e75                  rts
003118  3228000a              move.w (0xa,A0),D1w
00311c  927900184d82          sub.w (0x00184d82).l,D1w
003122  0a0100ff              eori.b #-0x1,D1b
003126  31410030              move.w D1w,(0x30,A0)
00312a  32280012              move.w (0x12,A0),D1w
00312e  927900184d86          sub.w (0x00184d86).l,D1w
003134  0a0100ff              eori.b #-0x1,D1b
003138  31410032              move.w D1w,(0x32,A0)
00313c  4e75                  rts
00313e  08b9000000184d1c      bclr.b #0x0,(0x00184d1c).l
003146  23fc001a400000184d92  move.l #0x1a4000,(0x00184d92).l
003150  47f90018749a          lea (0x18749a).l,A3
003156  383c004c              move.w #0x4c,D4w
00315a  7000                  moveq 0x0,D0
00315c  101b                  move.b (A3)+,D0b
00315e  e588                  lsl.l #0x2,D0
003160  41fa059c              lea (0x59c,PC),A0
003164  4e71                  nop
003166  20700000              movea.l (0x0,A0,D0w*0x1),A0
00316a  08100007              btst.b #0x7,(A0)
00316e  67000020              beq.w 0x00003190
003172  48e70810              movem.l {  A3 D4},-(SP)
003176  4ebaffa0              jsr 0x00003118
00317a  4eba01d4              jsr 0x00003350
00317e  4e71                  nop
003180  4eba0084              jsr 0x00003206
003184  4e71                  nop
003186  4eba00e2              jsr 0x0000326a
00318a  4e71                  nop
00318c  4cdf0810              movem.l (SP)+,{  D4 A3}
003190  51ccffc8              dbf D4w,0x0000315a
003194  227900184d92          movea.l (0x00184d92).l,A1
00319a  4eb900000484          jsr 0x00000484.l
0031a0  08f9000000184d1c      bset.b #0x0,(0x00184d1c).l
0031a8  4e75                  rts
0031aa  08100007              btst.b #0x7,(A0)
0031ae  6700001c              beq.w 0x000031cc
0031b2  2f00                  move.l D0,-(SP)
0031b4  4ebaff62              jsr 0x00003118
0031b8  4eba0196              jsr 0x00003350
0031bc  4e71                  nop
0031be  4eba0046              jsr 0x00003206
0031c2  4e71                  nop
0031c4  4eba00a4              jsr 0x0000326a
0031c8  4e71                  nop
0031ca  201f                  move.l (SP)+,D0
0031cc  d1fc00000080          adda.l #0x80,A0
0031d2  51c8ffd6              dbf D0w,0x000031aa
0031d6  4e75                  rts
0031d8  08100007              btst.b #0x7,(A0)
0031dc  6700001c              beq.w 0x000031fa
0031e0  2f00                  move.l D0,-(SP)
0031e2  4ebaff34              jsr 0x00003118
0031e6  4eba0168              jsr 0x00003350
0031ea  4e71                  nop
0031ec  4eba0018              jsr 0x00003206
0031f0  4e71                  nop
0031f4  00764e71201f          ori.w #0x4e71,(0x1f,A6,D2w*0x1)
0031fa  91fc00000080          suba.l #0x80,A0
003200  51c8ffd6              dbf D0w,0x000031d8
003204  4e75                  rts
003206  7200                  moveq 0x0,D1
003208  3028000a              move.w (0xa,A0),D0w
00320c  907900184d8a          sub.w (0x00184d8a).l,D0w
003212  0800000f              btst.l #0xf,D0
003216  67000004              beq.w 0x0000321c
00321a  4440                  neg.w D0w
00321c  4e71                  nop
00321e  b068002e              cmp.w (0x2e,A0),D0w
003222  65000016              bcs.w 0x0000323a
003226  323cffff              move.w #-0x1,D1w
00322a  08100000              btst.b #0x0,(A0)
00322e  66000038              bne.w 0x00003268
003232  08900007              bclr.b #0x7,(A0)
003236  60000030              bra.w 0x00003268
00323a  30280012              move.w (0x12,A0),D0w
00323e  907900184d8e          sub.w (0x00184d8e).l,D0w
003244  0800000f              btst.l #0xf,D0
003248  67000004              beq.w 0x0000324e
00324c  4440                  neg.w D0w
00324e  4e71                  nop
003250  0c400100              cmpi.w #0x100,D0w
003254  65000012              bcs.w 0x00003268
003258  323cffff              move.w #-0x1,D1w
00325c  08100000              btst.b #0x0,(A0)
003260  66000006              bne.w 0x00003268
003264  08900007              bclr.b #0x7,(A0)
003268  4e75                  rts
00326a  3c3900187496          move.w (0x00187496).l,D6w
003270  247900184d92          movea.l (0x00184d92).l,A2
003276  0c41ffff              cmpi.w #-0x1,D1w
00327a  6700006c              beq.w 0x000032e8
00327e  47f90007ad38          lea (0x7ad38).l,A3
003284  d7e8003c              adda.l (0x3c,A0),A3
003288  2653                  movea.l (A3),A3
00328a  301b                  move.w (A3)+,D0w
00328c  08100006              btst.b #0x6,(A0)
003290  6600005e              bne.w 0x000032f0
003294  34a80032              move.w (0x32,A0),(A2)
003298  322b0006              move.w (0x6,A3),D1w
00329c  d352                  add.w D1w,(A2)
00329e  025201ff              andi.w #0x1ff,(A2)
0032a2  1213                  move.b (A3),D1b
0032a4  8312                  or.b D1b,(A2)
0032a6  356b00020002          move.w (0x2,A3),(0x2,A2)
0032ac  356800300004          move.w (0x30,A0),(0x4,A2)
0032b2  322b0004              move.w (0x4,A3),D1w
0032b6  d36a0004              add.w D1w,(0x4,A2)
0032ba  026a01ff0004          andi.w #0x1ff,(0x4,A2)
0032c0  12280001              move.b (0x1,A0),D1b
0032c4  4a2b0001              tst.b (0x1,A3)
0032c8  67000006              beq.w 0x000032d0
0032cc  122b0001              move.b (0x1,A3),D1b
0032d0  832a0004              or.b D1b,(0x4,A2)
0032d4  8d6a0004              or.w D6w,(0x4,A2)
0032d8  d5fc00000008          adda.l #0x8,A2
0032de  d7fc00000008          adda.l #0x8,A3
0032e4  51c8ffae              dbf D0w,0x00003294
0032e8  23ca00184d92          move.l A2,(0x00184d92).l
0032ee  4e75                  rts
0032f0  34a80032              move.w (0x32,A0),(A2)
0032f4  322b0006              move.w (0x6,A3),D1w
0032f8  d352                  add.w D1w,(A2)
0032fa  025201ff              andi.w #0x1ff,(A2)
0032fe  1213                  move.b (A3),D1b
003300  8312                  or.b D1b,(A2)
003302  08520005              bchg.b #0x5,(A2)
003306  356b00020002          move.w (0x2,A3),(0x2,A2)
00330c  356800300004          move.w (0x30,A0),(0x4,A2)
003312  322b0004              move.w (0x4,A3),D1w
003316  4441                  neg.w D1w
003318  0641fff0              addi.w #-0x10,D1w
00331c  d36a0004              add.w D1w,(0x4,A2)
003320  026a01ff0004          andi.w #0x1ff,(0x4,A2)
003326  12280001              move.b (0x1,A0),D1b
00332a  4a2b0001              tst.b (0x1,A3)
00332e  67000006              beq.w 0x00003336
003332  122b0001              move.b (0x1,A3),D1b
003336  832a0004              or.b D1b,(0x4,A2)
00333a  8d6a0004              or.w D6w,(0x4,A2)
00333e  d5fc00000008          adda.l #0x8,A2
003344  d7fc00000008          adda.l #0x8,A3
00334a  51c8ffa4              dbf D0w,0x000032f0
00334e  6098                  bra.b 0x000032e8
003350  08900005              bclr.b #0x5,(A0)
003354  6700002a              beq.w 0x00003380
003358  47f900078b50          lea (0x78b50).l,A3
00335e  32280002              move.w (0x2,A0),D1w

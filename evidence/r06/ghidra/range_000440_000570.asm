; Acknowledged Ghidra 12.2 68040 superset. Verify MC68000 boundaries independently; no ROM changes.
000442  4e71                  nop
000444  4e75                  rts
000446  20c0                  move.l D0,(A0)+
000448  51c9fffc              dbf D1w,0x00000446
00044c  4e75                  rts
00044e  22d8                  move.l (A0)+,(A1)+
000450  2009                  move.l A1,D0
000452  02800000001f          andi.l #0x1f,D0
000458  66000008              bne.w 0x00000462
00045c  d3fc00000020          adda.l #0x20,A1
000462  51c9ffea              dbf D1w,0x0000044e
000466  4e75                  rts
000468  43f9001a4000          lea (0x1a4000).l,A1
00046e  4eba0014              jsr 0x00000484
000472  4e71                  nop
000474  33c0001b4000          move.w D0w,(0x001b4000).l
00047a  08f9000000184d1c      bset.b #0x0,(0x00184d1c).l
000482  4e75                  rts
000484  22bc01800000          move.l #0x1800000,(A1)
00048a  d3fc00000008          adda.l #0x8,A1
000490  b3fc001a4800          cmpa.l #0x1a4800,A1
000496  66ec                  bne.b 0x00000484
000498  4e75                  rts
00049a  2803                  move.l D3,D4
00049c  02840000ff00          andi.l #0xff00,D4
0004a2  e08c                  lsr.l #0x8,D4
0004a4  13fc000000184c01      move.b #0x0,(0x00184c01).l
0004ac  09f900184c01          bset.b D4,(0x00184c01).l
0004b2  2403                  move.l D3,D2
0004b4  4842                  swap D2
0004b6  04420001              subi.w #0x1,D2w
0004ba  0283000000ff          andi.l #0xff,D3
0004c0  49f900183d00          lea (0x183d00).l,A4
0004c6  e18c                  lsl.l #0x8,D4
0004c8  2a04                  move.l D4,D5
0004ca  e38c                  lsl.l #0x1,D4
0004cc  d885                  add.l D5,D4
0004ce  d9c4                  adda.l D4,A4
0004d0  e98b                  lsl.l #0x4,D3
0004d2  2a03                  move.l D3,D5
0004d4  e38b                  lsl.l #0x1,D3
0004d6  d685                  add.l D5,D3
0004d8  d9c3                  adda.l D3,A4
0004da  323c000b              move.w #0xb,D1w
0004de  4eba001c              jsr 0x000004fc
0004e2  4e71                  nop
0004e4  51cafff4              dbf D2w,0x000004da
0004e8  08f9000700184c01      bset.b #0x7,(0x00184c01).l
0004f0  13f900184c0100184c00  move.b (0x00184c01).l,(0x00184c00).l
0004fa  4e75                  rts
0004fc  28db                  move.l (A3)+,(A4)+
0004fe  51c9fffc              dbf D1w,0x000004fc
000502  4e75                  rts
000504  08b9000700184c00      bclr.b #0x7,(0x00184c00).l
00050c  6700008a              beq.w 0x00000598
000510  0839000100184c00      btst.b #0x1,(0x00184c00).l
000518  67000018              beq.w 0x00000532
00051c  41f90019cc00          lea (0x19cc00).l,A0
000522  43f900184000          lea (0x184000).l,A1
000528  303c007f              move.w #0x7f,D0w
00052c  4eba006c              jsr 0x0000059a
000530  4e71                  nop
000532  0839000200184c00      btst.b #0x2,(0x00184c00).l
00053a  67000018              beq.w 0x00000554
00053e  41f90019c400          lea (0x19c400).l,A0
000544  43f900184300          lea (0x184300).l,A1
00054a  303c007f              move.w #0x7f,D0w
00054e  4eba004a              jsr 0x0000059a
000552  4e71                  nop
000554  0839000300184c00      btst.b #0x3,(0x00184c00).l
00055c  67000018              beq.w 0x00000576
000560  41f90019c800          lea (0x19c800).l,A0
000566  43f900184600          lea (0x184600).l,A1
00056c  303c007f              move.w #0x7f,D0w
000570  4eba0028              jsr 0x0000059a

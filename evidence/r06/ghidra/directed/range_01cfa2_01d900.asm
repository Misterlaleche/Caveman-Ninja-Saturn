; Directed 68040-superset Ghidra disassembly. MC68000 compatibility requires independent verification; raw bytes exact.
01cfa2  4a680036              tst.w (0x36,A0)
01cfa6  6606                  bne.b 0x0001cfae
01cfa8  4eba078c              jsr 0x0001d736
01cfac  4e71                  nop
01cfae  4a280026              tst.b (0x26,A0)
01cfb2  6778                  beq.b 0x0001d02c
01cfb4  4eb9000430ba          jsr 0x000430ba.l
01cfba  7001                  moveq 0x1,D0
01cfbc  4ebaf0e6              jsr 0x0001c0a4
01cfc0  317c00400034          move.w #0x40,(0x34,A0)
01cfc6  4a680036              tst.w (0x36,A0)
01cfca  6750                  beq.b 0x0001d01c
01cfcc  082800030024          btst.b #0x3,(0x24,A0)
01cfd2  6758                  beq.b 0x0001d02c
01cfd4  703b                  moveq 0x3b,D0
01cfd6  4eb900001274          jsr 0x00001274.l
01cfdc  08b900070018751a      bclr.b #0x7,(0x0018751a).l
01cfe4  117c00180050          move.b #0x18,(0x50,A0)
01cfea  317c00040004          move.w #0x4,(0x4,A0)
01cff0  08d00005              bset.b #0x5,(A0)
01cff4  42680006              clr.w (0x6,A0)
01cff8  4268004c              clr.w (0x4c,A0)
01cffc  082800000025          btst.b #0x0,(0x25,A0)
01d002  670c                  beq.b 0x0001d010
01d004  08d00006              bset.b #0x6,(A0)
01d008  08e80001004e          bset.b #0x1,(0x4e,A0)
01d00e  601c                  bra.b 0x0001d02c
01d010  08900006              bclr.b #0x6,(A0)
01d014  08a80001004e          bclr.b #0x1,(0x4e,A0)
01d01a  6010                  bra.b 0x0001d02c
01d01c  117c00180050          move.b #0x18,(0x50,A0)
01d022  08390004001bc6de      btst.b #0x4,(0x001bc6de).l
01d02c  4dfa000e              lea (0xe,PC),A6
01d030  4e71                  nop
01d032  7e00                  moveq 0x0,D7
01d034  1e280050              move.b (0x50,A0),D7b
01d038  4ef67000              jmp (0x0,A6,D7w*0x1)
01d060  117c00140050          move.b #0x14,(0x50,A0)
01d066  317c0160000a          move.w #0x160,(0xa,A0)
01d06c  08390004001bc772      btst.b #0x4,(0x001bc772).l
01d074  66ff317c00a0          bne.l: 0x317dd116
01d07a  00124279              ori.b #0x79,(A2)
01d07e  00187802              ori.b #0x2,(A0)+
01d082  427900187804          clr.w (0x00187804).l
01d088  4eb900010450          jsr 0x00010450.l
01d08e  0c3900ba001bc61b      cmpi.b #-0x46,(0x001bc61b).l
01d096  66ff703b4eb9          bne.l: 0x703d1f51
01d0a0  4eb9000039be          jsr 0x000039be.l
01d0a6  4eb9000430ba          jsr 0x000430ba.l
01d0ac  0c390051001bc7fa      cmpi.b #0x51,(0x001bc7fa).l
01d0b4  66ff70014eba          bne.l: 0x70031f70
01d0ba  efea0c390055          bfins D0,(0x55,A2){D0:D1}
01d0c0  001bc4b1              ori.b #-0x4f,(A3)+
01d0c4  66ff6000ff64          bne.l: 0x6002d02a
01d0ca  08e80000005e          bset.b #0x0,(0x5e,A0)
01d0d0  672c                  beq.b 0x0001d0fe
01d0d2  2268005a              movea.l (0x5a,A0),A1
01d0d6  4ebafd5c              jsr 0x0001ce34
01d0da  4eba0510              jsr 0x0001d5ec
01d0de  4e71                  nop
01d0e0  4dfa0014              lea (0x14,PC),A6
01d0e4  4e71                  nop
01d0e6  3e280004              move.w (0x4,A0),D7w
01d0ea  e54f                  lsl.w #0x2,D7w
01d0ec  4eb67000              jsr (0x0,A6,D7w*0x1)
01d0f0  4efa0614              jmp 0x0001d706
01d0fe  317c2380001c          move.w #0x2380,(0x1c,A0)
01d104  4eb9000121e2          jsr 0x000121e2.l
01d10a  0c40ffff              cmpi.w #-0x1,D0w
01d10e  671a                  beq.b 0x0001d12a
01d110  23480044              move.l A0,(0x44,A1)
01d114  317c2390001c          move.w #0x2390,(0x1c,A0)
01d11a  4eb9000121e2          jsr 0x000121e2.l
01d120  0c40ffff              cmpi.w #-0x1,D0w
01d124  6704                  beq.b 0x0001d12a
01d126  23480044              move.l A0,(0x44,A1)
01d12a  4dfa005a              lea (0x5a,PC),A6
01d12e  4e71                  nop
01d130  3e3900184d20          move.w (0x00184d20).l,D7w
01d136  02470007              andi.w #0x7,D7w
01d13a  e54f                  lsl.w #0x2,D7w
01d13c  21767000005a          move.l (0x0,A6,D7w*0x1),(0x5a,A0)
01d142  608e                  bra.b 0x0001d0d2
01d29e  43fa009a              lea (0x9a,PC),A1
01d2a2  4e71                  nop
01d2a4  4ebafb8e              jsr 0x0001ce34
01d2a8  4eba0342              jsr 0x0001d5ec
01d2ac  4e71                  nop
01d2ae  4dfa0014              lea (0x14,PC),A6
01d2b2  4e71                  nop
01d2b4  3e280004              move.w (0x4,A0),D7w
01d2b8  e54f                  lsl.w #0x2,D7w
01d2ba  4eb67000              jsr (0x0,A6,D7w*0x1)
01d2be  4efa0446              jmp 0x0001d706
01d35a  43fa0036              lea (0x36,PC),A1
01d35e  4e71                  nop
01d360  4ebafad2              jsr 0x0001ce34
01d364  4eba0286              jsr 0x0001d5ec
01d368  4e71                  nop
01d36a  4eba039a              jsr 0x0001d706
01d36e  4e71                  nop
01d370  0c680180000a          cmpi.w #0x180,(0xa,A0)
01d376  6c0a                  bge.b 0x0001d382
01d378  0c68ff80000a          cmpi.w #-0x80,(0xa,A0)
01d37e  6f02                  ble.b 0x0001d382
01d380  4e75                  rts
01d382  08390005001bc555      btst.b #0x5,(0x001bc555).l
01d38a  67ff4efa02c6          beq.l: 0x4efbd652
01d390  4e71                  nop
01d392  0030fe000000          ori.b #0x0,(0x0,A0,D0w*0x1)
01d398  00010210              ori.b #0x10,D1b
01d39c  0000e000              ori.b #0x0,D0b
01d3a0  00010210              ori.b #0x10,D1b
01d3a4  00002000              ori.b #0x0,D0b
01d3a8  00010210              ori.b #0x10,D1b
01d3ac  00002000              ori.b #0x0,D0b
01d3b0  00010210              ori.b #0x10,D1b
01d3b4  0000e000              ori.b #0x0,D0b
01d3b8  00010210              ori.b #0x10,D1b
01d3bc  0000e000              ori.b #0x0,D0b
01d3c0  00010210              ori.b #0x10,D1b
01d3c4  00002000              ori.b #0x0,D0b
01d3c8  00010210              ori.b #0x10,D1b
01d3cc  00002000              ori.b #0x0,D0b
01d3d0  00010210              ori.b #0x10,D1b
01d3d4  0000e000              ori.b #0x0,D0b
01d3d8  000100ff              ori.b #-0x1,D1b
01d3e2  43fa0036              lea (0x36,PC),A1
01d3e6  4e71                  nop
01d3e8  4ebafa4a              jsr 0x0001ce34
01d3ec  4eba01fe              jsr 0x0001d5ec
01d3f0  4e71                  nop
01d3f2  4eba0312              jsr 0x0001d706
01d3f6  4e71                  nop
01d3f8  0c680180000a          cmpi.w #0x180,(0xa,A0)
01d3fe  6c0a                  bge.b 0x0001d40a
01d400  0c68ff80000a          cmpi.w #-0x80,(0xa,A0)
01d406  6f02                  ble.b 0x0001d40a
01d408  4e75                  rts
01d40a  08390004001bc604      btst.b #0x4,(0x001bc604).l
01d412  66ff4efa023e          bne.l: 0x4efbd652
01d418  4e71                  nop
01d422  4a680036              tst.w (0x36,A0)
01d426  67000088              beq.w 0x0001d4b0
01d42a  43fa00f8              lea (0xf8,PC),A1
01d42e  4e71                  nop
01d430  4ebafa02              jsr 0x0001ce34
01d434  0c680180000a          cmpi.w #0x180,(0xa,A0)
01d43a  6c0a                  bge.b 0x0001d446
01d43c  0c68ff80000a          cmpi.w #-0x80,(0xa,A0)
01d442  6f1e                  ble.b 0x0001d462
01d444  4e75                  rts
01d446  08900006              bclr.b #0x6,(A0)
01d44a  08a80001004e          bclr.b #0x1,(0x4e,A0)
01d450  08390005001bc695      btst.b #0x5,(0x001bc695).l
01d458  66ff317c0160          bne.l: 0x317dd5ba
01d462  08d00006              bset.b #0x6,(A0)
01d466  08390001001bc7a5      btst.b #0x1,(0x001bc7a5).l
01d46e  67ff08e80001          beq.l: 0x08e9d471
01d4b0  08e80001005f          bset.b #0x1,(0x5f,A0)
01d4b6  6720                  beq.b 0x0001d4d8
01d4b8  08390006001bc4c0      btst.b #0x6,(0x001bc4c0).l
01d4c0  67ff117c001c          beq.l: 0x117dd4de
01d4c6  0050317c              ori.w #0x317c,(A0)
01d4ca  00050004              ori.b #0x4,D5b
01d4ce  4228005f              clr.b (0x5f,A0)
01d4d2  42680008              clr.w (0x8,A0)
01d4d6  4e75                  rts
01d4d8  08b900070018751a      bclr.b #0x7,(0x0018751a).l
01d52c  082800000023          btst.b #0x0,(0x23,A0)
01d532  6636                  bne.b 0x0001d56a
01d534  43fa008e              lea (0x8e,PC),A1
01d538  4e71                  nop
01d53a  4ebaf8f8              jsr 0x0001ce34
01d53e  08a80006004f          bclr.b #0x6,(0x4f,A0)
01d544  661e                  bne.b 0x0001d564
01d546  08a80007004f          bclr.b #0x7,(0x4f,A0)
01d54c  6602                  bne.b 0x0001d550
01d54e  4e75                  rts
01d550  066800300012          addi.w #0x30,(0x12,A0)
01d556  08390007001bc59b      btst.b #0x7,(0x001bc59b).l
01d55e  66ff52680006          bne.l: 0x5269d566
01d564  08d00005              bset.b #0x5,(A0)
01d568  4e75                  rts
01d56a  08280006005f          btst.b #0x6,(0x5f,A0)
01d570  6650                  bne.b 0x0001d5c2
01d572  53680008              subq.w #0x1,(0x8,A0)
01d576  6502                  bcs.b 0x0001d57a
01d578  4e75                  rts
01d57a  317c00100008          move.w #0x10,(0x8,A0)
01d580  52680006              addq.w #0x1,(0x6,A0)
01d584  08d00005              bset.b #0x5,(A0)
01d588  08e80007005f          bset.b #0x7,(0x5f,A0)
01d58e  6710                  beq.b 0x0001d5a0
01d590  0c6800030006          cmpi.w #0x3,(0x6,A0)
01d596  6606                  bne.b 0x0001d59e
01d598  08e80006005f          bset.b #0x6,(0x5f,A0)
01d59e  4e75                  rts
01d5a0  08f9000000184d76      bset.b #0x0,(0x00184d76).l
01d5a8  4eb900010d46          jsr 0x00010d46.l
01d5ae  0c390000001bc581      cmpi.b #0x0,(0x001bc581).l
01d5b6  66ff4eb90001          bne.l: 0x4ebad5b9
01d5c2  4e75                  rts
01d5e4  117c00140050          move.b #0x14,(0x50,A0)
01d5ea  4e75                  rts
01d5ec  53680008              subq.w #0x1,(0x8,A0)
01d5f0  6502                  bcs.b 0x0001d5f4
01d5f2  4e75                  rts
01d5f4  08a80000005f          bclr.b #0x0,(0x5f,A0)
01d5fa  6714                  beq.b 0x0001d610
01d5fc  4dfa0134              lea (0x134,PC),A6
01d600  4e71                  nop
01d602  3e280004              move.w (0x4,A0),D7w
01d606  7c00                  moveq 0x0,D6
01d608  1c367000              move.b (0x0,A6,D7w*0x1),D6b
01d60c  9d680006              sub.w D6w,(0x6,A0)
01d610  4dfa0036              lea (0x36,PC),A6
01d614  4e71                  nop
01d616  3e280004              move.w (0x4,A0),D7w
01d61a  e34f                  lsl.w #0x1,D7w
01d61c  7c00                  moveq 0x0,D6
01d61e  1c367000              move.b (0x0,A6,D7w*0x1),D6b
01d706  4a680034              tst.w (0x34,A0)
01d70a  6602                  bne.b 0x0001d70e
01d70c  4e75                  rts
01d70e  08e80000005f          bset.b #0x0,(0x5f,A0)
01d714  6702                  beq.b 0x0001d718
01d716  4e75                  rts
01d718  4dfa0018              lea (0x18,PC),A6
01d71c  4e71                  nop
01d71e  3e280004              move.w (0x4,A0),D7w
01d722  7c00                  moveq 0x0,D6
01d724  1c367000              move.b (0x0,A6,D7w*0x1),D6b
01d728  dd680006              add.w D6w,(0x6,A0)
01d72c  08d00005              bset.b #0x5,(A0)
01d730  4e75                  rts
01d736  08a80000005f          bclr.b #0x0,(0x5f,A0)
01d73c  6602                  bne.b 0x0001d740
01d73e  4e75                  rts
01d740  4dfafff0              lea (-0x10,PC),A6
01d744  3e280004              move.w (0x4,A0),D7w
01d748  7c00                  moveq 0x0,D6
01d74a  1c367000              move.b (0x0,A6,D7w*0x1),D6b
01d74e  9d680006              sub.w D6w,(0x6,A0)
01d752  4e75                  rts

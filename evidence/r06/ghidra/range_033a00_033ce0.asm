; Acknowledged Ghidra 12.2 68040 superset. Verify MC68000 boundaries independently; no ROM changes.
033aac  43fa00de              lea (0xde,PC),A1
033ab0  4e71                  nop
033ab2  7000                  moveq 0x0,D0
033ab4  30280004              move.w (0x4,A0),D0w
033ab8  e788                  lsl.l #0x3,D0
033aba  3c310000              move.w (0x0,A1,D0w*0x1),D6w
033abe  3e310002              move.w (0x2,A1,D0w*0x1),D7w
033ac2  2a310004              move.l (0x4,A1,D0w*0x1),D5
033ac6  43f900184e16          lea (0x184e16).l,A1
033acc  4eba01a6              jsr 0x00033c74
033ad0  4e71                  nop
033ad2  0c42ffff              cmpi.w #-0x1,D2w
033ad6  66000026              bne.w 0x00033afe
033ada  08f9000000184d72      bset.b #0x0,(0x00184d72).l
033ae2  33f9001bc08000184d6c  move.w (0x001bc080).l,(0x00184d6c).l
033aec  33c5001bc000          move.w D5w,(0x001bc000).l
033af2  4845                  swap D5
033af4  33c5001bc006          move.w D5w,(0x001bc006).l
033afa  6000003a              bra.w 0x00033b36
033afe  43f900184e96          lea (0x184e96).l,A1
033b04  4eba016e              jsr 0x00033c74
033b08  4e71                  nop
033b0a  0c42ffff              cmpi.w #-0x1,D2w
033b0e  66000026              bne.w 0x00033b36
033b12  08f9000000184d72      bset.b #0x0,(0x00184d72).l
033b1a  33f9001bc08000184d6c  move.w (0x001bc080).l,(0x00184d6c).l
033b24  33c5001bc000          move.w D5w,(0x001bc000).l
033b2a  4845                  swap D5
033b2c  33c5001bc006          move.w D5w,(0x001bc006).l
033b32  60000056              bra.w 0x00033b8a
033b36  0839000000184d72      btst.b #0x0,(0x00184d72).l
033b3e  6600004a              bne.w 0x00033b8a
033b42  066800010050          addi.w #0x1,(0x50,A0)
033b48  0c6805800050          cmpi.w #0x580,(0x50,A0)
033b4e  6500003a              bcs.w 0x00033b8a
033b52  08f9000000184d72      bset.b #0x0,(0x00184d72).l
033b5a  33f9001bc08000184d6c  move.w (0x001bc080).l,(0x00184d6c).l
033b64  3039001bc080          move.w (0x001bc080).l,D0w
033b6a  06400004              addi.w #0x4,D0w
033b6e  0c79003800184d6c      cmpi.w #0x38,(0x00184d6c).l
033b76  66000006              bne.w 0x00033b7e
033b7a  06400008              addi.w #0x8,D0w
033b7e  33c0001bc000          move.w D0w,(0x001bc000).l
033b84  4eba00ae              jsr 0x00033c34
033b88  4e71                  nop
033b8a  4e75                  rts
033c34  7000                  moveq 0x0,D0
033c36  3039001bc080          move.w (0x001bc080).l,D0w
033c3c  e288                  lsr.l #0x1,D0
033c3e  45fa000e              lea (0xe,PC),A2
033c42  4e71                  nop
033c44  33f20000001bc006      move.w (0x0,A2,D0w*0x1),(0x001bc006).l
033c4c  4e75                  rts
033c74  7400                  moveq 0x0,D2
033c76  3028000a              move.w (0xa,A0),D0w
033c7a  9069000a              sub.w (0xa,A1),D0w
033c7e  0800000f              btst.l #0xf,D0
033c82  67000004              beq.w 0x00033c88
033c86  4440                  neg.w D0w
033c88  4e71                  nop
033c8a  b046                  cmp.w D6w,D0w
033c8c  64000028              bcc.w 0x00033cb6
033c90  30280012              move.w (0x12,A0),D0w
033c94  04400008              subi.w #0x8,D0w
033c98  32290012              move.w (0x12,A1),D1w
033c9c  04410010              subi.w #0x10,D1w
033ca0  9041                  sub.w D1w,D0w
033ca2  0800000f              btst.l #0xf,D0
033ca6  67000004              beq.w 0x00033cac
033caa  4440                  neg.w D0w
033cac  4e71                  nop
033cae  b047                  cmp.w D7w,D0w
033cb0  64000004              bcc.w 0x00033cb6
033cb4  74ff                  moveq -0x1,D2
033cb6  4e75                  rts
033cb8  43fa0014              lea (0x14,PC),A1
033cbc  4e71                  nop
033cbe  7200                  moveq 0x0,D1
033cc0  32280004              move.w (0x4,A0),D1w
033cc4  e589                  lsl.l #0x2,D1
033cc6  22711000              movea.l (0x0,A1,D1w*0x1),A1
033cca  4e91                  jsr (A1)
033ccc  4e75                  rts

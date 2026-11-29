; Directed 68040-superset Ghidra disassembly. MC68000 compatibility requires independent verification; raw bytes exact.
001bba  700f                  moveq 0xf,D0
001bbc  4eb900001274          jsr 0x00001274.l
001c34  00022714              ori.b #0x14,D2b
001c38  43fa0686              lea (0x686,PC),A1
001c3c  4e71                  nop
001c3e  23fc0000000000184c1a  move.l #0x0,(0x00184c1a).l
001c48  4eba039c              jsr 0x00001fe6
001c4c  4e71                  nop
001c4e  4e75                  rts
001c50  700f                  moveq 0xf,D0
001c52  4eb900001274          jsr 0x00001274.l
001c60  00156000              ori.b #0x0,(A5)
001c64  323c007f              move.w #0x7f,D1w
001c68  4eb90000044e          jsr 0x0000044e.l
001c6e  41f90006f600          lea (0x6f600).l,A0
001c74  43f900156020          lea (0x156020).l,A1
001c7a  323c007f              move.w #0x7f,D1w
001c7e  4eb90000044e          jsr 0x0000044e.l
001c84  41f90006f800          lea (0x6f800).l,A0
001c8a  43f900156800          lea (0x156800).l,A1
001c90  323c007f              move.w #0x7f,D1w
001c94  4eb90000044e          jsr 0x0000044e.l
001c9a  41f90006f000          lea (0x6f000).l,A0
001ca0  43f900146000          lea (0x146000).l,A1
001ca6  323c007f              move.w #0x7f,D1w
001caa  4eb90000044e          jsr 0x0000044e.l
001cb0  45fa02da              lea (0x2da,PC),A2
001cb4  4e71                  nop
001cb6  4eb900022714          jsr 0x00022714.l
001cbc  43fa0762              lea (0x762,PC),A1
001cc0  4e71                  nop
001cc2  23fc0080000000184c1a  move.l #0x800000,(0x00184c1a).l
001ccc  4eba0318              jsr 0x00001fe6
001cd0  4e71                  nop
001cd2  4e75                  rts
001cd4  4e75                  rts
001cd6  700f                  moveq 0xf,D0
001cd8  4eb900001274          jsr 0x00001274.l
001d50  4c1a4eba              muls.l (A2)+,D2-D4
001d54  02924e714e75          andi.l #0x4e714e75,(A2)
001d5a  4e75                  rts
001d5c  4eb900001148          jsr 0x00001148.l
001d62  47f900076f90          lea (0x76f90).l,A3
001d68  263c00100400          move.l #0x100400,D3
001d6e  4eb90000049a          jsr 0x0000049a.l
001d74  41f90006da00          lea (0x6da00).l,A0
001d7a  43f900156000          lea (0x156000).l,A1
001d80  323c007f              move.w #0x7f,D1w
001d84  4eb90000044e          jsr 0x0000044e.l
001d8a  45fa0216              lea (0x216,PC),A2
001d8e  4e71                  nop
001d90  4eb900022760          jsr 0x00022760.l
001d96  3e3c00c0              move.w #0xc0,D7w
001d9a  4eba0fac              jsr 0x00002d48
001d9e  4e71                  nop
001da0  4e75                  rts
001da2  4eb900001148          jsr 0x00001148.l
001da8  47f900076f90          lea (0x76f90).l,A3
001dae  263c00100400          move.l #0x100400,D3
001db4  4eb90000049a          jsr 0x0000049a.l
001dba  41f90006de00          lea (0x6de00).l,A0
001dc0  43f900156000          lea (0x156000).l,A1
001dc6  323c007f              move.w #0x7f,D1w
001dca  4eb90000044e          jsr 0x0000044e.l
001dd0  45fa01d0              lea (0x1d0,PC),A2
001dd4  4e71                  nop
001dd6  4eb900022760          jsr 0x00022760.l
001ddc  3e3c00c0              move.w #0xc0,D7w
001de0  4eba0f66              jsr 0x00002d48
001de4  4e71                  nop
001de6  4e75                  rts
001de8  4eb900001148          jsr 0x00001148.l
001dee  47f9000770e0          lea (0x770e0).l,A3
001df4  263c00100400          move.l #0x100400,D3
001dfa  4eb90000049a          jsr 0x0000049a.l
001e00  41f90006e200          lea (0x6e200).l,A0
001e06  43f900156000          lea (0x156000).l,A1
001e0c  323c007f              move.w #0x7f,D1w
001e10  4eb90000044e          jsr 0x0000044e.l
001e16  45fa018a              lea (0x18a,PC),A2
001e1a  4e71                  nop
001e1c  4eb900022760          jsr 0x00022760.l
001e22  3e3c00c0              move.w #0xc0,D7w
001e26  4eba0f20              jsr 0x00002d48
001e2a  4e71                  nop
001e2c  4e75                  rts
001e2e  4eb900001148          jsr 0x00001148.l
001e34  47f900077200          lea (0x77200).l,A3
001e3a  263c00100400          move.l #0x100400,D3
001e40  4eb90000049a          jsr 0x0000049a.l
001e46  41f90006e600          lea (0x6e600).l,A0
001e4c  43f900156000          lea (0x156000).l,A1
001e52  323c007f              move.w #0x7f,D1w
001e56  4eb90000044e          jsr 0x0000044e.l
001e5c  45fa0144              lea (0x144,PC),A2
001e60  4e71                  nop
001e62  4eb900022760          jsr 0x00022760.l
001e68  3e3c00c0              move.w #0xc0,D7w
001e6c  4eba0eda              jsr 0x00002d48
001e70  4e71                  nop
001e72  4e75                  rts
001e74  4eb900001148          jsr 0x00001148.l
001e7a  47f900076f90          lea (0x76f90).l,A3
001e80  263c00100400          move.l #0x100400,D3
001e86  4eb90000049a          jsr 0x0000049a.l
001e8c  41f90006dc00          lea (0x6dc00).l,A0
001e92  43f900156000          lea (0x156000).l,A1
001e98  323c007f              move.w #0x7f,D1w
001e9c  4eb90000044e          jsr 0x0000044e.l
001ea2  45fa0120              lea (0x120,PC),A2
001ea6  4e71                  nop
001ea8  4eb900022760          jsr 0x00022760.l
001eae  3e3c00c0              move.w #0xc0,D7w
001eb2  4eba0e94              jsr 0x00002d48
001eb6  4e71                  nop
001eb8  4e75                  rts
001eba  4eb900001148          jsr 0x00001148.l
001ec0  47f900076f90          lea (0x76f90).l,A3
001ec6  263c00100400          move.l #0x100400,D3
001ecc  4eb90000049a          jsr 0x0000049a.l
001ed2  41f90006e000          lea (0x6e000).l,A0
001ed8  43f900156000          lea (0x156000).l,A1
001ede  323c007f              move.w #0x7f,D1w
001ee2  4eb90000044e          jsr 0x0000044e.l
001ee8  45fa00da              lea (0xda,PC),A2
001eec  4e71                  nop
001eee  4eb900022760          jsr 0x00022760.l
001ef4  3e3c00c0              move.w #0xc0,D7w
001ef8  4eba0e4e              jsr 0x00002d48
001efc  4e71                  nop
001efe  4e75                  rts
001f00  4eb900001148          jsr 0x00001148.l
001f06  47f900077170          lea (0x77170).l,A3
001f0c  263c00100400          move.l #0x100400,D3
001f12  4eb90000049a          jsr 0x0000049a.l
001f18  41f90006e400          lea (0x6e400).l,A0
001f1e  43f900156000          lea (0x156000).l,A1
001f24  323c007f              move.w #0x7f,D1w
001f28  4eb90000044e          jsr 0x0000044e.l
001f2e  45fa0094              lea (0x94,PC),A2
001f32  4e71                  nop
001f34  4eb900022760          jsr 0x00022760.l
001f3a  3e3c00c0              move.w #0xc0,D7w
001f3e  4eba0e08              jsr 0x00002d48
001f42  4e71                  nop
001f44  4e75                  rts
001f46  4eb900001148          jsr 0x00001148.l
001f4c  47f9000772f0          lea (0x772f0).l,A3
001f52  263c00100400          move.l #0x100400,D3
001f58  4eb90000049a          jsr 0x0000049a.l
001f5e  41f90006e800          lea (0x6e800).l,A0
001f64  43f900156000          lea (0x156000).l,A1
001f6a  323c007f              move.w #0x7f,D1w
001f6e  4eb90000044e          jsr 0x0000044e.l
001f74  45fa004e              lea (0x4e,PC),A2
001f78  4e71                  nop
001f7a  4eb900022760          jsr 0x00022760.l
001f80  3e3c00c0              move.w #0xc0,D7w
001f84  4eba0dc2              jsr 0x00002d48
001f88  4e71                  nop
001f8a  4e75                  rts

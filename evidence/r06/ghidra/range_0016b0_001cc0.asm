; Acknowledged Ghidra 12.2 68040 superset. Verify MC68000 boundaries independently; no ROM changes.
0016b0  4eba18f8              jsr 0x00002faa
0016b4  4e71                  nop
0016b6  33fc0000001bc002      move.w #0x0,(0x001bc002).l
0016be  4eb90000339a          jsr 0x0000339a.l
0016c4  4eb900027c2e          jsr 0x00027c2e.l
0016ca  4eb90000075a          jsr 0x0000075a.l
0016d0  4eb900026cea          jsr 0x00026cea.l
0016d6  4eb9000271f0          jsr 0x000271f0.l
0016dc  4eb900027186          jsr 0x00027186.l
0016e2  4eb90002725e          jsr 0x0002725e.l
0016e8  4eb900024e7a          jsr 0x00024e7a.l
0016ee  4eb900025cf4          jsr 0x00025cf4.l
0016f4  4eb900001148          jsr 0x00001148.l
0016fa  4eb9000013d0          jsr 0x000013d0.l
001700  4eb900001148          jsr 0x00001148.l
001706  4eb900000d9c          jsr 0x00000d9c.l
00170c  4eb90002699a          jsr 0x0002699a.l
001712  4eb9000033ec          jsr 0x000033ec.l
001718  4eb9000120fa          jsr 0x000120fa.l
00171e  4eb90000fdee          jsr 0x0000fdee.l
001724  41f900184f16          lea (0x184f16).l,A0
00172a  4eb90000fb5a          jsr 0x0000fb5a.l
001730  41f900184f96          lea (0x184f96).l,A0
001736  4eb90000fb5a          jsr 0x0000fb5a.l
00173c  4eb900033588          jsr 0x00033588.l
001742  4eb900011e0a          jsr 0x00011e0a.l
001748  4eb900033540          jsr 0x00033540.l
00174e  4eb900033662          jsr 0x00033662.l
001754  4eb90003361a          jsr 0x0003361a.l
00175a  4eb900010d6e          jsr 0x00010d6e.l
001760  4e71                  nop
001762  4e71                  nop
001764  4e71                  nop
001766  4e71                  nop
001768  4e71                  nop
00176a  4e71                  nop
00176c  4eb900025d0c          jsr 0x00025d0c.l
001772  4eb90000313e          jsr 0x0000313e.l
001778  4eb90002c450          jsr 0x0002c450.l
00177e  4eb90002d7b4          jsr 0x0002d7b4.l
001784  4eb90002d73e          jsr 0x0002d73e.l
00178a  4eb90002d816          jsr 0x0002d816.l
001790  4eb90002990e          jsr 0x0002990e.l
001796  4eb90002a31c          jsr 0x0002a31c.l
00179c  4eb900028e56          jsr 0x00028e56.l
0017a2  4eb90002906c          jsr 0x0002906c.l
0017a8  4eb900029d58          jsr 0x00029d58.l
0017ae  4eb900044176          jsr 0x00044176.l
0017b4  4e71                  nop
0017b6  4e71                  nop
0017b8  4e71                  nop
0017ba  4e71                  nop
0017bc  4e71                  nop
0017be  4e71                  nop
0017c0  08b9000000184d72      bclr.b #0x0,(0x00184d72).l
0017c8  670000e8              beq.w 0x000018b2
0017cc  4eb90002a1d8          jsr 0x0002a1d8.l
0017d2  4eb9000005b0          jsr 0x000005b0.l
0017d8  4eb900000354          jsr 0x00000354.l
0017de  4eb900000c50          jsr 0x00000c50.l
0017e4  4eba17c4              jsr 0x00002faa
0017e8  4e71                  nop
0017ea  4eb900028d7e          jsr 0x00028d7e.l
0017f0  4eb90000339a          jsr 0x0000339a.l
0017f6  4eba024e              jsr 0x00001a46
0017fa  4e71                  nop
0017fc  33fc000000184d70      move.w #0x0,(0x00184d70).l
001804  33fc000000187520      move.w #0x0,(0x00187520).l
00180c  4eb900000354          jsr 0x00000354.l
001812  0c790006001bc086      cmpi.w #0x6,(0x001bc086).l
00181a  66000030              bne.w 0x0000184c
00181e  4eb90000038c          jsr 0x0000038c.l
001824  4eb900046732          jsr 0x00046732.l
00182a  4eb900044552          jsr 0x00044552.l
001830  33fc0000001bc000      move.w #0x0,(0x001bc000).l
001838  33fc0001001bc0a8      move.w #0x1,(0x001bc0a8).l
001840  4eb9000220e6          jsr 0x000220e6.l
001846  4ef90000162e          jmp 0x0000162e.l
00184c  4eba175c              jsr 0x00002faa
001850  4e71                  nop
001852  4eb900000354          jsr 0x00000354.l
001858  33fc0000001bc002      move.w #0x0,(0x001bc002).l
001860  4eb90000339a          jsr 0x0000339a.l
001866  4eb900027c2e          jsr 0x00027c2e.l
00186c  4eb900028da8          jsr 0x00028da8.l
001872  4eb90000075a          jsr 0x0000075a.l
001878  4eb900026cea          jsr 0x00026cea.l
00187e  4eb9000271f0          jsr 0x000271f0.l
001884  4eb900027186          jsr 0x00027186.l
00188a  4eb90002725e          jsr 0x0002725e.l
001890  4eb900024e7a          jsr 0x00024e7a.l
001896  4eb900025cf4          jsr 0x00025cf4.l
00189c  4eb900001148          jsr 0x00001148.l
0018a2  4eb90000038c          jsr 0x0000038c.l
0018a8  4eb9000013d0          jsr 0x000013d0.l
0018ae  6000fe50              bra.w 0x00001700
0018b2  08b9000700184d74      bclr.b #0x7,(0x00184d74).l
0018ba  67000080              beq.w 0x0000193c
0018be  4eb900029636          jsr 0x00029636.l
0018c4  4eba16e4              jsr 0x00002faa
0018c8  4e71                  nop
0018ca  4eb900000354          jsr 0x00000354.l
0018d0  4eba0e0e              jsr 0x000026e0
0018d4  4e71                  nop
0018d6  4eba16d2              jsr 0x00002faa
0018da  4e71                  nop
0018dc  33fc000000184d76      move.w #0x0,(0x00184d76).l
0018e4  4eb90000339a          jsr 0x0000339a.l
0018ea  4eb900027c2e          jsr 0x00027c2e.l
0018f0  4eb90000f954          jsr 0x0000f954.l
0018f6  4eb90000fd24          jsr 0x0000fd24.l
0018fc  4eb90000075a          jsr 0x0000075a.l
001902  4eb900026cea          jsr 0x00026cea.l
001908  4eb9000271f0          jsr 0x000271f0.l
00190e  4eb900027186          jsr 0x00027186.l
001914  4eb90002725e          jsr 0x0002725e.l
00191a  4eb900024e7a          jsr 0x00024e7a.l
001920  4eb900025cf4          jsr 0x00025cf4.l
001926  4eb900001148          jsr 0x00001148.l
00192c  4eb90000038c          jsr 0x0000038c.l
001932  4eb9000013d0          jsr 0x000013d0.l
001938  6000fdc6              bra.w 0x00001700
00193c  4eba124e              jsr 0x00002b8c
001940  4e71                  nop
001942  08b9000700184d75      bclr.b #0x7,(0x00184d75).l
00194a  6700003e              beq.w 0x0000198a
00194e  33fc000000184d70      move.w #0x0,(0x00184d70).l
001956  33fc000000187520      move.w #0x0,(0x00187520).l
00195e  4eba164a              jsr 0x00002faa
001962  4e71                  nop
001964  4eb900000354          jsr 0x00000354.l
00196a  33fc0001001bc0a8      move.w #0x1,(0x001bc0a8).l
001972  4eb90000038c          jsr 0x0000038c.l
001978  4eb90000339a          jsr 0x0000339a.l
00197e  4eb9000220e6          jsr 0x000220e6.l
001984  4ef90000162e          jmp 0x0000162e.l
00198a  4eb90002a0ac          jsr 0x0002a0ac.l
001990  6000fd6e              bra.w 0x00001700
0019b0  00184d72              ori.b #0x72,(A0)+
0019b4  33f9001bc08000184d6c  move.w (0x001bc080).l,(0x00184d6c).l
0019be  3039001bc080          move.w (0x001bc080).l,D0w
0019c4  06400004              addi.w #0x4,D0w
0019c8  33c0001bc000          move.w D0w,(0x001bc000).l
0019ce  4eb900033c34          jsr 0x00033c34.l
0019d4  0c79003c001bc080      cmpi.w #0x3c,(0x001bc080).l
0019dc  66000066              bne.w 0x00001a44
0019e0  33fc003c001bc000      move.w #0x3c,(0x001bc000).l
0019e8  33fc0006001bc006      move.w #0x6,(0x001bc006).l
0019f0  60000052              bra.w 0x00001a44
001a40  001bc006              ori.b #0x6,(A3)+
001a44  4e75                  rts
001a46  3f39001bc080          move.w (0x001bc080).l,-(SP)
001a4c  33fc0000001bc000      move.w #0x0,(0x001bc000).l
001a54  4eb90000075a          jsr 0x0000075a.l
001a5a  33df001bc000          move.w (SP)+,(0x001bc000).l
001a60  33fc000000187496      move.w #0x0,(0x00187496).l
001a68  4eb900001148          jsr 0x00001148.l
001a6e  4eb900000d9c          jsr 0x00000d9c.l
001a74  47f9000775f0          lea (0x775f0).l,A3
001a7a  263c00100200          move.l #0x100200,D3
001a80  4eb90000049a          jsr 0x0000049a.l
001a86  4eb900001148          jsr 0x00001148.l
001a8c  47f900077380          lea (0x77380).l,A3
001a92  263c00100400          move.l #0x100400,D3
001a98  4eb90000049a          jsr 0x0000049a.l
001a9e  4eb900001148          jsr 0x00001148.l
001aa4  47f9000776e0          lea (0x776e0).l,A3
001aaa  263c00100100          move.l #0x100100,D3
001ab0  4eb90000049a          jsr 0x0000049a.l
001ab6  7000                  moveq 0x0,D0
001ab8  3039001bc080          move.w (0x001bc080).l,D0w
001abe  45fa0020              lea (0x20,PC),A2
001ac2  4e71                  nop
001ac4  24720000              movea.l (0x0,A2,D0w*0x1),A2
001ac8  4e92                  jsr (A2)
001aca  33fc000000184d76      move.w #0x0,(0x00184d76).l
001ad2  4eb900000354          jsr 0x00000354.l
001ad8  4eb900001148          jsr 0x00001148.l
001ade  4e75                  rts
001b34  4e75                  rts
001b36  700f                  moveq 0xf,D0
001b38  4eb900001274          jsr 0x00001274.l
001b58  f60043f90015          move16 (A0)+,(0x43f90015).l
001b5e  6020                  bra.b 0x00001b80
001b80  41f90006ea00          lea (0x6ea00).l,A0
001b86  43f900146000          lea (0x146000).l,A1
001b8c  323c007f              move.w #0x7f,D1w
001b90  4eb90000044e          jsr 0x0000044e.l
001b96  45fa03f4              lea (0x3f4,PC),A2
001b9a  4e71                  nop
001b9c  4eb900022714          jsr 0x00022714.l
001ba2  43fa05bc              lea (0x5bc,PC),A1
001ba6  4e71                  nop
001ba8  23fc0000000000184c1a  move.l #0x0,(0x00184c1a).l
001bb2  4eba0432              jsr 0x00001fe6
001bb6  4e71                  nop
001bb8  4e75                  rts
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

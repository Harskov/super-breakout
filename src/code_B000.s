; the start vector's routine: installs the vertical blank, keypad and display list handlers, clears RAM, copies the
; display list and the settings for the TV standard the PAL register gives ($0F: NTSC, probably), sets up the graphics
; and the missiles, then runs func_B250 and func_BCC7 once per vertical blank, when func_B17F sets D_0041
func_B000:
        lda     #$00
        sta     NMIEN
        ldy     #<func_B17F
        sty     VVBLKD
        ldx     #>func_B17F
        stx     VVBLKD+1
        lda     #<func_B16D
        sta     VKYBDF
        lda     #>func_B16D
        sta     VKYBDF+1
        lda     #<func_B140
        sta     VDSLST
        lda     #>func_B140
        sta     VDSLST+1
        lda     #$C0
        sta     NMIEN
        cli
        lda     #$40
        sta     D_0000
        sta     IRQEN
        lda     #$02
        sta     SKCTL
        lda     #$00
        ldx     #$80
@L_B039:
        sta     D_0000,x
        sta     D_0500,x
        sta     D_0580,x
        sta     D_0600,x
        sta     D_0680,x
        sta     D_0700,x
        inx
        bne     @L_B039
        lda     D_BD22+$2BE
        sta     D_0005
        lda     D_BD22+$2BF
        sta     D_0006
        lda     #$3D
        sta     D_0007
        lda     #$03
        sta     GRACTL
        lda     PAL
        cmp     #$0F
        beq     @L_B077
        lda     #$6E
        sta     D_0095
        lda     #$0A
        sta     D_0096
        inc     D_009B
        ldx     #$02
        ldy     #$00
        beq     @L_B081
@L_B077:
        lda     #$6A
        sta     D_0095
        ldx     #$00
        ldy     #$00
        sty     D_0096
@L_B081:
        lda     D_BD22+$249,x
        sta     D_0700,y
        iny
        inx
        cpx     D_0095
        bcc     @L_B081
        lda     #$09
        sta     D_0095
        ldx     #$00
@L_B093:
        lda     D_BD22+$2B7,x
        sta     D_0700,y
        iny
        inx
        cpx     D_0095
        bcc     @L_B093
        ldx     D_0096
        ldy     #$00
@L_B0A3:
        lda     D_BD22,x
        sta     D_0019,y
        inx
        iny
        cpy     #$0A
        bcc     @L_B0A3
        lda     #$F8
        sta     CHBASE
        lda     #$18
        sta     PMBASE
        lda     #$14
        sta     PRIOR
        lda     #$4F
        sta     SIZEM
        lda     #$00
        sta     AUDCTL
        sta     D_0038
        lda     #>D_1000
        sta     D_0053
        lda     #$00
        sta     D_0052
        tay
@L_B0D3:
        sta     (D_0052),y
        iny
        bne     @L_B0D3
        inc     D_0053
        ldx     D_0053
        cpx     #$20
        bcc     @L_B0D3
        ldy     #$3E
@L_B0E2:
        tya
        and     #$0F
        beq     @L_B0F0
        cmp     #$0F
        bcs     @L_B0F0
        lda     #$FF
        sta     D_1000,y
@L_B0F0:
        dey
        bne     @L_B0E2
        lda     #$0F
        ldy     D_0019
@L_B0F7:
        sta     D_1B00,y
        iny
        cpy     D_001C
        bcc     @L_B0F7
        lda     #$40
        sta     HPOSM0
        lda     #$B7
        sta     HPOSM1
        lda     #$36
        sta     HPOSM2
        lda     #$32
        sta     HPOSM3
        ldy     #$00
        tya
@L_B116:
        ldx     #$04
@L_B118:
        sta     D_1A00,y
        iny
        dex
        bpl     @L_B118
        clc
        adc     #$04
        cmp     #$CC
        bcc     @L_B116
        lda     #$3C
        sta     D_0004
        jsr     func_B33F
@L_B12D:
        lda     D_0041
        beq     @L_B12D
        lda     #$00
        sta     D_0041
        inc     D_0038
        jsr     func_B250
        jsr     func_BCC7
        jmp     @L_B12D
; display list interrupt (func_B000 sets VDSLST): after WSYNC, playfield colour 0 for band D_0039 from D_BD22+$1D,
; or from D_BD22+$24 while bit 7 of D_003D is clear; D_0004 negative mixes it with D_0001 (probably attract-mode colours);
; func_B17F restarts the band count each frame, and the seventh band sets DMACTL to $3E
func_B140:
        pha
        txa
        pha
        tya
        pha
        ldx     D_0039
        lda     D_BD22+$1D,x
        bit     D_003D
        bmi     @L_B151
        lda     D_BD22+$24,x
@L_B151:
        ldy     D_0004
        bpl     @L_B159
        eor     D_0001
        and     #$F6
@L_B159:
        sta     WSYNC
        sta     COLPF0
        inx
        stx     D_0039
        cpx     #$07
        bcc     func_B179
        lda     #$3E
        sta     DMACTL
        bne     func_B179
; installed in VKYBDF by func_B000: keeps A (probably the key the BIOS passes) in D_0024 only once D_0025, which
; func_B17F counts up each vertical blank, has reached 10 since the last one, then restarts that count;
; falls into func_B179, which restores the registers and returns from the interrupt
func_B16D:
        ldx     D_0025
        cpx     #$0A
        bcc     @L_B175
        sta     D_0024
@L_B175:
        lda     #$00
        sta     D_0025
; the interrupt exit func_B140 branches to and func_B16D falls into: pulls Y, X and A and returns
func_B179:
        pla
        tay
        pla
        tax
        pla
        rti
; deferred vertical blank (func_B000 sets VVBLKD): places player 0 at D_004A from controller D_003B's pot (D_0011,x),
; centred on D_002C, the middle of its highest and lowest readings (D_0028, D_0030), ignoring changes under 2, or from D_0026
; and D_0027 while D_0034 is set; then reloads D_0008-D_0010, sets D_0041 for the frame loop and counts D_0025 up to $80
func_B17F:
        lda     #$00
        sta     D_0039
        lda     D_0036
        beq     @L_B189
        bne     @L_B193
@L_B189:
        lda     D_0034
        beq     @L_B1BB
        lda     D_0011
        cmp     #$E4
        bne     @L_B196
@L_B193:
        jmp     @L_B236
@L_B196:
        sec
        sbc     D_0026
        php
        bcs     @L_B1A0
        eor     #$FF
        adc     #$01
@L_B1A0:
        lsr     a
        lsr     a
        plp
        bcs     @L_B1A9
        eor     #$FF
        adc     #$01
@L_B1A9:
        clc
        adc     D_0027
        bvc     @L_B1B2
        lda     #$71
        bne     @L_B1B6
@L_B1B2:
        bpl     @L_B1B6
        lda     #$00
@L_B1B6:
        sta     D_0027
        jmp     @L_B21E
@L_B1BB:
        lda     D_003B
        tay
        asl     a
        tax
        lda     D_0011,x
        cmp     D_0028,y
        bcc     @L_B1CC
        sta     D_0028,y
        bcs     @L_B1D4
@L_B1CC:
        cmp     D_0030,y
        bcs     @L_B1DF
        sta     D_0030,y
@L_B1D4:
        lda     D_0028,y
        clc
        adc     D_0030,y
        ror     a
        sta     D_002C,y
@L_B1DF:
        lda     D_0011,x
        sec
        sbc     D_002C,y
        php
        bcs     @L_B1EC
        eor     #$FF
        adc     #$01
@L_B1EC:
        cmp     #$50
        bcc     @L_B1F2
        lda     #$50
@L_B1F2:
        plp
        bcs     @L_B1F9
        eor     #$FF
        adc     #$01
@L_B1F9:
        clc
        adc     #$50
        tax
        sec
        sbc     D_009D
        bcs     @L_B206
        eor     #$FF
        adc     #$01
@L_B206:
        cmp     #$02
        bcc     @L_B20C
        stx     D_009D
@L_B20C:
        lda     D_009D
        lsr     a
        lsr     a
        sta     D_009C
        lsr     a
        lsr     a
        clc
        adc     D_009C
        sta     D_009C
        lda     D_009D
        sec
        sbc     D_009C
@L_B21E:
        clc
        adc     #$47
        bit     D_004B
        bmi     @L_B22B
        cmp     #$AD
        bcc     @L_B231
        lda     #$AC
@L_B22B:
        cmp     #$B1
        bcc     @L_B231
        lda     #$B1
@L_B231:
        sta     D_004A
        sta     HPOSP0
@L_B236:
        ldx     #$08
@L_B238:
        lda     D_BD22+$14,x
        sta     D_0008,x
        dex
        bpl     @L_B238
        lda     #$01
        sta     D_0041
        lda     D_0025
        bmi     @L_B24A
        inc     D_0025
@L_B24A:
        pla
        tay
        pla
        tax
        pla
        rti
; acts on the key func_B16D left in D_0024 (then $FF; kept in D_0023): $0E (probably Reset) back to the opening, $0C
; (probably Start) a new game, $0A on player 1's turn one more player; bits 5-7 of D_003F stop a key acting on two
; frames in a row; every path goes on to func_B448
func_B250:
        lda     D_0024
        ldx     #$FF
        stx     D_0024
        sta     D_0023
        cmp     #$0E
        bne     @L_B28D
        lda     #$3C
        sta     D_0004
        lda     #$00
        sta     D_003F
        sta     D_0040
        sta     D_003E
        sta     D_0035
        sta     D_0037
        sta     D_0036
        ldx     #$27
@L_B270:
        sta     D_0678,x
        dex
        bpl     @L_B270
        ldx     #$07
        lda     #$0F
@L_B27A:
        sta     D_1BAC,x
        dex
        bpl     @L_B27A
        lda     D_003F
        and     #$20
        bne     @L_B28A
        ora     #$20
        sta     D_003F
@L_B28A:
        jmp     func_B33F
@L_B28D:
        lda     D_0023
        cmp     #$0C
        beq     @L_B29C
        lda     D_003F
        and     #$C0
        sta     D_003F
@L_B299:
        jmp     @L_B317
@L_B29C:
        lda     D_003F
        and     #$20
        bne     @L_B299
        lda     D_003F
        ora     #$20
        sta     D_003F
        lda     #$08
        sta     D_003A
        lda     #$00
        sta     D_0004
        sta     D_0034
        sta     CONSOL
        tax
@L_B2B6:
        sta     D_0600,x
        inx
        bne     @L_B2B6
        lda     #$01
        jsr     func_BC98
        ldx     #$03
        ldy     D_0040
@L_B2C5:
        lda     #$10
        sta     D_0650,x
        txa
        clc
        adc     #$05
        tax
        dey
        bpl     @L_B2C5
        lda     #$FF
        sta     D_0035
        sta     D_0045
        ldy     #$00
        tya
@L_B2DB:
        sta     D_1C00,y
        sta     D_1D00,y
        sta     D_1E00,y
        sta     D_1F00,y
        iny
        bne     @L_B2DB
        ldx     #$17
        ldy     #$2F
@L_B2EE:
        lda     D_BD22+$D0,x
        sta     D_1B66,y
        dey
        sta     D_1B66,y
        dey
        dex
        bpl     @L_B2EE
        ldy     D_003B
@L_B2FE:
        lda     #$C0
        sta     D_0028,y
        lda     #$68
        sta     D_002C,y
        lda     #$20
        sta     D_0030,y
        cpy     D_0040
        bcs     @L_B314
        iny
        bne     @L_B2FE
@L_B314:
        jmp     func_B407
@L_B317:
        lda     D_003B
        bne     @L_B327
        lda     D_0023
        cmp     #$0A
        beq     @L_B32A
        lda     D_003F
        and     #$A0
        sta     D_003F
@L_B327:
        jmp     func_B39A
@L_B32A:
        bit     D_003F
        bvs     @L_B327
        lda     D_003F
        ora     #$40
        sta     D_003F
        inc     D_0040
        lda     #$00
        sta     D_0004
        sta     D_0038
        jsr     func_BC98
; shows the player count D_0040 (0-3, reset past 3): "ONE" to "FOUR" into D_0617 and "PLAYER", with "S" after it
; past one, into D_061D, and a 0 digit for that player in the line D_0650 (cleared first at one); with D_0004 at $3C or more
; it copies "COPYRIGHT 1982 ATARI" to D_068C and goes to func_B3D6, else falls into func_B3B9
func_B33F:
        lda     D_0040
        beq     @L_B34B
        cmp     #$04
        bcc     @L_B353
        lda     #$00
        sta     D_0040
@L_B34B:
        ldx     #$27
@L_B34D:
        sta     D_0650,x
        dex
        bpl     @L_B34D
@L_B353:
        ldx     #$00
@L_B355:
        lda     D_BD22+$6F,x
        sta     D_061D,x
        inx
        cpx     #$06
        bcc     @L_B355
        lda     #$00
        ldy     D_0040
        beq     @L_B368
        lda     #$33
@L_B368:
        sta     D_0623
        ldx     D_BD22+$134,y
        inx
        inx
        inx
        lda     #$10
        sta     D_0650,x
        ldx     D_BD22+$134,y
        ldy     #$00
@L_B37B:
        lda     D_BD22+$7A,x
        sta     D_0617,y
        iny
        inx
        cpy     #$05
        bcc     @L_B37B
        lda     D_0004
        cmp     #$3C
        bcc     func_B3B9
        ldx     #$13
@L_B38F:
        lda     D_BD22+$9E,x
        sta     D_068C,x
        dex
        bpl     @L_B38F
        bmi     func_B3D6
; with D_003B 0 and D_0023 at $0B, sets bit 7 of D_003F once, steps D_003E and falls into func_B3B9; otherwise jumps
; to func_B448, keeping only bits 5 and 6 of D_003F when D_003B is 0 and D_0023 is not $0B
func_B39A:
        lda     D_003B
        bne     @L_B3AA
        lda     D_0023
        cmp     #$0B
        beq     @L_B3AD
        lda     D_003F
        and     #$60
        sta     D_003F
@L_B3AA:
        jmp     func_B448
@L_B3AD:
        bit     D_003F
        bmi     @L_B3AA
        lda     D_003F
        ora     #$80
        sta     D_003F
        inc     D_003E
; clears the player graphics D_1C00-D_1FFF (PMBASE $18 at single-line resolution) and copies the line D_0650
; to D_0678; falls into func_B3D6
func_B3B9:
        ldy     #$00
        tya
@L_B3BC:
        sta     D_1C00,y
        sta     D_1D00,y
        sta     D_1E00,y
        sta     D_1F00,y
        iny
        bne     @L_B3BC
        ldx     #$27
@L_B3CD:
        lda     D_0650,x
        sta     D_0678,x
        dex
        bpl     @L_B3CD
; restarts D_0004 and, after func_BC98, shows variant D_003E (0-3, reset past 3): its 16-character name from D_BD22+$2F
; ("BREAKOUT", "PROGRESSIVE", "DOUBLE", "CAVITY") into D_0600 and its byte from D_BD22+$2B into D_003D;
; falls into func_B407
func_B3D6:
        lda     #$00
        sta     D_0004
        jsr     func_BC98
        lda     D_003E
        cmp     #$04
        bcc     @L_B3E7
        lda     #$00
        sta     D_003E
@L_B3E7:
        tax
        lda     D_BD22+$2B,x
        sta     D_003D
        txa
        asl     a
        asl     a
        asl     a
        asl     a
        tay
        ldx     #$00
@L_B3F5:
        lda     D_BD22+$2F,y
        cpx     #$10
        bcc     @L_B3FE
        lda     #$00
@L_B3FE:
        sta     D_0600,x
        iny
        inx
        cpx     #$10
        bcc     @L_B3F5
; sets every player up from D_0040 down to 0 (the wall, two renewals in D_0066, D_005A $28, D_005E 0), then the
; first player's turn (func_BAE5) and the balls (func_BC5A); sets the dividers of channels 1-3 and falls into func_B448
func_B407:
        ldx     D_0040
@L_B409:
        stx     D_003B
        jsr     func_BC09
        ldx     D_003B
        lda     #$02
        sta     D_0066,x
        lda     #$28
        sta     D_005A,x
        lda     #$00
        sta     D_005E,x
        dex
        bpl     @L_B409
        jsr     func_BAE5
        jsr     func_BC5A
        lda     #$5B
        sta     AUDF1
        lda     #$60
        sta     AUDF2
        lda     #$6C
        sta     AUDF3
        lda     #$00
        sta     D_004D
        sta     D_004E
        sta     D_0037
        sta     D_0036
        ldx     #$07
        lda     #$0F
@L_B442:
        sta     D_1BAC,x
        dex
        bpl     @L_B442
; the play routine, every frame: the start tune and the control-mode reading, the pause, key $01, the serve and PLAYER n UP,
; the end of a ball's turn, of a round and of the game with its ratings, the point tally, then for each ball from 2 to 0 the
; paddle, wall, brick and pocket tests and its move; the fields of a ball's record lie 3 bytes apart from D_007A
func_B448:
        lda     #$00
        sta     AUDC1
        sta     AUDC2
        sta     AUDC3
        sta     AUDC4
        ldx     #$27
@L_B458:
        lda     D_0650,x
        sta     D_0628,x
        dex
        bpl     @L_B458
        lda     D_0035
        cmp     #$FF
        beq     @L_B469
        bne     @L_B4A8
@L_B469:
        ldx     D_003A
        beq     @L_B4CB
        lda     D_0038
        and     #$07
        bne     @L_B498
        lda     D_BD22+$235,x
        sta     AUDF4
        lda     #$A8
        sta     AUDC4
        dex
        stx     D_003A
        beq     @L_B49B
        cpx     #$04
        bne     @L_B498
        lda     D_0011
        cmp     #$E4
        beq     @L_B493
        sta     D_0026
        lda     #$FF
        sta     D_0034
@L_B493:
        lda     #$04
        sta     CONSOL
@L_B498:
        jmp     @L_B55E
@L_B49B:
        lda     #$00
        sta     D_004A
        sta     HPOSP0
        lda     D_0011
        cmp     #$E4
        bne     @L_B4AB
@L_B4A8:
        jmp     @L_B50D
@L_B4AB:
        lda     D_0034
        beq     @L_B4B3
        lda     #$3A
        sta     D_0027
@L_B4B3:
        ldy     #$03
        lda     #$FC
@L_B4B7:
        sta     (D_001F),y
        dey
        bpl     @L_B4B7
        lda     D_003D
        and     #$60
        beq     @L_B4CB
        ldy     #$03
        lda     #$FC
@L_B4C6:
        sta     (D_0021),y
        dey
        bpl     @L_B4C6
@L_B4CB:
        ldx     D_003C
        lda     D_007A,x
        bne     @L_B4E4
        lda     D_0023
        cmp     #$0D
        bne     @L_B4DD
        lda     D_0036
        eor     #$FF
        sta     D_0036
@L_B4DD:
        lda     D_0036
        beq     @L_B4E4
        jmp     @L_BAE1
@L_B4E4:
        lda     D_0037
        bne     @L_B509
        lda     D_0048
        cmp     #$05
        bne     @L_B509
        lda     D_003B
        bne     @L_B509
        lda     D_0023
        cmp     #$01
        bne     @L_B509
        lda     #$01
        jsr     func_BC98
        lda     #$FF
        sta     D_0037
        ldx     #$07
@L_B503:
        sta     D_1BAC,x
        dex
        bpl     @L_B503
@L_B509:
        lda     D_0048
        bne     @L_B54D
@L_B50D:
        ldy     #$03
        lda     #$00
@L_B511:
        sta     (D_001F),y
        sta     (D_0021),y
        dey
        bpl     @L_B511
        lda     D_0038
        and     #$80
        beq     @L_B529
        ldx     #$27
@L_B520:
        lda     D_0678,x
        sta     D_0628,x
        dex
        bpl     @L_B520
@L_B529:
        ldx     D_0040
@L_B52B:
        ldy     D_BD22+$134,x
        lda     TRIG0,x
        lsr     a
        stx     D_0095
        ldx     #$03
@L_B536:
        lda     D_0628,y
        and     #$3F
        bcs     @L_B53F
        ora     #$40
@L_B53F:
        sta     D_0628,y
        iny
        dex
        bpl     @L_B536
        ldx     D_0095
        dex
        bpl     @L_B52B
        bmi     @L_B571
@L_B54D:
        lda     D_0045
        beq     @L_B5A1
        ldx     #$00
        lda     D_0034
        bne     @L_B559
        ldx     D_003B
@L_B559:
        lda     TRIG0,x
        beq     @L_B574
@L_B55E:
        ldx     #$0A
@L_B560:
        lda     D_BD22+$6F,x
        sta     D_0604,x
        dex
        bpl     @L_B560
        clc
        lda     D_003B
        adc     #$11
        sta     D_060B
@L_B571:
        jmp     @L_B5A1
@L_B574:
        lda     #$A8
        sta     AUDC1
        lda     #$00
        sta     D_0045
        sta     D_0042
        sta     D_004D
        sta     D_004E
        sta     D_0004
        lda     D_BD22+$1B2
        sta     D_0043
        lda     #$01
        sta     SIZEP0
        sta     D_004B
        sta     D_007A
        lda     #$5B
        sta     D_004F
        ldx     #$0F
        lda     #$00
@L_B59B:
        sta     D_0600,x
        dex
        bpl     @L_B59B
@L_B5A1:
        lda     D_004D
        ora     D_004E
        beq     @L_B5AA
        jmp     @L_B68B
@L_B5AA:
        lda     D_0047
        bne     @L_B5B2
        lda     D_0048
        bne     @L_B5B5
@L_B5B2:
        jmp     @L_B6C4
@L_B5B5:
        lda     D_003B
        cmp     D_0040
        bcs     @L_B5BE
@L_B5BB:
        jmp     @L_B64B
@L_B5BE:
        inc     D_0048
        lda     D_0048
        jsr     func_BC98
        lda     D_0048
        cmp     #$06
        bcc     @L_B5BB
        ldx     #$07
        lda     #$0F
@L_B5CF:
        sta     D_1BAC,x
        dex
        bpl     @L_B5CF
        lda     #$00
        sta     D_0004
        sta     D_0037
        sta     D_0036
        jsr     func_BC98
        ldx     #$0F
@L_B5E2:
        lda     D_BD22+$8E,x
        sta     D_0600,x
        dex
        bpl     @L_B5E2
        ldx     #$27
@L_B5ED:
        lda     D_0650,x
        and     #$3F
        sta     D_0650,x
        dex
        bpl     @L_B5ED
        ldx     D_0040
@L_B5FA:
        ldy     D_BD22+$134,x
        lda     D_0650,y
        and     #$0F
        sta     D_0095
        asl     a
        asl     a
        clc
        adc     D_0095
        asl     a
        sta     D_0095
        clc
        lda     D_0651,y
        and     #$0F
        adc     D_0095
        sta     D_0095
        lda     D_003E
        asl     a
        asl     a
        asl     a
        tay
        iny
@L_B61D:
        lda     D_0095
        cmp     D_BD22+$108,y
        bcc     @L_B62A
        iny
        tya
        and     #$07
        bne     @L_B61D
@L_B62A:
        dey
        tya
        and     #$07
        asl     a
        asl     a
        ldy     D_BD22+$134,x
        stx     D_0095
        tax
@L_B636:
        lda     D_BD22+$E8,x
        sta     D_0678,y
        inx
        iny
        txa
        and     #$03
        bne     @L_B636
        ldx     D_0095
        dex
        bpl     @L_B5FA
        jmp     @L_BAE1
@L_B64B:
        lda     #$FF
        sta     D_0045
        ldx     D_003B
        lda     D_004C
        sta     D_005A,x
        lda     D_0044
        sta     D_005E,x
        lda     D_0049
        sta     D_0066,x
        lda     D_0046
        sta     D_0062,x
        ldy     #$02
        lda     D_BD22+$130,x
        tax
@L_B667:
        lda     D_007D,y
        sta     D_006E,x
        inx
        dey
        bpl     @L_B667
        inc     D_003B
        lda     D_003B
        cmp     D_0040
        bcc     @L_B67E
        beq     @L_B67E
        lda     #$00
        sta     D_003B
@L_B67E:
        lda     #$80
        sta     D_0025
        jsr     func_BAE5
        jsr     func_BC5A
        jmp     @L_BAE1
@L_B68B:
        lda     D_004F
        cmp     #$2F
        beq     @L_B6A1
        lda     #$03
        ldy     D_004E
        bne     @L_B69D
        ldy     D_004D
        cpy     #$64
        bcc     @L_B6A3
@L_B69D:
        lda     #$2F
        sta     D_004F
@L_B6A1:
        lda     #$01
@L_B6A3:
        and     D_0038
        bne     @L_B6C4
        lda     D_004D
        beq     @L_B6B2
        jsr     func_BB7E
        dec     D_004D
        bne     @L_B6C4
@L_B6B2:
        lda     D_004E
        beq     @L_B6C0
        jsr     func_BB7E
        dec     D_004D
        dec     D_004E
        jmp     @L_B6C4
@L_B6C0:
        lda     #$5B
        sta     D_004F
@L_B6C4:
        ldx     #$02
@L_B6C6:
        stx     D_003C
        lda     #$00
        sta     D_0058
        lda     D_BD22+$188,x
        sta     D_0059
        lda     D_007A,x
        bpl     @L_B6D8
        jmp     @L_BAD9
@L_B6D8:
        beq     @L_B707
        lda     #$00
        sta     D_007A,x
        sta     D_0092,x
        lda     D_001E
        sta     D_008C,x
        lda     #$C0
        jsr     func_BC8D
        lda     D_0080,x
        sta     D_0083,x
        sta     HPOSP1,x
        lda     RANDOM
        and     #$03
        ora     #$01
        sta     D_0086,x
        lda     #$00
        sta     D_0089,x
        lda     D_007D,x
        and     #$20
        beq     @L_B707
        lda     #$04
        sta     D_0092,x
@L_B707:
        lda     P1PL,x
        and     #$01
        bne     @L_B711
        jmp     @L_B86A
@L_B711:
        lda     D_007D,x
        rol     a
        bpl     @L_B724
        cpx     #$00
        bne     @L_B724
        bit     D_003D
        bvc     @L_B724
        lda     #$01
        sta     D_007B
        inc     D_0047
@L_B724:
        lda     D_007D,x
        and     #$3F
        sta     D_007D,x
        lda     D_0046
        bne     @L_B79B
        lda     D_003D
        bmi     @L_B79B
        beq     @L_B73E
        dec     D_0049
        bpl     @L_B73E
        lda     #$FF
        sta     D_0046
        bne     @L_B79B
@L_B73E:
        ldx     D_003B
        jsr     func_BC09
        jsr     func_BBAD
        ldx     D_003B
        lda     D_0062,x
        sta     D_0046
        lda     D_003D
        and     #$20
        beq     @L_B79B
        lda     D_007A
        bpl     @L_B77C
        lda     #>D_0092
        sta     D_0053
        lda     #<D_0092
        sta     D_0052
@L_B75E:
        ldy     D_003C
        lda     (D_0052),y
        ldy     #$00
        sta     (D_0052),y
        sec
        lda     D_0052
        sbc     #$03
        sta     D_0052
        cmp     #<D_007A
        bcs     @L_B75E
        ldx     D_003C
        lda     #$80
        sta     D_007A,x
        lda     #$00
        jsr     func_BC8D
@L_B77C:
        ldx     #$02
@L_B77E:
        lda     D_007A,x
        bpl     @L_B78F
        lda     #$01
        sta     D_007A,x
        lda     D_BD22+$18B,x
        sta     D_0080,x
        lda     #$20
        sta     D_007D,x
@L_B78F:
        dex
        bpl     @L_B77E
        ldx     #$00
        stx     D_003C
        lda     D_BD22+$188,x
        sta     D_0059
@L_B79B:
        ldx     D_003C
        lda     D_0086,x
        and     #$01
        bne     @L_B7A5
        beq     @L_B80B
@L_B7A5:
        lda     #$A8
        sta     AUDC3
        sec
        lda     D_0083,x
        sbc     D_004A
        clc
        adc     #$01
        bmi     @L_B7C2
        bit     D_004B
        bmi     @L_B7B9
        lsr     a
@L_B7B9:
        lsr     a
        cmp     #$04
        bcc     @L_B7C4
        lda     #$03
        bne     @L_B7C4
@L_B7C2:
        lda     #$00
@L_B7C4:
        tay
        cmp     #$02
        bcc     @L_B7CB
        eor     #$03
@L_B7CB:
        asl     a
        sta     D_0095
        tya
        and     #$02
        eor     #$02
        sta     D_0086,x
        lda     D_0089,x
        cmp     #$0C
        bcc     @L_B7E5
        cmp     #$10
        bcc     @L_B7FA
        lda     #$10
        sta     D_0089,x
        bne     @L_B7FA
@L_B7E5:
        ldx     #$02
@L_B7E7:
        lda     D_0089,x
        cmp     #$0C
        bcs     @L_B7F5
        lda     D_007D,x
        and     #$20
        bne     @L_B7F5
        inc     D_0089,x
@L_B7F5:
        dex
        bpl     @L_B7E7
        ldx     D_003C
@L_B7FA:
        lda     D_0089,x
        and     #$1C
        ora     D_0095
        asl     a
        sta     D_0092,x
        bit     D_003D
        bpl     @L_B80B
        dec     D_0043
        bmi     @L_B80E
@L_B80B:
        jmp     @L_B86A
@L_B80E:
        sec
        lda     D_004C
        sbc     #$05
        bne     @L_B817
        lda     #$28
@L_B817:
        sta     D_004C
        ldy     D_0042
        iny
        cpy     #$10
        bcs     @L_B822
        sty     D_0042
@L_B822:
        lda     D_BD22+$1B2,y
        sta     D_0043
        ldx     D_003B
        lda     D_BD22+$128,x
        sta     D_0056
        lda     D_BD22+$12C,x
        sta     D_0057
        ldy     #$38
@L_B835:
        lda     (D_0056),y
        tax
        iny
        lda     (D_0056),y
        iny
        iny
        sta     (D_0056),y
        dey
        txa
        sta     (D_0056),y
        tya
        sec
        sbc     #$04
        tay
        bpl     @L_B835
        lda     #$00
        ldy     D_0044
        inc     D_0044
        cpy     #$04
        bcc     @L_B85E
        lda     #$FF
        cpy     #$07
        bcc     @L_B85E
        ldy     #$00
        sty     D_0044
@L_B85E:
        ldy     #$01
        sta     (D_0056),y
        lsr     a
        lsr     a
        dey
        sta     (D_0056),y
        jsr     func_BBAD
@L_B86A:
        ldx     D_003C
        lda     D_007A,x
        bne     @L_B876
        lda     D_007D,x
        and     #$C0
        beq     @L_B879
@L_B876:
        jmp     @L_B9FA
@L_B879:
        lda     D_0083,x
        cmp     #$47
        bcs     @L_B881
        lda     #$47
@L_B881:
        cmp     #$B6
        bcc     @L_B887
        lda     #$B6
@L_B887:
        sec
        sbc     #$47
        lsr     a
        lsr     a
        lsr     a
        tay
        iny
        lda     #$02
        sta     D_0053
        sec
        lda     D_008C,x
        sbc     D_001A
        bcc     @L_B876
        sty     D_0095
        tay
        lda     D_1A00,y
        ldy     D_0095
        sta     D_0095
        clc
        adc     #$08
        asl     a
        rol     D_0053
        asl     a
        rol     D_0053
        asl     a
        rol     D_0053
        sta     D_0052
        lda     (D_0052),y
        cmp     #$FE
        beq     @L_B8E8
        lda     D_007D,x
        and     #$20
        beq     @L_B876
        tya
        cpy     #$07
        bcc     @L_B8C5
        sbc     #$06
@L_B8C5:
        cmp     #$03
        bcc     @L_B8D7
        cmp     #$07
        bcs     @L_B8D7
        lda     D_0095
        cmp     #$18
        bcc     @L_B8D7
        cmp     #$2C
        bcc     @L_B8E5
@L_B8D7:
        lda     D_0048
        beq     @L_B8EE
        lda     D_0045
        bne     @L_B8EE
        lda     #$80
        sta     D_007D,x
        inc     D_0047
@L_B8E5:
        jmp     @L_B9FA
@L_B8E8:
        lda     D_007D,x
        and     #$20
        beq     @L_B926
@L_B8EE:
        tya
        cpy     #$07
        bcc     @L_B8F5
        sbc     #$06
@L_B8F5:
        tax
        lda     #$00
        sta     D_0096
        lda     #$03
        cpx     #$04
        bcs     @L_B902
        lda     #$01
@L_B902:
        cpx     #$06
        bcc     @L_B90A
        rol     D_0096
        asl     D_0096
@L_B90A:
        ldx     D_0095
        cpx     #$1D
        bcs     @L_B915
        lsr     D_0096
        sec
        rol     D_0096
@L_B915:
        cpx     #$28
        bcc     @L_B91B
        and     #$02
@L_B91B:
        ldx     D_003C
        and     D_0086,x
        ora     D_0096
        sta     D_0086,x
        jmp     @L_B9FA
@L_B926:
        lda     #$00
        sta     D_0004
        ldx     D_003B
        lda     D_0095
        lsr     a
        clc
        adc     D_BD22+$128,x
        tax
        cpy     #$07
        bcc     @L_B939
        inx
@L_B939:
        lda     D_0500,x
        and     D_BD22+$1C6,y
        sta     D_0500,x
        ldx     #$00
        sty     D_0099
@L_B946:
        lda     D_00A8,x
        beq     @L_B951
        inx
        cpx     #$08
        beq     @L_B96E
        bne     @L_B946
@L_B951:
        ldy     D_003C
        lda     D_0086,y
        and     #$01
        sta     D_00A0,x
        lda     #$05
        sta     D_00A8,x
        txa
        asl     a
        tax
        lda     D_0099
        clc
        adc     D_0052
        sta     D_00B0,x
        lda     #$00
        adc     D_0053
        sta     D_00B1,x
@L_B96E:
        ldx     D_003C
        lda     D_0095
        cmp     #$04
        bcs     @L_B97C
        lda     D_0086,x
        and     #$02
        sta     D_0086,x
@L_B97C:
        dec     D_0046
        ldy     #$FF
        ldx     D_0095
        lda     #$07
        bit     D_003D
        bmi     @L_B99C
        cpx     #$20
        bcc     @L_B9B0
        lda     #$05
        cpx     #$28
        bcc     @L_B9B0
        ldy     #$00
        lda     #$03
        cpx     #$30
        bcc     @L_B9B0
        bcs     @L_B9AE
@L_B99C:
        cpx     #$10
        bcc     @L_B9B0
        lda     #$05
        cpx     #$20
        bcc     @L_B9B0
        ldy     #$00
        lda     #$03
        cpx     #$30
        bcc     @L_B9B0
@L_B9AE:
        lda     #$01
@L_B9B0:
        sta     D_0095
        clc
        ldx     D_0047
        dex
        dex
        bmi     @L_B9C0
        adc     D_0095
        dex
        bmi     @L_B9C0
        adc     D_0095
@L_B9C0:
        adc     D_004D
        sta     D_004D
        lda     D_004E
        adc     #$00
        sta     D_004E
        ldx     D_003C
        lda     D_0086,x
        eor     #$01
        sta     D_0086,x
        lda     D_007D,x
        ora     #$80
        sta     D_007D,x
        cpy     #$00
        beq     @L_B9FA
        lda     #$10
        cmp     D_0089,x
        bcc     @L_B9FA
        beq     @L_B9FA
        sta     D_0089,x
        lda     D_0092,x
        and     #$04
        ora     #$20
        sta     D_0092,x
        lda     #$00
        sta     D_0043
        lda     #$04
        cmp     D_0042
        bcc     @L_B9FA
        sta     D_0042
@L_B9FA:
        ldx     D_003C
        lda     M0PL
        and     D_BD22+$1C3,x
        bne     @L_BA12
        lda     M1PL
        and     D_BD22+$1C3,x
        beq     @L_BA1D
        lda     D_0086,x
        ora     #$02
        bne     @L_BA16
@L_BA12:
        lda     D_0086,x
        and     #$01
@L_BA16:
        sta     D_0086,x
        lda     #$A8
        sta     AUDC2
@L_BA1D:
        sec
        lda     D_008C,x
        cmp     D_001B
        bcs     @L_BA4F
        lda     #$A8
        sta     AUDC2
        lda     D_007D,x
        and     #$7F
        sta     D_007D,x
        lda     D_0086,x
        ora     #$01
        sta     D_0086,x
        lda     #$00
        sta     SIZEP0
        lda     #$FF
        sta     D_004B
        lda     RANDOM
        and     #$07
        bne     @L_BA4F
        clc
        lda     D_0083,x
        adc     #$01
        sta     D_0083,x
        sta     HPOSP1,x
@L_BA4F:
        ldx     D_003C
        lda     #$00
        jsr     func_BC8D
        bit     D_003D
        bpl     @L_BA83
        lda     D_004C
        ldx     D_003C
        clc
        adc     D_008C,x
        sec
        sbc     D_001B
        sta     D_0096
        and     #$07
        tax
        lda     D_BD22+$18E,x
        sta     D_0095
        lda     D_0096
        lsr     a
        lsr     a
        lsr     a
        tax
        lda     D_BD22+$196,x
        and     D_0095
        bne     @L_BA83
        ldx     D_003C
        lda     D_007D,x
        and     #$7F
        sta     D_007D,x
@L_BA83:
        ldx     D_003C
        inc     D_008F,x
        lda     D_008F,x
        and     #$03
        ora     D_0092,x
        tay
        lda     D_BD22+$138,y
        clc
        adc     D_009B
        sta     D_0096
        lda     D_BD22+$160,y
        adc     D_009B
        sta     D_0097
        lda     D_0086,x
        and     #$01
        beq     @L_BAB5
        clc
        lda     D_008C,x
        adc     D_0096
        cmp     D_001D
        bcc     @L_BABA
        lda     #$FF
        sta     D_007A,x
        dec     D_0047
        jmp     @L_BAD9
@L_BAB5:
        sec
        lda     D_008C,x
        sbc     D_0096
@L_BABA:
        sta     D_008C,x
        lda     #$C0
        jsr     func_BC8D
        lda     D_0086,x
        and     #$02
        beq     @L_BACF
        sec
        lda     D_0083,x
        sbc     D_0097
        jmp     @L_BAD4
@L_BACF:
        clc
        lda     D_0083,x
        adc     D_0097
@L_BAD4:
        sta     D_0083,x
        sta     HPOSP1,x
@L_BAD9:
        ldx     D_003C
        dex
        bmi     @L_BAE1
        jmp     @L_B6C6
@L_BAE1:
        sta     HITCLR
        rts
; starts player D_003B's turn: once the start tune is over, selects that player's controller in CONSOL (controller 1 in
; the stick-offset mode, D_0034); clears the balls, widens the paddle, restores the player's saved state and wall, and
; colours the player's score; the four instructions after its rts are reached by no code
func_BAE5:
        lda     D_003A
        bne     @L_BAFA
        lda     #$00
        ldx     D_0034
        bne     @L_BAF1
        lda     D_003B
@L_BAF1:
        ora     #$04
        sta     CONSOL
        lda     #$FF
        sta     D_0024
@L_BAFA:
        ldy     #$00
        tya
@L_BAFD:
        sta     D_1D00,y
        sta     D_1E00,y
        sta     D_1F00,y
        iny
        bne     @L_BAFD
        lda     #$01
        sta     SIZEP0
        sta     D_004B
        ldx     D_003B
        lda     D_005A,x
        sta     D_004C
        lda     D_005E,x
        sta     D_0044
        lda     D_0066,x
        sta     D_0049
        lda     D_0062,x
        sta     D_0046
        ldy     #$02
        lda     D_BD22+$130,x
        tax
@L_BB28:
        lda     D_006E,x
        sta     D_007D,y
        inx
        dey
        bpl     @L_BB28
        lda     #$01
        sta     D_0047
        ldx     D_003B
        lda     D_BD22+$128,x
        sta     D_0052
        lda     D_BD22+$12C,x
        sta     D_0053
        ldy     #$34
        lda     #$00
@L_BB45:
        sta     (D_0052),y
        iny
        cpy     #$40
        bcc     @L_BB45
        jsr     func_BBAD
        ldx     #$27
@L_BB51:
        lda     D_0650,x
        and     #$3F
        sta     D_0650,x
        dex
        bpl     @L_BB51
        ldy     D_003B
        ldx     D_BD22+$134,y
        ldy     #$04
@L_BB63:
        lda     D_0650,x
        ora     #$80
        sta     D_0650,x
        inx
        dey
        bpl     @L_BB63
        rts
@L_BB70:
        clc
        lda     D_0052
        adc     #$10
        sta     D_0052
        lda     D_0053
        adc     #$00
        sta     D_0053
        rts
; adds one to player D_003B's four-digit count in the line D_0650 (digits $90-$99: $10-$19 with colour bits $80),
; probably the score, carrying into the digit before; then a pure tone at volume 8 ($A8) on channel 1 at frequency D_004F
func_BB7E:
        ldy     #$03
        lda     D_003B
        asl     a
        asl     a
        clc
        adc     D_003B
        adc     #$03
        tax
@L_BB8A:
        clc
        lda     D_0650,x
        adc     #$01
        ora     #$90
        sta     D_0650,x
        cmp     #$9A
        bcc     @L_BBA2
        lda     #$90
        sta     D_0650,x
        dex
        dey
        bpl     @L_BB8A
@L_BBA2:
        lda     #$A8
        sta     AUDC1
        lda     D_004F
        sta     AUDF1
        rts
; draws player D_003B's wall from its 64-byte record: each two-byte row's 14 bits become $FE (a brick) or 0 on two
; screen lines from $1040, one row every $20 bytes
func_BBAD:
        ldx     D_003B
        lda     D_BD22+$128,x
        sta     D_0056
        lda     D_BD22+$12C,x
        sta     D_0057
        lda     #>D_1000
        sta     D_0053
        sta     D_0055
        lda     #<(D_1000+$40)
        sta     D_0052
        lda     #<(D_1000+$50)
        sta     D_0054
        ldy     #$00
        sty     D_0098
@L_BBCB:
        ldy     D_0098
        lda     (D_0056),y
        sta     D_0050
        iny
        lda     (D_0056),y
        sta     D_0051
        iny
        sty     D_0098
        ldy     #$0E
@L_BBDB:
        ror     D_0050
        ror     D_0051
        lda     #$00
        bcc     @L_BBE5
        lda     #$FE
@L_BBE5:
        sta     (D_0052),y
        sta     (D_0054),y
        dey
        bne     @L_BBDB
        clc
        lda     D_0052
        adc     #$20
        sta     D_0052
        bcc     @L_BBF7
        inc     D_0053
@L_BBF7:
        clc
        lda     D_0054
        adc     #$20
        sta     D_0054
        bcc     @L_BC02
        inc     D_0055
@L_BC02:
        lda     D_0098
        cmp     #$40
        bcc     @L_BBCB
        rts
; loads player X's wall into its 64-byte record: the variant's 32-byte pattern from D_BD22+$1D5 (PROGRESSIVE), +$1F5 or
; +$215 (CAVITY), the rest cleared; D_0062,x is the brick count ($70, or $68 in CAVITY), and CAVITY marks two of the
; player's saved ball states $20, its waiting balls
func_BC09:
        lda     #$70
        sta     D_0062,x
        stx     D_0097
        lda     D_BD22+$128,x
        sta     D_0056
        lda     D_BD22+$12C,x
        sta     D_0057
        lda     D_BD22+$130,x
        sta     D_0098
        tax
        lda     #$C0
        sta     D_006E,x
        sta     D_006F,x
        sta     D_0070,x
        ldx     #$00
        lda     D_003D
        bmi     @L_BC43
        ldx     #$20
        and     #$20
        beq     @L_BC43
        lda     #$68
        ldx     D_0097
        sta     D_0062,x
        ldx     D_0098
        lda     #$20
        sta     D_006F,x
        sta     D_006E,x
        ldx     #$40
@L_BC43:
        ldy     #$00
@L_BC45:
        lda     D_BD22+$1D5,x
        sta     (D_0056),y
        iny
        inx
        cpy     #$20
        bcc     @L_BC45
        lda     #$00
@L_BC52:
        sta     (D_0056),y
        iny
        cpy     #$40
        bcc     @L_BC52
        rts
; readies balls 2 to 0: a ball whose D_007D has bit 5 (one of CAVITY's waiting balls) goes back to its pocket at the x
; from D_BD22+$18B; any other gets a random x from $4B to $B3 and D_007D $C0, and stays out of play ($FF) until served
func_BC5A:
        ldx     #$02
@L_BC5C:
        lda     #$FF
        sta     D_007A,x
        lda     D_007D,x
        and     #$20
        beq     @L_BC75
        lda     #$01
        sta     D_007A,x
        lda     D_BD22+$18B,x
        sta     D_0080,x
        lda     #$20
        sta     D_007D,x
        bne     @L_BC89
@L_BC75:
        lda     RANDOM
        and     #$78
        cmp     #$70
        bcc     @L_BC80
        sbc     #$40
@L_BC80:
        clc
        adc     #$4B
        sta     D_0080,x
        lda     #$C0
        sta     D_007D,x
@L_BC89:
        dex
        bpl     @L_BC5C
        rts
; stores A in three bytes in a row through the pointer D_0058, from the offset D_008C,x
func_BC8D:
        ldy     D_008C,x
        sta     (D_0058),y
        iny
        sta     (D_0058),y
        iny
        sta     (D_0058),y
        rts
; shows ball number A (0-5, kept in D_0048) beside the left wall: with 0 it first refills D_1B66-D_1BAA with $0F, the
; side walls' missile bits; then it ORs the digit's five rows from D_BD22+$B2 (five bytes per digit) into the missile 2
; and 3 bits of D_1BA0, each row on two lines
func_BC98:
        sta     D_0048
        tax
        bne     @L_BCA9
        ldy     #$44
        lda     #$0F
@L_BCA1:
        sta     D_1B66,y
        dey
        bpl     @L_BCA1
        lda     #$00
@L_BCA9:
        asl     a
        asl     a
        clc
        adc     D_0048
        tax
        ldy     #$00
@L_BCB1:
        lda     D_1BA0,y
        and     #$0F
        ora     D_BD22+$B2,x
        sta     D_1BA0,y
        sta     D_1BA1,y
        inx
        iny
        iny
        cpy     #$0A
        bcc     @L_BCB1
        rts
; shrinks broken bricks: of eight slots (D_00A8,x counting 5 down to 0), the even or odd ones by D_0038's low bit each
; frame write the next narrower brick byte from D_BD22+$23D and +$243 to the brick's two lines through D_00B0,x;
; bit 0 of D_00A0,x (the ball's direction when it broke the brick) picks which line leads
func_BCC7:
        lda     D_0038
        and     #$01
        tax
@L_BCCC:
        cpx     #$08
        bpl     @L_BD21
        ldy     D_00A8,x
        beq     @L_BD19
        stx     D_0099
        txa
        asl     a
        tax
        lda     D_00B0,x
        sta     D_009E
        lda     D_00B1,x
        sta     D_009F
        ldx     D_0099
        lda     D_00A0,x
        and     #$01
        bne     @L_BD00
        lda     D_BD22+$23D,y
        sty     D_009A
        ldy     #$00
        sta     (D_009E),y
        ldy     D_009A
        lda     D_BD22+$243,y
        sty     D_009A
        ldy     #$10
        sta     (D_009E),y
        jmp     @L_BD14
@L_BD00:
        lda     D_BD22+$243,y
        sty     D_009A
        ldy     #$00
        sta     (D_009E),y
        ldy     D_009A
        lda     D_BD22+$23D,y
        sty     D_009A
        ldy     #$10
        sta     (D_009E),y
@L_BD14:
        ldy     D_009A
        dey
        sty     D_00A8,x
@L_BD19:
        txa
        clc
        adc     #$02
        tax
        jmp     @L_BCCC
@L_BD21:
        rts

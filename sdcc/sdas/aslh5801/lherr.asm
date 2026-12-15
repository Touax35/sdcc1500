	.title	LH5801 assembly errors

	; The letter before the code is the error the listing must show.
	; 'o' is an LH5801V operand rejected by .lh5801.
	; 'a' is an operand the assembler must not truncate or relocate.

	.lh5801
	.area	Prog(REL,CON)

	n	=	0x20
	nn	=	0x0584
	ab	=	0x0685
	i	=	0x21

        ADC VL	;o ; 32
        ADC VH	;o ; B2
        ADC (V)	;o ; 33
        ADC# (V)	;o ; FD 33
        ADI (V) n	;o ; 7F 20
        ADI #(V) n	;o ; FD 7F 20
        ADR V	;o ; FD FA
        AND (V)	;o ; 39
        AND #(V)	;o ; FD 39
        ANI (V) i	;o ; 79 21
        ANI #(V) i	;o ; FD 79 21
        BII (V) i	;o ; 7D 21
        BII #(V) i	;o ; FD 7D 21
        BIT (V)	;o ; 3F
        BIT #(V)	;o ; FD 3F
        CPA (V)	;o ; 37
        CPA #(V)	;o ; FD 37
        CPA VH	;o ; B6
        CPA VL	;o ; 36
        CPI VH i	;o ; 7C 21
        CPI VL i	;o ; 7E 21
        DCA (V)	;o ; BC
        DCA #(V)	;o ; FD BC
        DCS (V)	;o ; 3C
        DCS #(V)	;o ; FD 3C
        DEC V	;o ; 76
        DEC VH	;o ; FD 72
        DEC VL	;o ; 72
        INC V	;o ; 74
        INC VH	;o ; FD 70
        INC VL	;o ; 70
        LDA (V)	;o ; 35
        LDA #(V)	;o ; FD 35
        LDA VH	;o ; B4
        LDA VL	;o ; 34
        LDE V	;o ; 77
        LDI VH i	;o ; 78 21
        LDI VL i	;o ; 7A 21
        LDX V	;o ; FD 38
        LIN V	;o ; 75
        ORA (V)	;o ; 3B
        ORA #(V)	;o ; FD 3B
        ORI (V) i	;o ; 7B 21
        ORI #(V) i	;o ; FD 7B 21
        POP V	;o ; FD 3A
        PSH V	;o ; FD B8
        SBC (V)	;o ; 31
        SBC #(V)	;o ; FD 31
        SBC VH	;o ; B0
        SBC VL	;o ; 30
        SDE V	;o ; 73
        SIN V	;o ; 71
        STA (V)	;o ; 3E
        STA #(V)	;o ; FD 3E
        STA VH	;o ; 98
        STA VL	;o ; 3A
        STX V	;o ; FD 7A
        EOR (V)	;o ; 3D
        EOR #(V)	;o ; FD 3D
        SIN #X	;o ; FD 41
        SIN #Y	;o ; FD 51
        SIN #U	;o ; FD 61
        SIN #V	;o ; FD 71
        SDE #X	;o ; FD 43
        SDE #Y	;o ; FD 53
        SDE #U	;o ; FD 63
        SDE #V	;o ; FD 73
        LIN #X	;o ; FD 45
        LIN #Y	;o ; FD 55
        LIN #U	;o ; FD 65
        LIN #V	;o ; FD 75
        LDE #X	;o ; FD 47
        LDE #Y	;o ; FD 57
        LDE #U	;o ; FD 67
        LDE #V	;o ; FD 77
        VEJ 0xF8	;o ; F8
        VEJ 0xFA	;o ; FA
        VEJ 0xFC	;o ; FC
        VEJ 0xFE	;o ; FE

	.area	Bad(REL,CON)
	.globl	ext
	BCH	ext		;a ; 9E 02
	BCH	other		;a ; 9E 04
	BCH	0x0685		;a ; 8E 7F
	BCH	+ext		;a ; 8E 00
	BCH	-ext		;a ; 9E 00
	BCH	+0x100		;a ; 8E 00
	BCH	-0x100		;a ; 9E 00
	ANI	A, 0x100	;a ; B9 00
	LDI	XH, 0x100	;a ; 48 00
	VEJ	0x100		;a ; 00
	LOP	UL,5		;a ; 88 00
	LOP	#5		;a ; 88 05
	LOP	+5		;a ; 88 05
	LOP	-5		;a ; 88 05
	LOP	5,6		;a ; 88 05
	LOP	0x100		;a ; 88 00
	LOP	ext		;a ; 88 00
	ADC	A		;a ; 00
	BCH	(X)		;a

	.area	Other(REL,CON)
other:
	NOP			; 38

	.end

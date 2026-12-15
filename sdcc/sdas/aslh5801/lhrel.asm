	.title	LH5801 relocatable and external operands

	.lh5801v
	.globl	xbyt, xwrd, dest

	.area	Prog(REL,CON)

	; Offsets in this area. The listing flags the relocated bytes.
rbyt	=	. + 0x0010
rwrd	=	. + 0x5432

	.byte	rbyt			;r10
	.word	rwrd			;r54r32
	ADC	(rwrd)			; A3r54r32
	ADC	#(rwrd)			; FD A3r54r32
	ADI	A, rbyt			; B3r10
	ADI	(rwrd), rbyt		; EFr54r32r10
	ADI	#(X), rbyt		; FD 4Fr10
	JMP	rwrd			; BAr54r32
	SJP	rwrd			; BEr54r32
	LDA	(rwrd)			; A5r54r32
	LDA	rbyt			; B5r10
	LDI	S, rwrd			; AAr54r32
	LDI	XH, rbyt		; 48r10
	STA	(rwrd)			; AEr54r32
	VEJ	rbyt			;r10

	; External symbols stay zero here; the fixup names the symbol.
	.byte	xbyt			;r00
	.word	xwrd			;r00r00
	ANI	A, xbyt			; B9r00
	JMP	xwrd			; BAr00r00
	JMP	dest			; BAr00r00
	LDA	(xwrd)			; A5r00r00
	LDA	(0x1234)		; A5 12 34

	; A signed displacement is absolute. A same-area label is not relocated.
	BCH	+0x21			; 8E 21
	BCH	-0x21			; 9E 21
	BCH	+0			; 8E 00
	BCH	-0			; 9E 00
	BCH	+0xFF			; 8E FF
	BCH	-0xFF			; 9E FF
tag:
	BCH	tag			; 9E 02
	BCH	tag2			; 8E 01
	NOP				; 38
tag2:

	.area	Local(REL,CON)
local:
	NOP				; 38
	JMP	local			; BAr00r00

	.area	AbsProg(ABS,CON)
abs:
	BCH	abs			; 9E 02
	JMP	abs			; BAr00r00

	.end

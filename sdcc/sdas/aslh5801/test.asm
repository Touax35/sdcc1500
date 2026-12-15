        ; Shorthands: an immediate instruction on A can be written with
        ; the manual's mnemonic of the same operation on memory, and an
        ; immediate operand. Each line gives the manual's form first.

        .globl offset
        n       =       0x20
        i       =       0x21        

        ADI A i      ; B3 21
        ANI A n      ; B9 20
        BII A i      ; BF 21
        CPI A i      ; B7 21
        EAI i        ; BD 21
        LDI A i      ; B5 21
        ORI A i      ; BB 21
        SBI A i      ; B1 21

        ADC i      ; B3 21
        AND n      ; B9 20
        BIT i      ; BF 21
        CPA i      ; B7 21
        EOR i      ; BD 21
        LDA i      ; B5 21
        ORA i      ; BB 21
        SBC i      ; B1 21

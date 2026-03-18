// Vector table
.org 0
        jmp reset
        jmp exIllegal
        jmp exUnaligned
        jmp exBadAccess

reset:  moviu sp, 0x0008 // stack pointer

loop:   store.short r0, r1
        load.short  r2, r0
        cmp r2, r1
        jne badMem
        addi r0, 2
        addi r1, 2
        cmpiu r0, 0x800000
        jl loop

test:   // some simple instruction tests
        moviu r3, 0x1234
        addi r3, 0x5678         // r3 = 0x12345678
        push r3
        pop r4                  // r4 = 0x12345678
        store.word r5, r3       // *(short*)r5 = 0x5678
        load.word r6, r5        // r6 = *(r5) = 0x5678
        mult r0, r3
        hlt

badMem:
        moviu r0, 0xbaad
        addi r0, 0xbeef
        hlt

exIllegal: // Illegal instruction 0x300
        moviu r0, 0x177e
        addi r0, 0x6a70
        hlt

exUnaligned: // Unaligned access 0x310
        moviu r0, 0xacce
        addi r0, 0x55ed
        hlt

exBadAccess: // Bad access 0x320
        moviu r0, 0xbada
        addi r0, 0xcce5
        hlt

// iterate(R0=cReal, R1=cImag, R2 = maxCount)
// Register usage:
//	R0, R1 temps
//	R2 = maxCount
// 	R4 == current count
iterate:
	// Initialize variables
	moviu  R4, 0
	assign R3, zr
	store.word R3, R4
	assign R3, zi
	store.word R3, R4
	assign R3, zr2
	store.word R3, R4
	assign R3, zi2
	store.word R3, R4
	assign R3, cr
	store.word R3, R0
	assign R3, ci
	store.word R3, R1
	assign R3, count
	store.word R3, R2

	// Initialize registers
	mov R4, R2 // count

iter_loop:
	addi R4, 1
	cmp
	jne iter_loop
	mov R0, 
		
		
// Constants
xres: .word 512
yres: .word 512
cr_min: .word -0x20000000
cr_max: .word 0x10000000
ci_min: .word -0x10000000
ci_max: .word 0x10000000
cr_delta: .word (cr_max-cr_min) / (xres - 1)
ci_delta: .word (ci_max-ci_min) / (yres - 1)

// Variables
cr: 	.word 0 
ci:		.word 0
count:	.word 0
zr:		.word 0
zi:		.word 0
dist:	.word 0
zr2:	.word 0
zi2:	.word 0
tmpr:	.word 0
tmpi: 	.word 0



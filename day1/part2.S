.section .rodata

.section .data

.section .bss
    read_buf: .space 64
write_buf:
    .space 1024
    write_buf_end = .

counts:
    .space 1024*4
    counts_end = .

.section .text
.globl _start

_start:
    # Yeah, we're clobbering saved registers
    la s1, read_buf
    li s2, 0
    li s3, 10

    .option push
    .option norelax
    la gp, __global_pointer$
    .option pop

number_loop:
    # Example: read(STDIN, read_buf, 1)
    li a0, 0
    mv a1, s1
    li a2, 1
    li a7, 63
    ecall

    # If this was the end of file, exit the number_loop
    beqz a0, end_loop

    lb t0, 0(s1)

    # If this is a new line, add the new number to the array
    li t1, '\n'
    beq t0, t1, add_number

    # Otherwise, it is a number so let's do the conversion
    addi t0, t0, -'0'
    mul s2, s2, s3
    add s2, s2, t0
    j number_loop

add_number:
    slli t0, s2, 2
    la t1, counts
    add t0, t0, t1
    lw t1, 0(t0)
    addi t1, t1, 1
    sw t1, 0(t0)
    li s2, 0
    j number_loop

end_loop:
    # Now we must search for the smallest three numbers
    la s1, counts

    # s2 and s3 will store the smallest number and the index
    li s2, -1
    li s3, 1

    # s4 and s5 will store the second smallest number and the index
    li s4, -1
    li s5, 1

    # s6 and s7 will store the third smallest number and the index
    li s6, -1
    li s7, 1

    # Store the address of the base and the end
    la s8, counts
    la s9, counts_end

max_loop:
    # Get the current index being scanned
    sub t0, s1, s8
    srli t0, t0, 2

    # Get the value stored at the index
    lw t1, 0(s1)

    beqz t1, no_new_min
    bltu t1, s2, new_1
    bltu t1, s4, new_2
    bltu t1, s6, new_3
    j no_new_min

    # Shuffle the old maxes down
new_1:
    mv t3, s2
    mv t2, s3
    mv s2, t1
    mv s3, t0
    mv t0, t2
    mv t1, t3

new_2:
    mv t3, s4
    mv t2, s5
    mv s4, t1
    mv s5, t0
    mv t0, t2
    mv t1, t3

new_3:
    mv s6, t1
    mv s7, t0

no_new_min:
    addi s1, s1, 4
    blt s1, s9, max_loop

    # At this point the maximum values will be in s3, s5, and s7
    # Multiply all of them together
    mul t0, s3, s5
    mul t0, t0, s7


    li s2, 10

    la a1, write_buf_end
    li t1, 0
    sb t1, 0(a1)
    li t1, '\n'
    sb t1, -1(a1)
    addi a1, a1, -2

convert_loop:
    rem t1, t0, s2 # % 10
    addi t1, t1, '0'
    sb t1, 0(a1)
    div t0, t0, s2 # /= 10
    beqz t0, end_conversion
    addi a1, a1, -1
    j convert_loop

end_conversion:

    # Figure out how many bytes to write
    la s2, write_buf_end
    sub a2, s2, a1
    li a0, 1
    li a7, 64
    ecall



    # --- Exit cleanly: exit(0) ---
    li   a0, 0              # exit status = 0
    li   a7, 93             # syscall: sys_exit (93)
    ecall

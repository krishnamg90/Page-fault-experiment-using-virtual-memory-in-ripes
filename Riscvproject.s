.data
msg1: .string "Access Count: "
msg2: .string "\nFault Count: "

access_count: .word 0
fault_count:  .word 0
valid_data:   .word 0xCAFEBABE

.text
.globl main

main:
    # Initialize counters
    la s0, access_count
    sw zero, 0(s0)
    la s1, fault_count
    sw zero, 0(s1)

    # ---- Test 1 (valid) ----
    la a0, valid_data
    jal ra, check_and_access

    # ---- Test 2 (valid) ----
    la a0, valid_data
    jal ra, check_and_access

    # ---- Test 3 (invalid) ----
    li a0, 0x0
    jal ra, check_and_access

    # ---- Test 4 (invalid) ----
    li a0, 0xDEAD0000
    jal ra, check_and_access

    # ---- Print Access Count ----
    la a0, msg1
    li a7, 4
    ecall

    la t0, access_count
    lw a0, 0(t0)
    li a7, 1
    ecall

    # ---- Print Fault Count ----
    la a0, msg2
    li a7, 4
    ecall

    la t1, fault_count
    lw a0, 0(t1)
    li a7, 1
    ecall

    # Exit
    li a7, 93
    li a0, 0
    ecall

# =====================================
# Function: check_and_access
# =====================================
check_and_access:
    # Get valid memory range dynamically
    la t0, valid_data      # lower bound
    addi t1, t0, 64        # upper bound (small range)

    # Check if address is valid
    blt a0, t0, fault
    bge a0, t1, fault

    # ---- VALID ACCESS ----
    la t2, access_count
    lw t3, 0(t2)
    addi t3, t3, 1
    sw t3, 0(t2)
    ret

# ---- PAGE FAULT ----
fault:
    la t2, fault_count
    lw t3, 0(t2)
    addi t3, t3, 1
    sw t3, 0(t2)
    ret
  
 
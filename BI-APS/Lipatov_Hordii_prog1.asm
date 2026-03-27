jal ra, start

floor_log:
floor_log a1, a0
jalr ra, ra, 0

start:
lw t1, 0x4(zero)
lw t0, 0x8(zero)

for:
beq t1, zero, end
lw a0, 0x0(t0)
jal ra, floor_log
sw a1, 0x0(t0)
addi t1, t1 ,-1
addi t0, t0, 4
jal ra, for

end:
jal ra, end
AS      = llvm-mc
LD      = ld.lld
ASFLAGS = -triple=riscv64 -mattr=+m,+a,+f,+d,+c -target-abi=lp64d -filetype=obj -g

.PHONY: all
all: part1 part2

part1: part1.S
	$(AS) $(ASFLAGS) part1.S -o part1.o
	$(LD) part1.o -o part1

part2: part2.S
	$(AS) $(ASFLAGS) part2.S -o part2.o
	$(LD) part2.o -o part2

# Synchronous FIFO with self-checking testbench

8-bit, 16-deep FIFO. Single clock, active-low synchronous reset.

## How it works
- Write and read pointers are one bit wider than the address.
- Empty: pointers are equal. Full: top bits differ, address bits match.
- Writes when full and reads when empty are ignored.
- Read data appears on `dout` after the clock edge.

## Verification
- A SystemVerilog queue is the reference model; `dout`, `full` and `empty` are checked every cycle.
- Directed tests: underflow, overflow, fill, drain, read with write at both limits.
- 3000 random cycles: write-heavy, read-heavy, balanced.
- Manual counters confirm the corner cases were hit (not SystemVerilog covergroups).

## Run (Icarus Verilog)
    iverilog -g2012 -o sim fifo.sv tb_fifo.sv
    vvp sim

## Results
Tested in Vivado XSim and Icarus Verilog: TEST PASSED.

![FIFO fill and drain waveform](waveform.png)

*`full` asserts after 16 writes, data is read out in order, and `empty` asserts once drained.*

## To add
SVA assertions and covergroups.

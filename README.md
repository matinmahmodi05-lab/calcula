Module hierarchy
----------------
tb_top
  `-- mult_top
      |-- ALU #(WIDTH=64)
      |-- Control_FSM
      |-- Counter
      |-- Multiplicand_reg (64-bit, shift left)
      |-- Multiplier_reg   (32-bit, shift right)
      `-- Product_reg      (64-bit, ALU write only; it does not shift)

Files
-----
mult_top.v      Top-level datapath and control connections
ALU.v           Parameterized adder/subtractor
Control_FSM.v   IDLE/CHECK/ADD/SHIFT/DONE controller
Counter.v       Six-bit down counter
tb_top.v       Testbench; creates tb_top.vcd
report.pdf      Verification report (two pages maximum)
waveform.png    Waveform image supplied from the online simulator

Compile and run (Icarus Verilog)


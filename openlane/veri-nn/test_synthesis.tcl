# Quick synthesis test to compare register array vs case-based ROM
# This will show us cell counts for each approach

yosys -import

# Test 1: Register-based memory (current approach)
read_verilog test_rom_synthesis.v
hierarchy -check -top test_register_memory
proc
opt
memory
techmap
opt
synth -top test_register_memory
stat

# Test 2: Case-based ROM (proposed approach)
design -reset
read_verilog test_rom_synthesis.v
hierarchy -check -top test_case_rom
proc
opt
synth -top test_case_rom
stat

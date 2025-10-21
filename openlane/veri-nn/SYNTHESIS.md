 running openlane synthesis

  check your environment:
  cd /home/kennykguo/asic-projects/openlane/veri-nn
  echo $OPENLANE_ROOT
  # should show: /home/kennykguo/asic-projects/dependencies/openlane_src

  run full flow (rtl → gds):
  cd /home/kennykguo/asic-projects/openlane/veri-nn
  flow.tcl -design . -tag neural_network_run1

  run synthesis only (test first):
  flow.tcl -design . -tag test_synth -synth_only

  check results:
  ls runs/neural_network_run1/results/final/gds/
  # your gds file will be: neural_network_top.gds

  config.json parameters explained:

  - CLOCK_PERIOD: 20.0 → 50mhz (matches your CLOCK_50 input)
  - FP_CORE_UTIL: 30 → use 30% of chip area (conservative for large design)
  - SYNTH_STRATEGY: AREA 0 → optimize for area (neural network is big)
  - DIODE_INSERTION_STRATEGY: 3 → fix antenna violations automatically

  expected issues & solutions:

  if synthesis fails with "can't read mem/matrix1.mif":
  # make sure you run from veri-nn directory
  cd /home/kennykguo/asic-projects/openlane/veri-nn
  flow.tcl -design . -tag run1

  if design is too large:
  - increase FP_CORE_UTIL to 40 or 50
  - or reduce clock period (slower clock = easier timing)

  memory persistence reminder:
  - weight memories (matrix1-4): ✅ persistent rom (from mif files)
  - image_memory: ❌ volatile sram (written at runtime)
  - vga video_mem: ❌ volatile sram (written by drawing logic)


   yosys reads the mif file at synthesis time and converts it to explicit initial values. these become part of the netlist.

  during place & route:
  - memory compiler sees initialized memory
  - generates rom or initialized sram macro
  - initial values are baked into the physical design

  in fabricated chip:
  - values are permanent - encoded in transistor configuration
  - acts like rom (read-only) or initialized sram
  - persists across power cycles if implemented as rom
  - does NOT persist if implemented as sram (but starts with correct values on power-up)

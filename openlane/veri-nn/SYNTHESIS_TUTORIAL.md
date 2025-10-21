# neural network asic synthesis tutorial
complete guide to synthesize your neural network from rtl to gds using openlane

## what you have

**design:** neural network with vga output, fpga-style i/o
- 18 verilog files in `src/`
- 4 weight memory files in `mem/` (225kb total)
- custom vga controller (no fpga primitives)
- all code is synthesis-ready

**openlane version:** 2023.07.19-1 (docker-based)

## prerequisites

1. **docker installed and running**
   ```bash
   docker --version
   # should show: Docker version 20.x or higher
   ```

2. **environment variables set** (should already be in your ~/.zshrc)
   ```bash
   export PDK_ROOT=/home/kennykguo/asic-projects/pdks
   export PDK=sky130A
   export OPENLANE_ROOT=/home/kennykguo/asic-projects/dependencies/openlane_src
   export CARAVEL_ROOT=/home/kennykguo/asic-projects/caravel
   ```

3. **verify setup**
   ```bash
   echo $PDK_ROOT
   # should show: /home/kennykguo/asic-projects/pdks

   ls $PDK_ROOT/sky130A
   # should show pdk files
   ```

---

## step 1: navigate to project

```bash
cd /home/kennykguo/asic-projects/openlane/veri-nn
```

**verify files are present:**
```bash
ls config.json          # openlane configuration
ls mem/*.mif            # weight memory files (4 files)
ls src/*.v              # verilog source files (18 files)
```

---

## step 2: understand the config.json

```bash
cat config.json
```

**key parameters:**
- `DESIGN_NAME: "neural_network_top"` - your top module
- `CLOCK_PORT: "CLOCK_50"` - 50mhz clock input
- `CLOCK_PERIOD: 20.0` - 50mhz (20ns period)
- `FP_CORE_UTIL: 30` - use 30% of chip area
- `VERILOG_FILES: [...]` - all 18 source files

---

## step 3: run synthesis only (test first)

**from the openlane directory** (not veri-nn):
```bash
cd /home/kennykguo/asic-projects/openlane

make veri-nn SYNTH_ONLY=1
```

**what this does:**
1. pulls docker image `efabless/openlane:2023.07.19-1`
2. mounts your design directory
3. runs yosys synthesis
4. reads mif files and bakes weight values into netlist
5. generates synthesized netlist (no place & route yet)

**expected time:** 5-15 minutes

**output location:**
```bash
ls veri-nn/runs/*/results/synthesis/
# will contain: neural_network_top.v (synthesized netlist)
```

---

## step 4: check synthesis results

**after synthesis completes:**
```bash
# find the run directory (timestamped)
ls -lt veri-nn/runs/

# check synthesis results
cd veri-nn/runs/<timestamp>/
cat reports/synthesis/1-synthesis.AREA_0.stat.rpt
```

**look for:**
- `Number of cells:` - how many standard cells
- `Chip area:` - estimated area in µm²
- `Number of wires:` - connectivity

**check for errors:**
```bash
grep -i "error" logs/synthesis/1-synthesis.log
```

if no errors, synthesis succeeded!

---

## step 5: run full flow (rtl → gds)

**if synthesis works, run the complete flow:**
```bash
cd /home/kennykguo/asic-projects/openlane

make veri-nn
```

**stages (in order):**
1. ✅ **synthesis** - verilog → gate-level netlist
2. **floorplan** - define chip dimensions, place pins
3. **placement** - place standard cells
4. **cts** - clock tree synthesis
5. **routing** - connect cells with metal layers
6. **lvs** - layout vs schematic verification
7. **drc** - design rule check
8. **gds generation** - final gdsii file

**expected time:** 30 minutes to several hours (depending on design size)

---

## step 6: monitor progress

**in another terminal:**
```bash
# watch the main log
tail -f /home/kennykguo/asic-projects/openlane/veri-nn/runs/*/logs/openlane.log

# or watch current stage
watch -n 1 'ls -lt /home/kennykguo/asic-projects/openlane/veri-nn/runs/*/logs/ | head -5'
```

**stages you'll see:**
```
1-synthesis.log
2-floorplan.log
3-placement.log
4-cts.log
5-routing.log
...
```

---

## step 7: check final results

**when complete:**
```bash
cd /home/kennykguo/asic-projects/openlane/veri-nn/runs/<timestamp>/

# final gds file
ls results/final/gds/neural_network_top.gds

# final lef file (abstract view)
ls results/final/lef/neural_network_top.lef

# final netlist
ls results/final/verilog/gl/neural_network_top.v
```

**view the layout:**
```bash
klayout results/final/gds/neural_network_top.gds
```

---

## step 8: check design statistics

```bash
cd veri-nn/runs/<timestamp>/reports/final/

# area and utilization
cat summary.rpt | grep -E "Area|Util"

# timing
cat summary.rpt | grep -E "WNS|TNS"

# cell count
cat summary.rpt | grep "Cell Count"
```

**key metrics:**
- **die area** - total chip size (µm²)
- **core utilization** - % of core area used
- **wns (worst negative slack)** - timing margin (should be positive)
- **cell count** - number of standard cells used

---

## common issues and fixes

### issue 1: synthesis fails - can't read mif files

**error:**
```
ERROR: Can't open 'mem/matrix1.mif' for reading
```

**fix:**
```bash
# make sure you're running from openlane directory, not veri-nn
cd /home/kennykguo/asic-projects/openlane
make veri-nn
```

### issue 2: design too large

**error:**
```
ERROR: Design utilization exceeds target
```

**fix:** edit `config.json`:
```json
"FP_CORE_UTIL": 40,  // increase from 30 to 40
```

### issue 3: timing violations

**error:**
```
WNS: -2.5ns
```

**fix:** edit `config.json`:
```json
"CLOCK_PERIOD": 25.0,  // slow down clock (50mhz → 40mhz)
```

### issue 4: docker permission denied

**error:**
```
permission denied while trying to connect to docker daemon
```

**fix:**
```bash
sudo usermod -aG docker $USER
# log out and log back in
```

---

## understanding your design

### memory persistence
- **weight matrices (matrix1-4):** ✅ **permanent**
  - initialized from mif files at synthesis time
  - values baked into netlist as rom/initialized sram
  - persist across power cycles

- **image_memory:** ❌ **volatile**
  - runtime-writable sram
  - loses data on power off
  - written by drawing logic before inference

- **vga video_mem:** ❌ **volatile**
  - runtime-writable sram
  - loses data on power off
  - written continuously by vga controller

### external connections needed

when you get silicon back, you'll need:

1. **power & ground**
   - 1.8v supply for core
   - 3.3v for i/o (if level shifters included)

2. **clock input**
   - 50mhz crystal oscillator to CLOCK_50 pin

3. **buttons** (4x)
   - connect to KEY[3:0] pins
   - add pull-up resistors

4. **switches** (10x)
   - connect to SW[9:0] pins

5. **leds** (10x)
   - connect to LEDR[9:0] pins through resistors

6. **7-segment displays** (6x)
   - connect to HEX0-5 pins
   - common cathode or anode (check your design)

7. **vga output**
   - digital rgb to dac converter
   - resistor ladder or dac chip (3x 1-bit dacs)
   - vga connector with hsync/vsync

---

## next steps after gds

1. **verify the design**
   ```bash
   # run lvs
   magic -dnull -noconsole -rcfile $PDK_ROOT/sky130A/libs.tech/magic/sky130A.magicrc \
     -T sky130A \
     results/final/gds/neural_network_top.gds
   ```

2. **view in klayout**
   ```bash
   klayout results/final/gds/neural_network_top.gds
   ```

3. **extract parasitics** (for accurate simulation)
   ```bash
   # use magic or other extraction tools
   ```

4. **submit for fabrication**
   - upload gds to fab (skywater, efabless mpw, etc.)
   - wait 3-6 months for chips

---

## quick reference commands

```bash
# synthesis only
cd /home/kennykguo/asic-projects/openlane
make veri-nn SYNTH_ONLY=1

# full flow
cd /home/kennykguo/asic-projects/openlane
make veri-nn

# check status
ls -lt veri-nn/runs/*/logs/

# view results
cd veri-nn/runs/<timestamp>/results/final/
ls -lh gds/

# clean up
rm -rf veri-nn/runs/*
```

---

## congratulations!

you've synthesized a complete neural network asic from rtl to gds. your design includes:
- 225kb of persistent weight storage
- full neural network inference engine
- vga video output with drawing interface
- all synthesized from pure verilog with no fpga primitives

**your gds file is ready for fabrication!**

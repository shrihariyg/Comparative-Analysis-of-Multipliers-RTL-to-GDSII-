# Comparative Analysis of Multipliers (RTL-to-GDSII)

This repository contains the design, simulation, and synthesis files for comparing two 16x16-bit Multiply-Accumulate (MAC) and Multiplier architectures:
1. **16x16-bit Structural Array Multiplier** (combinational and pipelined versions)
2. **16x16-bit Pipelined Wallace Tree Multiplier** (using 7:3 compressors)

The designs are verified through Verilog simulation and synthesized using **Cadence Genus Synthesis Solution** targeting the `slow.lib` technology library. Physical layouts are exported as standard **GDSII** files.

---

## 📁 Repository Structure

```text
├── rtl/                   # Register Transfer Level (Verilog HDL source files)
│   ├── array_multiplier.v    # 16x16 Structural Array Multiplier
│   ├── wallace_multiplier.v  # 5-stage pipelined 16x16 Wallace Tree Multiplier
│   └── mul_array.v           # Reference 8-bit multiplier
├── tb/                    # Verification Testbenches
│   ├── tb_array_multiplier.v # Testbench for combinational Array Multiplier
│   ├── tb_wallace_multiplier.v # Testbench for pipelined Wallace Tree Multiplier
│   └── tb_mul_array.v        # Testbench for 8-bit multiplier
├── layout/                # Physical Design layouts (GDSII databases)
│   ├── array16.gds           # GDS layout database for Array Multiplier
│   └── Wallace_Tree_Mult.gds # GDS layout database for Wallace Tree Multiplier
├── docs/                  # Project Documentation, reports, and screenshots
│   ├── Array/             # Array multiplier synthesis reports & waveforms
│   ├── Wallacetree/       # Wallace tree synthesis reports & waveforms
│   ├── genus_commands.png # Genus synthesis command reference flow
│   └── datasheet.txt      # Technical datasheet
└── README.md              # Project overview & documentation
```

---

## 🛠️ Architecture Details

### 1. Structural Array Multiplier
* **File**: [array_multiplier.v](./rtl/array_multiplier.v)
* **Structure**: Structural matrix of $16 \times 16$ partial product generators.
* **Adder Chain**: 32-bit Ripple Carry Adders structurally constructed from 1-bit full adders.
* **Data Path**:
  * **Combinational (`array16`)**: Pure combinational logic.
  * **Pipelined MAC (`mac_array16`)**: Registers inserted to stage operations and latch outputs, optimized for a 10 ns clock domain (100 MHz).

### 2. Pipelined Wallace Tree Multiplier
* **File**: [wallace_multiplier.v](./rtl/wallace_multiplier.v)
* **Structure**: 16 partial products are grouped and reduced using high-speed 7:3 compressors.
* **Pipeline Stages**: 5-stage register pipeline to maximize clock frequency:
  * **Stage 1 (Layer 1)**: $16 \to 8$ signals using 7:3 compressors.
  * **Stage 2 (Layer 2)**: $8 \to 4$ signals using 7:3 compressors.
  * **Stage 3 (Layer 3)**: $4 \to 3$ signals using 7:3 compressors.
  * **Stage 4 (Layer 4)**: $3 \to 2$ signals using 3:2 Carry-Save Adders.
  * **Stage 5 (Final Stage)**: 32-bit addition to compute final output product.
* **Speed**: Designed for high-frequency operations, running at 2 ns clock period (500 MHz).

---

## 🚀 Verification & Simulation

The designs were verified using testbenches that inject random operands and check outputs against a golden behavioral model.

### Running Simulation (e.g. using Icarus Verilog)
To run the simulations and output the VCD waveform files, execute:

```bash
# Compile and run Array Multiplier Simulation
iverilog -o sim_array.vvp rtl/array_multiplier.v tb/tb_array_multiplier.v
vvp sim_array.vvp

# Compile and run Wallace Tree Multiplier Simulation
iverilog -o sim_wallace.vvp rtl/wallace_multiplier.v tb/tb_wallace_multiplier.v
vvp sim_wallace.vvp
```

### Waveform Visualizations

Verification waveforms were analyzed in **SimVision**. 

#### Array Multiplier Simulation Waveform
![Array Multiplier Waveform](./docs/Array/Screenshot%20from%202026-01-25%2007-51-26.png)

#### Wallace Tree Multiplier Simulation Waveform
![Wallace Tree Multiplier Waveform](./docs/Wallacetree/Screenshot%20from%202026-01-24%2007-09-31.png)

---

## ⚡ RTL Synthesis (Cadence Genus)

Synthesis is performed using Cadence Genus targeting standard cells from the `slow` library. The primary commands run in the CLI are shown in the screenshot below.

#### Genus Synthesis Command Reference Flow
![Genus Commands](./docs/genus_commands.png)

### Commands Flow Checklist
1. **Initialize libraries and HDL paths**:
   ```tcl
   set_db init_lib_search_path {../Lib/}
   set_db init_hdl_search_path {../RTL/}
   set_db library {slow.lib}
   ```
2. **Read HDL and Elaborate**:
   ```tcl
   read_hdl array16.v  # or wallace_multiplier.v
   elaborate
   ```
3. **Apply constraints (SDC)**:
   ```tcl
   read_sdc array16.sdc
   ```
4. **Synthesize & Optimize**:
   ```tcl
   syn_generic
   syn_map
   syn_opt
   ```
5. **Generate Reports**:
   ```tcl
   report_timing
   report_power
   report_qor
   ```

#### Genus GUI Module Browser (Array Multiplier Hierarchy)
![Genus GUI Module Hierarchy](./docs/Array/Screenshot%20from%202026-01-25%2008-27-51.png)

#### Genus Schematic View (Pipelined Array Multiplier)
![Pipelined Array Multiplier Schematic](./docs/Array/Screenshot%20from%202026-01-25%2008-26-48.png)

#### Genus Schematic View (Pipelined Wallace Tree Multiplier)
![Pipelined Wallace Tree Multiplier Schematic](./docs/Wallacetree/Screenshot%20from%202026-01-25%2001-48-15.png)

---

## 📊 Synthesis Metrics & Comparison

Below is the comparative synthesis metrics data targeting `slow.lib` under worst-case operating conditions:

| Synthesis Metric | Combinational Array (`array16`) | Pipelined Array MAC (`mac_array16`) | Pipelined Wallace Tree MAC (`MAC_WallaceTree`) |
| :--- | :---: | :---: | :---: |
| **Clock Domain** | `virt_clk` | `clk` | `clk` |
| **Clock Period** | 10.0 ns | 10.0 ns | 2.0 ns |
| **Timing Slack** | N/A | 3.17 ns | 1.13 ns |
| **Critical Path Delay** | N/A | 6.83 ns | 0.87 ns (873 ps) |
| **Total Leaf Cells** | 116 | 126 | 99 |
| **Sequential Cells** | 0 | 34 | 37 |
| **Combinational Cells** | 116 | 92 | 62 |
| **Leakage Power** | N/A | 52.16 nW | 17.95 nW |
| **Internal Power** | N/A | 57.81 µW | 167.90 µW |
| **Switching Power** | N/A | 49.16 µW | 191.28 µW |
| **Total Power** | N/A | 107.03 µW | **359.20 µW** |

### Key Observations
* **Area Efficiency**: The Wallace Tree design requires fewer combinational cells (62 vs 92) and fewer total cells (99 vs 126) compared to the Array MAC design, despite implementing the same $16 \times 16$ multiplication width. This is due to the efficient logic reduction properties of 7:3 compressors.
* **Speed (Frequency)**: Pipelining combined with Wallace reduction compressor trees yields a maximum frequency of **500 MHz** (clock period: 2.0 ns) with timing slack to spare. In comparison, the structural Array MAC operates in the 100 MHz clock domain with a datapath delay of 6.83 ns.
* **Power consumption**: The Wallace Tree MAC dissipates more dynamic power (359.20 µW vs 107.03 µW) primarily because it runs 5x faster. At equivalent frequencies, the Wallace Tree is more power-efficient due to its reduced capacitance (fewer cells and nets).

---

## 🎨 Physical Layout (GDSII)

The post-route layouts are generated and saved as binary GDSII files in the repository:
* **Array Multiplier Layout**: [`array16.gds`](./layout/array16.gds) (Size: 4.54 MB)
* **Wallace Tree Multiplier Layout**: [`Wallace_Tree_Mult.gds`](./layout/Wallace_Tree_Mult.gds) (Size: 4.40 MB)

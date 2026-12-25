# 4-Tap Digital FIR Filter (Parameterized Verilog RTL)

Parameterized Verilog RTL design and behavioral verification of a **4-Tap Direct-Form Low-Pass Finite Impulse Response (FIR) Filter (`fir_filter`)** operating on 8-bit signed fixed-point samples, verified in **Xilinx Vivado**.

---

## 1. Architecture & Filter Specifications

The filter implements a 4-tap direct-form convolution pipeline using a signed shift register (`shift_reg`), symmetric linear-phase coefficients, and a 16-bit signed multiply-accumulate (`acc`) stage scaled to an 8-bit signed output (`acc[15:8]`).

### Difference Equation
$$y[n] = \left\lfloor \frac{b_0 x[n] + b_1 x[n-1] + b_2 x[n-2] + b_3 x[n-3]}{256} \right\rfloor$$

with symmetric low-pass coefficients:
$$b = [1,\; 2,\; 2,\; 1] \quad \left(\sum b_k = 6\right)$$

### Design Parameters (`fir_filter.v`)
| Parameter / Feature | Value / Description |
| :--- | :--- |
| **Module Name** | `fir_filter` |
| **Filter Taps (`N`)** | `4` (parameterized) |
| **Data Width (`DATA_WIDTH`)** | `8`-bit signed (`-128` to `+127`) |
| **Coefficients (`coeff[0:3]`)** | `[1, 2, 2, 1]` (symmetric, linear phase) |
| **Accumulator Width** | `16`-bit signed (`acc[15:0]`) |
| **Output Scaling** | Upper 8 bits (`acc[15:8]`, equivalent to $\div 256$) |
| **Reset Type** | Asynchronous active-high (`posedge reset`) |

---

## 2. Port Description (`fir_filter.v`)

| Port | Direction | Width / Type | Description |
| :--- | :---: | :---: | :--- |
| `clk` | Input | 1-bit | System clock (rising-edge triggered) |
| `reset` | Input | 1-bit | Active-high reset (clears shift register and output) |
| `data_in` | Input | `DATA_WIDTH` (`signed [7:0]`) | 8-bit signed discrete-time input sample |
| `data_out` | Output (`reg`) | `DATA_WIDTH` (`signed [7:0]`) | 8-bit signed scaled filtered output |

---

## 3. Verification & Simulation Results (`tb_fir_filte.v`)

The filter is simulated with a `10 ns` clock period (`100 MHz`, rising edges at `5 ns`, `15 ns`, `25 ns`, ...) over `150 ns`:
1. **Reset Phase (`0 – 20 ns`):** `reset = 1`, `data_in = 0x00` clears all taps and sets `data_out = 0x00`.
2. **Impulse Test (`30 – 40 ns`):** `data_in = 8'd100` (`0x64`) followed by zeros (`0x00`). Peak accumulator value reaches `100 × 2 = 200` (`0x00C8`), so the upper-byte scaled output `acc[15:8]` remains `0x00`.
3. **Step Response (`80 – 150 ns`):** `data_in = 8'd50` (`0x32`) held constant across all four taps. Once the pipeline fills at `125 ns`, the accumulator reaches `50 × (1 + 2 + 2 + 1) = 300` (`0x012C`), producing `data_out = acc[15:8] = 8'h01`.

### Transaction Summary
| Time Window (ns) | `reset` | `data_in` (Hex / Dec) | Accumulator (`acc`) | `data_out` (`acc[15:8]`) | Phase |
| :---: | :---: | :---: | :---: | :---: | :--- |
| 0 – 20 | `1` | `0x00` (0) | `0x0000` (0) | `0x00` | Reset |
| 30 – 40 | `0` | `0x64` (100) | up to `0x00C8` (200) | `0x00` | Impulse input |
| 40 – 80 | `0` | `0x00` (0) | `200 → 100 → 0` | `0x00` | Impulse decay |
| 80 – 125 | `0` | `0x32` (50) | `50 → 150 → 250` | `0x00` | Step pipeline fill |
| 125 – 150 | `0` | `0x32` (50) | `0x012C` (300) | **`0x01`** | Steady-state step output |

### Behavioral Simulation Waveform
![4-Tap FIR Filter Simulation Waveform](simulation.png)

> 📄 **Full Report:** See [`FIR_Filter_Report.pdf`](FIR_Filter_Report.pdf) for the formatted design and simulation report.

---

## 4. Repository Structure

```text
.
├── fir_filter.v           # Parameterized 4-tap signed FIR filter RTL
├── tb_fir_filte.v         # Verilog testbench (impulse & step response)
├── simulation.png         # Vivado behavioral simulation waveform
├── FIR_Filter_Report.pdf  # Detailed design & simulation report
└── README.md              # Project documentation

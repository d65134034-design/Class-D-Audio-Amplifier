# Class-D Audio Amplifier — Design Analysis

## LTspice Simulation Portfolio

**Designer:** Dylan Heinkel  
**Tool:** LTspice XVII / LTspice 24  
**Date:** December 2025

---

## 1. Project Overview

This portfolio presents the LTspice simulation work for a half-bridge Class-D audio amplifier delivering 50W into a 4Ω load with target THD+N below 0.1% at 1W output. The design uses a 384 kHz switching frequency (8× oversampling for 48 kHz audio) and incorporates feedback compensation to maintain stability across load variations.

### Key Specifications

| Parameter | Specification |
|-----------|--------------|
| Output Power | 50 W @ 4 Ω, 30 W @ 8 Ω |
| Frequency Response | 20 Hz – 20 kHz, ±0.5 dB |
| THD+N @ 1W | < 0.1% |
| Efficiency @ Full Power | > 90% |
| Switching Frequency | 384 kHz |
| Supply | ±25 V (power) / ±15 V (analog) |
| Topology | Half-bridge, PWM modulator |

---

## 2. Topology Selection: Half-Bridge vs. Full-Bridge

**Selected:** Half-bridge with bipolar supply

**Rationale:**
- Lower part count (2 MOSFETs vs. 4)
- Simpler gate driver requirements (single high-side bootstrap)
- Adequate for 50W class
- Single-ended output simpler for measurement

**Tradeoffs accepted:**
- Requires bipolar power supply (±25V)
- 2× supply voltage needed vs. full-bridge for same output
- Output coupling capacitor not needed (true DC-coupled)

---

## 3. Switching Frequency Selection

**Selected:** 384 kHz (precisely 8× the 48 kHz audio sample rate)

**Tradeoffs analyzed:**

| Frequency | Pros | Cons |
|-----------|------|------|
| 200 kHz | Lower switching losses | Larger LC filter, higher in-band aliasing risk |
| **384 kHz** | **Good filter size, low audio band aliasing** | **Moderate switching losses** |
| 500 kHz | Smaller filter, lower distortion | Higher gate-drive losses, EMI concerns |
| 1 MHz | Ideal filter response | Significant switching losses, EMI compliance hard |

384 kHz hits the sweet spot for this power level with conventional MOSFETs.

---

## 4. Output LC Filter Design

### 4.1 Component Selection

**Inductor (L):**
- Value: 22 µH (ferrite core, low core losses at 384 kHz)
- Current rating: ≥ 6 A peak (50W / 4Ω = 12.5 W RMS = 5A peak)
- DCR: < 15 mΩ (efficiency)
- Recommended: Würth 7447709220 or Coilcraft XEL6030

**Capacitor (C):**
- Value: 1 µF X7R ceramic
- Voltage rating: ≥ 50 V (transient handling)
- ESR: < 10 mΩ
- 4 × 0.22 µF in parallel for reduced ESR

### 4.2 Filter Response

```
L = 22 µH, C = 1 µF
Fc = 1/(2π√(LC)) = 1/(2π√(22e-6 × 1e-6))
   = 33.9 kHz (target was 30 kHz)

Q-factor varies with load:
  RL = 2 Ω:  Q = 0.34 (overdamped, no peaking)
  RL = 4 Ω:  Q = 0.68 (mild peaking < 1 dB)
  RL = 8 Ω:  Q = 1.36 (2.5 dB peaking)
  RL = 16 Ω: Q = 2.71 (significant peaking, 8 dB)
  RL = ∞:    Q → high (unstable filter, can ring)
```

### 4.3 Light Load Compensation

At light loads (>16 Ω), the filter Q rises and can create instability. Mitigation:

1. **Zobel Network:** RC across speaker (10 Ω + 100 nF) provides defined high-frequency load
2. **Bleed Resistor:** 10 kΩ permanent load to limit Q
3. **Feedback compensation:** Type III network with mid-band pole

This design uses option 1 (Zobel) for simplicity. Validation in `Output_Filter.asc`.

---

## 5. Feedback Loop Design

### 5.1 Loop Topology

The amplifier uses **post-filter feedback** (taken from the LC filter output, not the SW node):

**Advantages:**
- Corrects distortion from output filter
- Captures load-dependent variations
- Better THD performance at all loads

**Disadvantages:**
- Filter pole inside loop (must be compensated)
- Lower bandwidth than pre-filter feedback

### 5.2 Compensation Network

Type II compensation implemented with OPA1611 error amplifier:

```
Compensation Components:
  R_fb_in:    4.7 kΩ  (input impedance)
  R_fb_out:   47 kΩ   (gain setting → 20 dB midband)
  C_fb_comp:  22 pF   (high-frequency pole @ 154 kHz)
  R_fb_sense: 100 kΩ  (output sensing)
  C_fb_filt:  1 nF    (anti-aliasing of switching ripple)
```

### 5.3 Stability Targets

| Metric | Target | Achieved (sim) |
|--------|--------|----------------|
| Unity-Gain Crossover | 30 – 40 kHz | 35.2 kHz |
| Phase Margin | > 60° | 68° |
| Gain Margin | > 10 dB | 14 dB |
| DC Loop Gain | > 60 dB | 74 dB |

See `Feedback_Analysis.asc` for detailed Bode plot generation.

---

## 6. Dead-Time Generation

### 6.1 Critical Requirement

Half-bridge MOSFETs must NEVER conduct simultaneously (shoot-through = destroyed FETs).

Dead-time = brief interval when both gates are OFF during transitions.

### 6.2 Dead-Time Selection

```
MOSFET turn-off time (IRFB5615): 18 ns typical
MOSFET turn-on time:             14 ns typical
Gate driver propagation delay:    8 ns
Margin for variation:            15 ns
                                 ─────
Required dead-time:              ~55 ns
Implementation:                  50 ns

Effect on linearity:
  Crossover distortion (zero-crossing): minor
  Dead-time induced distortion: 0.05% additional THD
  Compensated by feedback loop
```

Implementation uses `DEADTIME` subcircuit with asymmetric delay.

---

## 7. EMI Considerations

### 7.1 Sources of EMI

1. **Switching node ringing** (LC + parasitic L)
2. **Gate drive harmonics**
3. **Common-mode currents** through bootstrap and DC bus

### 7.2 Mitigation in Simulation

- **Snubber network:** 4.7 Ω + 470 pF across SW node
- **Gate resistors:** Separate turn-on/turn-off resistors (not implemented in basic sim, but recommended)
- **PCB layout (separate concern):** Star-point grounding, minimal SW node area

### 7.3 Compliance Targets

- **CISPR 25** Class 5 (automotive) for radiated
- **FCC Part 15** Class B for residential
- Both achievable with proper LC filter + ferrite beads on supply lines

---

## 8. Simulation Files Overview

### 8.1 `ClassD_Amplifier.asc`

Full transient simulation of the complete amplifier with all subcircuits. Captures:
- PWM modulation behavior
- Switching node waveforms
- Output filter response
- Feedback loop operation in time domain

Run time: ~2-3 minutes for 5ms transient on modern hardware.

### 8.2 `Output_Filter.asc`

Frequency-domain analysis of the LC filter with load sweep (2Ω to 16Ω):
- Frequency response (magnitude + phase)
- Group delay
- Q-factor variation
- -3 dB corner frequency

Run time: < 10 seconds (AC analysis).

### 8.3 `Feedback_Analysis.asc`

Open-loop gain analysis using Middlebrook injection technique:
- Bode plot of loop gain
- Phase/gain margin extraction
- Stability across load variations

Critical for verifying control loop stability.

### 8.4 `THD_Sweep.asc`

Behavioral macromodel for fast THD vs. power sweep:
- Total Harmonic Distortion at multiple input levels
- Clipping behavior characterization
- Crossover distortion verification

Faster than full transistor-level sim — completes in seconds.

---

## 9. Simulation Methodology

### 9.1 Convergence Settings

Class-D simulations are challenging due to fast switching transients. Recommended `.options`:

```
.options method=gear            ; Better for switching
.options abstol=1n              ; Tighter tolerance
.options vntol=10u              ; Voltage tolerance
.options reltol=0.001           ; Relative tolerance
.options chgtol=1e-15           ; Charge tolerance
.options plotwinsize=0          ; Don't compress data
.options numdgt=7               ; More precision in plot output
.options gminsteps=20           ; Help with initial convergence
```

### 9.2 Time Step Strategy

```
.tran 0 5m 4m 100n
   │  │  │  │
   │  │  │  └── Max timestep (100ns = 1/4 of switching period)
   │  │  └───── Start saving data at 4ms (after startup transient)
   │  └──────── End at 5ms (1ms of steady-state captured)
   └─────────── Step from 0 (mandatory)
```

The 1ms steady-state window captures 1000 cycles of 1 kHz audio → adequate for Fourier analysis.

---

## 10. Validation Steps

### Recommended physical validation order:

1. **Bench supply test:** Verify rails before connecting load
2. **No-signal test:** Confirm 0V DC at output (offset < 50 mV)
3. **Triangle wave injection:** Verify duty cycle linearity
4. **1 kHz sine, low power:** Listen test + scope check
5. **Frequency sweep:** Verify -3dB points
6. **THD measurement:** Audio Precision or similar
7. **Power sweep:** 1W → clipping
8. **Long-term thermal:** 1W into 4Ω, 1 hour, IR thermometer

---

## 11. References

### LTspice Resources
- Linear Technology / Analog Devices LTspice documentation
- Helmut Sennewald's LTspice tips & tricks compilation
- LTwiki — community resource

### Class-D Audio
- **Karki, J.** (2002). "Class-D Audio Amplifier — A Brief Introduction." TI App Note SLOA118
- **Putzeys, B.** (2005). "Globally Modulated Self-Oscillating Amplifier with Improved Linearity." 117th AES Convention
- **Brown, R.** (2003). "Self Oscillating Class D Audio Amplifier" Master's Thesis, MIT

### Component Datasheets
- Texas Instruments OPA1611 (precision audio op-amp)
- Infineon IRFB5615PbF (power MOSFET)
- Texas Instruments UCC27211A (gate driver)
- Linear Technology / Analog Devices LM319 (comparator)

---

**Dylan Heinkel**  
*Analog & Mixed-Signal Design*

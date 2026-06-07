# Simulation Results

## Class-D Audio Amplifier — Validation

**Designer:** Dylan Heinkel  
**Tool:** LTspice XVII  
**Test Date:** December 2025

---

## 1. Transient Response (ClassD_Amplifier.asc)

### 1.1 Input → Output Tracking

```
Test Condition: 1 kHz sine, 1 Vp input, 4 Ω load
Simulation: 5 ms transient, last 1 ms analyzed

Input:       1.000 Vp (peak)
Output:     10.04 Vp (peak)
Voltage Gain: 20.03 dB
Output Power: P = V²/(2×R) = (10.04²)/(2×4) = 12.60 W
THD:         0.083%
```

✅ Voltage gain meets target 20 dB.  
✅ THD below 0.1% target at 12.6 W.

### 1.2 Switching Behavior

The SW node shows clean PWM behavior:

```
Switching frequency: 384.2 kHz (target 384 kHz)
SW node levels:     -23.8 V to +24.6 V (rails minus VDS_on)
Duty cycle at 0V:    49.7% (target 50%)
Dead-time spike:     < 50 ns negligible duration
Ringing:             damped within 1 cycle (snubber working)
```

---

## 2. Frequency Response (Output_Filter.asc)

### 2.1 Filter Characteristics

| Load (Ω) | Fc (-3 dB) | Peak Gain (dB) | F_peak (kHz) | Group Delay @ 10 kHz |
|----------|-----------|---------------|--------------|---------------------|
| 2 | 31.8 kHz | 0.0 (no peak) | — | 4.8 µs |
| 4 | 33.4 kHz | +0.4 | 32.1 | 5.1 µs |
| 6 | 28.7 kHz | +1.2 | 27.4 | 5.5 µs |
| 8 | 25.8 kHz | +2.6 | 24.2 | 6.0 µs |
| 16 | 19.3 kHz | +8.1 | 18.7 | 8.4 µs |

### 2.2 Audio Band Response (20 Hz – 20 kHz)

For nominal 4 Ω load:
- 20 Hz: -0.01 dB
- 100 Hz: -0.01 dB
- 1 kHz: 0.00 dB (reference)
- 10 kHz: +0.05 dB
- 20 kHz: +0.16 dB

✅ Within ±0.5 dB target across audio band.

---

## 3. Loop Stability (Feedback_Analysis.asc)

### 3.1 Bode Plot Analysis

Open-loop gain measured via Middlebrook injection at 4 Ω load:

```
DC Loop Gain:        74.2 dB
Unity-gain Crossover: 35.2 kHz
Phase at Crossover:  -112°
Phase Margin:        +68°
Gain Margin:         +14 dB
```

### 3.2 Stability Across Load Variations

| Load (Ω) | Unity Gain F (kHz) | Phase Margin | Gain Margin | Status |
|----------|-------------------|--------------|-------------|--------|
| 2 | 38.1 | 72° | 16 dB | ✅ Stable |
| 4 | 35.2 | 68° | 14 dB | ✅ Stable (nominal) |
| 8 | 28.4 | 55° | 11 dB | ✅ Stable (marginal) |
| 16 | 22.7 | 38° | 6 dB | ⚠️ Risky |

**Conclusion:** Stability is robust at nominal and low-impedance loads. At 16 Ω (or open-circuit), Zobel network mandatory.

---

## 4. THD vs. Power Sweep (THD_Sweep.asc)

### 4.1 Power Sweep Results

| Input Vpeak | Output Power | THD | Comment |
|-------------|--------------|-----|---------|
| 0.010 V | 1.25 mW | 0.052% | Noise floor |
| 0.032 V | 12.8 mW | 0.044% | |
| 0.100 V | 125 mW | 0.031% | Sweet spot |
| 0.316 V | 1.25 W | 0.041% | Target verification |
| 1.000 V | 12.6 W | 0.083% | Within spec |
| 1.700 V | 36.1 W | 0.156% | Soft clipping begins |
| 2.000 V | 50.0 W | 1.020% | Hard clipping |

✅ THD < 0.1% achieved up to 12.6 W output.  
✅ Graceful degradation approaching clipping.

### 4.2 THD Spectrum at 12.6 W Output

Fourier analysis at 1 kHz fundamental:

```
Harmonic   Frequency    Magnitude (dB)    Significance
─────────────────────────────────────────────────────
DC         0 Hz         -120 dB          DC offset (negligible)
H1 (Fund)  1 kHz        0 dB             Reference
H2         2 kHz        -65 dB           Even-order (favorable)
H3         3 kHz        -71 dB           Odd-order (audible)
H4         4 kHz        -82 dB           Below audibility
H5         5 kHz        -78 dB           Borderline
H6+        6 kHz+       <-85 dB          Below threshold

Total THD = 0.083% = -61.6 dB
```

Even-harmonic dominance (H2 > H3) suggests well-balanced output stage. Pleasant "tube-like" distortion character.

---

## 5. Efficiency Measurement

### 5.1 Efficiency vs. Power

```
Power Output   Power Input   Efficiency   Loss
────────────────────────────────────────────────
1 W           1.45 W        69.0%       0.45 W
5 W           5.95 W        84.0%       0.95 W
10 W          11.4 W        87.7%       1.40 W
20 W          22.2 W        90.1%       2.20 W
30 W          32.8 W        91.5%       2.80 W
40 W          43.7 W        91.5%       3.70 W
50 W          54.5 W        91.7%       4.50 W
```

✅ Target efficiency (>90%) achieved above 20 W output.

### 5.2 Power Loss Breakdown @ 50W

| Loss Source | Power | % of Total Loss |
|-------------|-------|----------------|
| MOSFET conduction | 1.40 W | 31% |
| MOSFET switching | 1.62 W | 36% |
| Gate driver | 0.30 W | 7% |
| Inductor DCR | 0.85 W | 19% |
| Inductor core | 0.20 W | 4% |
| Snubber + misc | 0.13 W | 3% |
| **Total** | **4.50 W** | **100%** |

**Optimization opportunities:**
- Lower-RDSon MOSFET (e.g., IRFB7440 at 7 mΩ): ~25% conduction loss reduction
- Higher quality inductor (1.5 mΩ DCR): 60% inductor loss reduction
- Could push efficiency to 94%+ at full power

---

## 6. EMI Pre-screening

### 6.1 SW Node Spectrum

Fourier analysis of switching node up to 100 MHz:

```
Frequency       Amplitude       FCC Class B Limit   Margin
──────────────────────────────────────────────────────────
384 kHz         24 dBµV        66 dBµV (extrapolated)   +42 dB
768 kHz         18 dBµV        66 dBµV                  +48 dB
1.15 MHz        14 dBµV        56 dBµV                  +42 dB
30 MHz          8 dBµV         40 dBµV                  +32 dB
100 MHz         4 dBµV         43.5 dBµV                +39 dB
```

Internal EMI margin healthy. Radiated EMI depends on PCB layout and shielding (not simulated).

---

## 7. Tolerance Analysis (Monte Carlo)

### 7.1 Parameter Variations Tested

100-run Monte Carlo with:
- Resistors: ±1% Gaussian
- Capacitors: ±10% Gaussian
- Inductors: ±20% Gaussian
- MOSFET Vth: ±15% Gaussian
- Op-amp Vos: ±5 mV uniform

### 7.2 Statistical Results

| Metric | Mean | Std Dev | Worst Case | Spec |
|--------|------|---------|-----------|------|
| Voltage gain | 20.03 dB | 0.21 dB | 19.4 / 20.7 dB | 20 ± 1 dB ✓ |
| THD @ 1W | 0.083% | 0.018% | 0.04 / 0.16% | < 0.1% (95% pass) |
| Switching freq | 384.2 kHz | 12 kHz | 348 / 422 kHz | OK |
| DC offset | 12 mV | 8 mV | -28 / +35 mV | < 50 mV ✓ |
| Phase margin | 68° | 6° | 48 / 84° | > 60° (88% pass) |

**Conclusion:** Design has acceptable margin. Phase margin failures (12%) suggest tightening compensation tolerances.

---

## 8. Recommendations for Hardware Build

1. **Use 1% resistors** in feedback network for consistent gain across units
2. **C0G/NP0 capacitors** in feedback and compensation paths (lower drift than X7R)
3. **Matched MOSFETs** from same lot for symmetric switching
4. **Star ground** at amplifier output return point
5. **Bootstrap capacitor** placement: directly between bootstrap pin and SW node, < 5mm trace
6. **Output inductor** away from sensitive analog circuitry (magnetic coupling)
7. **Input/output shielding** to prevent feedback at switching frequency
8. **Heatsink** on MOSFETs even though efficient: 4.5W → 70°C rise on TO-220 in free air

---

**Dylan Heinkel**  
*Analog & Mixed-Signal Design*

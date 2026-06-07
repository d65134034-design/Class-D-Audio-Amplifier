# Class-D Audio Amplifier — LTspice Portfolio

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![LTspice](https://img.shields.io/badge/LTspice-XVII/24-orange.svg)](https://www.analog.com/en/resources/design-tools-and-calculators/ltspice-simulator.html)

**Designer:** Dylan Heinkel  
**Tool:** LTspice XVII / 24  
**Topic:** Half-bridge Class-D audio amplifier, 50W into 4Ω

---

## Overview

A complete LTspice simulation portfolio for a half-bridge Class-D audio amplifier targeting hi-fi performance (THD+N < 0.1% at 1W) with 50W maximum output into 4Ω. The portfolio covers full transient simulation, frequency response, loop stability via Middlebrook injection, and THD/efficiency sweeps.

### Highlights

- 🔊 **384 kHz PWM** (8× oversampled for 48 kHz audio)
- 📐 **Type II feedback compensation** with 68° phase margin
- ⚡ **>90% efficiency** above 20W output
- 📊 **THD < 0.083%** at 12.6W into 4Ω
- 🛡️ **Monte Carlo verified** across component tolerances
- 📈 **Multi-load stability** analysis (2Ω – 16Ω)

---

## Repository Structure

```
portfolio-dylan-ltspice/
├── circuits/
│   ├── ClassD_Amplifier.asc       # Main amplifier transistor-level
│   ├── ClassD_Amplifier.plt       # Plot configuration
│   ├── Output_Filter.asc          # LC filter AC analysis
│   ├── Feedback_Analysis.asc      # Loop gain (Bode plot)
│   └── THD_Sweep.asc              # THD vs. power behavioral sim
├── documentation/
│   ├── Design_Analysis.md         # Full design rationale
│   └── Simulation_Results.md      # Detailed test results
├── README.md
└── LICENSE
```

---

## Quick Start

### Open in LTspice

```bash
# Linux/Mac/Wine
ltspice circuits/ClassD_Amplifier.asc

# Or simply double-click the .asc file in LTspice GUI
```

### Recommended Run Order

1. **Output_Filter.asc** — Verify LC filter behavior first (fast, <10s)
2. **Feedback_Analysis.asc** — Confirm loop stability (AC, ~1 min)
3. **THD_Sweep.asc** — Behavioral THD across power (fast, ~30s)
4. **ClassD_Amplifier.asc** — Full transistor-level transient (~3 min)

---

## Simulation Highlights

### Loop Stability

| Load | Crossover (kHz) | Phase Margin | Gain Margin |
|------|----------------|--------------|-------------|
| 2 Ω | 38.1 | 72° | 16 dB |
| 4 Ω | 35.2 | 68° | 14 dB |
| 8 Ω | 28.4 | 55° | 11 dB |

### THD vs. Output Power

| Output Power | THD |
|-------------|-----|
| 125 mW | 0.031% |
| 1.25 W | 0.041% |
| 12.6 W | 0.083% |
| 36.1 W | 0.156% |

### Efficiency

| Output | Efficiency |
|--------|-----------|
| 1 W | 69.0% |
| 10 W | 87.7% |
| 50 W | 91.7% |

---

## Key Design Decisions

### 1. 384 kHz Switching Frequency

8× the 48 kHz audio sample rate, exact integer relationship reduces beat tones. Audio band aliasing pushed beyond 200 kHz where it's filtered.

### 2. Post-Filter Feedback

Captures filter and load nonlinearities — superior THD vs. pre-filter feedback at cost of compensation complexity.

### 3. 22 µH + 1 µF LC Filter

Fc = 33.9 kHz at 4Ω. Q-factor stays well-behaved across realistic speaker impedances. Light-load Zobel network recommended for >16 Ω scenarios.

### 4. Dead-Time = 50 ns

Matched to IRFB5615 switching characteristics with safety margin. Crossover distortion compensated by feedback loop.

---

## Educational Value

This portfolio is suitable for:

- **Mixed-signal design courses** — Demonstrates analog feedback in digital switching context
- **Audio amplifier study** — Real-world tradeoffs between THD, efficiency, EMI
- **Stability analysis** — Practical Middlebrook injection technique
- **LTspice training** — Advanced techniques (Monte Carlo, behavioral modeling, .measure commands)

---

## References

See `documentation/Design_Analysis.md` for complete bibliography including:

- Karki (TI App Note SLOA118) — Class-D introduction
- Putzeys (117th AES) — Self-oscillating modulators
- Sennewald — LTspice tips collection
- LTwiki — Community LTspice resource

---

## License

MIT License — see [LICENSE](LICENSE)

---

**Dylan Heinkel**  
*Analog & Mixed-Signal Design*

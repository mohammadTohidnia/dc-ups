# DC UPS – Component selection rules (all blocks)

Apply to every part in B0 and M1–M10. Order: 1 ratings → 2 stock → 3 practical → 4 cheapest.

## 0. Worst-case conditions to design against

| Net / area | Normal max | Worst case used for ratings |
|---|---|---|
| Adapter side, VIN_P, VBUS (M1, M2, M3 input, M5 output, M6/M7 input) | 24.7 V (24 V +3 %), up to 28.7 V before OVLO trips | **45 V** (TVS clamp). Adapter fault up to ~32 V (adapter OVP 105–135 %) |
| Battery side: B+, PACK+, charger output, balance taps (B0, M3 out, M4, M5 input) | 20.5 V (4.1 V/cell) | **21 V** (4.2 V/cell), plus inductive spikes when protection FETs open → use ≥ 30 V parts, semis ≥ 40 V |
| Outputs 12 V / 9 V / 5 V | set voltage | set voltage + load/cable transients; use ≥ 2× for capacitors |
| 3V3 logic (M7 out, M8, M9, M10) | 3.3 V | 3.6 V; parts ≥ 6.3 V |
| Currents | adapter 4.5 A, battery 4.2 A, outputs 2/2/3 A | use the **current-limit max** of the stage that feeds the part, not the nominal load |
| Ambient | — | **50 °C** inside the enclosure, plus self-heating |

## 1. Electrical ratings with margin, per component type

General rule: rating ≥ worst-case stress with margin; voltage ≥ worst case (≥ 1.25–1.5× for semiconductors and electrolytics, ≥ 2× working for ceramics); continuous current/power at ≤ 75–80 % (resistors and Zeners ≤ 50 %); junctions ≤ 125 °C.

| Type | Voltage | Current / power | Other checks |
|---|---|---|---|
| **MOSFET** | V_DS ≥ 1.3× worst case incl. ringing (45 V → ≥ 60 V; battery side → ≥ 40 V). V_GS(max) ≥ 1.25× gate drive, or clamp the gate (Zener) | P = I_rms² × R_DS(on) at hot T_J (≈ 1.5–1.8× the 25 °C value); T_J ≤ 125 °C with the real RθJA of our copper | **SOA** for any linear operation (hot-swap, inrush, ideal-diode turn-on): margin ≥ 1.3× at hot temperature; R_DS(on) specified at the gate voltage we really apply (logic-level if driven from 3.3 V); body-diode direction correct |
| **Schottky / rectifier diode** | V_RRM ≥ 1.25–1.5× max reverse voltage (45 V net → ≥ 60 V) | I_F(avg) ≤ 75 % of rating; I_FSM ≥ expected surge | Schottky leakage rises strongly with temperature – check at 85–100 °C |
| **TVS** | V_RWM ≥ max normal voltage incl. tolerance (24.7 V → 28 V); V_C (at I_PP) ≤ abs-max of everything behind it | P_PP ≥ expected surge (600 W SMB default; SMC if more) | Bidirectional where reverse polarity is possible; only for short pulses – sustained OV is handled by OVLO/fuse |
| **Zener** | V_Z tolerance gives the needed clamp | P ≤ 50 % of rating; bias current ≥ knee current (≈ 0.25 mA+) | — |
| **Fuse** | Voltage rating ≥ worst-case voltage at that point (≥ 45 V on adapter side; ≥ 21 V on battery side, prefer ≥ 32 V) | I_normal ≤ 75 % of rating after temperature re-rating; inrush I²t ≤ ~20–25 % of melting I²t (slow-blow if inrush) | Breaking capacity ≥ maximum fault current available (adapter ~8 A; battery can deliver hundreds of A → ≥ 100 A rating there) |
| **Resistor** | Working voltage ≥ 1.5× voltage across it (0603 ≈ 75 V, 1206 ≈ 200 V) | P ≤ 50 % of rating at 50 °C (check derating curve above 70 °C) | Tolerance 1 % (0.1 % for charger voltage divider); sense resistors: P at current-limit max ≤ 50 %, TCR ≤ 100 ppm/K, Kelvin layout; pulse rating for inrush/gate resistors |
| **Ceramic capacitor (MLCC)** | Rated V ≥ 2× working DC and ≥ worst-case transient (45 V nets → 100 V; 12 V out → 25 V; 5 V out → 16 V; 3V3 → 10 V) | Ripple current for buck input caps (check self-heating ≤ 20 °C) | X7R/X5R for decoupling, **C0G** for timing, crystals, RF, filters; check **effective capacitance at DC bias** (manufacturer tool) ≥ required value |
| **Electrolytic / polymer capacitor** | Rated V ≥ 1.25–1.5× worst case (45 V net → 63 V; 21 V battery → 35 V) | Ripple current at f_sw ≤ rating at the real temperature | Life at real temperature (rating doubles per 10 °C below max) ≥ 5 years 24/7 ≈ 45 000 h; ESR/impedance suits the job (damping needs ESR, output filters need low ESR) |
| **Power inductor (buck)** | — | I_sat ≥ 1.2× peak current at the IC's current-limit max; I_rms (thermal) ≥ 1.25× DC load | Shielded; DCR loss acceptable; value per IC datasheet |
| **CM choke / ferrite bead** | Rated V ≥ 1.25× worst case (45 V → ≥ 63 V, prefer 80–100 V) | Rated current ≥ 1.25× DC current | Impedance in the band we need (≈ 150 kHz–30 MHz for conducted EMI); bead impedance drops with DC bias – check the curve at our current |
| **Regulator / controller IC** | Abs-max ≥ worst-case transient (45 V nets → 60 V class); recommended range covers normal max (28.7 V) | Output current ≤ 80 % of rated; T_J ≤ 125 °C at 50 °C ambient with real RθJA | UVLO/OVLO thresholds and tolerances verified; pins tied to battery or bus rated for those voltages; logic I/O compatible with 3.3 V |
| **MCU / digital / sensor IC** | Supply and every I/O within abs-max incl. 3.6 V worst case; inputs from higher-voltage nets go through dividers/clamps | I/O source/sink ≤ 50 % of max per pin and per port | Monitor ICs: common-mode range ≥ bus worst case (INA226/INA3221 up to 36 V – OK on 28.7 V VBUS only if transients are clamped; check) |
| **Connector / jack / terminal** | Voltage rating ≥ working voltage; insulation/withstand OK | Current per contact ≤ 75 % of rating (temperature rise) | Keyed/polarised; rated for hot-plug where users plug it; mating-cycle rating for frequently used ports |
| **Battery cell / holder** | Cell max 4.2 V; holder voltage fine | Continuous discharge ≥ 1.5× worst-case current (4.2 A → ≥ 6.3 A; 35E = 8 A ✓); holder contact ≥ 1.25× (≥ 5.3 A) | Contact resistance loss checked; cells from one genuine batch |
| **Crystal** | — | Drive level ≤ max | Load capacitance and ESR per CC2640R2F requirements; frequency tolerance + stability within the BLE budget |
| **LED** | Reverse voltage not exceeded | I_F ≤ 50 % of max (we use ~2 mA) | Colour/brightness at low current |
| **Switch / button** | Rated V ≥ signal voltage | Rated current ≥ 2× | Life cycles; no power switching through it |

## 2. Availability
In stock at Mouser IT or DigiKey IT at selection time (note quantity and date). Avoid "end of life" / "NRND". Prefer parts with a same-footprint alternative in stock.

## 3. Practical
Package we can solder and lay out (prefer leaded packages: SOT-23, SOD-123, SMA/SMB, DPAK, D2PAK, 0603+; avoid leadless power packages unless needed); known manufacturer; datasheet, footprint/3D model and – for simulated parts – a PSpice model available.

## 4. Price
Among candidates passing 1–3, choose the lowest qty-1 price at Mouser IT / DigiKey IT. Record the price, stock and date in the BOM notes.

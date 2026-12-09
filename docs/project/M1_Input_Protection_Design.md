# M1 – Input protection: circuit description

Block M1 of the DC UPS main board (owner: Person A). Schematic: `hardware/main-board/DC-UPS.DSN`, folder `M1_INPUT`, page `M1_INPUT_PROTECTION`.
Part numbers: `bom/DC_UPS_BOM_v4.xlsx` (block M1). LM5069 values: `docs/calculations/LM5069_Design_Calculator_DC_UPS_M1_v2.xlsx`.
References below are the **schematic** references (the BOM references will be aligned to them after annotation).

## 1. Purpose

M1 is the only entry point of power into the board. It takes the 24 V from the Mean Well GST120A24-P1M adapter and delivers a protected, current-limited rail **VIN_P** to the adapter ideal diode (M2) and to the battery charger (M3). It must:

- survive a reversed adapter, surges and wrong adapters (up to the TVS clamp, ≈ 45 V);
- disconnect the adapter outside the 18–28 V window, so the charger (33 V absolute maximum) is never exposed to overvoltage – the battery takes over through M5;
- limit inrush current when the adapter is plugged into a board whose capacitors are empty;
- limit the current in a short circuit and retry automatically;
- reduce noise conducted back to the adapter cable (EMI);
- tell the MCU whether a good adapter is present (**ADAPTER_OK**);
- carry the charger's input-current sense resistor, which must see the total adapter current.

## 2. Interfaces

| Port / net | Direction | Connects to | Notes |
|---|---|---|---|
| J1 (barrel jack) | input | adapter | 24 V, up to 4.5 A |
| **VIN_P** | output (power) | M2 (ideal diode input), M3 (charger supply) | 18–28.7 V, ≤ 5 A |
| **VIN_HS** | output (sense) | M3 charger current-sense input (ACP) | node between Q2 and R9; R9 = charger input-current sense, ACN = VIN_P |
| **ADAPTER_OK** | output (logic) | M9 (MCU GPIO) | 3.3 V logic, high = adapter present and in range |
| 3V3 | supply (global) | from M7 | PGD pull-up only |
| GND | ground (global) | board ground | after the common-mode choke |
| GND_IN | local | jack return, TVS, Q1 gate resistor | connects to GND only through the second winding of FL1 |

## 3. Signal chain

```
J1 → F1 → D1 (TVS) → Q1 (reverse polarity) → FL1 (CM choke) → C1/C2/C3 → R6 + Q2 (hot-swap, U1 LM5069) → D3, C5 → R9 (R_AC) → VIN_P
      VIN_CLAMPED      VIN_PROT                 VIN_FILT                      VIN_HS                                         VIN_P
```

## 4. Sections

### 4.1 Input connector – J1 (Same Sky PJ-063BH)
2.5 × 5.5 mm barrel jack (2.5 mm centre pin, 8 A, right-angle, shielded). Mates the adapter's 2.5 × 5.5 mm plug; a 2.1 mm plug (common 12/19 V adapters) does not fit, which avoids plugging a wrong adapter by mistake. Centre pin = +24 V, sleeve and shield = GND_IN. 8 A rating gives > 25 % margin at 4.5 A.

### 4.2 Input fuse – F1 (Bel Fuse 0680L7000-05)
7 A time-lag fuse, 125 VDC, 2410 size. Last-resort protection that the electronic limit cannot give: a shorted TVS or Q1, or a wrong, very strong supply. Time-lag so the inrush into the input capacitors does not blow it. Normal current 4.5 A = 64 % of rating.

### 4.3 Surge clamp – D1 (Würth 824521281, SMBJ28CA type)
Bidirectional TVS, 28 V stand-off, 45.4 V clamp at 13.3 A, 600 W. Clamps short spikes (cable inductance at hot-plug or at hot-swap turn-off, ESD) to ≤ 45 V, which sets the 60 V+ rating of all parts behind it. Bidirectional so that a reversed adapter (−24 V) does not forward-bias it and short the adapter; Q1 handles the reverse polarity. Sustained overvoltage is not the TVS's job (U1 OVLO and F1).

### 4.4 Reverse-polarity protection – Q1, D2, R1
- **Q1** (Vishay SQD50P06-15L, P-channel, −60 V, 15.5 mΩ, DPAK) in the positive line: **drain to the jack side (VIN_CLAMPED), source to the circuit (VIN_PROT)**.
- With a correct adapter, the body diode conducts first, the source rises to ≈ 24 V, the gate is held low by R1, so V_GS ≈ −12 V and Q1 turns fully on (≈ 0.3–0.5 W loss at 4.5 A instead of ≈ 2 W for a Schottky).
- With a reversed adapter, the body diode is reverse-biased and V_GS ≈ 0: Q1 stays off, nothing flows.
- **D2** (MMSZ5242BT1G, 12 V Zener, cathode to source, anode to gate) limits |V_GS| to 12 V; without it V_GS would be −24 V (−45 V in a surge) and exceed the ±20 V gate rating.
- **R1** (47 kΩ, gate to GND_IN) biases the Zener (≈ 0.26 mA at 24 V, 0.7 mA at 45 V).

### 4.5 EMI filter – FL1 (Murata PLT10HH9016R0PNL)
Common-mode choke, 6 A, 900 Ω at 10 MHz, 100 VDC. One winding is in the +24 V line, the other in the return line: the load current flows in opposite directions, so it does not saturate the core, while common-mode noise from the converters sees a high impedance and is kept off the adapter cable. **The return winding must be in series with the ground path** (GND_IN ↔ GND); a winding shorted to GND on both ends does nothing.

### 4.6 Input capacitors – C1, C2, C3 (+ 100 nF at U1 VIN)
- **C2, C3** (1 µF, 100 V, X7R, 1206): local bypass at the hot-swap FET, as recommended by the LM5069 datasheet. 100 V rating because X7R loses much of its capacitance at high DC bias and the clamp level is 45 V.
- **C1** (47 µF, 63 V electrolytic, ESR ≈ 0.65 Ω): damping. The adapter cable inductance and the ceramic capacitors form a resonant circuit; at hot-plug the voltage could ring to almost 2 × 24 V. The ESR of C1 damps this ringing (ESR ≈ √(L/C) of the cable–ceramic circuit).
- **100 nF / 100 V** at the U1 VIN pin, connected at the R6 input pad: local decoupling of the controller.

### 4.7 Hot-swap controller – U1 (TI LM5069MM-2), Q2, R6
U1 drives the N-channel MOSFET **Q2** (Nexperia PSMN7R6-100BSEJ, 100 V, 7.6 mΩ, D2PAK) in series with the sense resistor **R6** (8 mΩ). GATE is charged ≈ 12 V above OUT, so OUT must be connected to the Q2 source.

| Function | Parts | Value (typ.) |
|---|---|---|
| Current limit (VIN–SENSE = 48.5/55/61.5 mV) | R6 = 8 mΩ | 6.06 / 6.88 / 7.69 A |
| Circuit breaker (≈ 2 × limit, fast gate pull-down) | R6 | ≈ 10–16 A |
| Power limit in Q2 during start-up / limiting | R7 = 20.0 kΩ (PWR) | 20 W |
| Fault timer / insertion delay / retry | C4 = 470 nF (TIMER) | 22 ms / 342 ms / 4.4 s |
| UVLO (enable / disable) | R2 = 95.3 kΩ, R3 = 15.4 kΩ | 20.0 V / 18.0 V |
| OVLO (disable / re-enable) | R4 = 47.5 kΩ, R5 = 4.64 kΩ | 28.1 V / 27.1 V |
| Power good | PGD (open drain) + R8 = 10 kΩ to 3V3 | high when Q2 V_DS < 1.25 V |

- **Start-up:** after the insertion delay, Q2 turns on slowly; current and power limits keep Q2 inside its safe operating area while the downstream capacitors charge (≈ 12.5 ms with 680 µF). SOA margin 15.7× at start-up, 11.7× for a hot short (TI recommends ≥ 1.3×). Q2 loss at full load ≈ 0.35 W, T_J ≈ 64 °C.
- **Faults:** if the limit lasts longer than the fault time, Q2 is switched off; the -2 version retries automatically (≈ 0.5 % duty cycle) – suitable for an unattended UPS.
- **UVLO/OVLO window:** outside 18–28 V the adapter is disconnected and the battery keeps the bus alive through M5. OVLO max (28.7 V) stays below the charger's 33 V absolute maximum.
- **Design rule for M6:** the output bucks must be enabled only after the hot-swap start-up is complete (EN default off + MCU delay, or gated by ADAPTER_OK / VBUS), otherwise Q2 cannot start the full load from 0 V.
- Values come from TI's LM5069 design calculator (`docs/calculations/LM5069_Design_Calculator_DC_UPS_M1_v2.xlsx`).

### 4.8 Output clamp and decoupling – D3, C5
- **D3** (B360A-13-F, 60 V 3 A Schottky, cathode to VIN_HS, anode to GND): when Q2 turns off fast (circuit breaker), the inductance of the downstream wiring would drive VIN_HS below ground; D3 clamps it and protects the U1 OUT pin.
- **C5** (1 µF, 100 V, X7R): local decoupling of VIN_HS. The bulk capacitance is downstream (VBUS hold-up capacitors in M2/M5).

### 4.9 Charger input-current sense – R9 (Bourns CRA2512-FZ-R010ELF)
10 mΩ, 1 %, 3 W, 2512. Placed after the hot-swap and **before VIN_P splits** to M2 and M3, so it carries the total adapter current. The charger (M3) measures the voltage across it (ACP = VIN_HS, ACN = VIN_P) and reduces the charging current when the total input current reaches ≈ 4.5 A, so the outputs always have priority and the 5 A adapter is never overloaded. Value set by the charger design (Person B). Loss ≈ 0.2 W at 4.5 A.

### 4.10 ADAPTER_OK – U1 PGD, R8
PGD is open drain; R8 (10 kΩ) pulls it up to the 3V3 rail (from M7, same supply as the MCU), so the signal has the MCU's logic level. **Known limitation:** 3V3 stays on during an outage (battery), but U1 is unpowered without the adapter; per the datasheet PGD is high until VIN rises above ≈ 5 V, so ADAPTER_OK would read "present" during a power cut. **Decision (option A, firmware):** the MCU treats the adapter as present only when ADAPTER_OK is high **and** VIN_P, measured by M8, is above ≈ 18 V. A falling edge on ADAPTER_OK (U1 pulls PGD low when UVLO trips) is used as the outage interrupt; on a rising edge the firmware checks VIN_P before trusting it. No extra hardware in M1; M8 needs a VIN_P divider into an ADC input (0–30 V range).

## 5. Net names

| Net | Between |
|---|---|
| VIN_RAW | J1 centre pin – F1 |
| VIN_CLAMPED | F1 – D1 – Q1 drain |
| VIN_PROT | Q1 source – FL1 input |
| VIN_FILT | FL1 output – C1/C2/C3 – R2/R4 – R6 input – U1 VIN |
| HS_SENSE | R6 output – Q2 drain – U1 SENSE |
| HS_GATE | U1 GATE – Q2 gate |
| VIN_HS | Q2 source – U1 OUT – D3 – C5 – R9 input |
| VIN_P | R9 output (port) |
| UVLO, OVLO, PWR, TIMER | U1 pins to their resistors/capacitor |
| ADAPTER_OK | U1 PGD – R8 (port) |
| GND_IN | J1 sleeve/shield – D1 – R1 – FL1 return winding (input side) |

## 6. Layout notes
- Wide copper (≥ 2 mm on 1 oz, or polygons) for the 4.5 A path J1 → R9; vias in parallel where the path changes layer.
- D1 and F1 next to J1; C2/C3 close to R6/Q2; the 100 nF at the U1 VIN pin.
- **Kelvin sense**: U1 VIN and SENSE tracks start directly on the R6 pads, not on the power copper; the same for the charger sense lines across R9.
- Q1 and Q2 tabs on copper areas (heat spreading), thermal vias to the bottom layer.
- D3 close to Q2 source / U1 OUT.
- GND_IN and GND joined only through FL1.

## 7. Open items
- ADAPTER_OK during an outage: option A chosen (section 4.10) – Person C to add the VIN_P measurement in M8 and the firmware check in M9.
- Confirm R9 value and the charger sense connection with Person B (charger IC choice).
- Verify the PSpice start-up / hot-plug behaviour (hardware/simulation/M1_input_protection).

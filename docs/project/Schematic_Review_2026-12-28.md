# DC UPS – Full schematic review (main board)

*28 Dec 2026. Checked from the Allegro netlist (`hardware/main-board/allegro/pstxnet.dat`, `pstxprt.dat`, `pstchip.dat`, made 13:45), the PDF of all 13 pages (`dc-ups.pdf`) and `bom/DC_UPS_BOM_v6.xlsx`. Every pin of every part was checked against its net. Values were checked against the datasheets and our calcs.*

**What the netlist says overall:** 251 parts, 139 nets. Every part has a footprint, and every footprint exists in `hardware/libraries/footprints`. There are no duplicate references.

Severity:
- 🔴 **must fix before PCB**: the board would not work, or would be damaged
- 🟠 **should fix**: works, but wrong or risky
- 🟡 **cleanup**: names, properties, notes

Owner: **A** = Person A (M1, M2, M5, M6, M7), **B** = Person B (B0, M3, M4), **C** = Person C (M8, M9, M10), **TOP** = whoever finishes the TOP sheet.

---

## 1. Summary – what must be fixed

| # | Sev. | Owner | Where | Problem | Fix |
|---|---|---|---|---|---|
| 1 | 🔴 | C | M9 U13 | **The CC2640R2F has no ground.** The symbol has no pin 49 (exposed pad). The netlist marks pad 49 as `NC_PINS='(49)'`. On the RGZ package the exposed pad is the **only** GND connection of the chip. | Edit the part: add pin 49 "EGP" (type Power) and connect it to GND. Re-netlist and check that U13.49 is on GND. |
| 2 | 🔴 | A | TOP near M8 | **ISNS_9_P and ISNS_9_N are the same net** (16 pins on "ISNS_9_N"). The 9 V shunt R36 has both ends on one net, and INA3221 channel 2 has IN+2 = IN−2, so it reads 0 A. | Separate the two wires on TOP (the stubs overlap). |
| 3 | 🔴 | B + C | M4 R27 / M8 R71 | **The battery shunt is drawn twice:** R27 (5 mΩ, M4) and R71 (5 mΩ, M8), both between B_P (N01493) and PACK_P (N01468). In parallel that's 2.5 mΩ, so the INA228 reads half the current. | Delete R71 from M8 and keep its ISNS_BAT_P/N ports. Keep R27 in M4, because it sits in the power path. |
| 4 | 🔴 | C | M9 J7 | **The debug header is wired wrong** (ARM 10-pin standard: 1 VTref, 2 TMS, 3 GND, 4 TCK, 5 GND, 6 TDO, 7 key, 8 TDI, 9 GND, 10 nRESET):<br>• pin 2 = TCKC and pin 4 = TMSC, so **TMS and TCK are swapped**<br>• pins 5 and 9 are not GND<br>• pin 10 is not on RESET_N<br><br>The XDS110 won't connect. | J7.2 → JTAG_TMSC (U13.24), J7.4 → JTAG_TCKC (U13.25), J7.5 and J7.9 → GND, J7.10 → RESET_N (U13.35). Pins 6, 7, 8 stay NC. |
| 5 | 🔴 | C | M9 / TOP | **No antenna.** C91.1 is a one-pin net, and the M9 ANTENNA port goes nowhere on TOP. | Add an antenna part in M9: a 1-pin PCB inverted-F antenna footprint like the LaunchPad's, or a 2.4 GHz chip antenna. Connect it to C91.1. Remove the ANTENNA port from the block. |
| 6 | 🔴 | A | M6a/b/c | **No output connectors.** The ISNS_12_N / ISNS_9_N / ISNS_5_N nets end at the TVS and the test pad, so the outputs reach no load. In the BOM, J5–J7 are still TBD. | Choose and draw the 3 output connectors (load side, after the TVS). |
| 7 | 🔴 | TOP | TOP / M10 | **TP2 "VBUS" is connected to nothing** (a one-pin net named VBUS). The real VBUS net is called N01301 because the VBUS wire on TOP has no net alias. | Put net alias **VBUS** on the M2/M5 → M6/M7 wire on TOP. |
| 8 | 🟠 | all | whole design | **All 49 pins with a no-connect "X" are listed on one net called `NC`.** That includes the buck RT/SS_TRK pins, BQ77915 CCFG/LPWR/CBO, BQ24610 BATDRV, the INA3221 PV/TC, the MCU spare DIO_11–19 and J7.5–10. I'm not sure whether PCB Editor treats "NC" as "no net" or as a real net. | When you first import into PCB Editor, select net **NC**. If ratsnest lines join these pins, it's a real short: fix it before routing. Each of these pins should be left unconnected anyway (all were checked against datasheets, see below). |
| 9 | 🟠 | TOP | TOP | Important power nets have no names: **VBUS = N01301, PACK_P = N01468, B_P = N01493**. That makes PCB rules (trace width, net classes) hard to set. | Add net aliases on TOP: VBUS, PACK_P, B_P (the B_P wire is on M4). |
| 10 | 🟠 | C | M8 C95–C97 | The 100 nF VS decoupling caps use the 1 µF **1206** part and footprint (C3216X7R2A105K160AA). The BOM says 0603 (GRM188R71C104KA01D). | Swap them to the 0603 part. |
| 11 | 🟡 | A | M7 U9.3 | Netlist warning ORCAP-36038: pin 3 has a no-connect X **and** a wire to SW. | Delete the X marker (the wire to SW is intended). |
| 12 | 🟡 | all | many parts | Part names (MPN) in the schematic don't match the value. The footprints are right; it only matters if a BOM is exported from Capture. List in §4. | Fix before the final BOM export. |
| 13 | 🟡 | A | BOM v6 | BOM references no longer match the schematic (the re-annotation renumbered M1–M8). M9/M10 still match. | Re-sync the BOM after the final annotate (on our list). |

---

## 2. Block by block

### M1 – Input protection (A) ✅
J1 → F1 7 A fuse → D2 SMBJ28CA TVS → Q1 P-FET reverse protection (D1 zener clamp, R1 47 k) → FL1 common-mode choke (GND_IN → GND through its second winding) → U1 LM5069-2 hot-swap:
- R2 8 mΩ sense → 55 mV / 8 mΩ ≈ 6.9 A limit (adapter: 5 A)
- Q2 D2PAK FET
- UVLO divider R4/R7, OVLO divider R5/R8
- TIMER C6, PWR R9
- D3 output Schottky to GND, C5

Then R3 10 mΩ (VIN_HS → VIN_P) is the shared input-current shunt for the INA238 and the charger ACP/ACN. PGD → ADAPTER_OK with R6 10 k to 3V3. All correct.
- 🟡 Q2: the part name is IRF1018ESTRLPBF (60 V) but the value says PSMN7R6-100BSEJ (100 V). Make the part = PSMN7R6-100BSEJ.

### M2 / M5 – Ideal diodes (A) ✅
- U2 (VIN_P → VBUS) and U5 (PACK_P → VBUS): EN tied to ANODE, VCAP cap to ANODE (C9 / C29), FET source on the anode side, drain on VBUS.
- Total VBUS capacitance ≈ 2 × 220 µF + ~34 µF ceramics ≈ 475 µF, under our 680 µF limit.
- 🟡 C7–C9 and C25, C26, C29 show "100 nF / 100 V" but use the part GRM188R71E474KA12D (470 nF, 25 V). Change them to GRM188R72A104KA35D.

### M3 – Charger BQ24610 (B) ✅ (complete now)
Checked against the datasheet:
- ACP/ACN across R3, with C106 differential filter and C109. Back-to-back P-FETs Q7/Q8 on ACDRV, with R73 1 k and R72 100 k gate-source.
- VCC through R74 10 Ω from the common source + C102.
- Q9/Q10 on HIDRV/LODRV; bootstrap D14 + C112; REGN C111.
- R75 10 mΩ charge sense + C107/C108.
- VFB 876 k / 100 k → **20.5 V** (4.1 V/cell).
- ISET1 → **1.5 A**, ISET2 → **0.2 A** precharge, ACSET → **4.5 A** input limit (under the 5 A adapter).
- TS 9.31 k / 430 k: exactly the TI example for a 103AT NTC, 0–45 °C.
- TTC 56 nF → ~5 h timer.
- STAT1/STAT2/PG pull-ups R82–R84 to 3V3.
- CE has an internal 1 MΩ pull-down, so the charger stays off until the MCU drives CHG_EN high.
- BATDRV floating: allowed by the datasheet when there is no power-path FET.

Issues:
- 🟡 Many part names don't match their values (R72–R89 use "RESISTOR" or the 47 k part, R76 uses the 100 k TNPW part, C105 22 pF and C110 56 nF use the 100 nF part).
- 🟡 NTC_CHG also goes to MCU DIO_27 (ADC). Fine, but when there is no adapter, VREF is 0 V, so firmware must ignore that reading then.

### M4 – Battery protection BQ7791500 (B) ✅ (earlier questions resolved)
Checked against the datasheet:
- **SRP on the cell side** (R12 from B_MINUS), **SRN on the pack side** (R17 from SNS_N): correct polarity.
- CCFG, LPWR and CBO floating → 5S, single device.
- CBI → VSS (balancing on); CTRC/CTRD → VSS (FET drivers on).
- PRES pulled up (normal mode); OCDP 604 k; LD 453 k to PACK− (GND).
- Low-side path: B_MINUS → R29 10 mΩ → Q4 (DSG) → Q5 (CHG) → GND. Gate resistors and 1 M gate-source resistors referenced to each FET's own source.
- J3: RT2 (pins 1–2) on B_MINUS for the protector, RT1 (pins 3–4) on GND for the charger. Correct.

Issues:
- 🔴 R27 + R71 duplicate shunt (item 3).
- 🟡 Stale note "Kelvin: connect directly to the R31 pads": the sense resistor is **R29** now.

### M6a/b/c – Output bucks (A) ✅ except items 2 and 6
- FB dividers 100 k / 9.09 k / 12.7 k / 24.9 k → 12 / 9 / 5 V.
- C_FF 47 pF; CBOOT 470 nF; VCC 2.2 µF; BIAS on the output + 1 µF.
- EN 100 k pull-down; PG 100 k to 3V3; SYNC/MODE → GND (auto mode).
- RT and SS_TRK open (500 kHz, internal soft start).
- Shunt, then TVS on the load side.

Issues:
- 🟡 Part names: the 22 µF caps use 12101C475K4T2A (4.7 µF/100 V); C33/C46/C54 47 nF use 06035A160JAT2A (16 pF); R44 24.9 k uses the 9.09 k part; D5 value text says SMBJ10A (the part is SMAJ10A); U8 is LM76003RNPR in the schematic, RNPT in the BOM.
- 🟡 Remove the stale note "Shunt resistor for INA3221 sensor in M8".

### M7 – 3.3 V (A) ✅
VIN/EN on VBUS, PG to GND, BST 100 nF, VCC 1 µF, FB 100 k / 43.2 k + 22 pF, L4 10 µH, 2 × 22 µF. 3V3 has exactly one source (L4). Only item 11 is open.

### M8 – Sensing (C) ✅ except items 3 and 10
- I²C pull-ups are now **2.2 k** ✅. WARNING and CRITICAL both go to INA_ALERT ✅.
- Addresses: 0x40 / 0x44 / 0x45 ✅.
- INA238 VBUS = VIN_P ✅; INA228 VBUS = PACK_P ✅.
- 🟡 R47–R49 use the 47 k part name.

### M9 – MCU (C) ❌ items 1, 4, 5
OK:
- VDDS/VDDS2/VDDS3/VDDS_DCDC after FL2 + 4 × 100 nF + 10 µF.
- DC/DC: L7 10 µH → VDDR/VDDR_RF with 10 µF + 2 × 100 nF.
- DCOUPL 1 µF; RESET_N 100 k + 100 nF.
- Y1 24 MHz on X24M_P/N (internal load caps); Y2 32.768 kHz + 2 × 15 pF.
- The RF balun/filter parts match the BOM.

Still to check: compare the RF chain topology with the TI LAUNCHXL-CC2640R2 schematic, which I couldn't check here. RF is decided mostly by layout, so copy the reference layout as well.

### M10 – UI (C) ✅ except item 7
- LEDs with series resistors (≈2 mA), button with pull-up and 1 ms RC.
- Board NTC divider on DIO_23 (ADC).
- TP1–TP10: VIN_P, ~~VBUS~~ (item 7), PACK_P, OUT_12/9/5, 3V3, GND, B_MINUS, SPARE (open, OK).

### TOP
All block interfaces connect correctly, except:
- ISNS_9_P/N short (item 2)
- VBUS to M10 (item 7)
- M9 ANTENNA port open (item 5)
- missing net aliases (item 9)

---

## 3. M9 GPIO map (from the netlist – for the firmware)

| DIO | Pin | Signal | Dir | Notes |
|---|---|---|---|---|
| 0 | 5 | LED_ADAPTER | out | green D9 |
| 1 | 6 | LED_ON_BATT | out | yellow D10 |
| 2 | 7 | LED_CHARGING | out | blue D11 |
| 3 | 8 | LED_FAULT | out | red D12 |
| 4 | 9 | LED_LEVEL | out | green D13 |
| 5 | 10 | CHG_EN | out | BQ24610 CE (internal 1 M pull-down) |
| 6 | 11 | EN_12V | out | 100 k pull-down in M6a |
| 7 | 12 | EN_9V | out | 100 k pull-down in M6b |
| 8 | 14 | EN_5V | out | 100 k pull-down in M6c |
| 9 | 15 | I2C_SCL | out | 2.2 k pull-up |
| 10 | 16 | I2C_SDA | bidir | 2.2 k pull-up |
| 11–19 | 17–21, 26–29 | spare | – | unconnected (DIO_16/17 = JTAG TDO/TDI) |
| 20 | 30 | PG_12V | in | 100 k pull-up |
| 21 | 31 | PG_9V | in | 100 k pull-up |
| 22 | 32 | PG_5V | in | 100 k pull-up |
| 23 | 36 | NTC_BOARD | ADC | board NTC (RT3) |
| 24 | 37 | BTN_USER | in, IRQ | active low |
| 25 | 38 | INA_ALERT | in, IRQ | wired-OR of the 3 INAs |
| 26 | 39 | ADAPTER_OK | in, IRQ | falling edge = outage; check VIN_P > 18 V |
| 27 | 40 | NTC_CHG | ADC | battery NTC RT1 (valid only with adapter) |
| 28 | 41 | CHG_PG | in | active low |
| 29 | 42 | CHG_STAT1 | in | |
| 30 | 43 | CHG_STAT2 | in | |

22 signals, 9 spare pins. Suggestion: put 2 spare DIOs (e.g. DIO_11/12) on test pads as a UART TX/RX for debug logs.

---

## 4. Part-property mismatches (🟡, before a Capture BOM export)

| Owner | Refs | Shown value | Part (MPN) actually in the schematic |
|---|---|---|---|
| A | C7, C8, C9, C25, C26, C29 | 100 nF / 100 V | GRM188R71E474KA12D (470 nF 25 V) |
| A | C30–C32, C34, C41–C43, C48, C49, C56–C59, C61, C62, C70, C71 | 22 µF / 25 V | 12101C475K4T2A (4.7 µF 100 V) |
| A | C36, C37, C45, C47, C53, C55, C66 | 4.7 µF / 100 V | 12101C475K4T2A: OK, but the BOM uses GRM32ER72A475KA35L |
| A | C33, C46, C54 | 47 nF / 100 V | 06035A160JAT2A (16 pF) |
| A | R44 | 24.9 k | RC0603FR-079K09L (9.09 k) |
| A | D5 | "SMBJ10A" | SMAJ10A (fix the value text) |
| A | Q2 | PSMN7R6-100BSEJ | IRF1018ESTRLPBF |
| B | R72–R89, R11–R29 | various | "RESISTOR" / RC0603FR-0747KL (47 k) |
| B | R76 | 876 k | TNPW0805100KBEEA (100 k) |
| B | R74 | 10 Ω | RC0603FR-0747KL |
| B | C105, C110 | 22 pF, 56 nF | GRM188R72A104KA35D (100 nF) |
| C | R47, R48, R49 | 10 k, 2.2 k, 2.2 k | RC0603FR-0747KL (47 k) |
| C | C95–C97 | 100 nF | C3216X7R2A105K160AA (1 µF, 1206 footprint) |
| C | R71 | 5 mΩ | WSL25128L000FEA18 (8 mΩ), and it must be deleted anyway |

Also: 0603 resistors use four different footprints (RC0603N_YAG, RES_RC0603_YAG, RESC1607X60N, RESC1608X55N). They all work, but one footprint per size is cleaner for assembly.

---

## 5. What I could not check here
- **Battery board** (B0): it's a separate project and isn't in this netlist.
- **RF chain vs LaunchPad:** needs TI's reference schematic and layout side by side.
- **MOSFET footprint pad numbers** (the drain tab on DPAK/SON packages): watch for "pin missing" or unconnected-pad warnings at the first PCB import.
- **Your open DRC items** (Synchronize Up, PG ports Passive, final Annotate + full DRC): still pending.

---

## 6. How the blocks work (for the blocks Person A didn't draw)

### M3 – Charger (BQ24610)
A **switching (buck) charger** that turns the 24 V adapter into a controlled current and voltage for the 5S Li-ion pack: constant current 1.5 A, then constant voltage 20.5 V.

| Part | What it does |
|---|---|
| U14 BQ24610 | Charger controller: 600 kHz synchronous buck, CC/CV, precharge, termination, safety timer, temperature window |
| Q7, Q8 (P-FETs, back to back) + R72, R73 | **ACFET/RBFET.** They connect the adapter (VIN_P) to the charger input (CHG_VIN) only when the adapter is valid. Back to back so that no current can flow either way when off: the battery can't leak back into the adapter. |
| R74 10 Ω + C102 | Filtered supply for the IC (VCC) |
| C99, C100, C101 | Charger input caps |
| Q9 (high side), Q10 (low side) | Buck switches driven by HIDRV/LODRV; PH is the switch node |
| D14 + C112 | Bootstrap: makes the gate voltage for the high-side FET (BTST above PH) |
| C111 | REGN: internal 6 V gate-drive supply |
| L12 10 µH | Buck inductor |
| R75 10 mΩ + C107, C108 | **Charge current sense** (SRP–SRN) |
| C103, C104 | Output caps on PACK_P |
| R76 / R77 (+ C105) | **Battery voltage divider** on VFB (2.1 V ref) → sets 20.5 V |
| R3 (in M1) + C106, C109 | **Input current sense** (ACP–ACN): the charger cuts its current if adapter current reaches 4.5 A (DPM), so the outputs keep priority |
| C113 | VREF 3.3 V reference for the dividers |
| R78 / R86 → ISET1 | Fast-charge current = 1.5 A |
| R79 / R87 → ISET2 | Precharge current (deeply discharged pack) and end-of-charge threshold = 0.2 A |
| R80 / R88 → ACSET | Input current limit = 4.5 A |
| R81 / R89 + R85 + battery NTC (RT1) | **TS**: charging allowed only between 0 and 45 °C |
| C110 | TTC safety timer (~5 h) |
| R82–R84 | Pull-ups for the open-drain STAT1, STAT2, PG → MCU |
| CE ← CHG_EN | MCU enables charging (internal pull-down = off by default) |

### M4 – Battery protection (BQ7791500)
A **stand-alone protector** that watches every cell and disconnects the pack's **negative** side if something is wrong. It works without the MCU.

| Part | What it does |
|---|---|
| U4 BQ7791500 | Cell over-voltage 4.2 V, under-voltage 2.9 V, over-current in discharge (60 mV → 6 A), short circuit, over-temperature, cell balancing |
| J2 + R11, R13–R15, R18, R20 (75 Ω) + C15, C17, C19, C21, C22 | Balance lead: RC filter on each cell tap VC0–VC5. The resistors also carry the balancing current. |
| R22 + C23, C24 | Filtered supply (VDD) and internal regulator cap (AVDD) |
| R29 10 mΩ + R12, R17, C16, C18, C20 | **Current sense** in the negative path, with a filter → SRP/SRN |
| Q4 (DSG) + Q5 (CHG), back to back | **The switches.** Q4 off stops discharge, Q5 off stops charge. Gate resistors R23, R24; R25, R28 keep the gates off by default. |
| R21 (OCDP) | Over-current delay (350 ms) |
| R26 (LD) | Detects when the load is removed, to recover after a fault |
| R16 + RT2 (via J3.1/J3.2) | Protector temperature sensing |
| R19 (PRES) | Keeps the chip in normal mode |
| J3 | Both battery NTCs: RT2 → protector (B_MINUS), RT1 → charger (GND) |
| J4 XT30 | Battery power connector: P = B_P, N = B_MINUS |
| R27 5 mΩ | Battery current shunt for the INA228 (B_P → PACK_P) |

**B_MINUS vs GND:** B_MINUS is the cells' minus. GND (PACK−) is on the other side of Q4/Q5. When the protector opens the FETs, B_MINUS "floats" relative to GND. That's why nothing outside M4 may connect to B_MINUS.

### M8 – Sensing
| Part | What it does |
|---|---|
| U10 INA3221 (0x40) | 3 channels: current through R31/R36/R41 (20 mΩ) and voltage of the 12/9/5 V outputs |
| U11 INA228 (0x44) | Battery: bidirectional current through R27, PACK_P voltage, **coulomb counter** for state of charge |
| U12 INA238 (0x45) | Adapter current through R3, VIN_P voltage (for the ADAPTER_OK check), internal temperature |
| C95–C97 | Supply decoupling |
| R48, R49 2.2 k | I²C pull-ups |
| R47 10 k | Pull-up for the shared INA_ALERT line |

### M9 – MCU + BLE (CC2640R2F)
| Part | What it does |
|---|---|
| U13 CC2640R2F | ARM Cortex-M3 + Bluetooth LE radio. Runs the firmware: reads sensors, drives the enables and LEDs, talks to the phone app |
| FL2 + C74, C75, C76, C77, C98 | Ferrite + decoupling for the 3.3 V supply pins (VDDS*) |
| L7 + C78, C79, C80 | Internal DC/DC converter (DCDC_SW → VDDR ≈ 1.7 V for the digital and RF core); saves power |
| C81 | DCOUPL: internal 1.27 V regulator cap |
| R63 + C84 | Reset pull-up and filter |
| Y1 24 MHz | Main clock (radio needs it); load caps are inside the chip |
| Y2 32.768 kHz + C82, C83 | Low-power real-time clock (sleep timing, BLE timing) |
| L8, L9, C85, C86, C87, C89 | **Balun:** converts the chip's differential RF (RF_P/RF_N) into a single 50 Ω line |
| L10, L11 (+ caps) | Low-pass filter to remove radio harmonics |
| C90 | DC block; C88, C92 DNM = spare tuning pads |
| C91 | Antenna matching → **antenna (to add)** |
| J7 | cJTAG programming/debug header for the XDS110 probe |

### M10 – User interface
| Part | What it does |
|---|---|
| D9–D13 + R64–R68 | 5 status LEDs at ~2 mA (adapter, on battery, charging, fault, level) |
| SW1 + R69 + C93 | Push button, active low, RC debounce |
| RT3 + R70 + C94 | Board temperature: NTC divider → ADC |
| TP1–TP10 | Probe points for bring-up |

# DC UPS – Review and interfaces for Person C (M8 sensing, M9 MCU + BLE, M10 user interface)

*From Person A, 20 Dec 2026. Based on the M8 schematic page, the BOM (`bom/DC_UPS_BOM_v5.xlsx`), the calc sheet (`docs/calculations/DC_UPS_calc_v3.xlsx`, sheet M8) and the DRC report `hardware/main-board/drc_mmd_v4.DRC`.*

## 1. Status at a glance

| Block | Status | Summary |
|---|---|---|
| **M8** sensing | ≈ 90 % | Monitors, addresses, alert and bus done; **I²C pull-up value wrong**; ports to M9 pending |
| **M9** MCU + BLE | not drawn yet | Parts in BOM; needs the ports and the GPIO map in section 6 |
| **M10** user interface | not drawn yet | Parts in BOM (5 LEDs, button, board NTC, test pads) |

---

## 2. What each block is for

| Block | Purpose | Contents |
|---|---|---|
| **M8 – Sensing** | Measure the power system so the MCU knows what's happening | **INA3221** (12 V / 9 V / 5 V outputs: current + voltage), **INA228** (battery current both directions + pack voltage + coulomb counter), **INA238** (adapter input current + VIN_P voltage), shared I²C pull-ups, shared alert line. **The shunt resistors are not in M8:** they sit in the power paths (M1, M4, M6 pages). |
| **M9 – MCU + BLE** | Supervision, logging, Bluetooth link to the app | CC2640R2F (RGZ, 7 × 7 mm), 24 MHz + 32.768 kHz crystals, DC/DC inductor, decoupling, RF balun/matching + PCB antenna, reset, cJTAG debug header. Its GPIOs read every status signal, drive every enable and run the I²C bus. |
| **M10 – User interface** | Local status without the phone | 5 status LEDs + resistors, 1 push button (pull-up + debounce), board NTC, test pads |

---

## 3. M8 review

### Done right ✅
- **INA3221 (U10), outputs:** IN+1/IN−1 = ISNS_12_P/N, IN+2/IN−2 = ISNS_9_P/N, IN+3/IN−3 = ISNS_5_P/N. P = buck side, N = load side, matching the M6 pages. The bus voltage is read on IN−, so it reports the voltage the load actually gets. VS = 3V3 + 100 nF; GND and EXP to GND; **A0 = GND → I²C address 0x40**. PV and TC (unused outputs) open: OK.
- **INA228 (U11), battery:** IN+ = ISNS_BAT_P, IN− = ISNS_BAT_N, **VBUS tied to IN−**, so it reads the PACK_P voltage. **A1 = 3V3, A0 = GND → 0x44**. VS + 100 nF.
- **INA238 (U12), input:** IN+ = ISNS_IN_P (= VIN_HS), IN− = ISNS_IN_N (= VIN_P), **VBUS tied to IN−**, so it reads VIN_P (needed for the ADAPTER_OK logic, section 5). **A1 = A0 = 3V3 → 0x45**. VS + 100 nF.
- INA228 / INA238 tolerate 85 V on their inputs: good for VIN_P and PACK_P.
- **No address clash:** 0x40 / 0x44 / 0x45, as in the BOM.
- **Shared alert:** INA228 ALERT, INA238 ALERT and INA3221 CRITICAL wired together (open-drain wired-OR), 10 k pull-up to 3V3, port **INA_ALERT**.
- **Shared I²C bus** with pull-ups to 3V3, ports **I2C_SDA / I2C_SCL**.

### To fix
1. [ ] **I²C pull-ups R48 / R49 are 4.7 k, but your calc (M8-32) and BOM (R60/R61, RC0603FR-072K2L) say 2.2 k.** At 400 kHz the rise time must be ≤ 300 ns:
   - 4.7 k × 100 pF × 0.8473 ≈ **398 ns** ❌
   - 2.2 k × 100 pF × 0.8473 ≈ **186 ns** ✅

   → **Change R48/R49 to 2.2 k**, or run the bus at 100 kHz and update the calc.
2. [ ] **Check the INA3221 WARNING pin (8).** It must go to INA_ALERT (or stay open), **not touch 3V3**. In the screenshot its wire runs very close to the VS / C74 wire. A crossing without a junction dot is fine; a dot is a fault. Check with the DRC option "Report all net names".
3. [ ] **Draw every shunt only once.**
   - Output shunts R87–R89 (20 mΩ) are drawn on the M6 pages and listed under M6. Don't draw them in M8. (The M6 section header in the BOM still says "output shunts R47/R51/R55 are listed under M8": old text, ignore it.)
   - Input shunt R9 (10 mΩ) is in M1.
   - **Battery shunt R43 (5 mΩ, WSL2512R0050FEA) is listed under M8 in the BOM, but it is not on your M8 page yet.** Agree with Person B where it is drawn (in the PACK_P path, on M4 or M8) and draw it once. Its Kelvin taps are ISNS_BAT_P / ISNS_BAT_N.

### Recommended (optional)
4. [ ] **RC filter on each sense pair:** 10 Ω in series on IN+ and IN−, plus 100 nF across them, close to the INA. It reduces buck switching noise; the three INA3221 channels benefit most.
5. [ ] Add a **text note with the I²C addresses** on the page: 0x40 INA3221, 0x44 INA228, 0x45 INA238.

### Still open (waits for M9)
- I2C_SDA, I2C_SCL, INA_ALERT → M9 on the TOP sheet.

### Known issue on TOP (Person A will fix – please don't touch)
- The DRC shows **ISNS_9_N and ISNS_9_P on the same net** at TOP near M8, at (4.30, 5.90). It's a wiring/alias problem on the TOP sheet. Person A will separate the two wires; please don't change those stubs or aliases.

---

## 4. Interfaces between Person A's blocks and yours

| From (Person A) | Signal / net | To (Person C) | Purpose |
|---|---|---|---|
| **M1** | **VIN_HS** → ISNS_IN_P | M8 INA238 IN+ | Buck side of R9 (10 mΩ input sense, shared with the charger's ACP). The INA238 measures the **total adapter current**. |
| **M1** | **VIN_P** → ISNS_IN_N | M8 INA238 IN− and VBUS | Load side of R9; also the **VIN_P voltage** used to confirm the adapter is really present. |
| **M1** | **ADAPTER_OK** (LM5069 PGD, open-drain, **10 k pull-up to 3V3 already in M1**) | M9 GPIO in | Adapter OK / outage detection (see section 5). |
| **M6a/b/c** | **ISNS_12_P / ISNS_9_P / ISNS_5_P** | M8 INA3221 IN+1/2/3 | Buck side of each 20 mΩ output shunt → output current |
| **M6a/b/c** | **ISNS_12_N / ISNS_9_N / ISNS_5_N** (= OUT_xxV node) | M8 INA3221 IN−1/2/3 | Load side of the shunt → output current + **output voltage** at the connector |
| **M9** | **EN_12V / EN_9V / EN_5V** | M6a/b/c EN pins | MCU turns each output on/off. **100 k pull-downs already in M6**, so outputs stay off while the MCU boots. |
| **M6a/b/c** | **PG_12V / PG_9V / PG_5V** (open-drain, **100 k pull-up to 3V3 already in M6**) | M9 GPIO in | "Output in regulation": low on overload, short or under-voltage |
| **M7** | **3V3** (global power symbol, no port) | M8, M9, M10 | Supplies all your circuits. Budget: ~26 mA estimated, rail designed for 300 mA (calc M7). **Don't add another 3.3 V source.** |
| all | **GND** (global) | all | Common board ground. **Never connect B_MINUS to GND** in your blocks. |

M2 and M5 (ideal diodes) have **no signals** to your blocks.

### From Person B's blocks (for completeness)
| From | Signal | To | Purpose |
|---|---|---|---|
| M4 | ISNS_BAT_P / ISNS_BAT_N | M8 INA228 | Battery current through the 5 mΩ shunt R43 (where it is drawn still to be agreed, see section 3) |
| M9 | CHG_EN | M3 CE | Enable/disable charging (Person B to add a default pull on CE) |
| M3 | CHG_PG, CHG_STAT1, CHG_STAT2 (open-drain) | M9 GPIO in | Charger power-good and charge status. **Pull-ups to 3V3 not placed yet:** agree with Person B whether they go in M3 or M9. |
| M4 | (no fault pin) | – | The BQ7791500 has no fault output to the MCU (Person B to confirm). Detect a protection trip in firmware from the INA228 (battery current = 0 while on battery). |

---

## 5. Firmware rules that come from the hardware (for S1)
1. **Output enable timing:** after power-up, keep EN_12V / EN_9V / EN_5V **low for ≥ 0.4 s**. The M1 hot-swap (LM5069) needs about 0.4 s to finish its start-up; if the outputs load VBUS earlier, it can't bring VBUS up.
2. **ADAPTER_OK (option A):**
   - **Falling edge = outage** → use it as an interrupt.
   - It reads **high falsely** when the adapter is gone (the LM5069 is unpowered and the pull-up wins). Treat "adapter present" as **ADAPTER_OK high AND INA238 VIN_P > ~18 V**.
   - On a rising edge, read VIN_P before believing it.
3. **PG_xx low while the matching EN_xx is high** = that output is in fault (overload/short/hiccup) → fault LED, log, app alert.
4. **I²C addresses:** INA3221 0x40, INA228 0x44, INA238 0x45. Bus at 400 kHz needs the 2.2 k pull-ups (section 3, fix 1).
5. **INA_ALERT** is shared (wired-OR). On an interrupt, read all three monitors' alert/flag registers to see which one fired.

---

## 6. M9 – required GPIOs

The **CC2640R2F RGZ (VQFN-48, 31 DIOs)** has enough pins. The I/O controller can route I²C to any DIO; only the **analog (ADC) input must be on an ADC-capable DIO** (DIO23–DIO30 on RGZ – check the datasheet). JTAG (TMS/TCK) and RESET_N are dedicated pins, not counted here.

| # | Signal (port name) | Dir. | From / to | Pull resistor | Notes |
|---|---|---|---|---|---|
| 1 | EN_12V | out | M6a EN | 100 k pull-down in M6 | Enable 12 V output (≥ 0.4 s after boot) |
| 2 | EN_9V | out | M6b EN | 100 k pull-down in M6 | Enable 9 V output |
| 3 | EN_5V | out | M6c EN | 100 k pull-down in M6 | Enable 5 V output |
| 4 | PG_12V | in | M6a PGOOD | 100 k pull-up to 3V3 in M6 | 12 V output OK |
| 5 | PG_9V | in | M6b PGOOD | 100 k pull-up in M6 | 9 V output OK |
| 6 | PG_5V | in | M6c PGOOD | 100 k pull-up in M6 | 5 V output OK |
| 7 | ADAPTER_OK | in, **interrupt** | M1 PGD | 10 k pull-up in M1 | Outage detection (section 5) |
| 8 | CHG_EN | out | M3 CE | default pull in M3 (Person B) | Enable/disable charging |
| 9 | CHG_PG | in | M3 PG | pull-up: M3 or M9 (to agree) | Charger input power good |
| 10 | CHG_STAT1 | in | M3 STAT1 | pull-up: M3 or M9 (to agree) | Charge status bit 1 |
| 11 | CHG_STAT2 | in | M3 STAT2 | pull-up: M3 or M9 (to agree) | Charge status bit 2 |
| 12 | I2C_SDA | bidir | M8 | 2.2 k in M8 | I²C data |
| 13 | I2C_SCL | out | M8 | 2.2 k in M8 | I²C clock |
| 14 | INA_ALERT | in, **interrupt** | M8 | 10 k in M8 | Shared monitor alert |
| 15 | LED_ADAPTER | out | M10 green LED | series resistor in M10 | Adapter present |
| 16 | LED_ON_BATT | out | M10 yellow LED | series resistor in M10 | Running on battery |
| 17 | LED_CHARGING | out | M10 blue LED | series resistor in M10 | Charging |
| 18 | LED_FAULT | out | M10 red LED | series resistor in M10 | Any fault |
| 19 | LED_LEVEL | out | M10 green LED | series resistor in M10 | Battery level (e.g. blink pattern) |
| 20 | BUTTON | in, interrupt | M10 SW1 | 10 k pull-up + 100 nF in M10 | User button, active low |
| 21 | NTC_BOARD | **analog in (ADC)** | M10 NTC divider | 10 k top resistor in M10 | Board temperature (BOM: DIO_23) |

**Total: 21 GPIOs** (your BOM row says "18 GPIO + 1 spare", so please update the count).

Optional spares: 2 pins for a UART debug/log port (TX/RX), 1–2 spare GPIOs to test pads.

**Please share the final GPIO map** (signal → DIO number) so the M9 block ports and the TOP sheet match.

### M9 – to draw
- [ ] CC2640R2F with the parts already in the BOM: crystals Y1/Y2 (+ load caps), DC/DC inductor, VDDS ferrite bead, decoupling, RESET_N pull-up, RF balun/matching, PCB antenna, DNM tuning pads, cJTAG header J7.
- [ ] Power from the **3V3** global symbol (VDDS); GND global.
- [ ] Hierarchical ports for all 21 signals above (same names as the ports in M1, M3, M6, M8, M10), then Synchronize Up on the M9 block.
- [ ] Layout notes on the page: antenna keep-out, RF ground, crystal close to the pins.

---

## 7. M10 – to draw
- [ ] 5 LEDs with series resistors (BOM rows M10: green D9/D13 with 604 Ω, yellow D10 and red D12 with 649 Ω, blue D11 with 200 Ω, all ~2 mA), driven by the LED_xx GPIOs.
- [ ] Button SW1 to GND, 10 k pull-up to 3V3, 100 nF debounce → BUTTON.
- [ ] Board NTC: 10 k top resistor from 3V3, NTC to GND, 100 nF filter → NTC_BOARD (ADC pin).
- [ ] Test pads TP1–TP10 (VIN_P, VBUS, PACK_P, OUT_12V, OUT_9V, OUT_5V, 3V3, GND, B_MINUS, SPARE). The power-net pads connect to nets from other blocks, so give M10 ports for those nets (or move the pads onto the blocks that own the nets). **B_MINUS test pad:** remember B_MINUS ≠ GND.
- [ ] Hierarchical ports for the LED, button and NTC signals → M9.

---

## 8. General notes
- **"Could not find … .OLB" messages when opening the project** are harmless (old library paths from other PCs). All symbols are inside the design and in `hardware/libraries/symbols`. Click OK. **Never run Update Cache / Replace Cache.**
- References were annotated on 18 Dec (Tools → Annotate, with "Include non-primitive parts" **off** so the block names M1…M10 stay). Use **Incremental** annotate for new parts.
- Hierarchical block names on TOP must stay (M8 = M8_SENSORS, etc.).
- The .DSN is binary and cannot be merged: **pull right before editing, push right after.**

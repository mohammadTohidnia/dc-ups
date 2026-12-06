# DC UPS Project – Complete Guide (state as of 4 Dec 2026)

> **Purpose of this file:** a complete hand-off of everything decided so far for the course project, so a new chat can continue directly with the **schematic design phase**.
> **Read this first**, then use the other project files for details (see Section 14).

---

## 0. Quick status

| Item | Status |
|---|---|
| Project topic | **Approved by the team**: general-purpose DC UPS with BLE monitoring |
| Architecture | **Decided**: Option B (24 V adapter + 5S Li-ion, no boost) |
| Outputs | **Decided**: 5 V / 3 A, 9 V / 2 A, 12 V / 2 A (57 W) |
| Battery | **Decided**: custom 5S1P, Samsung INR18650-35E class cells, on a holder board (B0) |
| Charging settings | **Decided**: 20.5 V, 1.5 A, 0–45 °C, input limit ~4.5 A |
| Adapter | **Decided**: Mean Well GST120A24-P1M (24 V / 5 A / 120 W) |
| Block diagram | **Done**: blocks B0, M1–M10 (+ S1, S2 software) |
| Work split | **Done**: user = **Person A (power path)** |
| IC selection | **Not started**: next step (check PSpice model availability first) |
| Schematic | **Not started**: next phase |
| GitHub repo | Recommended, **not created yet** |

---

## 1. Course and team context

- **Course:** Electronic Systems Engineering, Politecnico di Torino, A.Y. 2026/27, **Prof. Vincenzo Randazzo**.
- **Team (3 students):** Seyed Milad Abedi Arzefooni (358685), Mohammad Tohidnia (355479), Jyotiraditya Satpathy (353517).
- Course projects use a **TI CC2640R2F + BLE + smartphone app**. The final PCB must be **testable in the real world**.
- The originally assigned topic (Project 43, Bluetooth radiation counter) was dropped because it could not be tested safely with a real source.
- **Tools:** OrCAD X (Capture CIS for schematics, PCB Editor for layout), PSpice for simulation.
- **Required deliverables:**
  1. Schematic in OrCAD Capture (power stages, battery part, MCU and BLE)
  2. PSpice simulations (power stages + switchover when the adapter is removed)
  3. PCB layout in OrCAD X
  4. BOM with selected part numbers
  5. Gerber files
  6. Technical report + CAD movie of the board
- **Open question for the professor:** is a physical prototype required, or only the design files? This affects how much bring-up/testing work is needed.

---

## 2. How the project idea evolved (and why)

1. **Origin:** at home, switching a room lamp disturbs a mini PC through its adapter (monitor loses picture); a power cut turns off PC, monitor and modem together. First idea was a modem-only UPS (12 V / 1 A).
2. **First proposal (sent to professor):** 19–20 V adapter, 4S battery + boost, outputs **19 V / 6.3 A** (mini PC), **5 V / 3 A** (monitor), **12 V / 1 A** (modem) = **147 W**. On battery this needed ~**170 W** from the pack and up to **14 A** at 12 V (empty 4S). The 19 V rail alone was ~120 W and needed a buck-boost.
3. **Decision:** remove the 19 V output and make the UPS **general purpose** with 5 V, 9 V and 12 V outputs. The mini PC is no longer supported.
4. **Decision:** choose **Option B** (24 V adapter + 5S battery, no boost) instead of Option A (19.5 V adapter + 4S + boost).
5. **Decision:** **5S1P** pack (small and light; ~45 min at full load is enough), built as a **custom pack on a holder board**.

> The project proposal document still describes the old 147 W design. The block diagram and requirements table must be updated before/when communicating the final design.

---

## 3. System requirements (current)

| Item | Target |
|---|---|
| Input | 24 V DC adapter, 120 W (certified, only the adapter touches mains) |
| Outputs | **5 V / 3 A** (15 W), **9 V / 2 A** (18 W), **12 V / 2 A** (24 W) |
| Total output | **57 W** at full load |
| Battery | 5S1P Li-ion, ~62–63 Wh, with on-board protection, balancing, fuel gauge |
| Runtime target | ≥ 30 min at full load (achieved: ~46 min); hours at typical loads |
| Switchover | No interruption at the outputs |
| Protections | Overcurrent/short circuit on outputs, over-temperature, input surge (TVS), EMI filtering (CM choke), reverse polarity |
| Interface | BLE app, status LEDs, one push button |
| MCU | TI CC2640R2F (supervision only, **not in the power path**) |

**Typical devices per output:**
- 5 V / 3 A: USB devices, Raspberry Pi, USB-C portable monitor, phone charging
- 9 V / 2 A: some routers and ONT/fibre boxes, small hubs
- 12 V / 2 A: modems/routers (most draw 0.5–1.5 A), small 12 V devices

---

## 4. Architecture: Option A vs Option B (Option B chosen)

**Option A:** 19.5 V adapter + 4S pack (12–16.8 V) + boost to ~17.5 V (always idling) + 3 bucks.
**Option B:** 24 V adapter + 5S pack (15–21 V) connected to the bus through its own ideal diode + 3 bucks. **No boost.**

| Criterion | Option A | **Option B (chosen)** |
|---|---|---|
| Power stages | 1 boost + 3 bucks | **3 bucks only** |
| Conversions on battery | 2 | **1** |
| Battery power at full load | 67.3 W | **62.6 W** |
| Worst-case battery current | 5.6 A (4S at 12 V) | **4.2 A** (5S at 15 V) |
| End-to-end efficiency on battery | ~85 % | **~91 %** |
| Standby losses | Boost always idling | None extra |
| Simulation | Extra boost stage | Switchover = two ideal diodes |
| Trade-off | 4S ICs very common, laptop-type adapter | 5S ICs fewer choices; industrial 24 V adapter |

**Why 5S:** 4S can't feed 12 V when empty (needs boost); 6S full (25.2 V) is above the 24 V adapter; 5S (15–21 V) is always above 12 V and always below 24 V.

**Key concepts explained in the conversation:**
- A converter never adds power: P_out = η · P_in. A boost raises voltage and lowers current but loses power as heat. Every extra stage makes the battery work harder.
- An "online-like" result with one conversion: on adapter and on battery, power always passes through exactly one regulator (the output buck), so outputs are always regulated (this is what fixes the lamp problem).

---

## 5. Power budget and calculations

### 5.1 Power from the bus (assumed efficiencies, to be replaced with datasheet values)

| Output | P_out | Assumed η | P from bus |
|---|---|---|---|
| 5 V / 3 A | 15.0 W | 88 % | 17.0 W |
| 9 V / 2 A | 18.0 W | 91 % | 19.8 W |
| 12 V / 2 A | 24.0 W | 93 % | 25.8 W |
| **Total** | **57.0 W** | | **62.6 W** |

Plus ~1 W for the 3.3 V aux rail (MCU, sensors, LEDs, controllers).

### 5.2 Battery current (Option B, no boost)

| 5S state | Voltage | I = 62.6 W / V |
|---|---|---|
| Empty (worst case) | 15.0 V | **4.2 A** (≈1.2C) |
| Nominal | 18.0 V | 3.5 A |
| Full | 21.0 V | 3.0 A |

The **4.2 A worst case** sizes: cells, pack wiring, fuse, battery ideal diode (M5), protection MOSFETs (M4), battery connector.

### 5.3 Energy and runtime (5S1P, 3.5 Ah cells)

- E_nom = 5 × 3.6 V × 3.5 Ah = **63 Wh** (with NKON's 3450 mAh rating: ~62 Wh)
- Usable (k_u = 0.85): 53.6 Wh at 4.2 V/cell charge; **~48 Wh at 4.1 V/cell (selected)**

| Scenario | P_out | P_bat | Runtime 4.2 V/cell | **Runtime 4.1 V/cell (selected)** |
|---|---|---|---|---|
| Full load | 57 W | 62.6 W | 51 min | **46 min** |
| Typical | 20 W | ~22.2 W | 2 h 25 min | **2 h 10 min** |
| Modem only | 10 W | ~11.1 W | 4 h 49 min | **4 h 20 min** |

Reference: home/office AC UPS ≈ 5–15 min at full load; DC router UPS products ≈ hours.

### 5.4 Adapter power budget (worst case: full load + charging)

| Consumer | Power |
|---|---|
| Outputs (from bus) | 62.6 W |
| Aux rail | ~1 W |
| Charger: 21 V × 1.5 A / 0.93 | ~33.9 W |
| **Total** | **~97.5 W → 4.1 A at 24 V** (≈81 % of a 120 W adapter) |

### 5.5 Formulas used

| Quantity | Formula |
|---|---|
| Pack voltage / capacity | V = N_s × V_cell; C = N_p × C_cell |
| Energy | E = V_nom × C [Wh] |
| Converter | P_out = η × P_in |
| Bus power | P_bus = Σ (P_out,i / η_i) |
| Battery current | I = P / V |
| C-rate | I / C_pack |
| Runtime | t = E_usable / P_bat |
| Charger input power | P = V_ch × I_ch / η_ch |
| CC charge time | t ≈ C / I_ch (3.5 / 1.5 ≈ 2.3 h; full charge 2.5–3 h) |

---

## 6. Battery subsystem decisions

### 6.1 Chemistry and cells
- **Li-ion NMC 18650**, known brand, bought from a reputable shop (fake cells are common).
- Rejected: **LiFePO4** (5S empty ≈ 12.5 V, too close to the 12 V output); **LiPo pouch RC packs** (unprotected, bad for 24/7 standby at full charge).
- Selected cell: **Samsung INR18650-35E** (or LG INR18650-MJ1 / Molicel M35A). NKON lists the 35E at **€2.29 incl. VAT** each (2025 production, 3450 mAh, 8 A max). Buy **6–7 cells** (5 + spares), measure voltages and pick 5 within ~0.05 V.

### 6.2 Configuration: 5S1P
- Meets the ≥30 min target, lightest/smallest option, < 100 Wh (simplified shipping), cheapest.
- 5S2P (111 Wh with 3 Ah cells) and 5S3P were rejected (size, weight, > 100 Wh shipping class).

### 6.3 Pack construction: custom, on a holder board (B0)
Sourcing options compared: (1) custom pack from branded cells, (2) ready-made OEM 5S1P packs, (3) power-tool battery (Parkside X20V 2 Ah), (4) RC LiPo. **Option 1 chosen**.
- Ready-made OEM packs checked (BatterySpace MJ1 pack, LiTech, GlobTek, WREKD, Tenergy): **none** has all of: ≥4.2 A continuous, 6-pin balance lead, NTC lead and fuse, sold in the EU. Many are rated only 2–3 A.
- Two ways to build the custom pack:
  - **Route A – welded pack** by an e-bike battery shop (nickel strip 0.15 × 8 mm, 16–18 AWG main leads, 6-pin JST-XH balance lead, NTC, inline 7.5 A fuse, fish-paper + heat-shrink). Never solder directly on cells; don't buy a cheap spot welder.
  - **Route B – battery holder board (CHOSEN)**: a small PCB designed in OrCAD with 5 single-cell holders. No welding, cells replaceable, fuse/NTC/taps are just PCB parts, and it is one more OrCAD-designed board.

**B0 battery board contents:**

| Item | Notes |
|---|---|
| 5 × single 18650 PCB holders | e.g. Keystone 1043 (~$2.99 at DigiKey). **Verify current rating ≥ 5 A** in the datasheet. |
| Small PCB (~100 × 80 mm) | Wide traces for the 4.2 A path, thin traces for balance taps |
| 6-pin JST-XH header + cable | Balance lead (B−, B1–B4, B+) to the main board |
| Main power connector | e.g. XT30 or 2-pin rated ≥ 10 A |
| Fuse holder + **7.5 A** fuse | In series with B+, close to the cells |
| **2 × 10 kΩ NTC** | Between the cells: **one for the charger (M3), one for the protection IC (M4)** (each IC needs its own thermistor) |
| Cell retention | Strap, cable ties or 3D-printed cover |

- Caveat: holder spring contacts add resistance (e.g. 0.1 Ω total → 1.8 W at 4.2 A); choose good holders and check temperature at full load.
- Assembly steps: solder holders/connectors/fuse/NTCs → check no short between main terminals → insert cells one at a time, each tap rising ~3.6 V.
- **Why the NTC and fuse must be at the cells:** the NTC must touch the cells to measure their temperature (on the main board it would read board temperature). A fuse on the main board would not protect the cable/connector between pack and board.
- **Balance lead** = one wire per cell junction (cells + 1 = 6 wires for 5S). It lets the board measure each cell, protect each cell (over/under-voltage), balance the cells and show per-cell voltages in the app. The total voltage alone hides a single overcharged or over-discharged cell.
- **Separate board vs main board:** B0 is shown as a separate battery board (keeps cells away from converter heat and the BLE antenna, smaller/cheaper main PCB, safer development). Putting the holders on the main board is possible (one board, no inter-board cable) if the layout rules are followed: cells at one end, antenna at the opposite end, NTCs between cells, mounting holes next to the holders, wide copper for the battery path.

### 6.4 Charging settings

| Parameter | Setting | Reason |
|---|---|---|
| Charge voltage | **20.5 V** (4.1 V/cell) | Much longer cell life in 24/7 standby, ~10 % less capacity. 21.0 V only if more runtime is needed. |
| Charge current | **1.5 A** (~0.43C) | Within standard-charge rating; full charge ~2.5–3 h |
| Pre-charge | ~150 mA | Deeply discharged cells, automatic in the IC |
| Temperature window | **0–45 °C** | Blocked outside, via NTC |
| Input current limit | **~4.5 A** | Keeps total under the 5 A adapter rating; outputs have priority |

### 6.5 Shipping and safety
- ADR/IMDG Special Provision 188: Li-ion cells ≤ 20 Wh and batteries ≤ 100 Wh ship with simplified rules by road/sea. One cell = 12.6 Wh, pack = 63 Wh → OK. Buy inside the EU.
- Test the protection circuit with a current-limited bench supply before connecting real cells; first charge at low current, supervised, in a fire-resistant bag; store at 40–60 % charge.

---

## 7. Input adapter

- **Mean Well GST120A24-P1M**: 24 V, 5 A, 120 W, 85–264 VAC, Level VI, ripple 180 mV, **2.5 × 5.5 mm barrel plug**, Class I with IEC C14 inlet (**EU C13 cord sold separately**), 167 × 67 × 35 mm. Price varies widely (~$43 Jameco to ~€90 excl. VAT at RS): compare EU distributors.
- **Avoid the -R7B variant** (4-pin DIN plug).
- Board-side barrel jack rated **≥ 5 A**.
- Why 24 V: above the full battery (21 V) so the adapter always wins the OR-ing; all outputs stay plain bucks; standard industrial product.
- Why 120 W: worst case ~97.5 W; a 90 W adapter would be overloaded while charging at full load.

---

## 8. Block diagram and block table

Block diagram file: **`UPS_Block_Diagram.pdf`** (project file). Two boards: **battery board (B0)** and **main board (M1–M10)**, plus software S1, S2.

| ID | Block | Function | Key specs |
|---|---|---|---|
| **B0** | Battery board | Holds 5 cells in series, pack fuse, NTCs | 5 × 18650 holders, 7.5 A fuse on B+, 2 × NTC, power + signal connectors |
| **M1** | Input protection | Barrel jack, reverse-polarity, TVS, CM choke, capacitors | Jack ≥ 5 A; TVS ~28 V standoff (clamps ~45 V); output **VIN_P**. Also holds the **charger input-current sense resistor** (before VIN_P splits) |
| **M2** | Ideal diode (adapter) | Adapter → bus; blocks reverse current into adapter | 60 V controller + MOSFET, ~5 A; ADAPTER_OK to MCU |
| **M3** | Charger | Charges pack from adapter side; input-current limit | 5S, 1.5 A / 20.5 V, input limit ~4.5 A, NTC 0–45 °C, STAT/EN to MCU |
| **M4** | Battery protection | Per-cell OV/UV, OC, short circuit, OT; balancing | 5S protection IC (e.g. BQ77915 class), back-to-back MOSFETs, sense resistor; FAULT to MCU; output **PACK+** |
| **M5** | Ideal diode (battery) | Battery → bus when bus < battery: **the no-break switchover**; includes bus hold-up capacitors | 60 V, ≥ 5 A |
| **M6a** | Buck 12 V / 2 A | Regulated output | Input 15–24 V, 60 V rated, EN_12V, current limit |
| **M6b** | Buck 9 V / 2 A | Regulated output | same, EN_9V |
| **M6c** | Buck 5 V / 3 A | Regulated output | same, EN_5V |
| **M7** | Aux 3.3 V | Always-on rail for MCU, sensors, LEDs | 60 V input buck, ~100–300 mA |
| **M8** | Sensing | V/I on 3 outputs, battery (both directions), input; board temperature | I²C monitors (e.g. 3-channel for outputs + one for battery); SoC by coulomb counting or a fuel-gauge IC (to decide) |
| **M9** | MCU + BLE | CC2640R2F, crystals, RF matching, PCB antenna, debug header; logging, supervision, app link | I²C master, GPIO enables/status |
| **M10** | User interface | Status LEDs + 1 push button | LEDs: adapter, on battery, charging, fault, level |
| **S1** | Firmware | Measurements, outage log, protection supervision, LEDs/button, BLE service | runs on M9 |
| **S2** | Phone app | Rails, battery level, outage log | BLE client |

### 8.1 Power nets

| Net | From → To | Voltage | Max current |
|---|---|---|---|
| VIN_P | M1 → M2, M3 | 24 V (surges to ~45 V) | ~4.5 A |
| B+ / B− | B0 → M4 | 15–20.5 V | 4.2 A |
| PACK+ | M4 → M5 (charger output also enters here) | 15–20.5 V | 4.2 A out / 1.5 A in |
| VBUS | M2, M5 → M6a–c, M7 | 15–24 V | ~4 A |
| OUT_12V / OUT_9V / OUT_5V | M6a–c → output connectors | 12 / 9 / 5 V | 2 / 2 / 3 A |
| 3V3 | M7 → M8, M9, M10 | 3.3 V | < 0.3 A |

### 8.2 Signal nets

| Signal | From → To | Purpose |
|---|---|---|
| 6 balance taps | B0 → M4 | Cell voltages, protection, balancing |
| NTC_CHG, NTC_PROT | B0 → M3, M4 | Cell temperature |
| I²C (SDA, SCL) | M9 ↔ M8 (and M3/M4 if they have I²C) | Measurements |
| EN_12V, EN_9V, EN_5V | M9 → M6a–c | Output on/off |
| CHG_STAT, CHG_EN | M3 ↔ M9 | Charging status / disable |
| PROT_FAULT | M4 → M9 | Battery protection tripped |
| ADAPTER_OK | M2 (or M1) → M9 | Outage detection and logging |
| BUTTON, LED lines | M10 ↔ M9 | Local interface |

### 8.3 Cross-block design rules (important)
1. **Charger input-current sense resistor must carry the total adapter current** → place it in M1, before VIN_P splits to M2 and M3.
2. **Charger output goes to PACK+, after the protection MOSFETs**, so M4 can also stop a faulty charge.
3. **Charger must be fed from the adapter side** (before M2), otherwise the battery could "charge itself" through the bus.
4. If M4 uses **low-side MOSFETs, battery B− ≠ board GND**: balance taps and the protection IC are referenced to B−. Handle in schematic and layout.
5. **Everything on VIN_P/VBUS must be rated 60 V** (TVS clamps ~45 V): bucks, aux regulator, ideal-diode controllers, charger input (or put an OVP/surge-stopper stage in front of the charger if its abs-max is lower).
6. **Protections in hardware:** converter current limits and the protection IC do the fast protection; the MCU only supervises, logs and shuts down. The board must be safe if the firmware crashes.

---

## 9. How the switchover works (M2 + M5)

- **Principle: the higher voltage wins.** M2 and M5 are ideal diodes whose outputs join at VBUS. No detection or MCU decision is involved.
- **Adapter present:** VBUS = 24 V > battery (≤ 20.5 V) → M5 blocked, adapter feeds everything and the charger charges.
- **Adapter lost:** bucks keep drawing from the bus capacitors; VBUS falls from 24 V to the battery voltage (e.g. 470 µF at ~2.6 A: 3.5 V drop in ~0.6 ms); M5's body diode conducts instantly and the controller turns the MOSFET fully on within µs; battery holds VBUS at 15–20.5 V. M2 blocks reverse current into the adapter.
- **Outputs never see it:** bucks regulate from any input between 15 and 24 V.
- **Adapter dip** (e.g. sags to 18 V with battery at 20 V): battery takes over, adapter takes back when it recovers. This blocks the lamp disturbance.
- **Adapter returns:** VIN_P > VBUS → M2 conducts → VBUS back to 24 V → M5 blocks → charger restarts (1.5 A).
- **Design details:** inrush when plugging in after a long outage (bus may rise up to 9 V at once; handle with M1 TVS/caps, optional soft-start/inrush limiter; **check in the PSpice switchover simulation**). After an outage, adapter feeds load + recharge = the ~98 W worst case.
- **Why ideal diodes:** a Schottky drops ~0.5 V (~2 W at 4 A); a MOSFET ideal diode with 10 mΩ loses ~0.16 W and turns off fast on reverse current.
- MCU only **observes** ADAPTER_OK (log, LEDs, app).

---

## 10. Work split (3 people)

**The user is Person A (power path).**

| | **Person A – Power path (USER)** | Person B – Battery | Person C – Control & software |
|---|---|---|---|
| Blocks | **M1, M2, M5, M6a, M6b, M6c, M7** | B0, M3, M4 | M8, M9, M10, S1, S2 |
| Owns | Adapter jack → output connectors | Cells → PACK+ | Measurement, decision, communication |
| PSpice | Each buck (ripple, load step); **switchover on adapter removal and return** (M2 + M5 + bus caps); plug-in inrush | Charger CC/CV (behavioral), protection thresholds | Little (sensor ranges/scaling) |
| PCB | Power section of main board (high-current paths, switch nodes, thermal copper) | Battery board + battery section of main board | MCU, RF matching, antenna keep-out, sensors |
| Hardest | Switchover sim, buck layout | Protection IC, B− vs GND | RF layout, firmware/app |

- A's blocks repeat: one 60 V buck family can serve M6a–c and M7 (mostly component-value changes).
- **Boundaries to agree on before drawing** (become hierarchical-block ports in Capture): VIN_P (A → B; A places the charger's sense resistor specified by B), PACK+ (B → A), VBUS range (for C's sensing), 3V3 current budget (C → A), I²C addresses/pull-ups, one GPIO map at 3.3 V logic, location of every current-sense resistor (C picks monitors; A and B place resistors).
- **Shared tasks:** main-board floorplan (all three); main-board .brd file owner suggested **A** (others route their sections, taking turns); battery board layout **B**; BOM merge **B**; Gerbers/DRC/CAD movie **C**; report sections by owner, one editor.

---

## 11. Workflow and tools

### 11.1 GitHub (recommended, not created yet)
- Great for firmware, app, Markdown docs, calculations, BOM CSV, PSpice netlists, **releases** for milestones/submission, **issues** per block.
- OrCAD files (.DSN, .OLB, .brd) are **binary**: history works, **merging doesn't**. Rules: one owner per file; possibly one .DSN per person referenced from the top-level design via hierarchical blocks (test early whether OrCAD X supports this); take turns on the main .brd; pull before starting, push when stopping. Git LFS locking optional.
- Suggested repo layout: `hardware/{main-board, battery-board, libraries, simulation}`, `firmware/`, `app/`, `docs/`, `bom/`, `production/`. Add a `.gitignore` for OrCAD backups, journals, logs, lock files and PSpice result data.

### 11.2 Where to take components from (Capture CIS + PSpice)
- **SamacSys / SnapMagic / Ultra Librarian** (Place Component, **M**): symbol + footprint (+ 3D), **no PSpice model** → not simulatable as is.
- **PSpice libraries** (`analog.olb`, `source.olb`, manufacturer models): simulatable, but **PCB Footprint property usually empty**.
- **Chosen strategy:**
  1. **Main design schematic (for PCB):** ICs, MOSFETs, TVS, connectors, inductors from SamacSys/SnapMagic/Ultra Librarian; check every pinout and footprint against the datasheet (LAB2 rule). Passives from any library with the PCB Footprint property set (e.g. 0603, 1206).
  2. **Separate PSpice projects per simulated block** (e.g. one per buck, one for the switchover M1 + M2 + M5 + bus caps), using PSpice-ready parts. **Keep component values identical** to the main schematic.
  3. Optional: attach a PSpice model to an imported symbol via the PSpice Model Editor import wizard, only if the professor wants the main schematic itself simulatable (ask).
- **Before choosing any IC, check its PSpice model:** TI product page → Design & development → PSpice model; verify it runs in OrCAD X PSpice (some TI models are encrypted for **PSpice for TI** only; if so, pick another IC or ask the professor whether PSpice for TI is acceptable). If no model exists, the switchover can be simulated with simplified parts (switch + diode for ideal diodes, R/C for bus and load).

### 11.3 OrCAD practice from the labs (see LAB1_NOTES.md, LAB2_OrCAD_Manage_Parts.md)
- No spaces/special characters in paths, file, library and net names; workspace under `C:\` (e.g. `C:\ORCAD_LABORATORIES`); daily zip backups `YYYY_MM_DD_vv_workspace.zip`.
- New project: enable **PSpice Simulation**; set title block (TitleBlock3) first; auto-reference parts on.
- **Net alias (N) on every net**; write layout notes on the schematic with text (T) (e.g. RF rules, DNM parts).
- Hierarchical ports, off-page connectors (same name = same net), power symbols (same name = same net; GND is not always earth).
- Custom parts in `ORCAD_MY_LIBRARY.olb`; unique pin names/numbers; Part From Spreadsheet for big ICs.
- Before netlist: Annotate, Cross Reference, DRC; every part needs a PCB Footprint; BOM with MPN (Live BOM).

---

## 12. Candidate parts mentioned so far (all to be verified)

| Block | Candidate | Status |
|---|---|---|
| M6a–c, M7 | TI **LM76003** (60 V, 3.5 A) or **LMR36015** (60 V class) | Candidates; check PSpice model, current per output, efficiency curves. (36 V parts like LMR33630 are **not** suitable because of the 45 V clamp.) |
| M2, M5 | 60 V ideal-diode controller + MOSFET | **Not chosen yet** |
| M1 | TVS ~28 V standoff, CM choke, barrel jack ≥ 5 A, reverse-polarity protection | Not chosen yet |
| M3 | 5S charger (e.g. TI BQ24610 class) | Not chosen yet (check input abs-max vs 45 V) |
| M4 | 5S protection (e.g. TI BQ77915 class) | Not chosen yet |
| M8 | I²C V/I monitors (e.g. INA226, INA3221) | Not chosen yet |
| B0 | Keystone 1043 holders, Samsung 35E cells, JST-XH 6-pin, XT30, 7.5 A fuse, 10 kΩ NTC ×2 | Holder current rating to verify |
| Adapter | Mean Well GST120A24-P1M + EU C13 cord | Selected |

---

## 13. Open items and next steps

### 13.1 Open items / assumptions to verify
- Replace assumed efficiencies (88/91/93 % bucks, 93 % charger) with datasheet curves; recompute budget.
- Measure real consumption of the target devices with a power meter.
- Confirm the **1 W aux** estimate once MCU/monitors/LEDs are chosen.
- Ask the professor: physical prototype required? Separate PSpice projects acceptable? PSpice for TI acceptable?
- Test whether OrCAD X hierarchical blocks can reference schematics in other .DSN files (for per-person files).
- Update the project proposal / requirements table to the 57 W, 24 V, 5S1P design.

### 13.2 Next phase: schematic design (Person A first steps)
1. With the team, **freeze the interfaces** (Section 8.1/8.2 + Section 10 boundaries) and create the top-level hierarchical design in Capture with one block per ID.
2. **Shortlist 2–3 ICs per block** for M2/M5 (60 V ideal-diode controllers) and M6/M7 (60 V bucks); check PSpice model availability and OrCAD compatibility **before** choosing.
3. Choose ICs, then design each block: component calculations (inductor, output caps, feedback divider, current limit, MOSFET for ideal diodes, bus hold-up capacitance, TVS).
4. Draw M1, M2, M5 first (the core of the UPS), then M6a–c and M7.
5. Build PSpice projects: one buck (ripple, load step), then the **switchover** (adapter removal and return, inrush).
6. Import footprints (SamacSys/SnapMagic/Ultra Librarian), verify against datasheets, assign PCB Footprint to every part.
7. Annotate → DRC → netlist; prepare the power-section floorplan for the main board.

---

## 14. Files in this project

| File | Content |
|---|---|
| `PROJECT_GUIDE_DC_UPS.md` (this file) | Full status, decisions, reasons, calculations, next steps |
| `UPS_Block_Diagram.pdf` | System block diagram with block IDs (B0, M1–M10), power paths, signals |
| `UPS_Battery_Subsystem.pdf` | 15-page battery-side design document: outputs, Option A vs B, chemistry, 5S1P, sourcing comparison, energy/runtime, charging, adapter, shipping, appendices (original 147 W calc, formulas, sources). Note: written before the holder-board (Route B) decision and before the "2 NTCs" correction |
| `LAB1_NOTES.md` | OrCAD Capture: setup, project creation, placing parts, ports, net aliases, annotation, cross reference, BOM/Live BOM, DRC, netlist |
| `LAB2_OrCAD_Manage_Parts.md` | OrCAD libraries: workspace, .olb, new parts, multi-section parts, spreadsheet parts, off-page/power symbols, good schematic practice (CC2640R2F) |

### Corrections made later in the conversation (supersede older files)
- Battery board needs **two NTCs** (one for the charger, one for the protection IC), not one shared NTC.
- Pack built as a **holder board (B0)** rather than a welded pack.
- With NKON's 35E rating (3450 mAh) the pack is ~62 Wh; runtime still ~45 min at full load.
- Bus-connected parts must be **60 V** rated (36 V bucks are not suitable).

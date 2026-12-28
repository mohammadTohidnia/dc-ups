# DC UPS – Review for Person B (B0 battery board, M3 charger, M4 protection)

*From Person A, 20 Dec 2026. Based on the schematic pages and the DRC report `hardware/main-board/drc_mmd_v4.DRC` (18 Dec 2026, 19:52).*

## 1. Status at a glance

| Block | Status | Summary |
|---|---|---|
| **B0** battery board | ≈ 95 % | Complete; one pin mapping to double-check |
| **M4** protection (BQ7791500) | ≈ 85 % | Nearly complete; a few pins to verify against the datasheet |
| **M3** charger (BQ24610) | ≈ 40 % | Control pins partly done; **power stage, blocking FETs, dividers and ports missing** |

**Priority:** finish M3, and draw the **input blocking FETs (ACFET + RBFET)** first. The power path (Person A's blocks) depends on them (see section 5).

---

## 2. B0 – Battery board

### Done right ✅
- Five cells in holders BH1–BH5 in series; **7 A fuse F1** at the top of the stack, in B_P before the XT30.
- **J1 XT30PW-F**: P = B_P (after the fuse), N = B_MINUS. Matches the agreed genders (main board J2 = XT30PW-M).
- **J2 6-pin balance header** with taps CELL_C1–C5 and B_MINUS.
- **J3 NTC header** with two separate thermistors: RT2 (NTC_P / NTC_P_R, protection, referenced to B_MINUS) and RT1 (NTC_C / NTC_C_R, charger, referenced to GND). Matches the main board J3 and the BOM note.
- Assembly note for the NTCs on the page.

### To check / do
- [ ] **Balance-pin mapping.** It must be **pin 1 = B− (C0), 2 = C1, 3 = C2, 4 = C3, 5 = C4, 6 = C5**, exactly as on the main board J2 → VC0…VC5 in M4. From the screenshot it was not clear which cell tap lands on which pin. **One swapped wire here can damage the protection IC.**
- [ ] Add **mounting holes** and the board outline if the battery board needs them.
- [ ] Annotate the battery-board design separately (its J1/J2/J3/F1 refs repeat the main board's; fine as long as it is a separate project/board).

---

## 3. M4 – Battery protection (BQ7791500)

### Done right ✅
- Cell inputs **VC0–VC5** through 75 Ω resistors + caps from J2 (CELL5 = pin 6).
- **Supply filters:** VDD via R22 1 k + C23 1 µF from CELL5; AVDD with C24 1 µF; VSS to B_MINUS.
- **Current sense:** R29 10 mΩ in B−, Kelvin RC filter (R12/R17 100 Ω, C18 differential, C16/C20 to B_MINUS) into SRP/SRN.
  - The DRC flags the net that is named both **B_MINUS and SNS_P** (ORCAP-1589 at (3.50, 3.20)). That is **intended**: the sense resistor's P side is B−. No change needed.
- **Low-side back-to-back N-FETs** Q4/Q5 (CSD18534Q5A, 60 V), common drain:
  - DSG → R23 → Q4 gate, R25 1 M gate–source
  - CHG → R24 → Q5 gate, R28 1 M gate–source
  - LD through R26 453 k to the pack side
- OCDP → R21 604 k; VTB → R16 10 k → TS with the protection NTC from J3 (NTC_PROT).
- Ports **PACK_P**, **ISNS_BAT_P / ISNS_BAT_N**; **NTC_CHG** passed through to M3.
- INA228 shunt **R27 5 mΩ** between B_P and PACK_P, right orientation (ISNS_BAT_P on the battery side, so discharge reads positive).

### To check against the BQ77915 / BQ7791500 datasheet
- [ ] **CCFG (pin 19) is left open (X).** CCFG sets the **cell count**. Check what the datasheet requires for **5S** (tie to VSS / AVDD, or open). A wrong setting makes the IC treat the pack as the wrong number of cells.
- [ ] **LPWR (14)** and **CBO (20)** are open; **CTRC / CTRD** are tied to B_MINUS. Confirm each in the pin table. Tying CTRC/CTRD to VSS must mean "FETs enabled", not "disabled".
- [ ] **SRP / SRN polarity:** check which side of R29 the datasheet wants on SRP and which on SRN. The polarity decides whether the IC sees a discharge as charge.
- [ ] The ground symbol at the **Q5 source / LD node** looks different from the others. Its **Name must be `GND`** (board ground = PACK−). In Capture only the name matters, not the shape.
- [ ] **Fault output:** the BQ7791500 does not seem to have a fault pin. Please confirm, and tell Person C so the firmware does not expect a PROT_FAULT signal. A trip can be detected from the INA228 instead (battery current = 0 while running on battery).

---

## 4. M3 – Charger (BQ24610)

### Done right ✅
- Input-current sense **ACP = VIN_HS, ACN = VIN_P**: correct orientation across R9 (10 mΩ, in M1). C11 100 n across ACP–ACN, C12 100 n to GND.
- **VCC** through R10 10 Ω + C10 1 µF from the **AC_S** node, as in the TI application circuit.
- **TTC** with C13 56 n (safety timer); **VREF** with C14 1 µF.
- **CE** ← CHG_EN; **STAT1 / STAT2 / PG** → CHG_STAT1 / CHG_STAT2 / CHG_PG ports.
- EPAD and GND connected.
- BATDRV left open: OK if no BATFET is used (battery → system goes through M5). Please confirm the datasheet allows leaving BATDRV open.

### Missing – to do (in priority order)
1. [ ] **Input blocking FETs (ACFET + RBFET):** two back-to-back **P-channel** MOSFETs between VIN_P and the charger's input node, gates driven by **ACDRV**, common source = **AC_S** (where R10/VCC already points). Without them the battery back-feeds VIN_P through the high-side FET's body diode (see section 5). DRC: ACDRV and AC_S currently have only one connection.
2. [ ] **Buck power stage:**
   - **HIDRV / LODRV** → high-side and low-side N-FETs (Q11 is already in the BOM as the low-side FET)
   - **PH** = switch node
   - **REGN** with 1 µF to GND
   - **bootstrap diode** REGN → BTST and **BTST capacitor to PH** (BTST currently goes only to a dangling alias)
   - **charger inductor** and **output capacitors**
3. [ ] **Charge-current sense resistor R_SR** (10 mΩ per calc M3-11) between the inductor and the battery, with its RC filter, into **SRP / SRN** (SRN = battery side).
4. [ ] **Programming dividers from VREF:**
   - **ISET1**: charge current 1.5 A
   - **ISET2**: pre-charge current
   - **ACSET**: input-current limit, R17 100 k / R18 37.4 k → 4.49 A (calc M3-31…34)
   - **VFB** divider from SRN: charge voltage **20.5 V** (4.1 V/cell)
5. [ ] **TS:** bias divider from VREF, with the charger NTC coming in through the **NTC_CHG** port (from M4 / J3).
6. [ ] **Hierarchical ports, then right-click the M3 block on TOP → Synchronize Up:**
   - **VIN_P**: charger power input (not only the ACN sense)
   - **charger output → PACK_P**: so charging goes through the M4 FETs (a faulty charge can then be stopped by M4)
   - **NTC_CHG** input
   - already there: VIN_HS, CHG_EN, CHG_PG, CHG_STAT1, CHG_STAT2
7. [ ] **Pull-ups to 3V3** for the open-drain **STAT1, STAT2, PG** (or agree with Person C to put them in M9), and a **default pull resistor on CE**, so charging is in a known state while the MCU boots.

### DRC items on M3 (from `drc_mmd_v4.DRC`)
- **ORCAP-1600 – net has fewer than two connections (10):** ACDRV, ACSET, AC_S, BTST, ISET1, ISET2, SRN, SRP, TS, VFB → fixed by items 1–5 above.
- **ORCAP-1608 – no driving source** on M3 nets (ACDRV, ACSET, CHG_PG, CHG_STAT1/2, ISET1/2, TS): pin-type warnings, can be ignored.
- After adding ports: **Synchronize Up** on the M3 block, otherwise the DRC reports "port has no matching pin in part instance above" (ORCAP-1638).

---

## 5. Interfaces with Person A's blocks (power path)

| # | Interface | Person A block | Person B block | Note |
|---|---|---|---|---|
| 1 | **PACK_P** | M5 input (ideal diode) | M4 output | ✅ Wired on TOP. Range 15–20.5 V, up to 4.26 A (M5 FET and LM74700 rated for this). |
| 2 | **VIN_P + VIN_HS** (R9 sense, 10 mΩ) | M1 ports | M3: ACN = VIN_P, ACP = VIN_HS | ✅ Orientation correct; R9 matches calc M3-13. **If R_AC changes, tell Person A: R9 is in M1.** M3 still needs a **VIN_P power port**. |
| 3 | **No back-feed into VIN_P** | M1 / M2 / ADAPTER_OK | M3 ACFET + RBFET | **Most important.** Without the blocking FETs, during an outage the battery keeps VIN_P alive: ADAPTER_OK (firmware option A reads VIN_P via the INA238) never sees the outage, current flows backwards into M1, and the input-current reading is wrong. |
| 4 | **GND vs B_MINUS** | all power blocks use GND | M4 low-side FETs between B_MINUS and GND | **Never connect B_MINUS to GND anywhere.** Board GND = PACK−; the battery current to the outputs returns through Q4/Q5, R29 and R27. |
| 5 | **Charger output → PACK_P** | same node as M5 input | M3 (port to add) | Must go to **PACK_P**, not VBUS. M5 (ideal diode) stops VBUS from charging the battery directly. |
| 6 | **Battery limits** | M5, M6 design values | B0 / M4 | Pack 15–21 V, 7 A fuse. If cell count or charge voltage changes, Person A's M5/M6 checks change. |

---

## 6. General notes
- **"Could not find … .OLB" messages when opening the project** are harmless: they are old library paths from other PCs. All symbols are stored inside the design (Design Cache) and in `hardware/libraries/symbols`. Click OK. **Never run Update Cache / Replace Cache.**
- References: the design was annotated on 18 Dec (`Tools → Annotate`, with "Include non-primitive parts" **off** so the block names M1…M8 stay). Use **Incremental** annotate for new parts; the BOM refs will be aligned at the end.
- Hierarchical block names on TOP must stay: M3 = M3_CHARGER, M4 = M4_PROTECTION.
- Before committing: pull first, push right after (the .DSN is binary and cannot be merged).

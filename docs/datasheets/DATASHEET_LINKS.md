# Datasheets to download

Save each PDF in the folder of its block (`EXT_B0/`, `M1/`, `M2_M5/`, ...), named after the MPN, e.g. `M1/PSMN7R6-100BSEJ.pdf`.
TI links open the PDF directly. Other links open a Mouser Italy search for the exact MPN: open the part, then click **Datasheet**.
Tick each line when the PDF is saved. Parts still marked TBD in the BOM are not listed: add them when you choose them.

## EXT + B0 – Adapter and battery board

- [ ] Mean Well GST120A24-P1M (adapter): https://www.mouser.it/c/?q=GST120A24-P1M
- [ ] Samsung INR18650-35E (cell): https://eu.nkon.nl/en/rechargeable/li-ion/18650-size/samsung-inr18650-35e.html (spec sheet linked on the page)
- [ ] Keystone 1043 (18650 holder, check current rating ≥ 5 A): https://www.mouser.it/c/?q=1043%20keystone
- [ ] JST B6B-XH-A (balance header, used on B0 and M4): https://www.mouser.it/c/?q=B6B-XH-A

## M1 – Input protection (Person A)

- [x] TI LM5069 (hot-swap controller): https://www.ti.com/lit/ds/symlink/lm5069.pdf (already saved: `M1/lm5069.pdf`)
- [ ] Same Sky PJ-063BH (barrel jack): https://www.mouser.it/c/?q=PJ-063BH
- [ ] Bel Fuse 0680L7000-05 (7 A fuse): https://www.mouser.it/c/?q=0680L7000-05
- [ ] Würth 824521281 (TVS): https://www.mouser.it/c/?q=824521281
- [ ] Vishay SQD50P06-15L_T4GE3 (reverse-polarity P-FET): https://www.mouser.it/c/?q=SQD50P06-15L_T4GE3
- [ ] onsemi MMSZ5242BT1G (12 V Zener): https://www.mouser.it/c/?q=MMSZ5242BT1G
- [ ] Murata PLT10HH9016R0PNL (CM choke): https://www.mouser.it/c/?q=PLT10HH9016R0PNL
- [ ] TDK C3216X7R2A105K160AA (1 µF 100 V): https://www.mouser.it/c/?q=C3216X7R2A105K160AA
- [ ] Würth 865060753005 (47 µF 63 V damping cap): https://www.mouser.it/c/?q=865060753005
- [ ] Murata GRM188R72A104KA35D (100 nF 100 V): https://www.mouser.it/c/?q=GRM188R72A104KA35D
- [ ] Nexperia PSMN7R6-100BSEJ (hot-swap N-FET, SOA curve needed): https://www.mouser.it/c/?q=PSMN7R6-100BSEJ
- [ ] Vishay WSL25128L000FEA (8 mΩ sense): https://www.mouser.it/c/?q=WSL25128L000FEA
- [ ] Bourns CRA2512-FZ-R010ELF (10 mΩ R_AC): https://www.mouser.it/c/?q=CRA2512-FZ-R010ELF
- [ ] Murata GRM188R71E474KA12D (470 nF C_TIMER): https://www.mouser.it/c/?q=GRM188R71E474KA12D
- [ ] Diodes Inc. B360A-13-F (OUT clamp Schottky): https://www.mouser.it/c/?q=B360A-13-F
- [ ] Yageo RC0603 series (all 0603 resistors, one datasheet for the series): https://www.mouser.it/c/?q=RC0603FR-0710KL

## M2 + M5 – Ideal diodes (Person A)

- [ ] TI LM74700-Q1 (ideal-diode controller): https://www.ti.com/lit/ds/symlink/lm74700-q1.pdf
- [ ] Pass MOSFETs Q1, Q2: TBD (≥ 60 V, ≤ 10 mΩ)
- [ ] Hold-up capacitor C4 (470 µF ≥ 63 V): TBD

## M3 – Charger (Person B)

- [ ] TI BQ24610: https://www.ti.com/lit/ds/symlink/bq24610.pdf

## M4 – Battery protection (Person B)

- [ ] TI BQ77915: https://www.ti.com/lit/ds/symlink/bq77915.pdf

## M6 + M7 – Output bucks and aux 3.3 V (Person A)

- [ ] TI LM76003 (M6a, M6b, M6c): https://www.ti.com/lit/ds/symlink/lm76003.pdf
- [ ] TI LMR36015 (M7): https://www.ti.com/lit/ds/symlink/lmr36015.pdf
- [ ] Inductors, output capacitors: TBD

## M8 – Sensing (Person C)

- [ ] TI INA226: https://www.ti.com/lit/ds/symlink/ina226.pdf
- [ ] TI INA3221: https://www.ti.com/lit/ds/symlink/ina3221.pdf

## M9 – MCU + BLE (Person C)

- [ ] TI CC2640R2F: https://www.ti.com/lit/ds/symlink/cc2640r2f.pdf

## Also useful (TI product pages: PSpice models, EVM user guides, design calculators)

For each TI IC, the product page `https://www.ti.com/product/<PART>` has a **Design & development** section with the PSpice model, the EVM user guide and any calculator. Save PSpice models in `hardware/simulation/<block>/models/`.

# M1 – Input protection: selected parts and LM5069 design (BOM v2, 4 Dec 2026)

Chain: J1 → F1 → D2 (TVS, bidirectional) → Q1 (P-FET reverse protection, D1 + R1 on gate) → L1 (CM choke) → C_in → Q2 + R_S (LM5069-2 hot-swap) → R_AC → VIN_P

Full M1 BOM is in `bom/DC_UPS_BOM_v2.xlsx` (v1 kept in `bom/archive/`). BOM refs are provisional and differ from the names used here:
J1→J3, F1→F2, D2 (TVS)→D1, Q1→Q5, D1 (Zener)→D7, R1 (gate)→R28, U1→U14, Q2→Q6, R_S→R27, R_AC→R1, R_PWR→R29, UVLO/OVLO R1–R4→R30–R33, R_PG→R34, C_TIMER→C14, D_out→D8.

## Selection rules (agreed)
1. Ratings with margin: voltage > 45 V worst case (TVS clamp), ~25 % current derating, enough breaking capacity; MOSFETs: SOA and R_DS(on).
2. In stock at Mouser IT / DigiKey IT.
3. Practical: solderable package (prefer leaded), known manufacturer, datasheet/models available.
4. Then the cheapest candidate (qty-1 price, Mouser/DigiKey IT).

## Selected parts v2 (prices qty 1, Mouser IT unless noted, 4 Dec 2026)

| Ref | Function | Part | Key specs | Price / stock |
|---|---|---|---|---|
| J1 | DC jack | Same Sky PJ-063BH | 2.5 × 5.5 mm, 8 A | €1.53, 6,555 |
| F1 | Fuse | Bel Fuse 0680L7000-05 | 7 A time-lag, 125 VDC, 2410 | €0.613, 4,003 |
| D2 | TVS | Würth 824521281 (WE-TVSP) | bidirectional, 28 V standoff, 45.4 V clamp, 600 W, SMB | €0.311, 990 |
| Q1 | Reverse P-FET | Vishay SQD50P06-15L_T4GE3 | −60 V, 15.5 mΩ, DPAK | €2.08, 13,948 |
| D1 | Gate Zener | onsemi MMSZ5242BT1G | 12 V, SOD-123 | €0.151, 8,548 |
| L1 | CM choke | Murata PLT10HH9016R0PNL | 6 A, 900 Ω @ 10 MHz, 100 VDC | €4.01, 1,051 |
| C_in | Ceramics ×2 (+1 on VIN_P) | TDK C3216X7R2A105K160AA | 1 µF 100 V 1206 | €0.675, 24,738 |
| C_damp | Damping electrolytic | Würth 865060753005 | 47 µF 63 V, Z ≤ 0.65 Ω @ 100 kHz, 5000 h | €0.613, 3,801 |
| U1 | Hot-swap controller | TI LM5069MM-2/NOPB | 9–80 V | DigiKey IT €4.69, 2,095 (Mouser 0) |
| Q2 | Hot-swap N-FET | Nexperia PSMN7R6-100BSEJ | 100 V, 7.6 mΩ, D2PAK | €3.79, 4,750 |
| R_S | Sense | Vishay WSL25128L000FEA | 8 mΩ 1 W 2512 | €1.54, 2,925 |
| R_AC | Charger input sense | Bourns CRA2512-FZ-R010ELF | 10 mΩ 3 W 2512 | €0.488, 107,189 |
| D_out | OUT clamp | Diodes Inc. B360A-13-F | 60 V 3 A Schottky, SMA | €0.48, 42,627 |

Rejected in the price pass: PJ-102BH (5 A – fails derating), Littelfuse 0408007.WR (32 VDC), Murata DLW5ATN500MQ2L choke (50 V rating, 50 Ω @ 100 MHz – too little margin/impedance), TDK ACM12V-701-2PL (cheaper, 8 A/80 V, but 0 stock until ~21 Dec 2026 – good backup), PSMN013-100YSE (cheaper €2.34 but LFPAK56, harder to hand-solder), Yageo PA2512 8 mΩ (not in stock).

## LM5069 calculator (TI Rev C) – v2 inputs
File: `docs/calculations/LM5069_Design_Calculator_DC_UPS_M1_v2.xlsx`.
V_IN 22.8 / 24 / 25 V; I_OUT(max) 5 A; C_LOAD 680 µF; T_A 50 °C; R_S 8 mΩ; Q2 PSMN7R6-100BSEJ, RθJA 40 °C/W, R_DS(on) 14 mΩ @ T_J; SOA (datasheet Fig. 4 read at 28 V): 100 µs 154 A, 1 ms 48 A, 10 ms 16 A, 100 ms 8 A, DC 4.2 A; P_LIM 20 W (R_PWR 20.0 kΩ); C_TIMER 470 nF; UVLO/OVLO option B: 95.3 k / 15.4 k / 47.5 k / 4.64 k; R_PG 10 k to 3V3.

## Results (v2)
- Current limit 6.06 / 6.88 / 7.69 A; circuit breaker ≈ 2× limit
- Q2 full-load loss 0.35 W, T_J ≈ 64 °C
- Start-up 12.5 ms typ; fault timer 22 ms; insertion delay 342 ms; retry 4.4 s
- SOA margin: start-up 15.7×, hot-short 11.7× (TI min 1.3×). With PSMN4R8-100BSEJ (alternative): 27× / 19.5×.
- UVLO on 18.8–21.2 V, off 17.6–18.3 V; OVLO off 27.5–28.7 V, on 26.1–28.1 V

## Design rules found
- Output bucks (M6) must be enabled only after the hot-swap start-up completes (EN default off + MCU delay, or gated by PGD/VBUS). With all outputs on at 14 V the FET cannot start (current margin −1.4 A at 20 W).
- Charger (M3) must have input blocking FETs so the battery cannot back-feed VIN_P (wrong ADAPTER_OK, live jack pins).
- If Q2 is swapped, re-run the LM5069 calculator with the new FET's SOA.

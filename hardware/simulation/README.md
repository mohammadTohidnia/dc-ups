# PSpice simulations

One small PSpice project per simulated block, using PSpice-ready parts (manufacturer models + `analog.olb` passives).
**Keep component values identical to the main schematic and to `bom/`.**

| Folder | Owner | What to simulate |
|---|---|---|
| `M1_input_protection/` | A | LM5069 hot-swap start-up, inrush, hot-short (if the model runs in OrCAD PSpice) |
| `M2_M5_switchover/` | A | Adapter removal and return: VBUS never below 15 V, M5 turn-on, inrush at re-plug |
| `M6_bucks/` | A | Each buck: output ripple, load step, start-up |
| `M7_aux_3v3/` | A | Aux buck start-up and load step |
| `M3_charger/` | B | CC/CV charge behaviour (behavioral model) |
| `M4_protection/` | B | Protection thresholds |

Save plots/screenshots of final results in each folder (`results/`) for the report.

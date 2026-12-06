# DC UPS – Electronic Systems Engineering project (PoliTo, A.Y. 2026/27)

General-purpose DC UPS: 24 V adapter + 5S1P Li-ion battery, outputs **12 V / 2 A, 9 V / 2 A, 5 V / 3 A** (57 W), no-break switchover with ideal diodes, TI CC2640R2F BLE monitoring.
Prof. Vincenzo Randazzo. Team: Seyed Milad Abedi Arzefooni, Mohammad Tohidnia, Jyotiraditya Satpathy.

**Start here:** `docs/project/PROJECT_GUIDE_DC_UPS.md` (decisions, calculations, block table, work split).

## Folder structure

```
dc-ups-prj/
├── README.md                  this file
├── .gitignore                 OrCAD / PSpice temporary files
├── hardware/
│   ├── main-board/            OrCAD project for the main board (M1–M10): .opj, .dsn, .brd
│   ├── battery-board/         OrCAD project for the battery holder board (B0)
│   ├── libraries/             shared symbols (.olb), footprints (.pad/.dra/.psm), 3D (.step)
│   └── simulation/            one PSpice project per simulated block (see its README)
├── firmware/                  S1 – CC2640R2F firmware
├── app/                       S2 – phone app (BLE client)
├── docs/
│   ├── project/               guide, selection rules, block notes, proposal, block diagram, battery document, slides
│   ├── calculations/          DC_UPS_calc.xlsx, LM5069 design calculator (+ archive/)
│   ├── datasheets/            one folder per block + DATASHEET_LINKS.md (download checklist)
│   └── report/                technical report and CAD movie
├── bom/                       current BOM (+ archive/ with older versions)
└── production/                Gerbers and drill files, one folder per release
```

## Block owners

| Person | Blocks |
|---|---|
| A – Power path | M1, M2, M5, M6a, M6b, M6c, M7 |
| B – Battery | B0, M3, M4 |
| C – Control & software | M8, M9, M10, S1, S2 |

## Rules

1. **No spaces or special characters** in file, folder, library or net names (OrCAD netlister).
2. **Versioned files:** `name_vN.xlsx`. When a new version is made, move the old one to the `archive/` folder next to it.
3. **Values must match** between `docs/calculations/`, `bom/`, the schematic and the PSpice projects. If one changes, update the others.
4. **OrCAD files are binary** (.dsn, .olb, .brd): they cannot be merged. One owner per file; take turns on the main board and announce it before editing.
5. If this folder becomes a Git repository: pull before you start working, push when you stop.

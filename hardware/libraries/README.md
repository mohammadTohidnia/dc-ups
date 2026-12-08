# Shared libraries

- `symbols/`  – Capture symbols (`.olb`) of downloaded parts (one `.olb` per part)
- `footprints/` – footprints (`.dra`, `.psm`), padstacks (`.pad`) and shapes (`.ssm`, `.fsm`)
- `step/` – 3D models (`.step`, `.stp`)

Same structure as the OrCAD workspace `libraries` folder (LAB2). Check every imported pinout and footprint against the datasheet before use.

## Adding parts (SnapMagic / Ultra Librarian / SamacSys)

OrCAD X always downloads into your own OrCAD folder
(`%HOME%\cdssetup\OrCAD_Capture\<version>\downloaded_parts`), not into the repo. So:

1. Place the part from Component Explorer as usual.
2. Double-click **`sync_downloaded_parts.bat`** (this folder). It copies new symbols, footprints and 3D models here.
   - Files already here and identical are skipped.
   - Files already here but different are **not** overwritten (a corrected footprint is kept) – the script lists them. Use `sync_downloaded_parts.bat -Force` only if the new download is the right one.
3. Commit `hardware/libraries` together with your schematic change.

## One-time setup on each PC (PCB Editor)

Setup → User Preferences → Paths → Library: add the repo folders to
- `psmpath` and `padpath`: `..\libraries\footprints`
- `steppath`: `..\libraries\step`

(relative to `hardware\main-board`, where the `.brd` is opened). Without this, PCB Editor cannot find footprints downloaded by another team member.

## Placing a part someone else already downloaded
No need to download it again: Place → Part → Add Library → pick its `.olb` in `hardware/libraries/symbols`.

## Rules
- Set **Manufacturer** and **Manufacturer Part Number** (BOM values) on the placed part in the schematic (Property Editor). The BOM reads these.
- Do not run "Update Cache" on downloaded parts – it can replace a symbol whose properties were edited.
- Fix a wrong footprint **here** (in the repo copy), commit it, and tell the team; never only in your local `downloaded_parts`.
- Use the BOM MPN even if the symbol came from an equivalent part (e.g. TVS: symbol SMBJ28CA, MPN Würth 824521281).
- No spaces in file names (OrCAD netlister). `step/SMBJ 28CA.step` came with a space from SnapMagic – keep the name as long as the footprint refers to it.

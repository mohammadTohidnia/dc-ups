<#
  sync_downloaded_parts.ps1  -  DC UPS project
  Copies parts downloaded by OrCAD X Component Explorer (SnapMagic, Ultra Librarian,
  SamacSys) from your OrCAD user folder into this repo:

    %HOME%\cdssetup\OrCAD_Capture\<version>\downloaded_parts\...
        *.olb                               -> hardware\libraries\symbols\
        *.dra *.psm *.pad *.ssm *.fsm *.bsm *.osm -> hardware\libraries\footprints\
        *.step *.stp                        -> hardware\libraries\step\

  Rules:
    - A file that is not in the repo yet is copied.
    - A file that is already in the repo and identical is skipped.
    - A file that is already in the repo but DIFFERENT is NOT overwritten
      (the repo copy may contain a corrected footprint). It is listed so you
      can check it. Run with -Force to overwrite those files.
    - *.orig backups and Ultra Librarian *.xml files are ignored.

  Use: double-click sync_downloaded_parts.bat after downloading parts,
       then commit hardware\libraries in Git.
#>
param([switch]$Force)

$ErrorActionPreference = 'Stop'
$libRoot = Split-Path -Parent $MyInvocation.MyCommand.Path      # ...\hardware\libraries

# Find the OrCAD user folder (HOME variable used by Cadence, then common defaults)
$candidates = @()
if ($env:HOME) { $candidates += $env:HOME }
$candidates += 'C:\SPB_Data'
if ($env:USERPROFILE) { $candidates += $env:USERPROFILE }

$sources = @()
foreach ($c in $candidates) {
    $capDir = Join-Path $c 'cdssetup\OrCAD_Capture'
    if (Test-Path -LiteralPath $capDir) {
        $sources += Get-ChildItem -LiteralPath $capDir -Directory |
            ForEach-Object { Join-Path $_.FullName 'downloaded_parts' } |
            Where-Object { Test-Path -LiteralPath $_ }
    }
    if ($sources.Count -gt 0) { break }
}

if ($sources.Count -eq 0) {
    Write-Host 'No downloaded_parts folder found.' -ForegroundColor Red
    Write-Host ('Looked in: ' + ($candidates -join ', '))
    Write-Host 'Check the HOME environment variable used by OrCAD X.'
    exit 1
}

$map = @{
    '.olb'  = 'symbols';
    '.dra'  = 'footprints'; '.psm' = 'footprints'; '.pad' = 'footprints';
    '.ssm'  = 'footprints'; '.fsm' = 'footprints'; '.bsm' = 'footprints'; '.osm' = 'footprints';
    '.step' = 'step';       '.stp' = 'step'
}

$copied = @(); $differs = @(); $same = 0

foreach ($src in $sources) {
    Write-Host "Source: $src"
    $files = Get-ChildItem -LiteralPath $src -Recurse -File |
        Where-Object { $_.FullName -notmatch '\\temp\\' -and $map.ContainsKey($_.Extension.ToLower()) }
    foreach ($f in $files) {
        $destDir  = Join-Path $libRoot $map[$f.Extension.ToLower()]
        if (-not (Test-Path -LiteralPath $destDir)) { New-Item -ItemType Directory -Path $destDir | Out-Null }
        $destFile = Join-Path $destDir $f.Name
        if (-not (Test-Path -LiteralPath $destFile)) {
            Copy-Item -LiteralPath $f.FullName -Destination $destFile
            $copied += "$($map[$f.Extension.ToLower()])\$($f.Name)"
        }
        else {
            $h1 = (Get-FileHash -LiteralPath $f.FullName -Algorithm SHA256).Hash
            $h2 = (Get-FileHash -LiteralPath $destFile  -Algorithm SHA256).Hash
            if ($h1 -eq $h2) { $same++ }
            elseif ($Force) {
                Copy-Item -LiteralPath $f.FullName -Destination $destFile -Force
                $copied += "$($map[$f.Extension.ToLower()])\$($f.Name)  (overwritten, -Force)"
            }
            else { $differs += "$($map[$f.Extension.ToLower()])\$($f.Name)" }
        }
    }
}

Write-Host ''
Write-Host ("Copied (new): {0}" -f $copied.Count) -ForegroundColor Green
$copied | ForEach-Object { Write-Host "   + $_" }
Write-Host ("Already in repo, identical: {0}" -f $same)
if ($differs.Count -gt 0) {
    Write-Host ("Different from the repo copy, NOT copied: {0}" -f $differs.Count) -ForegroundColor Yellow
    $differs | ForEach-Object { Write-Host "   ! $_" }
    Write-Host '   Check these. If the download is the right one, run: sync_downloaded_parts.bat -Force'
}
$spaces = $copied | Where-Object { $_ -match ' ' -and $_ -notmatch '-Force' }
if ($spaces) {
    Write-Host 'Warning: some file names contain spaces (OrCAD rule: no spaces). Check them:' -ForegroundColor Yellow
    $spaces | ForEach-Object { Write-Host "   $_" }
}
Write-Host ''
Write-Host 'Next: in Git, commit the hardware\libraries folder (e.g. "Add footprints for M1 parts").'

# Databasexporten med verktygen från claude-artifacts (dec 2026, ersätter ArtifactData list med out_dir).
# db_list med as_file ger en textfil med ett JSON-objekt per rad (id, data, version, updatedAt). Skriptet delar upp den i
# data\db-export\<kollektion>\<id>.json (bara data, som förut) och data\db-export\<kollektion>\_versions.json (id -> version, för ifVersion).
#   pwsh -NoProfile -File scripts/dbexport.ps1 -Collection assets -File <sökvägen från db_list>
param([Parameter(Mandatory)][string]$Collection, [Parameter(Mandatory)][string]$File, [string]$OutDir = (Join-Path $PSScriptRoot '../data/db-export'))
$ErrorActionPreference = 'Stop'
$enc = [Text.UTF8Encoding]::new($false)
$dir = Join-Path $OutDir $Collection; New-Item -ItemType Directory -Force $dir | Out-Null
$ver = [ordered]@{}; $n = 0
foreach ($line in [IO.File]::ReadAllLines($File, [Text.Encoding]::UTF8)) {
  $i = $line.IndexOf('{'); if ($i -lt 0) { continue }
  try { $o = $line.Substring($i) | ConvertFrom-Json } catch { continue }
  if (-not $o.id -or $null -eq $o.data) { continue }
  $id = [string]$o.id; if ($id -match '[\\/:*?"<>|]') { continue }
  [IO.File]::WriteAllText((Join-Path $dir "$id.json"), ($o.data | ConvertTo-Json -Depth 30 -Compress), $enc)
  $ver[$id] = $o.version; $n++
}
[IO.File]::WriteAllText((Join-Path $dir '_versions.json'), ($ver | ConvertTo-Json -Compress), $enc)
"$($Collection): $n dokument exporterade till $dir"

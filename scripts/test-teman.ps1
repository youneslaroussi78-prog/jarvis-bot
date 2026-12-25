# Tester för teman.ps1 (grafens bekräftelse, facit, planutkast) och temaplaner i paper.ps1 -Open. Påhittade dagscandles, rör aldrig riktig data.
# Kör:  powershell -ExecutionPolicy Bypass -File test-teman.ps1
$ErrorActionPreference = 'Stop'
$teman = Join-Path $PSScriptRoot 'teman.ps1'; $paper = Join-Path $PSScriptRoot 'paper.ps1'
$PSEXE = (Get-Process -Id $PID).Path; $root = Join-Path ([IO.Path]::GetTempPath()) "jarvis-tema-$([guid]::NewGuid().ToString('N').Substring(0, 8))"
$enc = [Text.UTF8Encoding]::new($false); $T0 = 1780000000; $script:pass = 0; $script:fail = 0
function W($f, $o) { [IO.File]::WriteAllText($f, ($o | ConvertTo-Json -Depth 12 -Compress), $enc) }
function ReadJ($f) { Get-Content $f -Raw -Encoding UTF8 | ConvertFrom-Json }
function Res($name, [scriptblock]$check) { try { $m = & $check; if ($m) { throw $m }; "OK  $name"; $script:pass++ } catch { "FEL $($name): $($_.Exception.Message)"; $script:fail++ } }
# dagscandles: växelvis +1,5 % och −0,7 % (upptrend) eller tvärtom (nedtrend)
function Days([int]$n, [double]$up, [double]$dn) { $c = 100.0; $o = @(); for ($i = 0; $i -lt $n; $i++) { $p = $c; $c = $c * $(if ($i % 2 -eq 0) { 1 + $up } else { 1 - $dn }); $o += , @(($T0 + 86400 * $i), $p, ([math]::Max($p, $c) * 1.004), ([math]::Min($p, $c) * 0.996), $c) }; $o }
function Setup($name, $bars, $ideas) {
  $d = Join-Path $root $name; New-Item -ItemType Directory -Force (Join-Path $d 'teman'), (Join-Path $d 'paper') | Out-Null
  W (Join-Path $d 'UPP.json') @{ bars = @($bars); currency = 'USD' }
  W (Join-Path $d 'teman/teman.json') @{ at = 'x'; themes = @(@{ id = 'tema-test'; title = 'Testtema'; created = '2026-05-01'; status = 'aktiv'; event = 'e'; chain = @('a', 'b'); ideas = @($ideas) }) }
  $d
}
$idea = @{ symbol = 'UPP'; ysym = 'UPP'; name = 'Upp AB'; side = 'long'; order = 2; why = 'leverantör'; confidence = 'medel'; horizonWeeks = 4 }
$up = Days 160 0.015 0.007; $nowT = $T0 + 86400 * 160

# 1. upptrend nära 20-dagarstoppen: köpidén är redo, betyg A, nivåer 2 ATR och 2R/3R
$d = Setup 'redo-kop' $up @($idea)
$null = & $PSEXE -NoProfile -ExecutionPolicy Bypass -File $teman -Check -DataDir $d -BarsDir $d -NowT $nowT
$x = (ReadJ (Join-Path $d 'teman/db-teman.json')).themes[0].ideas[0]
Res 'redo-kop' { $t = $x.tech; if (-not $t.ready -or $t.grade -ne 'A') { "ska vara redo A: $($t.grade) $($t.note)" } elseif ([double]$t.entry -le [double]$t.hi20) { 'entry ska ligga över 20-dagarstoppen' } elseif ([math]::Abs(([double]$t.t1 - [double]$t.entry) - 2 * ([double]$t.entry - [double]$t.stop)) -gt 0.05) { 'mål 1 ska vara 2R' } }
Res 'facit-start' { $f = ReadJ (Join-Path $d 'teman/facit.json'); $k = @($f.items.PSObject.Properties)[0].Value; if ([int64]$k.t0 -ne $nowT -or $null -ne $k.d7) { 'första kursen ska sparas, d7 tom' } }
# 2. samma graf, blankningsidé: trenden bekräftar inte
$d2 = Setup 'blanka-upptrend' $up @(@{ symbol = 'UPP'; ysym = 'UPP'; side = 'short'; order = 1; why = 'x'; confidence = 'hög' })
$null = & $PSEXE -NoProfile -ExecutionPolicy Bypass -File $teman -Check -DataDir $d2 -BarsDir $d2 -NowT $nowT
Res 'blanka-upptrend' { $t = (ReadJ (Join-Path $d2 'teman/db-teman.json')).themes[0].ideas[0].tech; if ($t.ready -or $t.grade -ne 'C' -or $t.note -notmatch 'trenden') { "ska inte vara redo: $($t.grade) $($t.note)" } }
# 3. facit efter 7 dagar: kursen 7 dagar efter första kursen, i idéns riktning
$d3 = Setup 'facit-7' $up @($idea); $t0 = $T0 + 86400 * 140; $p0 = [double]$up[140][4]; $p7 = [double]$up[147][4]
W (Join-Path $d3 'teman/facit.json') @{ at = 'x'; items = @{ 'tema-test|UPP|long' = @{ themeId = 'tema-test'; symbol = 'UPP'; ysym = 'UPP'; side = 'long'; order = 2; confidence = 'medel'; t0 = $t0; p0 = $p0; retNow = 0; d7 = $null; d30 = $null } } }
$null = & $PSEXE -NoProfile -ExecutionPolicy Bypass -File $teman -Check -DataDir $d3 -BarsDir $d3 -NowT $nowT
Res 'facit-7' { $db = ReadJ (Join-Path $d3 'teman/db-teman.json'); $f = $db.themes[0].ideas[0].facit; $want = [math]::Round(($p7 / $p0 - 1) * 100, 2); if ([double]$f.d7 -ne $want -or $null -ne $f.d30) { "d7 $($f.d7) ska vara $want och d30 tom" } elseif ($db.stats.order.'2'.d7.n -ne 1) { 'facit per ordning ska räkna idén' } }
# 4. felaktig idé hoppas över och skrivs ut
$d4 = Setup 'fel-ide' $up @(@{ symbol = 'UPP'; ysym = 'UPP'; side = 'long'; order = 5; why = ''; confidence = 'kanske' })
$o4 = (& $PSEXE -NoProfile -ExecutionPolicy Bypass -File $teman -Check -DataDir $d4 -BarsDir $d4 -NowT $nowT) -join "`n"
Res 'fel-ide' { if ($o4 -notmatch 'FEL i teman.json' -or @((ReadJ (Join-Path $d4 'teman/db-teman.json')).themes[0].ideas).Count) { 'felaktig idé ska skrivas ut och hoppas över' } }
# 5. planutkast och paper.ps1 -Open: utkastet nekas, granskad plan med earningsDays läggs, utan earningsDays nekas
$null = & $PSEXE -NoProfile -ExecutionPolicy Bypass -File $teman -Plans -DataDir $d -BarsDir $d -NowT $nowT
$pf = Get-ChildItem (Join-Path $d 'paper') -Filter 'plan-tema-*.json' | Select-Object -First 1
Res 'planutkast' { if (-not $pf) { 'inget planutkast' } else { $p = (ReadJ $pf.FullName | ForEach-Object { $_ } | Select-Object -First 1); if ($p.thesis -notmatch 'UTKAST' -or $p.theme -ne 'Testtema' -or $p.horizon -ne 'swing' -or $p.id -ne 'tema-upp') { 'utkastet ska vara märkt UTKAST, swing, med temat' } } }
W (Join-Path $d 'scan.json') @{ regime = 'Neutral'; candidates = @(); soon = @() }
W (Join-Path $d 'paper/ledger.json') @{ v = 1; created = 'test'; start = 100000; currency = 'SEK'; trades = @(); equity = @(); lessons = @(); events = @() }
W (Join-Path $d 'paper/makrokalender.json') @{ events = @() }
function OpenPlan($p) { $f = Join-Path $d 'paper/plan-x.json'; [IO.File]::WriteAllText($f, (ConvertTo-Json -InputObject @($p) -Depth 8), $enc); (& $PSEXE -NoProfile -ExecutionPolicy Bypass -File $paper -Open tema-upp -Plan $f -DataDir (Join-Path $d 'paper') -BarsDir $d -NowT $nowT -ScanFile (Join-Path $d 'scan.json')) -join "`n" }
$p = (ReadJ $pf.FullName | ForEach-Object { $_ } | Select-Object -First 1)
$o5 = OpenPlan $p
Res 'open-utkast-nekas' { if ($o5 -notmatch 'NEJ.*utkast') { "utkastet ska nekas: $o5" } }
$p.thesis = 'Granskad temaplan.'; $o6 = OpenPlan $p
Res 'open-utan-rapportdatum' { if ($o6 -notmatch 'NEJ.*earningsDays') { "plan utan earningsDays ska nekas: $o6" } }
$p.earningsDays = 40; $o7 = OpenPlan $p
Res 'open-temaplan' { $L = ReadJ (Join-Path $d 'paper/ledger.json'); $t = @($L.trades)[0]; if ($o7 -notmatch 'JA' -or $t.strategy -ne 'tema' -or $t.sector -ne 'Tema: Testtema' -or $t.mgmt -ne 'r1trail') { "temaplanen ska läggas som strategi tema: $o7" } }
Remove-Item -Recurse -Force $root -ErrorAction SilentlyContinue
"Tester: $($script:pass) av $($script:pass + $script:fail) godkända"
if ($script:fail) { exit 1 }

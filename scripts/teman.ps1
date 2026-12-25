# Teman och följdkedjor (YL 2026-12-25). Pappershandel, inga riktiga order.
# Morgonscannen läser nyheterna, jämför med references\scenarier.md och skriver data\teman\teman.json:
#   { at, themes: [ { id, title, created "ÅÅÅÅ-MM-DD", status "aktiv"|"stängd", scenario, event, sources [url], chain ["steg", ...],
#       ideas: [ { symbol, ysym, name, side "long"|"short", order 1|2|3, why, exposure, confidence "hög"|"medel"|"låg", horizonWeeks, invalidation } ],
#       review } ] }
# Det här skriptet:
#   -Check  hämtar dagsdata för varje idé, kollar om grafen bekräftar (trend åt temats håll och nära utbrott ur 20-dagarsrangen),
#           räknar facit (utfall efter 7 och 30 dagar, per ordning och säkerhet) och skriver data\teman\db-teman.json (→ meta/teman)
#   -Plans  skriver planutkast (UTKAST) för de idéer som är redo till data\paper\plan-tema-<tid>.json; Jarvis granskar och kör paper.ps1 -Open
param([switch]$Check, [switch]$Plans, [string]$DataDir, [string]$BarsDir, [int64]$NowT = 0)
$ErrorActionPreference = 'Stop'
$data = if ($DataDir) { $DataDir } else { Join-Path $PSScriptRoot '../data' }
$tdir = Join-Path $data 'teman'; if (-not (Test-Path $tdir)) { New-Item -ItemType Directory -Force $tdir | Out-Null }
if (-not $NowT) { $NowT = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds() }
$enc = [Text.UTF8Encoding]::new($false)
function Save($f, $o) { [IO.File]::WriteAllText($f, ($o | ConvertTo-Json -Depth 12 -Compress), $enc) }
function N($v) { if ($null -eq $v -or "$v" -eq '') { return [double]::NaN }; try { [double]$v } catch { [double]::NaN } }
function Ok([double]$v) { -not ([double]::IsNaN($v) -or [double]::IsInfinity($v)) }
function Txt($v) { if ($null -eq $v) { '' } else { ([string]$v).Trim() } }
function RoundTo([double]$v, [int]$d) { [math]::Round($v, $d) }
function DecOf([double]$p) { if ($p -ge 1) { 2 } elseif ($p -ge 0.01) { 4 } else { 6 } }
function Ema($a, [int]$n) { $k = 2 / ($n + 1); $e = $a[0]; for ($i = 1; $i -lt $a.Count; $i++) { $e = $a[$i] * $k + $e * (1 - $k) }; $e }
function Sma($a, [int]$n) { if ($a.Count -lt $n) { return [double]::NaN }; ($a[($a.Count - $n)..($a.Count - 1)] | Measure-Object -Average).Average }
function Atr($h, $l, $c, [int]$n) { $tr = @(); for ($i = 1; $i -lt $c.Count; $i++) { $tr += [math]::Max($h[$i] - $l[$i], [math]::Max([math]::Abs($h[$i] - $c[$i - 1]), [math]::Abs($l[$i] - $c[$i - 1]))) }; Sma $tr $n }
function Rsi($c, [int]$n) { $g = 0.0; $l = 0.0; $s = [math]::Max(1, $c.Count - 100)
  for ($i = $s; $i -lt $c.Count; $i++) { $d = $c[$i] - $c[$i - 1]; $up = [math]::Max($d, 0); $dn = [math]::Max(-$d, 0); if ($i -lt $s + $n) { $g += $up / $n; $l += $dn / $n } else { $g = ($g * ($n - 1) + $up) / $n; $l = ($l * ($n - 1) + $dn) / $n } }
  if ($l -eq 0) { 100 } else { 100 - 100 / (1 + $g / $l) } }
# marknad efter Yahoo-symbolens ändelse
$SUF = [ordered]@{ '.ST' = 'Sverige'; '.OL' = 'Norge'; '.CO' = 'Danmark'; '.HE' = 'Finland'; '.DE' = 'Tyskland'; '.PA' = 'Frankrike'; '.AS' = 'Nederländerna'; '.SW' = 'Schweiz'; '.L' = 'Storbritannien'; '.MI' = 'Italien'; '.MC' = 'Spanien'; '.TO' = 'Kanada'; '=F' = 'Råvaror'; '-USD' = 'Krypto' }
function MarketOf([string]$y) { foreach ($k in $SUF.Keys) { if ($y.EndsWith($k)) { return $SUF[$k] } }; 'USA' }
$CCY = @{ 'Sverige' = 'SEK'; 'Norge' = 'NOK'; 'Danmark' = 'DKK'; 'Finland' = 'EUR'; 'Tyskland' = 'EUR'; 'Frankrike' = 'EUR'; 'Nederländerna' = 'EUR'; 'Italien' = 'EUR'; 'Spanien' = 'EUR'; 'Schweiz' = 'CHF'; 'Storbritannien' = 'GBX'; 'Kanada' = 'CAD'; 'Råvaror' = 'USD'; 'Krypto' = 'USD'; 'USA' = 'USD' }
$BARS = @{}
function Daily([string]$y) {
  if ($BARS.ContainsKey($y)) { return $BARS[$y] }
  if ($BarsDir) { $o = Get-Content (Join-Path $BarsDir "$y.json") -Raw -Encoding UTF8 | ConvertFrom-Json; $r = @{ bars = @($o.bars); currency = $o.currency } }
  else {
    $res = (Invoke-RestMethod -Uri "https://query2.finance.yahoo.com/v8/finance/chart/$([uri]::EscapeDataString($y))?range=1y&interval=1d" -Headers @{ 'User-Agent' = 'Mozilla/5.0' } -TimeoutSec 30).chart.result[0]
    $q = $res.indicators.quote[0]; $out = @()
    for ($i = 0; $i -lt $res.timestamp.Count; $i++) { if ($null -eq $q.close[$i] -or $null -eq $q.high[$i]) { continue }; $out += , @([int64]$res.timestamp[$i], [double]$q.open[$i], [double]$q.high[$i], [double]$q.low[$i], [double]$q.close[$i]) }
    $r = @{ bars = $out; currency = [string]$res.meta.currency }
  }
  if ($r.currency -eq 'GBp') { $r.currency = 'GBX' }
  $BARS[$y] = $r; $r
}
# Grafens bekräftelse för en idé: trenden åt temats håll (pris mot EMA20, EMA20 mot EMA50, 200-dagars) och nära utbrott ur 20-dagarsrangen.
# Nivåer: entry strax bortom 20-dagarstoppen (botten för blankning), stopp 2 ATR bort, mål 2R och 3R (avsluten sköts av paper.ps1: halva vid +1R).
function Tech($idea) {
  $B = Daily $idea.ysym; $bs = @($B.bars)
  if ($bs.Count -lt 60) { return [ordered]@{ ok = $false; ready = $false; grade = 'C'; note = "för lite historik ($($bs.Count) dagar)" } }
  $h = @($bs | ForEach-Object { [double]$_[2] }); $l = @($bs | ForEach-Object { [double]$_[3] }); $c = @($bs | ForEach-Object { [double]$_[4] })
  $last = $c[-1]; $e20 = Ema $c 20; $e50 = Ema $c 50; $s200 = Sma $c 200; $atr = Atr $h $l $c 14; $rsi = Rsi $c 14
  $n0 = $bs.Count - 20; $hi20 = ($h[$n0..($bs.Count - 1)] | Measure-Object -Maximum).Maximum; $lo20 = ($l[$n0..($bs.Count - 1)] | Measure-Object -Minimum).Minimum
  $sh = $idea.side -eq 'short'; $g = if ($sh) { -1 } else { 1 }; $dec = DecOf $last
  $trend = if ($sh) { $last -lt $e20 -and $e20 -lt $e50 } else { $last -gt $e20 -and $e20 -gt $e50 }
  $strong = (-not (Ok $s200)) -or $(if ($sh) { $last -lt $s200 } else { $last -gt $s200 })
  $entry = if ($sh) { $lo20 - 0.1 * $atr } else { $hi20 + 0.1 * $atr }
  $stop = $entry - $g * 2 * $atr; $risk = [math]::Abs($entry - $stop)
  $dist = $g * ($entry - $last) / $last * 100; $stopPct = $risk / $entry * 100
  $grade = if ($trend -and $strong -and $idea.confidence -ne 'låg') { 'A' } elseif ($trend) { 'B' } else { 'C' }
  $why = @()
  if (-not $trend) { $why += "trenden bekräftar inte än (pris $(RoundTo $last $dec), EMA20 $(RoundTo $e20 $dec), EMA50 $(RoundTo $e50 $dec))" }
  if ($dist -gt 4) { $why += "$(RoundTo $dist 1) % kvar till utbrottet" }
  if ($dist -lt -1) { $why += "utbrottet har redan gått $(RoundTo (-$dist) 1) % förbi, vänta på en rekyl och ny range" }
  if ($stopPct -gt 8) { $why += "för volatil (stopp $(RoundTo $stopPct 1) % bort, högst 8 %)" }
  if (-not $sh -and $rsi -gt 78) { $why += "överköpt (RSI $(RoundTo $rsi 0))" }
  if ($sh -and $rsi -lt 30) { $why += "översåld (RSI $(RoundTo $rsi 0)), blanka inte" }
  $ready = $grade -in 'A', 'B' -and -not $why.Count
  [ordered]@{ ok = $true; ready = $ready; grade = $grade; price = (RoundTo $last $dec); dec = $dec; currency = $B.currency; trend = $trend; strong = $strong
    ema20 = (RoundTo $e20 $dec); ema50 = (RoundTo $e50 $dec); sma200 = $(if (Ok $s200) { RoundTo $s200 $dec } else { $null }); atr = (RoundTo $atr $dec); rsi = (RoundTo $rsi 0)
    hi20 = (RoundTo $hi20 $dec); lo20 = (RoundTo $lo20 $dec); entry = (RoundTo $entry $dec); stop = (RoundTo $stop $dec); t1 = (RoundTo ($entry + $g * 2 * $risk) $dec); t2 = (RoundTo ($entry + $g * 3 * $risk) $dec)
    distPct = (RoundTo $dist 1); stopPct = (RoundTo $stopPct 1); note = $(if ($ready) { "redo: $(if ($sh) { 'blankning under' } else { 'köp över' }) $(RoundTo $entry $dec)" } else { $why -join '; ' }) }
}

$tf = Join-Path $tdir 'teman.json'
if (-not (Test-Path $tf)) { Save $tf ([ordered]@{ at = $null; themes = @() }); 'Inga teman än: teman.json skapad (tom).' }
$T = Get-Content $tf -Raw -Encoding UTF8 | ConvertFrom-Json
$themes = @($T.themes | Where-Object { $_ })
# kontroll av temafilen: fel idéer hoppas över och skrivs ut
$errs = @()
foreach ($th in $themes) {
  if (-not (Txt $th.id) -or -not (Txt $th.title)) { $errs += 'ett tema saknar id eller title'; continue }
  if (@($th.chain | Where-Object { Txt $_ }).Count -lt 2) { $errs += "$($th.id): kedjan ska ha minst två steg" }
  foreach ($i in @($th.ideas)) {
    $bad = @(); if (-not (Txt $i.ysym)) { $bad += 'ysym' }; if ($i.side -notin 'long', 'short') { $bad += 'side' }; if ([int](N $i.order) -notin 1, 2, 3) { $bad += 'order 1–3' }
    if (-not (Txt $i.why)) { $bad += 'why' }; if ($i.confidence -notin 'hög', 'medel', 'låg') { $bad += 'confidence hög/medel/låg' }
    if ($bad.Count) { $errs += "$($th.id)/$($i.symbol): saknar $($bad -join ', ')"; $i | Add-Member -Force skip $true }
  }
}
foreach ($e in $errs) { "FEL i teman.json: $e" }

# facit: första kursen när idén syns, sedan utfallet efter 7 och 30 dagar i idéns riktning
$ff = Join-Path $tdir 'facit.json'; $F = [ordered]@{}
if (Test-Path $ff) { foreach ($p in (Get-Content $ff -Raw -Encoding UTF8 | ConvertFrom-Json).items.PSObject.Properties) { $F[$p.Name] = $p.Value } }
function CloseAt($bs, [int64]$t) { foreach ($b in $bs) { if ([int64]$b[0] -ge $t) { return [double]$b[4] } }; [double]::NaN }

$out = @(); $ready = @()
if ($Check -or $Plans) {
  foreach ($th in $themes) {
    if (-not (Txt $th.id)) { continue }
    $act = $th.status -ne 'stängd'
    $ideasOut = @()
    foreach ($i in @($th.ideas)) {
      if ($i.skip) { continue }
      $key = "$($th.id)|$($i.ysym)|$($i.side)"; $fx = $F[$key]
      $needFacit = $null -eq $fx -or $null -eq $fx.d30
      if (-not $act -and -not $needFacit) { $ideasOut += [ordered]@{ idea = $i; tech = $null; facit = $fx }; continue }
      try { $tech = Tech $i } catch { $tech = [ordered]@{ ok = $false; ready = $false; grade = 'C'; note = "ingen data eller fel i beräkningen ($($_.Exception.Message), rad $($_.InvocationInfo.ScriptLineNumber))" } }
      $g = if ($i.side -eq 'short') { -1 } else { 1 }
      if ($tech.ok) {
        $bs = @((Daily $i.ysym).bars); $last = [double]$bs[-1][4]
        if ($null -eq $fx) {
          if ($act) { $fx = [pscustomobject][ordered]@{ themeId = $th.id; theme = $th.title; symbol = $i.symbol; ysym = $i.ysym; side = $i.side; order = [int]$i.order; confidence = $i.confidence; t0 = $NowT; p0 = $last; retNow = 0.0; d7 = $null; d30 = $null }; $F[$key] = $fx }
        } else {
          $fx.retNow = RoundTo ($g * ($last / [double]$fx.p0 - 1) * 100) 2
          foreach ($d in 7, 30) { $k = "d$d"; if ($null -eq $fx.$k -and $NowT -ge [int64]$fx.t0 + $d * 86400) { $px = CloseAt $bs ([int64]$fx.t0 + $d * 86400); if (Ok $px) { $fx.$k = RoundTo ($g * ($px / [double]$fx.p0 - 1) * 100) 2 } } }
        }
      }
      $ideasOut += [ordered]@{ idea = $i; tech = $tech; facit = $fx }
      if ($act -and $tech.ready) { $ready += [ordered]@{ theme = $th; idea = $i; tech = $tech } }
    }
    # pwsh 7 kan ha gjort om datumet till DateTime vid inläsningen
    $cd = if ($th.created -is [datetime]) { $th.created.Date } elseif (Txt $th.created) { try { [datetime]::ParseExact(([string]$th.created).Substring(0, 10), 'yyyy-MM-dd', $null) } catch { $null } } else { $null }
    $ageD = if ($cd) { [math]::Round(($NowT - [DateTimeOffset]::new($cd, [TimeSpan]::Zero).ToUnixTimeSeconds()) / 86400) } else { $null }
    $maxW = (@($th.ideas | ForEach-Object { N $_.horizonWeeks } | Where-Object { Ok $_ }) + @(4) | Measure-Object -Maximum).Maximum
    $old = $act -and $null -ne $ageD -and $ageD -gt $maxW * 7 + 7
    $out += [ordered]@{ id = $th.id; title = $th.title; created = $(if ($cd) { $cd.ToString('yyyy-MM-dd') } else { $th.created }); status = $th.status; scenario = $th.scenario; event = $th.event; sources = @($th.sources); chain = @($th.chain); review = $th.review; ageDays = $ageD; old = $old
      ideas = @($ideasOut | ForEach-Object { $x = $_.idea; [ordered]@{ symbol = $x.symbol; ysym = $x.ysym; name = $x.name; side = $x.side; order = [int]$x.order; why = $x.why; exposure = $x.exposure; confidence = $x.confidence; horizonWeeks = $x.horizonWeeks; invalidation = $x.invalidation; tech = $_.tech
        facit = $(if ($_.facit) { [ordered]@{ retNow = $_.facit.retNow; d7 = $_.facit.d7; d30 = $_.facit.d30; since = $(if ($_.facit.t0) { [DateTimeOffset]::FromUnixTimeSeconds([int64]$_.facit.t0).ToString('yyyy-MM-dd') } else { $null }) } } else { $null }) } }) }
    if ($old) { "GAMMALT TEMA: $($th.id) är $ageD dagar (horisont $maxW veckor): stäng det (status stängd, review) eller förnya kedjan." }
  }
  Save $ff ([ordered]@{ at = [DateTimeOffset]::FromUnixTimeSeconds($NowT).ToString('yyyy-MM-ddTHH:mm:ssZ'); items = $F })
  # facit per ordning och säkerhet: andel rätt riktning och snitt i procent efter 7 och 30 dagar
  $stats = [ordered]@{}
  foreach ($dim in 'order', 'confidence') { $m = [ordered]@{}
    foreach ($grp in (@($F.Values) | Group-Object { [string]$_.$dim })) { $r = [ordered]@{ n = $grp.Count }
      foreach ($k in 'd7', 'd30') { $v = @($grp.Group | Where-Object { $null -ne $_.$k } | ForEach-Object { [double]$_.$k }); $r[$k] = $(if ($v.Count) { [ordered]@{ n = $v.Count; hit = [math]::Round(@($v | Where-Object { $_ -gt 0 }).Count / $v.Count * 100); avg = (RoundTo (($v | Measure-Object -Average).Average) 2) } } else { $null }) }
      $m[$grp.Name] = $r }
    $stats[$dim] = $m }
  $db = [ordered]@{ at = [DateTimeOffset]::FromUnixTimeSeconds($NowT).ToString('yyyy-MM-ddTHH:mm:ssZ'); active = @($out | Where-Object { $_.status -ne 'stängd' }).Count; ready = $ready.Count; themes = @($out); stats = $stats }
  Save (Join-Path $tdir 'db-teman.json') $db
  "--- teman: $(@($out).Count) ($($db.active) aktiva), idéer redo: $($ready.Count) ---"
  foreach ($t in $out) { if ($t.status -eq 'stängd') { continue }; "TEMA $($t.title)"
    foreach ($x in $t.ideas) { $te = $x.tech; "  {0} {1,-6} {2,-12} ordning {3} {4,-5} | {5}" -f $(if ($te -and $te.ready) { '*' } else { ' ' }), $x.side, $x.symbol, $x.order, $(if ($te) { $te.grade } else { '-' }), $(if ($te) { $te.note } else { '' }) } }
}

if ($Plans) {
  if (-not $ready.Count) { 'Inga temaidéer redo, inga planutkast.'; return }
  $pl = foreach ($r in $ready) { $th = $r.theme; $i = $r.idea; $te = $r.tech; $sh = $i.side -eq 'short'; $mk = MarketOf $i.ysym
    $ccy = if (Txt $te.currency) { $te.currency } else { $CCY[$mk] }
    # förslag på andel av kapitalet: stoppet kostar cirka 1,5 % av portföljen för A och 1 % för B; Jarvis justerar efter läget
    $allocD = [math]::Max(1, [math]::Min(100, [math]::Round($(if ($te.grade -eq 'A') { 1.5 } else { 1.0 }) / [double]$te.stopPct * 100, 0)))
    $sid = ($i.symbol -replace '[^A-Za-z0-9]', '').ToLower(); if (-not $sid) { $sid = ($i.ysym -replace '[^A-Za-z0-9]', '').ToLower() }
    [ordered]@{ id = "tema-$sid"; horizon = 'swing'; side = $i.side; product = @{ type = 'underliggande' }; fractional = ($mk -eq 'Krypto'); theme = $th.title; themeId = $th.id; order = [int]$i.order
      symbol = $i.symbol; name = $i.name; ysym = $i.ysym; market = $mk; currency = $ccy; dec = $te.dec; entry = $te.entry; stop = $te.stop; t1 = $te.t1; t2 = $te.t2
      grade = $te.grade; rsi = $te.rsi; earningsDays = $null; allocPct = $allocD
      thesis = "Tema: $($th.title). Kedja: $((@($th.chain) | Where-Object { Txt $_ }) -join ' → '). Idé (ordning $($i.order), säkerhet $($i.confidence)): $($i.why)$(if (Txt $i.exposure) { " Exponering: $($i.exposure)." }) UTKAST: läs nyheterna, fyll earningsDays och skriv om thesis, events och against."
      htf = "Dagstrend $(if ($sh) { 'ned' } else { 'upp' }): pris $($te.price), EMA20 $($te.ema20), EMA50 $($te.ema50)$(if ($null -ne $te.sma200) { ", 200-dagars $($te.sma200)" })."
      level = "20-dagarsrangen $($te.lo20)–$($te.hi20), ATR $($te.atr)."
      confluence = @("Följdkedja: ordning $($i.order), säkerhet $($i.confidence)", "Trend: pris $(if ($sh) { 'under' } else { 'över' }) EMA20 och EMA50$(if ($te.strong) { ' och 200-dagars' })", "Utbrott ur 20-dagarsrangen $(if ($sh) { 'nedåt' } else { 'uppåt' })")
      trigger = "$(if ($sh) { 'Blanka' } else { 'Köp' }) vid BOS $(if ($sh) { 'under' } else { 'över' }) $($te.entry) (20-dagars$(if ($sh) { 'botten' } else { 'toppen' }))"
      invalidation = $(if (Txt $i.invalidation) { "$($i.invalidation); i grafen $(if ($sh) { 'över' } else { 'under' }) $($te.stop)" } else { "$(if ($sh) { 'Över' } else { 'Under' }) $($te.stop) är läget fel" })
      against = @('Kedjan kan redan vara inprisad av marknaden', 'Nyheten kan vända eller visa sig mindre än väntat')
      events = 'Kontrollera rapportdatum (Twelve Data get_earnings) och makrokalendern; skriv earningsDays.'; correlation = 'Högst två idéer per tema (sektorgränsen i paper.ps1).'
      exit = 'Halva vid +1R, stoppet till break-even och sedan 1R bakom; resten vid mål 2 eller efter 21 dagar.'
      gates = [ordered]@{ htf = $true; events = $true; confluence = $true; discount = $true; bos = $true; stop = $true; rr = $true; invalidation = $true; risk = $true } } }
  $stamp = [DateTimeOffset]::FromUnixTimeSeconds($NowT).ToLocalTime().ToString('yyyyMMdd-HHmm')
  $pf = Join-Path $data "paper/plan-tema-$stamp.json"; [IO.File]::WriteAllText($pf, (ConvertTo-Json -InputObject @($pl) -Depth 6), [Text.UTF8Encoding]::new($true)); "planutkast -> $pf"
}

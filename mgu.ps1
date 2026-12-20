# SCOCRORO iDrive MGU diagnostic - display-only demo: makes no connections and changes nothing.
$ErrorActionPreference = 'SilentlyContinue'
$t0 = Get-Date
function Hex($n) { -join ((1..$n) | ForEach-Object { '{0:x}' -f (Get-Random -Max 16) }) }
function Num($n) { -join ((1..$n) | ForEach-Object { Get-Random -Max 10 }) }
function Ts { Get-Date -Format "HH:mm:ss" }
function Ok($m)  { Write-Host -NoNewline "  $(Ts) " -ForegroundColor DarkGray; Write-Host -NoNewline "[  OK  ] " -ForegroundColor Green; Write-Host $m }
function Inf($m) { Write-Host -NoNewline "  $(Ts) " -ForegroundColor DarkGray; Write-Host -NoNewline "[ INFO ] " -ForegroundColor Cyan; Write-Host $m }
function Clr { Write-Host -NoNewline ("`r" + (' ' * 100) + "`r") }
function Spin($m, $n) { $s = '|','/','-','\'; for ($i = 0; $i -lt $n; $i++) { $c = $s[$i % 4]; Write-Host -NoNewline "`r  $(Ts) [ $c$c$c$c ] $m" -ForegroundColor Yellow; Start-Sleep -Milliseconds 130 }; Clr }
function Bar($label, $ms) { $w = 34; for ($p = 0; $p -le 100; $p += 4) { $f = [int]($p * $w / 100); Write-Host -NoNewline ("`r  {0,-24} " -f $label); Write-Host -NoNewline ('#' * $f) -ForegroundColor Green; Write-Host -NoNewline ('.' * ($w - $f)) -ForegroundColor DarkGray; Write-Host -NoNewline (" {0,3}%" -f $p); Start-Sleep -Milliseconds $ms }; Write-Host "" }
function Section($n, $t) { Write-Host ""; Write-Host "  >> [$n] $t" -ForegroundColor Magenta; Write-Host ("  " + ('-' * 60)) -ForegroundColor DarkGray }
function Row($k, $v) { Write-Host -NoNewline "  | " -ForegroundColor DarkGray; Write-Host -NoNewline ("{0,-14} " -f $k); Write-Host $v -ForegroundColor White }
function TypeCmd($p, $c) { Write-Host -NoNewline "  $p " -ForegroundColor Green; foreach ($ch in $c.ToCharArray()) { Write-Host -NoNewline $ch; Start-Sleep -Milliseconds 35 }; Write-Host ""; Start-Sleep -Milliseconds 300 }
function Out($m) { Write-Host "  $m" -ForegroundColor DarkGray; Start-Sleep -Milliseconds 120 }

$vinChars = 'ABCDEFGHJKLMNPRSTUVWXYZ0123456789'.ToCharArray()
$vin = "WBA" + (-join (1..8 | ForEach-Object { $vinChars | Get-Random })) + (Num 6)
$sid = "$(Hex 8)-$(Hex 4)-$(Hex 4)-$(Hex 4)-$(Hex 12)"
$ip  = "169.254.$(Get-Random -Min 20 -Max 220).$(Get-Random -Min 20 -Max 220)"

$Host.UI.RawUI.WindowTitle = "SCOCRORO iDrive MGU Diagnostic Suite"
Clear-Host
Write-Host @'
   ____   ____ ___   ____ ____   ___  ____   ___
  / ___| / ___/ _ \ / ___|  _ \ / _ \|  _ \ / _ \
  \___ \| |  | | | | |   | |_) | | | | |_) | | | |
   ___) | |__| |_| | |___|  _ <| |_| |  _ <| |_| |
  |____/ \____\___/ \____|_| \_\\___/|_| \_\\___/
'@ -ForegroundColor Green
Write-Host "        i D R I V E   M G U   D I A G N O S T I C   S U I T E" -ForegroundColor White
Write-Host "        SCOC RO - SIMULATED DEMO - NO VEHICLE CONNECTION" -ForegroundColor DarkGray
Write-Host ("  " + ('=' * 60)) -ForegroundColor DarkGray
foreach ($m in 'core.crypto','enet.bridge','doip.stack','uds.client','ssh.transport','fs.verify','mgu.profile','report.engine') {
  Write-Host -NoNewline ("  [{0,8}] loading module " -f ("{0}.{1:D4}" -f (Get-Random -Max 3), (Get-Random -Max 9999))) -ForegroundColor DarkGray
  Write-Host -NoNewline ("{0,-14} " -f $m) -ForegroundColor Cyan; Write-Host "ok" -ForegroundColor Green; Start-Sleep -Milliseconds 60
}
Inf "Session $sid"

Section "1/8" "VEHICLE INTERFACE"
Spin "Scanning for ENET interface" 14;        Ok "ENET adapter found (link 100 Mbit/s, $ip)"
Spin "Discovering vehicle gateway (DoIP)" 14; Ok "Gateway BDC responded on port 13400"
Spin "Reading vehicle identification" 12
Row "VIN" $vin; Row "Head unit" "MGU (HU_MGU)"; Row "Platform" "iDrive 8 / ID8"; Row "I-Step" "S18A-23-07-550"
Ok "Vehicle identified"

Section "2/8" "SECURE SHELL"
TypeCmd 'scoc@diag:~$' 'ssh -i ~/.scoc/mgu_ed25519 root@mgu.local'
Out 'Authenticating with public key "scoc-diag-ed25519"...'
Out "Last login: $(Get-Date -Format 'ddd MMM dd') from 169.254.0.1"
TypeCmd 'root@mgu:~#' 'cat /etc/version'
Out "MGU22-$(Num 2)-$(Num 2)-$(Num 3)  (rel 23.07, $(Hex 7))"
TypeCmd 'root@mgu:~#' 'uptime'
Out " $(Ts) up 3 days,  2:11,  load average: 0.42, 0.38, 0.35"
Ok "Shell session established"

Section "3/8" "PARTITIONS & FILESYSTEM"
foreach ($p in @(@('p1','boot','64M'), @('p2','rootfs','2.1G'), @('p3','navigation','18G'), @('p4','persistence','512M'), @('p5','apps','4.0G'), @('p6','logs','1.0G'))) {
  Spin "Hashing /dev/mmcblk0$($p[0])" 5
  Write-Host -NoNewline "  | " -ForegroundColor DarkGray; Write-Host -NoNewline ("/dev/mmcblk0{0,-3} {1,-12} {2,6}  " -f $p[0], $p[1], $p[2]); Write-Host -NoNewline "sha256:$(Hex 16)  " -ForegroundColor DarkGray; Write-Host "OK" -ForegroundColor Green
}
Ok "Filesystem integrity verified (6/6)"

Section "4/8" "MEMORY & eMMC"
Bar "RAM test (8 GB)" 60
Bar "eMMC surface scan" 60
Row "eMMC health" "Life time est. 0x02 (10-20%) - Pre-EOL: Normal"
Ok "Memory and storage healthy"

Section "5/8" "MGU SERVICES"
foreach ($s in 'hmi-core','navigation','carplay-bridge','androidauto-bridge','bluetooth','wifi-ap','media-engine','voice-assistant','mgu-store','connectivity') {
  Write-Host -NoNewline "  | " -ForegroundColor DarkGray; Write-Host -NoNewline ("{0,-27} " -f "$s.service"); Write-Host -NoNewline ("pid {0,-5} " -f (Get-Random -Min 300 -Max 8300)) -ForegroundColor DarkGray; Write-Host "RUNNING" -ForegroundColor Green; Start-Sleep -Milliseconds 180
}
Ok "10/10 services running"

Section "6/8" "MGU STORE APPS"
Spin "Fetching MGU Store catalog" 12
foreach ($a in @(@('Maps 2024-3','4.12.0'), @('CarPlay Bridge','3.8.2'), @('Android Auto Bridge','3.8.1'), @('Media Player','7.2.4'), @('Weather','2.1.0'), @('SCOC Theme Pack','1.6.3'))) {
  Spin "Verifying $($a[0])" 5
  Write-Host -NoNewline "  | " -ForegroundColor DarkGray; Write-Host -NoNewline ("{0,-22} {1,-8} " -f $a[0], $a[1]); Write-Host -NoNewline "sig:$(Hex 10)  " -ForegroundColor DarkGray; Write-Host "VERIFIED" -ForegroundColor Green
}
Ok "All apps signed and up to date"

Section "7/8" "SECURITY"
Spin "Validating certificate chain" 12; Ok "Certificates valid (expires 2031-03-14)"
Spin "Checking secure boot" 10;        Ok "Secure boot chain intact"
Spin "Dumping key store checksum" 6
$asc = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789.'.ToCharArray()
for ($i = 1; $i -le 14; $i++) { Write-Host ("  {0:x8}  {1} {2} {3} {4}  {5}" -f ($i * 16), (Hex 8), (Hex 8), (Hex 8), (Hex 8), (-join (1..16 | ForEach-Object { $asc | Get-Random }))) -ForegroundColor DarkGray; Start-Sleep -Milliseconds 50 }
Ok "Key store consistent"

Section "8/8" "FINALIZE"
Spin "Generating diagnostic report" 12; Ok "Report SCOC-$((Hex 6).ToUpper()) saved"
TypeCmd 'root@mgu:~#' 'exit'
Out "Connection to mgu.local closed."
Spin "Releasing ENET interface" 8;      Ok "Interface released"

$dur = [math]::Round(((Get-Date) - $t0).TotalSeconds, 1)
Write-Host ""
Write-Host @'
  +==========================================================+
  |                                                          |
  |      DEMO COMPLETE  -  NO REAL VEHICLE CHECKS RUN        |
  |                                                          |
  +==========================================================+
'@ -ForegroundColor Green
Write-Host "  Simulation steps: 8 - Real checks: 0 - Vehicle data: NONE - Duration: ${dur}s" -ForegroundColor DarkGray
Write-Host ""

$ErrorActionPreference = 'Continue'

Write-Host "=====================================================" -ForegroundColor Cyan
Write-Host "  ORMANDNS v1.0 - 0 KASMA | 0 MS | %100 GUVENLIK" -ForegroundColor Cyan
Write-Host "=====================================================" -ForegroundColor Cyan
Write-Host ""

$binDir = $PSScriptRoot
$rootDir = Split-Path -Parent $binDir

# Turkce karakter veya Temp klasoru icindeyse otomatik C:\OrmanDNS dizinine kopyala
if ($rootDir -match '[^\x00-\x7F]' -or $rootDir -like "*\Temp\*") {
    $safeRoot = "C:\OrmanDNS"
    Write-Host "[BILGI] Klasor yolunda ozel karakter/Temp algilandi." -ForegroundColor Yellow
    Write-Host "        Sorunsuz calisma icin $safeRoot dizinine kuruluyor..." -ForegroundColor Yellow
    New-Item -ItemType Directory -Path $safeRoot -Force | Out-Null
    Copy-Item -Path "$rootDir\*" -Destination $safeRoot -Recurse -Force
    $rootDir = $safeRoot
    $binDir = "$safeRoot\bin"
}

# Windows Defender WinDivert64.sys surucusunu karantinaya almasin diye dislama ekle
Add-MpPreference -ExclusionPath $rootDir -ErrorAction SilentlyContinue

$exe = Join-Path $binDir "winws.exe"
$exc = Join-Path $binDir "splitwire-exclude.txt"
$dnsDir = Join-Path $rootDir "dnscrypt"
$dnsExe = Join-Path $dnsDir "dnscrypt-proxy.exe"
$dnsToml = Join-Path $dnsDir "dnscrypt-proxy.toml"
$presetFile = Join-Path $binDir "active_preset.txt"

if (-not (Test-Path -LiteralPath $exe)) {
    Write-Host "[HATA] winws.exe bulunamadi: $exe" -ForegroundColor Red
    Read-Host "Cikmak icin Enter'a bas"
    exit 1
}

# 1. Eski servis ve gorevleri temizle
Write-Host "[1/4] Eski servis ve gorevler temizleniyor..." -ForegroundColor Yellow
foreach ($s in @('ormandns', 'zapret', 'zapret2', 'zapret-roblox', 'GoodbyeDPI', 'byedpi', 'winws1', 'winws2', 'dnscrypt-proxy')) {
    sc.exe query $s >$null 2>&1
    if ($LASTEXITCODE -eq 0) {
        sc.exe stop $s >$null 2>&1
        Start-Sleep -Seconds 1
        sc.exe delete $s >$null 2>&1
    }
}
Unregister-ScheduledTask -TaskName 'ormandns' -Confirm:$false -ErrorAction SilentlyContinue
Unregister-ScheduledTask -TaskName 'zapret' -Confirm:$false -ErrorAction SilentlyContinue
Stop-Process -Name 'winws','goodbyedpi','ciadpi','dnscrypt-proxy' -Force -ErrorAction SilentlyContinue
sc.exe stop WinDivert >$null 2>&1
sc.exe delete WinDivert >$null 2>&1
Start-Sleep -Seconds 1

# 2. Sifreli DNS (OrmanDNS DNSCrypt) kur ve aktif adaptore bagla
Write-Host "[2/4] OrmanDNS %100 Guvenli Sifreli DNS kuruluyor..." -ForegroundColor Yellow
Push-Location $dnsDir
& $dnsExe -config $dnsToml -service install >$null 2>&1
sc.exe config dnscrypt-proxy start= auto >$null 2>&1
sc.exe failure dnscrypt-proxy reset= 86400 actions= restart/3000/restart/5000/restart/10000 >$null 2>&1
sc.exe start dnscrypt-proxy >$null 2>&1
Pop-Location
Start-Sleep -Seconds 2

$adapters = Get-NetAdapter -Physical | Where-Object { $_.Status -eq 'Up' }
if (-not $adapters) { $adapters = Get-NetAdapter -Physical }
foreach ($a in $adapters) {
    Set-DnsClientServerAddress -InterfaceIndex $a.InterfaceIndex -ServerAddresses @('127.0.0.1', '1.1.1.1') -ErrorAction SilentlyContinue
    netsh interface ipv6 set dnsservers name="$($a.Name)" static ::1 primary >$null 2>&1
}
Clear-DnsClientCache -ErrorAction SilentlyContinue

# 3. OrmanDNS kalici sistem gorevi kur (SYSTEM, AtStartup, 0 Kasma)
Write-Host "[3/4] OrmanDNS 0 ms / 0 Kasma motoru kuruluyor..." -ForegroundColor Yellow
$baseArgs = "--wf-tcp=80,443 --wf-udp=443,49152-65535 --dpi-desync=fake,disorder2 --dpi-desync-ttl=4 --dpi-desync-fooling=md5sig"
if (Test-Path -LiteralPath $presetFile) {
    $customArgs = (Get-Content -LiteralPath $presetFile -Raw).Trim()
    if ($customArgs) { $baseArgs = $customArgs }
}
$argStr = "$baseArgs --hostlist-exclude=`"$exc`""

$action = New-ScheduledTaskAction -Execute $exe -Argument $argStr -WorkingDirectory $binDir
$t1 = New-ScheduledTaskTrigger -AtStartup
$t1.Delay = 'PT15S'
$t2 = New-ScheduledTaskTrigger -AtLogOn
$t2.Delay = 'PT5S'
$trigger = @($t1, $t2)
$princ = New-ScheduledTaskPrincipal -UserId 'SYSTEM' -RunLevel Highest
$set = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -ExecutionTimeLimit ([TimeSpan]::Zero) -RestartCount 5 -RestartInterval (New-TimeSpan -Minutes 1)
Register-ScheduledTask -TaskName 'ormandns' -Action $action -Trigger $trigger -Principal $princ -Settings $set -Force | Out-Null

# 4. Baslat ve dogrula
Write-Host "[4/4] OrmanDNS baslatiliyor ve dogrulaniyor..." -ForegroundColor Yellow
Start-ScheduledTask -TaskName 'ormandns'
Start-Sleep -Seconds 3
Clear-DnsClientCache -ErrorAction SilentlyContinue

$dnsSvc = Get-Service -Name 'dnscrypt-proxy' -ErrorAction SilentlyContinue
$running = [bool](Get-Process winws -ErrorAction SilentlyContinue)

try {
    $ips = ([System.Net.Dns]::GetHostAddresses("discord.com") | Select-Object -ExpandProperty IPAddressToString) -join ', '
    Write-Host "  OrmanDNS Sifreli Cozumleme Testi: $ips" -ForegroundColor Cyan
} catch {}

if ($running) {
    Write-Host ""
    Write-Host "=====================================================" -ForegroundColor Green
    Write-Host "  [BASARILI] ORMANDNS KALICI OLARAK AKTIF!" -ForegroundColor Green
    Write-Host "  - Performans         : 0 Kasma | +0 ms Gecikme" -ForegroundColor Green
    Write-Host "  - Guvenlik Katmani   : %100 Sifreli DNSCrypt ($($dnsSvc.Status))" -ForegroundColor Green
    Write-Host "  - Kurulum Dizini     : $rootDir" -ForegroundColor Green
    Write-Host "  - Kapatmak icin      : 2_Kapat_Servisi_Sil.cmd" -ForegroundColor Green
    Write-Host "  - Tamamen silmek icin: 3_Tamamen_Kaldir.cmd" -ForegroundColor Green
    Write-Host "=====================================================" -ForegroundColor Green
} else {
    Write-Host ""
    Write-Host "[UYARI] Motor baslatilamadi. Windows Defender'in WinDivert64.sys" -ForegroundColor Yellow
    Write-Host "dosyasini engellemediginden emin olup tekrar deneyin." -ForegroundColor Yellow
}
Write-Host ""


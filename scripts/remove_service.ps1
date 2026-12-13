$ErrorActionPreference = 'SilentlyContinue'

Write-Host "=====================================================" -ForegroundColor Yellow
Write-Host "  ORMANDNS - SERVISLER DURDURULUYOR VE SILINIYOR" -ForegroundColor Yellow
Write-Host "=====================================================" -ForegroundColor Yellow
Write-Host ""

foreach ($s in @('ormandns', 'zapret', 'zapret2', 'zapret-roblox', 'GoodbyeDPI', 'byedpi', 'winws1', 'winws2', 'dnscrypt-proxy')) {
    sc.exe query $s >$null 2>&1
    if ($LASTEXITCODE -eq 0) {
        Write-Host "Servis kapatiliyor ve siliniyor: $s" -ForegroundColor Yellow
        sc.exe stop $s >$null 2>&1
        Start-Sleep -Seconds 2
        sc.exe delete $s >$null 2>&1
    }
}

Unregister-ScheduledTask -TaskName 'ormandns' -Confirm:$false -ErrorAction SilentlyContinue
Unregister-ScheduledTask -TaskName 'zapret' -Confirm:$false -ErrorAction SilentlyContinue
Stop-Process -Name 'winws','goodbyedpi','ciadpi','dnscrypt-proxy' -Force -ErrorAction SilentlyContinue
Start-Sleep -Seconds 1

sc.exe stop WinDivert >$null 2>&1
sc.exe delete WinDivert >$null 2>&1
sc.exe stop WinDivert1.4 >$null 2>&1
sc.exe delete WinDivert1.4 >$null 2>&1

# Localhost DNS ayarini normal Cloudflare / otomatik DNS'e cevir (internet kopmamasi icin)
$adapters = Get-NetAdapter -Physical
foreach ($a in $adapters) {
    Set-DnsClientServerAddress -InterfaceIndex $a.InterfaceIndex -ServerAddresses @('1.1.1.1', '1.0.0.1') -ErrorAction SilentlyContinue
    netsh interface ipv6 set dnsservers name="$($a.Name)" source=dhcp >$null 2>&1
}
Clear-DnsClientCache -ErrorAction SilentlyContinue

Write-Host ""
Write-Host "=====================================================" -ForegroundColor Green
Write-Host "  [BASARILI] OrmanDNS servisleri ve WinDivert" -ForegroundColor Green
Write-Host "  tamamen durduruldu ve sistemden kaldirildi!" -ForegroundColor Green
Write-Host "  (Tekrar acmak istersen: 1_Kalici_Ac.cmd)" -ForegroundColor Green
Write-Host "=====================================================" -ForegroundColor Green
Write-Host ""

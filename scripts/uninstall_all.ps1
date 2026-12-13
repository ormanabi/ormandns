$ErrorActionPreference = 'SilentlyContinue'

$binDir = $PSScriptRoot
$rootDir = Split-Path -Parent $binDir

Write-Host "=====================================================" -ForegroundColor Red
Write-Host "  ORMANDNS BILGISAYARDAN TAMAMEN KALDIRILIYOR" -ForegroundColor Red
Write-Host "=====================================================" -ForegroundColor Red
Write-Host ""

# 1. Servisleri, gorevi ve WinDivert surucusunu kaldir
foreach ($s in @('ormandns', 'zapret', 'zapret2', 'zapret-roblox', 'GoodbyeDPI', 'byedpi', 'winws1', 'winws2', 'dnscrypt-proxy')) {
    sc.exe stop $s >$null 2>&1
    Start-Sleep -Seconds 1
    sc.exe delete $s >$null 2>&1
}
Unregister-ScheduledTask -TaskName 'ormandns' -Confirm:$false -ErrorAction SilentlyContinue
Unregister-ScheduledTask -TaskName 'zapret' -Confirm:$false -ErrorAction SilentlyContinue
Stop-Process -Name 'winws','goodbyedpi','ciadpi','dnscrypt-proxy' -Force -ErrorAction SilentlyContinue
Start-Sleep -Seconds 1
sc.exe stop WinDivert >$null 2>&1
sc.exe delete WinDivert >$null 2>&1

# 2. DNS ayarlarini otomatik (DHCP) varsayilana dondur
$adapters = Get-NetAdapter -Physical
foreach ($a in $adapters) {
    Set-DnsClientServerAddress -InterfaceIndex $a.InterfaceIndex -ResetServerAddresses -ErrorAction SilentlyContinue
    netsh interface ipv4 set dnsservers name="$($a.Name)" source=dhcp >$null 2>&1
    netsh interface ipv6 set dnsservers name="$($a.Name)" source=dhcp >$null 2>&1
}
Clear-DnsClientCache -ErrorAction SilentlyContinue

# Defender dislamasini kaldir
Remove-MpPreference -ExclusionPath $rootDir -ErrorAction SilentlyContinue
Remove-MpPreference -ExclusionPath "C:\OrmanDNS" -ErrorAction SilentlyContinue

Write-Host "[BASARILI] Tum servisler silindi ve DNS otomatik ayara donduruldu." -ForegroundColor Green
Write-Host "Kurulum klasoru temizleniyor: $rootDir" -ForegroundColor Yellow

# 3. Arka planda klasoru tamamen sil
Start-Process cmd.exe -ArgumentList "/c timeout /t 2 /nobreak >nul & rmdir /s /q `"$rootDir`" & if exist `"C:\OrmanDNS`" rmdir /s /q `"C:\OrmanDNS`"" -WindowStyle Hidden

$ErrorActionPreference = 'Continue'
$binDir = $PSScriptRoot
$presetFile = Join-Path $binDir "active_preset.txt"

Write-Host "=====================================================" -ForegroundColor Cyan
Write-Host "  ORMANDNS - INTERNET SERVIS SAGLAYICI SECIMI" -ForegroundColor Cyan
Write-Host "=====================================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "  [1] Turk Telekom / Kablonet / Genel (Varsayilan - Discord + Roblox + Web)" -ForegroundColor White
Write-Host "  [2] Turkcell Superonline (Fiber / VDSL Ozel Profil)" -ForegroundColor White
Write-Host "  [3] Turk Telekom Alternatif (TTL=3)" -ForegroundColor White
Write-Host "  [4] Mobil Hotspot (Turkcell / Vodafone / TT Mobil)" -ForegroundColor White
Write-Host ""

$secim = Read-Host "Seciminiz (1-4)"
switch ($secim) {
    '2' {
        $argsVal = "--wf-tcp=80,443 --wf-udp=443,49152-65535 --dpi-desync=fake --dpi-desync-fooling=md5sig --dpi-desync-ttl=3"
        $name = "Turkcell Superonline"
    }
    '3' {
        $argsVal = "--wf-tcp=80,443 --wf-udp=443,49152-65535 --dpi-desync=fake,disorder2 --dpi-desync-ttl=3 --dpi-desync-fooling=md5sig"
        $name = "Turk Telekom Alternatif (TTL=3)"
    }
    '4' {
        $argsVal = "--wf-tcp=80,443 --wf-udp=443,49152-65535 --dpi-desync=multisplit --dpi-desync-split-pos=2"
        $name = "Mobil Hotspot"
    }
    default {
        $argsVal = "--wf-tcp=80,443 --wf-udp=443,49152-65535 --dpi-desync=fake,disorder2 --dpi-desync-ttl=4 --dpi-desync-fooling=md5sig"
        $name = "Turk Telekom / Kablonet / Genel"
    }
}

Set-Content -LiteralPath $presetFile -Value $argsVal -Encoding ASCII
Write-Host ""
Write-Host "[OK] Secilen profil kaydedildi: $name" -ForegroundColor Green
Write-Host "OrmanDNS yeni profil ile yeniden baslatiliyor..." -ForegroundColor Yellow
Write-Host ""
& (Join-Path $binDir "install_service.ps1")

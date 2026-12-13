# ⚡ Zapret TR — Kalıcı ama Tek Tıkla Silinebilir DPI & Şifreli DNS Sistemi

🌐 **Canlı Web Sitesi & İndirme Sayfası:** **[https://ormanabi.github.io/zapret-tr/](https://ormanabi.github.io/zapret-tr/)**  
📦 **Doğrudan İndir (v1.0.0 ZIP - 6.24 MB):** **[Zapret-TR-v1.0.zip](https://github.com/ormanabi/zapret-tr/releases/download/v1.0.0/Zapret-TR-v1.0.zip)**

Türkiye İSS'lerindeki DPI (Deep Packet Inspection) paket engellerini ve `195.175.254.2` şeffaf DNS yakalamasını **+0 ms ek ping** ve **%0 hız kaybı** ile aşan, bilgisayar açıldığında penceresiz otomatik başlayan ve istenildiği an **tek tıkla kapatılıp silinebilen** taşınabilir Windows 10/11 (24H2 uyumlu) sistemi.

---

## ✨ Öne Çıkan Özellikler

- **Çift Katmanlı Motor (`Zapret` + `DNSCrypt`):** Hem TCP/UDP DPI paket parçalamayı (`winws.exe`) hem de port 53 İSS DNS müdahalesini aşan şifreli DNS'i (`dnscrypt-proxy`) tek pakette kurar.
- **Tam Discord & Roblox UDP Desteği:** Web (`TCP 80,443`), QUIC (`UDP 443`), Discord Ses/Yayın ve Roblox oyun sunucusu portlarını (`UDP 49152-65535`) kapsar.
- **Windows 11 24H2 Uyumlu Kalıcı `SYSTEM` Görevi:** Klasik servis kurulumlarının çalışma dizini hatalarına takılmaz; her açılışta arka planda siyah pencere açmadan otomatik başlar.
- **Anti-Cheat Dostu Tek Tık Durdurma:** `2_Kapat_Servisi_Sil.cmd` ile `WinDivert` çekirdek sürücüsü 2 saniyede kaldırılır ve DNS güvenle normale döndürülür.
- **110+ Banka, e-Devlet & Oyun Beyaz Listesi:** `gov.tr`, `edu.tr`, tüm Türk bankaları, Steam, Epic Games ve Riot Games/Valorant trafiğine dokunmaz.
- **Türkçe Karakter & Defender Koruması:** Klasör yolunda Türkçe karakter varsa otomatik `C:\Zapret-TR` dizinine kurar ve `WinDivert64.sys` için klasör istisnası tanımlar.

---

## 🚀 Kullanım (30 Saniye)

1. **[Zapret-TR-v1.0.zip](https://github.com/ormanabi/zapret-tr/releases/download/v1.0.0/Zapret-TR-v1.0.zip)** arşivini indirip bir klasöre çıkartın.
2. Klasör içindeki araçlardan istediğinize **çift tıklayın** (otomatik Yönetici İzni ister):
   - **`1_Kalici_Ac.cmd`** → Kalıcı olarak kurar ve anında başlatır.
   - **`2_Kapat_Servisi_Sil.cmd`** → Servisleri ve `WinDivert` sürücüsünü kaldırıp geçici kapatır (internet kopmaz).
   - **`3_Tamamen_Kaldir.cmd`** → Tüm servisleri siler, DNS'i otomatik DHCP'ye döndürür ve klasörü bilgisayardan kaldırır.
   - **`4_ISS_Modu_Degistir.cmd`** → Türk Telekom, Superonline, Kablonet ve Mobil Hotspot profilleri arasında geçiş yapar.

---

## 🔐 SHA-256 Doğrulama

```text
Dosya  : Zapret-TR-v1.0.zip (6.24 MB)
SHA256 : 4fffab67368bc6f7e92720a39126cc42cf91bbfb8f606c956ef07e259eb1d254
```

## 📜 Açık Kaynak Bileşenler

- [bol-van/zapret](https://github.com/bol-van/zapret) (MIT License)
- [basil00/WinDivert v2.2.2](https://github.com/basil00/WinDivert) (LGPLv3 License)
- [DNSCrypt/dnscrypt-proxy v2.1.21](https://github.com/DNSCrypt/dnscrypt-proxy) (ISC License)

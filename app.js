const SHA256_HASH = "294372d59f16728fe641bcb138ad2d29b1cc7bc1a7e5ef19e1c99866c5614225";

const TERMINAL_SCENES = {
  install: {
    caption: "OrmanDNS 0 Kasma / 0 ms motoru + %100 güvenli DNSCrypt kurulumu",
    html:
`<span class="t-cyan">=====================================================
  ORMANDNS v1.0 - 0 KASMA | 0 MS | %100 GUVENLIK
=====================================================</span>

<span class="t-yellow">[1/4] Eski servis ve gorevler temizleniyor...</span>
<span class="t-yellow">[2/4] OrmanDNS %100 Guvenli Sifreli DNS kuruluyor...</span>
<span class="t-yellow">[3/4] OrmanDNS 0 ms / 0 Kasma motoru kuruluyor...</span>
<span class="t-yellow">[4/4] OrmanDNS baslatiliyor ve dogrulaniyor...</span>
  <span class="t-cyan">OrmanDNS Sifreli Cozumleme Testi: 162.159.135.232, 162.159.136.232</span>

<span class="t-green">=====================================================
  [BASARILI] ORMANDNS KALICI OLARAK AKTIF!
  - Performans         : 0 Kasma | +0 ms Gecikme
  - Guvenlik Katmani   : %100 Sifreli DNSCrypt (Running)
  - Kapatmak icin      : 2_Kapat_Servisi_Sil.cmd
=====================================================</span>`
  },
  pause: {
    caption: "Anti-cheat oyunlar öncesi 2 saniyede servis ve WinDivert kaldırma",
    html:
`<span class="t-yellow">=====================================================
  ORMANDNS - SERVISLER DURDURULUYOR VE SILINIYOR
=====================================================</span>

<span class="t-muted">Servis kapatiliyor ve siliniyor: dnscrypt-proxy</span>
<span class="t-muted">Sistem gorevi kaldiriliyor: ormandns (winws.exe)</span>
<span class="t-muted">Cekirdek surucusu durduruluyor: WinDivert</span>
<span class="t-muted">DNS baglantisi Cloudflare / DHCP ayarina donduruluyor...</span>

<span class="t-green">=====================================================
  [BASARILI] OrmanDNS servisleri ve WinDivert
  tamamen durduruldu ve sistemden kaldirildi!
  (Tekrar acmak istersen: 1_Kalici_Ac.cmd)
=====================================================</span>`
  },
  uninstall: {
    caption: "Sıfır iz bırakarak tüm servisleri, sürücüleri ve klasörü siler",
    html:
`<span class="t-rose">=====================================================
  ORMANDNS BILGISAYARDAN TAMAMEN KALDIRILIYOR
=====================================================</span>

<span class="t-muted">- OrmanDNS gorevi ve WinDivert surucusu siliniyor...</span>
<span class="t-muted">- DNSCrypt servisi kaldiriliyor...</span>
<span class="t-muted">- Tum ag bagdastiricilari otomatik DHCP DNS'e donduruluyor...</span>
<span class="t-muted">- Windows Defender dislama kaydi temizleniyor...</span>

<span class="t-green">[BASARILI] Tum servisler silindi ve DNS otomatik ayara donduruldu.</span>
<span class="t-yellow">Kurulum klasoru temizleniyor... Tamamlandi!</span>`
  },
  isp: {
    caption: "Türk Telekom, Superonline, Kablonet ve Mobil Hotspot profil seçici",
    html:
`<span class="t-cyan">=====================================================
  ORMANDNS - INTERNET SERVIS SAGLAYICI SECIMI
=====================================================</span>

  [1] Turk Telekom / Kablonet / Genel (Discord + Roblox + Web)
  [2] Turkcell Superonline (Fiber / VDSL Ozel Profil)
  [3] Turk Telekom Alternatif (TTL=3)
  [4] Mobil Hotspot (Turkcell / Vodafone / TT Mobil)

Seciminiz (1-4): <span class="t-cyan">2</span>

<span class="t-green">[OK] Secilen profil kaydedildi: Turkcell Superonline</span>
<span class="t-yellow">OrmanDNS yeni profil ile yeniden baslatiliyor...</span>`
  }
};

// Interactive terminal tabs
const terminalOutput = document.getElementById("terminal-output");
const terminalCaption = document.getElementById("terminal-caption");
const tabs = document.querySelectorAll(".script-tab");

function setTerminalMode(mode) {
  const scene = TERMINAL_SCENES[mode] || TERMINAL_SCENES.install;
  tabs.forEach((btn) => btn.classList.toggle("active", btn.dataset.mode === mode));
  terminalOutput.innerHTML = scene.html;
  terminalCaption.textContent = scene.caption;
}

tabs.forEach((btn) => {
  btn.addEventListener("click", () => setTerminalMode(btn.dataset.mode));
});
setTerminalMode("install");

// FAQ Accordion
document.querySelectorAll(".faq-question").forEach((qBtn) => {
  qBtn.addEventListener("click", () => {
    const item = qBtn.closest(".faq-item");
    item.classList.toggle("open");
  });
});

// Copy SHA-256 Toast
const toast = document.getElementById("toast");
let toastTimer = null;

function copyHash() {
  navigator.clipboard.writeText(SHA256_HASH).then(() => {
    toast.classList.add("show");
    clearTimeout(toastTimer);
    toastTimer = setTimeout(() => toast.classList.remove("show"), 2400);
  });
}

document.getElementById("copy-sha-hero")?.addEventListener("click", copyHash);
document.getElementById("copy-sha-bottom")?.addEventListener("click", copyHash);

// Fetch live download count from GitHub Releases API
fetch("https://api.github.com/repos/ormanabi/ormandns/releases/latest")
  .then((r) => (r.ok ? r.json() : null))
  .then((data) => {
    if (!data || !Array.isArray(data.assets) || !data.assets.length) return;
    const asset = data.assets.find((a) => a.name.toLowerCase().includes("ormandns")) || data.assets[0];
    const mb = (asset.size / (1024 * 1024)).toFixed(2);
    const dl = asset.download_count || 0;
    const metaEl = document.getElementById("release-meta");
    if (metaEl) {
      metaEl.textContent = dl > 0 ? `${data.tag_name} • ${mb} MB • ${dl} indirme` : `${data.tag_name} • ${mb} MB`;
    }
  })
  .catch(() => {});

// Subtle animated network packet background canvas
(function initCanvas() {
  const canvas = document.getElementById("network-canvas");
  if (!canvas) return;
  const ctx = canvas.getContext("2d");
  let w = 0, h = 0;
  const nodes = [];
  const NODE_COUNT = 34;

  function resize() {
    w = canvas.width = window.innerWidth;
    h = canvas.height = window.innerHeight;
  }
  window.addEventListener("resize", resize);
  resize();

  for (let i = 0; i < NODE_COUNT; i++) {
    nodes.push({
      x: Math.random() * w,
      y: Math.random() * h,
      vx: (Math.random() - 0.5) * 0.35,
      vy: (Math.random() - 0.5) * 0.35,
      r: Math.random() * 1.8 + 1
    });
  }

  function frame() {
    ctx.clearRect(0, 0, w, h);
    for (let i = 0; i < nodes.length; i++) {
      const a = nodes[i];
      a.x += a.vx;
      a.y += a.vy;
      if (a.x < 0 || a.x > w) a.vx *= -1;
      if (a.y < 0 || a.y > h) a.vy *= -1;

      ctx.beginPath();
      ctx.arc(a.x, a.y, a.r, 0, Math.PI * 2);
      ctx.fillStyle = "rgba(52, 211, 153, 0.55)";
      ctx.fill();

      for (let j = i + 1; j < nodes.length; j++) {
        const b = nodes[j];
        const dx = a.x - b.x;
        const dy = a.y - b.y;
        const dist = Math.hypot(dx, dy);
        if (dist < 165) {
          ctx.beginPath();
          ctx.moveTo(a.x, a.y);
          ctx.lineTo(b.x, b.y);
          ctx.strokeStyle = `rgba(56, 189, 248, ${(1 - dist / 165) * 0.16})`;
          ctx.lineWidth = 1;
          ctx.stroke();
        }
      }
    }
    requestAnimationFrame(frame);
  }
  requestAnimationFrame(frame);
})();

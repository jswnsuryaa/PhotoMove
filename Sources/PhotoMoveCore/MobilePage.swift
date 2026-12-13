import Foundation

enum MobilePage {
    static let html = #"""
<!doctype html>
<html lang="id">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover">
  <meta name="theme-color" content="#f4f7fc">
  <meta name="apple-mobile-web-app-capable" content="yes">
  <meta name="apple-mobile-web-app-status-bar-style" content="default">
  <meta name="format-detection" content="telephone=no">
  <title>PhotoMove</title>
  <style>
    :root {
      --ink: #0b1526;
      --muted: #6b778c;
      --line: #e7edf6;
      --blue: #146ef5;
      --blue-dark: #0756d2;
      --green: #0d9f6e;
      --green-soft: #e9f9f2;
      --danger: #d63c4c;
      --card: rgba(255, 255, 255, 0.92);
    }

    * { box-sizing: border-box; }

    html { min-height: 100%; max-width: 100%; overflow-x: clip; background: #f4f7fc; }

    body {
      margin: 0;
      min-height: 100svh;
      max-width: 100%;
      overflow-x: clip;
      color: var(--ink);
      font-family: -apple-system, BlinkMacSystemFont, "SF Pro Display", "Segoe UI", sans-serif;
      -webkit-font-smoothing: antialiased;
      background:
        radial-gradient(780px 460px at 108% -8%, rgba(72, 145, 255, 0.18), transparent 68%),
        radial-gradient(600px 420px at -18% 24%, rgba(14, 184, 151, 0.12), transparent 62%),
        #f4f7fc;
    }

    button { font: inherit; }

    .shell {
      width: 100%;
      max-width: 720px;
      margin: 0 auto;
      padding: max(26px, env(safe-area-inset-top)) 20px max(34px, env(safe-area-inset-bottom));
    }

    .top {
      display: flex;
      align-items: center;
      gap: 14px;
      min-width: 0;
      margin-bottom: 24px;
    }

    .brand {
      width: 52px;
      height: 52px;
      flex: 0 0 52px;
      display: grid;
      place-items: center;
      border-radius: 17px;
      color: white;
      background: linear-gradient(145deg, #1c7cf8 0%, #075bd7 72%);
      box-shadow: 0 10px 24px rgba(13, 91, 215, 0.28), inset 0 1px 0 rgba(255, 255, 255, 0.3);
    }

    .brand svg { width: 27px; height: 27px; }

    .titles { min-width: 0; flex: 1; }

    h1 {
      margin: 0;
      font-size: 24px;
      line-height: 1.15;
      letter-spacing: -0.035em;
      font-weight: 750;
    }

    .subtitle {
      margin: 4px 0 0;
      color: var(--muted);
      font-size: 14px;
      line-height: 1.35;
    }

    .live {
      display: flex;
      align-items: center;
      gap: 7px;
      flex: 0 0 auto;
      padding: 8px 11px;
      border: 1px solid rgba(13, 159, 110, 0.16);
      border-radius: 999px;
      color: #087852;
      background: rgba(232, 250, 243, 0.8);
      font-size: 12px;
      font-weight: 650;
    }

    .live span {
      width: 7px;
      height: 7px;
      border-radius: 50%;
      background: var(--green);
      box-shadow: 0 0 0 4px rgba(13, 159, 110, 0.1);
    }

    .card {
      border: 1px solid rgba(220, 229, 242, 0.86);
      border-radius: 26px;
      width: 100%;
      max-width: 100%;
      min-width: 0;
      overflow: hidden;
      background: var(--card);
      box-shadow: 0 18px 50px rgba(26, 56, 102, 0.08), 0 2px 8px rgba(26, 56, 102, 0.03);
      backdrop-filter: blur(16px);
      -webkit-backdrop-filter: blur(16px);
    }

    .select-card { padding: 14px; }

    .drop {
      position: relative;
      min-height: 238px;
      display: flex;
      flex-direction: column;
      align-items: center;
      justify-content: center;
      padding: 28px 20px;
      border: 1.5px dashed #cbd8ea;
      border-radius: 20px;
      background: linear-gradient(180deg, rgba(249, 251, 255, 0.9), rgba(244, 248, 255, 0.55));
      text-align: center;
      transition: border-color 160ms ease, background 160ms ease, transform 160ms ease;
      cursor: pointer;
      -webkit-tap-highlight-color: transparent;
    }

    .drop.dragging {
      border-color: var(--blue);
      background: #eef5ff;
      transform: scale(0.995);
    }

    .upload-glyph {
      width: 70px;
      height: 70px;
      display: grid;
      place-items: center;
      margin-bottom: 16px;
      border: 1px solid #dbe7f8;
      border-radius: 22px;
      color: var(--blue);
      background: linear-gradient(145deg, #f7fbff, #e9f2ff);
      box-shadow: 0 10px 22px rgba(20, 110, 245, 0.1), inset 0 1px 0 white;
    }

    .upload-glyph svg { width: 32px; height: 32px; }

    .drop h2 {
      margin: 0 0 6px;
      font-size: 19px;
      line-height: 1.2;
      letter-spacing: -0.025em;
    }

    .drop p {
      max-width: min(330px, 100%);
      margin: 0 0 18px;
      color: var(--muted);
      font-size: 13px;
      line-height: 1.45;
    }

    .primary, .secondary, .ghost {
      border: 0;
      border-radius: 14px;
      font-weight: 700;
      cursor: pointer;
      transition: transform 120ms ease, opacity 120ms ease, background 160ms ease;
      -webkit-tap-highlight-color: transparent;
    }

    .primary:active, .secondary:active, .ghost:active { transform: scale(0.975); }

    .primary {
      min-height: 50px;
      padding: 0 23px;
      color: white;
      background: linear-gradient(180deg, #247af7, #0860dd);
      box-shadow: 0 9px 22px rgba(12, 97, 224, 0.24), inset 0 1px 0 rgba(255, 255, 255, 0.25);
      font-size: 15px;
    }

    .primary:disabled { opacity: 0.48; cursor: default; transform: none; }

    .secondary {
      min-height: 44px;
      padding: 0 18px;
      color: var(--blue-dark);
      background: #eaf2ff;
      font-size: 14px;
    }

    .ghost {
      min-height: 36px;
      padding: 0 5px;
      color: var(--blue);
      background: transparent;
      font-size: 13px;
    }

    #fileInput {
      position: fixed;
      width: 1px;
      height: 1px;
      left: -9999px;
      opacity: 0;
      pointer-events: none;
    }

    .selection { padding: 8px 4px 2px; }

    .section-row {
      display: flex;
      align-items: center;
      justify-content: space-between;
      gap: 14px;
      padding: 8px 5px 12px;
    }

    .section-row strong { font-size: 14px; letter-spacing: -0.01em; }

    .preview-grid {
      display: grid;
      grid-template-columns: repeat(auto-fill, minmax(92px, 1fr));
      gap: 9px;
      max-height: 44vh;
      overflow-y: auto;
      padding: 1px 1px 8px;
      scrollbar-width: thin;
    }

    .thumb {
      position: relative;
      aspect-ratio: 1 / 1;
      overflow: hidden;
      border: 1px solid #e2e9f3;
      border-radius: 14px;
      background: linear-gradient(145deg, #eef3fa, #e3ebf6);
    }

    .thumb img, .thumb video {
      width: 100%;
      height: 100%;
      display: block;
      object-fit: cover;
    }

    .thumb-fallback {
      position: absolute;
      inset: 0;
      display: grid;
      place-items: center;
      padding: 8px;
      color: #718096;
      font-size: 10px;
      font-weight: 650;
      text-align: center;
      word-break: break-word;
    }

    .thumb-remove {
      position: absolute;
      top: 6px;
      right: 6px;
      width: 26px;
      height: 26px;
      display: grid;
      place-items: center;
      padding: 0;
      border: 1px solid rgba(255, 255, 255, 0.6);
      border-radius: 50%;
      color: white;
      background: rgba(8, 18, 34, 0.62);
      backdrop-filter: blur(8px);
      -webkit-backdrop-filter: blur(8px);
      font-size: 16px;
      line-height: 1;
      cursor: pointer;
    }

    .video-badge {
      position: absolute;
      left: 7px;
      bottom: 7px;
      padding: 3px 7px;
      border-radius: 7px;
      color: white;
      background: rgba(8, 18, 34, 0.66);
      font-size: 10px;
      font-weight: 700;
      backdrop-filter: blur(8px);
    }

    .action-bar {
      display: flex;
      align-items: center;
      justify-content: space-between;
      gap: 16px;
      padding: 14px 4px 3px;
    }

    .file-meta { min-width: 0; }

    .file-meta strong { display: block; font-size: 14px; }
    .file-meta span { display: block; margin-top: 2px; color: var(--muted); font-size: 12px; }

    .progress-card, .success-card { margin-top: 14px; padding: 24px; }

    .progress-head {
      display: flex;
      align-items: center;
      gap: 16px;
      margin-bottom: 20px;
    }

    .pulse {
      position: relative;
      width: 50px;
      height: 50px;
      flex: 0 0 50px;
      display: grid;
      place-items: center;
      border-radius: 16px;
      color: var(--blue);
      background: #eaf2ff;
    }

    .pulse::after {
      content: "";
      position: absolute;
      inset: -5px;
      border: 1px solid rgba(20, 110, 245, 0.22);
      border-radius: 20px;
      animation: pulse 1.7s ease-out infinite;
    }

    @keyframes pulse {
      0% { transform: scale(0.94); opacity: 0.8; }
      75%, 100% { transform: scale(1.11); opacity: 0; }
    }

    .progress-title { min-width: 0; }
    .progress-title h2 { margin: 0 0 3px; font-size: 18px; letter-spacing: -0.025em; }
    .progress-title p { margin: 0; color: var(--muted); font-size: 12px; }

    .bar-track {
      width: 100%;
      height: 9px;
      overflow: hidden;
      border-radius: 999px;
      background: #e9eef6;
    }

    .bar-fill {
      width: 0%;
      height: 100%;
      border-radius: inherit;
      background: linear-gradient(90deg, #2480f9, #0cb9a1);
      transition: width 180ms ease;
    }

    .progress-foot {
      display: flex;
      justify-content: space-between;
      gap: 12px;
      margin-top: 9px;
      color: var(--muted);
      font-size: 12px;
    }

    .success-card { text-align: center; }

    .success-icon {
      width: 66px;
      height: 66px;
      display: grid;
      place-items: center;
      margin: 2px auto 16px;
      border: 1px solid #c9efdf;
      border-radius: 50%;
      color: var(--green);
      background: var(--green-soft);
    }

    .success-icon svg { width: 32px; height: 32px; }
    .success-card h2 { margin: 0 0 6px; font-size: 22px; letter-spacing: -0.03em; }
    .success-card p { margin: 0 auto 18px; max-width: 420px; color: var(--muted); font-size: 14px; line-height: 1.5; }

    .failure-box {
      margin: 14px 0 18px;
      padding: 12px 14px;
      border: 1px solid #ffd8dc;
      border-radius: 13px;
      color: #8b2631;
      background: #fff2f3;
      font-size: 12px;
      line-height: 1.5;
      text-align: left;
    }

    .spinner {
      width: 21px;
      height: 21px;
      border: 2.5px solid #c8dcff;
      border-top-color: var(--blue);
      border-radius: 50%;
      animation: spin 0.8s linear infinite;
    }

    @keyframes spin { to { transform: rotate(360deg); } }

    .appear { animation: arrive 280ms cubic-bezier(.2, .8, .2, 1) both; }
    @keyframes arrive {
      from { opacity: 0; transform: translateY(10px) scale(0.99); }
      to { opacity: 1; transform: translateY(0) scale(1); }
    }

    main {
      width: 100%;
      min-width: 0;
    }

    main section {
      min-width: 0;
    }

    footer {
      display: flex;
      align-items: center;
      justify-content: center;
      gap: 7px;
      padding: 22px 10px 4px;
      color: #8995a8;
      font-size: 11px;
      text-align: center;
    }

    footer svg { width: 13px; height: 13px; flex: 0 0 13px; }

    [hidden] { display: none !important; }

    @media (max-width: 430px) {
      .shell { padding-left: 14px; padding-right: 14px; }
      .top { gap: 11px; margin-bottom: 18px; }
      .brand { width: 46px; height: 46px; flex-basis: 46px; border-radius: 15px; }
      h1 { font-size: 21px; }
      .subtitle { font-size: 12px; }
      .live { display: none; }
      .drop { min-height: 220px; }
      .action-bar { align-items: stretch; flex-direction: column; gap: 12px; }
      .action-bar .primary { width: 100%; }
    }
  </style>
</head>
<body>
  <div class="shell">
    <header class="top">
      <div class="brand" aria-hidden="true">
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
          <rect x="3" y="5" width="14" height="14" rx="3.2"></rect>
          <path d="M7 15l3.1-3.2a1.4 1.4 0 0 1 2 0l1.7 1.8"></path>
          <path d="M13.5 12.5l1.4-1.4a1.4 1.4 0 0 1 2 0l.6.6"></path>
          <circle cx="12.4" cy="9.2" r="1.15" fill="currentColor" stroke="none"></circle>
          <path d="M19.5 9.5v7.2a2.8 2.8 0 0 1-2.8 2.8H9.5"></path>
          <path d="M18.8 5.5l2.1 2.1-2.1 2.1" transform="translate(0 4)"></path>
        </svg>
      </div>
      <div class="titles">
        <h1>Kirim ke Mac</h1>
        <p class="subtitle">Pilih foto, sisanya PhotoMove yang urus.</p>
      </div>
      <div class="live"><span></span>Wi-Fi</div>
    </header>

    <main>
      <section class="card select-card" id="selectCard">
        <input id="fileInput" type="file" accept="image/*,video/*,.heic,.heif,.livephoto" multiple>

        <div class="drop" id="dropZone">
          <div class="upload-glyph" aria-hidden="true">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round">
              <path d="M4.5 15.5V8.8A2.8 2.8 0 0 1 7.3 6h9.4a2.8 2.8 0 0 1 2.8 2.8v6.7"></path>
              <path d="M4.5 14.2l3.1-3.1a1.7 1.7 0 0 1 2.4 0l2.2 2.2"></path>
              <path d="M12.1 14.4l1.3-1.3a1.7 1.7 0 0 1 2.4 0l3.7 3.7"></path>
              <circle cx="15.8" cy="9.5" r="1.15"></circle>
              <path d="M12 21v-6.2"></path>
              <path d="M9.5 17.1L12 14.6l2.5 2.5"></path>
            </svg>
          </div>
          <h2>Pilih foto dari HP</h2>
          <p>Bisa banyak sekaligus. Format asli tetap utuh, termasuk HEIC dan video.</p>
          <button type="button" class="primary" id="pickButton">Pilih dari Foto</button>
        </div>

        <div class="selection" id="selection" hidden>
          <div class="section-row">
            <strong id="countLabel">0 item dipilih</strong>
            <button type="button" class="ghost" id="clearButton">Hapus semua</button>
          </div>
          <div class="preview-grid" id="previewGrid" aria-label="Pratinjau file terpilih"></div>
          <div class="action-bar">
            <div class="file-meta">
              <strong id="sizeLabel">0 MB</strong>
              <span>Dipindah langsung ke folder pilihan di Mac</span>
            </div>
            <button type="button" class="primary" id="sendButton">Kirim ke Mac</button>
          </div>
        </div>
      </section>

      <section class="card progress-card appear" id="progressCard" hidden aria-live="polite">
        <div class="progress-head">
          <div class="pulse" aria-hidden="true"><div class="spinner"></div></div>
          <div class="progress-title">
            <h2 id="progressTitle">Mengirim foto</h2>
            <p id="progressFile">Menyiapkan...</p>
          </div>
        </div>
        <div class="bar-track"><div class="bar-fill" id="progressBar"></div></div>
        <div class="progress-foot">
          <span id="progressPercent">0%</span>
          <span id="progressCount">0 dari 0</span>
        </div>
      </section>

      <section class="card success-card appear" id="successCard" hidden aria-live="polite">
        <div class="success-icon" id="successIcon" aria-hidden="true">
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
            <path d="M5 12.5l4.2 4.2L19 7"></path>
          </svg>
        </div>
        <h2 id="successTitle">Foto berhasil dipindah</h2>
        <p id="successSubtitle">Semua file sudah masuk ke Mac.</p>
        <div class="failure-box" id="failureBox" hidden></div>
        <button type="button" class="secondary" id="againButton">Pilih foto lain</button>
      </section>
    </main>

    <footer>
      <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
        <path d="M12 3l7 3v5c0 4.4-2.9 8-7 10-4.1-2-7-5.6-7-10V6l7-3z"></path>
        <path d="M9.5 12l1.7 1.7 3.5-3.7"></path>
      </svg>
      Transfer lokal · file tidak lewat internet
    </footer>
  </div>

  <script>
    (() => {
      "use strict";

      const token = new URLSearchParams(location.search).get("t") || "";
      const input = document.getElementById("fileInput");
      const dropZone = document.getElementById("dropZone");
      const pickButton = document.getElementById("pickButton");
      const selection = document.getElementById("selection");
      const previewGrid = document.getElementById("previewGrid");
      const countLabel = document.getElementById("countLabel");
      const sizeLabel = document.getElementById("sizeLabel");
      const clearButton = document.getElementById("clearButton");
      const sendButton = document.getElementById("sendButton");
      const selectCard = document.getElementById("selectCard");
      const progressCard = document.getElementById("progressCard");
      const progressBar = document.getElementById("progressBar");
      const progressPercent = document.getElementById("progressPercent");
      const progressCount = document.getElementById("progressCount");
      const progressFile = document.getElementById("progressFile");
      const progressTitle = document.getElementById("progressTitle");
      const successCard = document.getElementById("successCard");
      const successIcon = document.getElementById("successIcon");
      const successTitle = document.getElementById("successTitle");
      const successSubtitle = document.getElementById("successSubtitle");
      const failureBox = document.getElementById("failureBox");
      const againButton = document.getElementById("againButton");

      let selected = [];
      let nextID = 1;
      let uploading = false;

      if (!token) {
        pickButton.disabled = true;
        sendButton.disabled = true;
        progressTitle.textContent = "Link tidak valid";
        progressFile.textContent = "Scan ulang QR dari aplikasi PhotoMove di Mac.";
      }

      const formatBytes = (bytes) => {
        if (!Number.isFinite(bytes) || bytes <= 0) return "0 KB";
        const units = ["B", "KB", "MB", "GB"];
        const power = Math.min(Math.floor(Math.log(bytes) / Math.log(1024)), units.length - 1);
        const value = bytes / Math.pow(1024, power);
        return value.toLocaleString("id-ID", { maximumFractionDigits: power === 0 ? 0 : 1 }) + " " + units[power];
      };

      const fileKey = (file) => [file.name, file.size, file.lastModified].join("|");

      const openPicker = () => {
        if (!uploading) input.click();
      };

      const addFiles = (fileList) => {
        const known = new Set(selected.map((item) => fileKey(item.file)));
        for (const file of Array.from(fileList || [])) {
          if (!file || (!file.type.startsWith("image/") && !file.type.startsWith("video/"))) continue;
          const key = fileKey(file);
          if (known.has(key)) continue;
          known.add(key);
          selected.push({ id: nextID++, file, url: URL.createObjectURL(file) });
        }
        input.value = "";
        render();
      };

      const removeItem = (id) => {
        const index = selected.findIndex((item) => item.id === id);
        if (index < 0) return;
        URL.revokeObjectURL(selected[index].url);
        selected.splice(index, 1);
        render();
      };

      const clearSelection = () => {
        selected.forEach((item) => URL.revokeObjectURL(item.url));
        selected = [];
        render();
      };

      const makeThumb = (item) => {
        const card = document.createElement("div");
        card.className = "thumb";

        if (item.file.type.startsWith("video/")) {
          const video = document.createElement("video");
          video.src = item.url;
          video.muted = true;
          video.playsInline = true;
          video.preload = "metadata";
          card.appendChild(video);

          const badge = document.createElement("span");
          badge.className = "video-badge";
          badge.textContent = "VIDEO";
          card.appendChild(badge);
        } else {
          const image = document.createElement("img");
          image.src = item.url;
          image.alt = "";
          image.loading = "lazy";
          const fallback = document.createElement("div");
          fallback.className = "thumb-fallback";
          fallback.textContent = item.file.name.split(".").pop()?.toUpperCase() || "FOTO";
          fallback.hidden = true;
          image.addEventListener("error", () => {
            image.hidden = true;
            fallback.hidden = false;
          }, { once: true });
          card.appendChild(image);
          card.appendChild(fallback);
        }

        const remove = document.createElement("button");
        remove.type = "button";
        remove.className = "thumb-remove";
        remove.setAttribute("aria-label", "Hapus " + (item.file.name || "file"));
        remove.textContent = "×";
        remove.addEventListener("click", (event) => {
          event.stopPropagation();
          removeItem(item.id);
        });
        card.appendChild(remove);
        return card;
      };

      const render = () => {
        const hasFiles = selected.length > 0;
        selection.hidden = !hasFiles;
        dropZone.hidden = hasFiles;

        if (!hasFiles) return;

        const totalBytes = selected.reduce((sum, item) => sum + item.file.size, 0);
        countLabel.textContent = selected.length.toLocaleString("id-ID") + " item dipilih";
        sizeLabel.textContent = formatBytes(totalBytes);
        previewGrid.replaceChildren();

        selected.slice(0, 60).forEach((item) => previewGrid.appendChild(makeThumb(item)));
        if (selected.length > 60) {
          const more = document.createElement("div");
          more.className = "thumb";
          more.style.display = "grid";
          more.style.placeItems = "center";
          more.style.color = "#65738b";
          more.style.fontSize = "13px";
          more.style.fontWeight = "700";
          more.textContent = "+" + (selected.length - 60);
          previewGrid.appendChild(more);
        }
      };

      const uploadOne = (file, onProgress) => new Promise((resolve, reject) => {
        const fallbackNames = ["Foto", "Video"];
        const name = file.name || (fallbackNames[file.type.startsWith("video/") ? 1 : 0] + "-" + Date.now() + (file.type.startsWith("video/") ? ".mov" : ".jpg"));
        const xhr = new XMLHttpRequest();
        const endpoint = "/upload?t=" + encodeURIComponent(token) + "&name=" + encodeURIComponent(name);

        xhr.open("POST", endpoint, true);
        xhr.setRequestHeader("Content-Type", "application/octet-stream");
        xhr.upload.onprogress = (event) => {
          if (event.lengthComputable) onProgress(event.loaded, event.total);
        };
        xhr.onload = () => {
          let result = null;
          try { result = JSON.parse(xhr.responseText); } catch (_) {}
          if (xhr.status >= 200 && xhr.status < 300 && result && result.ok) {
            resolve(result);
          } else {
            reject(new Error(result && result.error ? result.error : "Gagal mengirim (" + xhr.status + ")"));
          }
        };
        xhr.onerror = () => reject(new Error("Koneksi ke Mac terputus. Pastikan masih di Wi-Fi yang sama."));
        xhr.onabort = () => reject(new Error("Pengiriman dibatalkan."));
        xhr.send(file);
      });

      const sendAll = async () => {
        if (uploading || selected.length === 0 || !token) return;

        const items = selected.slice();
        const totalBytes = Math.max(1, items.reduce((sum, item) => sum + item.file.size, 0));
        let completedBytes = 0;
        let sent = 0;
        let duplicates = 0;
        const failures = [];
        uploading = true;

        sendButton.disabled = true;
        selectCard.hidden = true;
        successCard.hidden = true;
        progressCard.hidden = false;
        progressBar.style.width = "0%";
        progressPercent.textContent = "0%";
        progressCount.textContent = "0 dari " + items.length;
        progressTitle.textContent = "Mengirim ke Mac";

        for (let index = 0; index < items.length; index++) {
          const item = items[index];
          progressFile.textContent = (index + 1) + " / " + items.length + " · " + (item.file.name || "Foto");
          progressBar.style.width = "0%";

          try {
            const result = await uploadOne(item.file, (loaded) => {
              const percent = Math.min(100, ((completedBytes + Math.min(loaded, item.file.size)) / totalBytes) * 100);
              progressBar.style.width = percent.toFixed(1) + "%";
              progressPercent.textContent = Math.round(percent) + "%";
            });

            if (result.duplicate) duplicates++;
            else sent++;
          } catch (error) {
            failures.push({ name: item.file.name || "Foto", message: error.message || "Gagal dikirim" });
          }

          completedBytes += item.file.size;
          const percent = Math.min(100, (completedBytes / totalBytes) * 100);
          progressBar.style.width = percent.toFixed(1) + "%";
          progressPercent.textContent = Math.round(percent) + "%";
          progressCount.textContent = (index + 1) + " dari " + items.length;
        }

        uploading = false;
        sendButton.disabled = false;
        progressCard.hidden = true;
        successCard.hidden = false;
        successCard.classList.remove("appear");
        void successCard.offsetWidth;
        successCard.classList.add("appear");

        const moved = sent + duplicates;
        if (moved > 0) {
          successTitle.textContent = moved === 1 ? "1 file berhasil dipindah" : moved + " file berhasil dipindah";
          let detail = duplicates > 0
            ? "File yang sama sudah ada di Mac, jadi tidak diduplikasi."
            : "Semua file sudah masuk ke folder pilihan di Mac.";
          if (failures.length > 0) detail += " " + failures.length + " file perlu dicoba lagi.";
          successSubtitle.textContent = detail;
          successIcon.style.color = "#0d9f6e";
          successIcon.style.background = "#e9f9f2";
          successIcon.style.borderColor = "#c9efdf";
        } else {
          successTitle.textContent = "Belum ada yang terkirim";
          successSubtitle.textContent = "Periksa koneksi Wi-Fi, lalu coba lagi dari aplikasi di Mac.";
          successIcon.style.color = "#d63c4c";
          successIcon.style.background = "#fff2f3";
          successIcon.style.borderColor = "#ffd8dc";
        }

        if (failures.length > 0) {
          failureBox.hidden = false;
          failureBox.replaceChildren();
          const title = document.createElement("strong");
          title.textContent = "File yang gagal:";
          failureBox.appendChild(title);
          failures.slice(0, 5).forEach((failure) => {
            const line = document.createElement("div");
            line.textContent = failure.name + " — " + failure.message;
            failureBox.appendChild(line);
          });
          if (failures.length > 5) {
            const line = document.createElement("div");
            line.textContent = "+" + (failures.length - 5) + " file lainnya";
            failureBox.appendChild(line);
          }
        } else {
          failureBox.hidden = true;
        }
      };

      const reset = () => {
        progressCard.hidden = true;
        successCard.hidden = true;
        selectCard.hidden = false;
        clearSelection();
      };

      pickButton.addEventListener("click", (event) => {
        event.stopPropagation();
        openPicker();
      });
      dropZone.addEventListener("click", openPicker);
      input.addEventListener("change", () => addFiles(input.files));
      clearButton.addEventListener("click", clearSelection);
      sendButton.addEventListener("click", sendAll);
      againButton.addEventListener("click", reset);

      ["dragenter", "dragover"].forEach((name) => {
        dropZone.addEventListener(name, (event) => {
          event.preventDefault();
          dropZone.classList.add("dragging");
        });
      });
      ["dragleave", "drop"].forEach((name) => {
        dropZone.addEventListener(name, (event) => {
          event.preventDefault();
          dropZone.classList.remove("dragging");
        });
      });
      dropZone.addEventListener("drop", (event) => {
        if (event.dataTransfer && event.dataTransfer.files) addFiles(event.dataTransfer.files);
      });

      window.addEventListener("beforeunload", (event) => {
        if (uploading) {
          event.preventDefault();
          event.returnValue = "";
        }
      });
    })();
  </script>
</body>
</html>
"""#
}

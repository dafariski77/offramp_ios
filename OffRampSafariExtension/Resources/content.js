(() => {
  let clipCount = 0;
  const startTime = Date.now();
  const seenSrcs = new Set();

  // Hide Reels / Shorts / Explore containers while keeping DMs & search intact
  const style = document.createElement("style");
  style.textContent = `
    a[href*="/reels"], a[href*="/explore"], ytd-reel-shelf-renderer, ytm-reel-shelf-renderer {
      display: none !important;
    }
  `;
  document.documentElement.appendChild(style);

  // Subtle 34pt translucent corner HUD pill
  const pill = document.createElement("div");
  pill.style.cssText = `
    position: fixed; bottom: 18px; right: 16px; z-index: 999999;
    height: 34px; padding: 0 12px; border-radius: 17px;
    background: rgba(11, 12, 14, 0.86); color: #F4F5F7;
    border: 1px solid #262A32; font: 600 13px/34px -apple-system, sans-serif;
    font-variant-numeric: tabular-nums; backdrop-filter: blur(12px);
  `;
  pill.textContent = "0 clips · 00:00";
  document.body.appendChild(pill);

  const observer = new IntersectionObserver((entries) => {
    for (const entry of entries) {
      if (entry.isIntersecting && entry.target.tagName === "VIDEO") {
        const key = entry.target.currentSrc || entry.target.src || String(seenSrcs.size);
        if (!seenSrcs.has(key)) {
          seenSrcs.add(key);
          clipCount += 1;
        }
      }
    }
  }, { threshold: 0.6 });

  const scanVideos = () => document.querySelectorAll("video").forEach((v) => observer.observe(v));
  scanVideos();
  new MutationObserver(scanVideos).observe(document.body, { childList: true, subtree: true });

  setInterval(() => {
    const secs = Math.floor((Date.now() - startTime) / 1000);
    const mm = String(Math.floor(secs / 60)).padStart(2, "0");
    const ss = String(secs % 60).padStart(2, "0");
    pill.textContent = `${clipCount} clips · ${mm}:${ss}`;
  }, 1000);

  window.addEventListener("pagehide", () => {
    browser.runtime.sendMessage({
      type: "sessionEnd",
      host: location.hostname,
      clipsCount: clipCount,
      startedAt: startTime,
      endedAt: Date.now()
    });
  });
})();

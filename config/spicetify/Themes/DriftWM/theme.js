// DriftWM Spicetify Theme Companion
// Live-reloads Material You colors.css whenever Matugen updates the wallpaper palette,
// without restarting Spotify or interrupting playback.

(function driftwmThemeLiveColors() {
  const STYLE_ID = "driftwm-live-colors";
  let lastCss = "";
  let inFlight = false;

  async function refreshColors() {
    if (inFlight) return;
    inFlight = true;
    try {
      const res = await fetch(`https://xpui.app.spotify.com/colors.css?ts=${Date.now()}`, {
        cache: "no-store",
      });
      if (!res.ok) return;
      const css = await res.text();
      if (!css || css === lastCss) return;
      lastCss = css;

      let el = document.getElementById(STYLE_ID);
      if (!el) {
        el = document.createElement("style");
        el.id = STYLE_ID;
        document.head.appendChild(el);
      }
      el.textContent = css;
    } catch {
      // Ignore transient fetch errors during startup
    } finally {
      inFlight = false;
    }
  }

  // Initial sync once DOM is ready, then check on focus & periodically
  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", refreshColors, { once: true });
  } else {
    refreshColors();
  }
  window.addEventListener("focus", refreshColors);
  setInterval(refreshColors, 4000);
})();

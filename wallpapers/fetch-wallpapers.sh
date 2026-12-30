#!/usr/bin/env bash
set -euo pipefail

# Curated high-res static & live wallpaper pack downloader (keeps git repo lightweight!)
# Usage:
#   ./fetch-wallpapers.sh             # 20 real 4K Northern Lights & Mountains + 6 HD/4K Live videos
#   ./fetch-wallpapers.sh --live      # 6 HD/4K Live looping video wallpapers (Aurora ISS, Atacama 4K Milky Way, Meteors, etc.)
#   ./fetch-wallpapers.sh --cyber     # 16 Cyberpunk & Rainy Neon Japan wallpapers
#   ./fetch-wallpapers.sh --space     # 10 4K Space & Nebula wallpapers
#   ./fetch-wallpapers.sh --anime     # 32 Rem / Ram / Re:Zero & Scenic Anime wallpapers
#   ./fetch-wallpapers.sh --all       # Download every pack

WALL_DIR="${WALLPAPER_DIR:-$HOME/Pictures/Wallpapers}"
mkdir -p "$WALL_DIR"
cd "$WALL_DIR"

MODE="${1:-default}"
UA_WIKI="DriftwmRiceFetcher/1.0 (https://github.com/yoka-cant-sleep/Driftwm-rice)"

dl() {
  local name="$1"
  local url="$2"
  local ua="${3:-Mozilla/5.0}"
  if [ -f "$name" ]; then
    echo "SKIP $name (already exists)"
    return
  fi
  curl -fsSL --retry 2 -A "$ua" -o "$name" "$url" && echo "OK   $name" || { rm -f "$name"; echo "FAIL $name"; }
}

fetch_nature() {
  echo "==> Downloading 12 real 4K Northern Lights (Aurora Borealis) photos..."
  dl "aurora-01-myvatn-iceland.jpg" "https://thumb.wikimedia.org/wikipedia/commons/thumb/9/99/039_Northern_lights_over_M%C3%BDvatn_%28Iceland%29_Photo_by_Giles_Laurent.jpg/3840px-039_Northern_lights_over_M%C3%BDvatn_%28Iceland%29_Photo_by_Giles_Laurent.jpg" "$UA_WIKI"
  dl "aurora-02-lofoten-norway.jpg" "https://thumb.wikimedia.org/wikipedia/commons/thumb/8/86/Lofoten%2C_Norway_%28Unsplash%29.jpg/3840px-Lofoten%2C_Norway_%28Unsplash%29.jpg" "$UA_WIKI"
  dl "aurora-03-abisko-sweden.jpg" "https://thumb.wikimedia.org/wikipedia/commons/thumb/a/a6/Aurora_in_Abisko_near_Tornetr%C3%A4sk.jpg/3840px-Aurora_in_Abisko_near_Tornetr%C3%A4sk.jpg" "$UA_WIKI"
  dl "aurora-04-alaska-eielson.jpg" "https://upload.wikimedia.org/wikipedia/commons/d/d3/Aurora_borealis_over_Eielson_Air_Force_Base%2C_Alaska.jpg" "$UA_WIKI"
  dl "aurora-05-magenta-g5-sweden.jpg" "https://thumb.wikimedia.org/wikipedia/commons/thumb/e/e3/Magenta_G5_aurora_over_Tuntorp%2C_Lysekil_Municipality_11.jpg/3840px-Magenta_G5_aurora_over_Tuntorp%2C_Lysekil_Municipality_11.jpg" "$UA_WIKI"
  dl "aurora-06-g5-curtains-sweden.jpg" "https://thumb.wikimedia.org/wikipedia/commons/thumb/9/9d/G5_aurora_over_Tuntorp%2C_Lysekil_Municipality_15.jpg/3840px-G5_aurora_over_Tuntorp%2C_Lysekil_Municipality_15.jpg" "$UA_WIKI"
  dl "aurora-07-pink-perseids.jpg" "https://thumb.wikimedia.org/wikipedia/commons/thumb/4/44/Pink_aurora_with_two_small_Perseid_meteors_over_Tuntorp.jpg/3840px-Pink_aurora_with_two_small_Perseid_meteors_over_Tuntorp.jpg" "$UA_WIKI"
  dl "aurora-08-perseids-night.jpg" "https://thumb.wikimedia.org/wikipedia/commons/thumb/3/31/Aurora_and_perseids.jpg/3840px-Aurora_and_perseids.jpg" "$UA_WIKI"
  dl "aurora-09-green-arcs-estonia.jpg" "https://thumb.wikimedia.org/wikipedia/commons/thumb/0/07/Virmalised_18.03.15_%282%29.jpg/3840px-Virmalised_18.03.15_%282%29.jpg" "$UA_WIKI"
  dl "aurora-10-reflections-estonia.jpg" "https://thumb.wikimedia.org/wikipedia/commons/thumb/b/b3/Auroras_in_Estonia.jpg/3840px-Auroras_in_Estonia.jpg" "$UA_WIKI"
  dl "aurora-11-chukotka-arctic.jpg" "https://upload.wikimedia.org/wikipedia/commons/4/4d/%D0%9F%D0%BE%D0%BB%D1%8F%D1%80%D0%BD%D0%BE%D0%B5_%D1%81%D0%B8%D1%8F%D0%BD%D0%B8%D0%B5_%D0%BD%D0%B0_%D0%A7%D1%83%D0%BA%D0%BE%D1%82%D0%BA%D0%B5.jpg" "$UA_WIKI"
  dl "aurora-12-crimson-green-lucim.jpg" "https://thumb.wikimedia.org/wikipedia/commons/thumb/7/76/Zorza_polarna%2C_Lucim-01.jpg/3840px-Zorza_polarna%2C_Lucim-01.jpg" "$UA_WIKI"

  echo "==> Downloading 8 real 4K Mountain photos..."
  dl "mountain-01-lake-louise-rockies.jpg" "https://thumb.wikimedia.org/wikipedia/commons/thumb/6/6c/1_lake_louise_pano_2019.jpg/3840px-1_lake_louise_pano_2019.jpg" "$UA_WIKI"
  dl "mountain-02-dolomites-falzarego.jpg" "https://thumb.wikimedia.org/wikipedia/commons/thumb/8/86/Cappella_Passo_Falzarego_Sass_Stria.jpg/3840px-Cappella_Passo_Falzarego_Sass_Stria.jpg" "$UA_WIKI"
  dl "mountain-03-raftsundet-norway.jpg" "https://upload.wikimedia.org/wikipedia/commons/4/45/Afternoon_at_Tennfjorden%2C_Raftsundet%2C_Hinn%C3%B8ya%2C_Norway%2C_2015_September.jpg" "$UA_WIKI"
  dl "mountain-04-julian-alps.jpg" "https://upload.wikimedia.org/wikipedia/commons/a/a4/Julian_Alps_with_Prisojnik_and_Razor.jpg" "$UA_WIKI"
  dl "mountain-05-scottish-highlands.jpg" "https://thumb.wikimedia.org/wikipedia/commons/thumb/3/3f/A_small_loch_in_the_saddle_between_Beinn_an_Dothaidh_and_Beinn_Dorain%2C_Scotland_01.jpg/3840px-A_small_loch_in_the_saddle_between_Beinn_an_Dothaidh_and_Beinn_Dorain%2C_Scotland_01.jpg" "$UA_WIKI"
  dl "mountain-06-aosta-alps-italy.jpg" "https://thumb.wikimedia.org/wikipedia/commons/thumb/d/d9/Lago_Fall%C3%A8re%2C_Valle_d%27Aosta_%282415m%29_002.jpg/3840px-Lago_Fall%C3%A8re%2C_Valle_d%27Aosta_%282415m%29_002.jpg" "$UA_WIKI"
  dl "mountain-07-lac-de-roy-alps.jpg" "https://thumb.wikimedia.org/wikipedia/commons/thumb/6/68/Lac_de_Roy_10.jpg/3840px-Lac_de_Roy_10.jpg" "$UA_WIKI"
  dl "mountain-08-mount-teide.jpg" "https://thumb.wikimedia.org/wikipedia/commons/thumb/3/35/20250708_Teide_03.jpg/3840px-20250708_Teide_03.jpg" "$UA_WIKI"
}

fetch_live() {
  echo "==> Downloading 6 real HD/4K Live Video Wallpapers..."
  dl "live-01-atacama-milkyway-4k.webm" "https://upload.wikimedia.org/wikipedia/commons/e/e0/ALMA_time-lapse_2011_%28part_1%29.webm" "$UA_WIKI"
  sleep 1
  dl "live-02-iss-aurora-space.webm" "https://upload.wikimedia.org/wikipedia/commons/e/ef/ISS075-E-90012-91124-20260907-Night_-_2026-09-07_ISS075_1113_Night.webm" "$UA_WIKI"
  sleep 1
  dl "live-03-geminids-meteors.webm" "https://upload.wikimedia.org/wikipedia/commons/e/e4/Geminids_2021.webm" "$UA_WIKI"
  sleep 1
  dl "live-04-orion-lake-stars.webm" "https://upload.wikimedia.org/wikipedia/commons/2/22/Imaging_the_Orion_Nebula_at_Mud_Lake.webm" "$UA_WIKI"
  sleep 1
  dl "live-05-solar-eclipse.webm" "https://upload.wikimedia.org/wikipedia/commons/1/17/Annular_Solar_Eclipse_-_26th_December_2019_-_Kinnigoli%2C_India_-_Timelapse_Video.webm" "$UA_WIKI"
  sleep 1
  dl "live-06-atlas-comet-sky.webm" "https://upload.wikimedia.org/wikipedia/commons/1/1d/3I-ATLAS_video_noirlab2525b.webm" "$UA_WIKI"

  if [ -x "$HOME/.local/bin/set-wallpaper" ]; then
    "$HOME/.local/bin/set-wallpaper" --gen-thumbs || true
  fi
}

fetch_cyber() {
  echo "==> Downloading 16 Cyberpunk & Rainy Neon Japan wallpapers..."
  dl "cyber-01-neon-4l3pmr.jpg" "https://w.wallhaven.cc/full/4l/wallhaven-4l3pmr.jpg"
  dl "cyber-02-neon-2evx9g.jpg" "https://w.wallhaven.cc/full/2e/wallhaven-2evx9g.jpg"
  dl "cyber-03-neon-oxwj1l.jpg" "https://w.wallhaven.cc/full/ox/wallhaven-oxwj1l.jpg"
  dl "cyber-04-neon-zyxpxy.jpg" "https://w.wallhaven.cc/full/zy/wallhaven-zyxpxy.jpg"
  dl "cyber-05-neon-gp3593.jpg" "https://w.wallhaven.cc/full/gp/wallhaven-gp3593.jpg"
  dl "cyber-06-neon-7j38je.png" "https://w.wallhaven.cc/full/7j/wallhaven-7j38je.png"
  dl "cyber-07-neon-y8wp1g.jpg" "https://w.wallhaven.cc/full/y8/wallhaven-y8wp1g.jpg"
  dl "cyber-08-neon-2166p6.png" "https://w.wallhaven.cc/full/21/wallhaven-2166p6.png"
  dl "cyber-09-neon-ml1zz1.jpg" "https://w.wallhaven.cc/full/ml/wallhaven-ml1zz1.jpg"
  dl "cyber-10-neon-weg677.png" "https://w.wallhaven.cc/full/we/wallhaven-weg677.png"
  dl "cyber-11-japan-wq37kp.jpg" "https://w.wallhaven.cc/full/wq/wallhaven-wq37kp.jpg"
  dl "cyber-12-japan-5gjlp9.jpg" "https://w.wallhaven.cc/full/5g/wallhaven-5gjlp9.jpg"
  dl "cyber-13-japan-lmyz8q.png" "https://w.wallhaven.cc/full/lm/wallhaven-lmyz8q.png"
  dl "cyber-14-japan-0qmxeq.png" "https://w.wallhaven.cc/full/0q/wallhaven-0qmxeq.png"
  dl "cyber-15-japan-8xxwyj.jpg" "https://w.wallhaven.cc/full/8x/wallhaven-8xxwyj.jpg"
  dl "cyber-16-japan-yqeoqk.jpg" "https://w.wallhaven.cc/full/yq/wallhaven-yqeoqk.jpg"
}

fetch_space() {
  echo "==> Downloading 10 4K Space & Nebula wallpapers..."
  dl "space-01-nebula-eoj9qr.jpg" "https://w.wallhaven.cc/full/eo/wallhaven-eoj9qr.jpg"
  dl "space-02-nebula-e78z9l.jpg" "https://w.wallhaven.cc/full/e7/wallhaven-e78z9l.jpg"
  dl "space-03-nebula-lq5z8p.jpg" "https://w.wallhaven.cc/full/lq/wallhaven-lq5z8p.jpg"
  dl "space-04-nebula-2emx69.jpg" "https://w.wallhaven.cc/full/2e/wallhaven-2emx69.jpg"
  dl "space-05-nebula-zm6g9v.jpg" "https://w.wallhaven.cc/full/zm/wallhaven-zm6g9v.jpg"
  dl "space-06-nebula-j86lwq.jpg" "https://w.wallhaven.cc/full/j8/wallhaven-j86lwq.jpg"
  dl "space-07-nebula-kw31kd.jpg" "https://w.wallhaven.cc/full/kw/wallhaven-kw31kd.jpg"
  dl "space-08-nebula-k7838q.jpg" "https://w.wallhaven.cc/full/k7/wallhaven-k7838q.jpg"
  dl "space-09-nebula-weowzp.jpg" "https://w.wallhaven.cc/full/we/wallhaven-weowzp.jpg"
  dl "space-10-nebula-zxy37j.jpg" "https://w.wallhaven.cc/full/zx/wallhaven-zxy37j.jpg"
}

fetch_anime() {
  echo "==> Downloading curated 16:9 Rem / Ram / Re:Zero & scenic anime wallpapers..."
  dl "anime-01-rem-ey7vjl.png" "https://w.wallhaven.cc/full/ey/wallhaven-ey7vjl.png"
  dl "anime-02-rem-28j5dm.jpg" "https://w.wallhaven.cc/full/28/wallhaven-28j5dm.jpg"
  dl "anime-03-rem-mp19lm.png" "https://w.wallhaven.cc/full/mp/wallhaven-mp19lm.png"
  dl "anime-04-rem-ram-d5175j.png" "https://w.wallhaven.cc/full/d5/wallhaven-d5175j.png"
  dl "anime-05-rem-p2e1ge.png" "https://w.wallhaven.cc/full/p2/wallhaven-p2e1ge.png"
  dl "anime-06-rem-ram-5g5ow3.jpg" "https://w.wallhaven.cc/full/5g/wallhaven-5g5ow3.jpg"
  dl "anime-07-rem-3k33e6.png" "https://w.wallhaven.cc/full/3k/wallhaven-3k33e6.png"
  dl "anime-08-rem-zxqk9o.png" "https://w.wallhaven.cc/full/zx/wallhaven-zxqk9o.png"
  dl "anime-09-rem-ram-lqjwvp.jpg" "https://w.wallhaven.cc/full/lq/wallhaven-lqjwvp.jpg"
  dl "anime-10-rem-ram-od5el9.png" "https://w.wallhaven.cc/full/od/wallhaven-od5el9.png"
  dl "anime-11-ram-eokelr.png" "https://w.wallhaven.cc/full/eo/wallhaven-eokelr.png"
  dl "anime-12-rem-ram-2kdr36.png" "https://w.wallhaven.cc/full/2k/wallhaven-2kdr36.png"
  dl "anime-13-rem-ram-lq5wzp.png" "https://w.wallhaven.cc/full/lq/wallhaven-lq5wzp.png"
  dl "anime-14-rem-ram-8xed5j.jpg" "https://w.wallhaven.cc/full/8x/wallhaven-8xed5j.jpg"
  dl "anime-15-rem-ram-p88ydp.png" "https://w.wallhaven.cc/full/p8/wallhaven-p88ydp.png"
  dl "anime-16-meadow-sky-g85vp3.jpg" "https://w.wallhaven.cc/full/g8/wallhaven-g85vp3.jpg"
  dl "anime-17-meadow-sky-5787d5.jpg" "https://w.wallhaven.cc/full/57/wallhaven-5787d5.jpg"
  dl "anime-18-meadow-sky-6oe337.png" "https://w.wallhaven.cc/full/6o/wallhaven-6oe337.png"
  dl "anime-19-meadow-sky-qr9987.jpg" "https://w.wallhaven.cc/full/qr/wallhaven-qr9987.jpg"
  dl "anime-20-meadow-sky-9dxkod.jpg" "https://w.wallhaven.cc/full/9d/wallhaven-9dxkod.jpg"
  dl "anime-21-meadow-sky-p955gm.jpg" "https://w.wallhaven.cc/full/p9/wallhaven-p955gm.jpg"
  dl "anime-22-meadow-sky-6ovvz6.png" "https://w.wallhaven.cc/full/6o/wallhaven-6ovvz6.png"
  dl "anime-34-scenic-9mjoy1.png" "https://w.wallhaven.cc/full/9m/wallhaven-9mjoy1.png"
  dl "anime-35-scenic-pkgkkp.png" "https://w.wallhaven.cc/full/pk/wallhaven-pkgkkp.png"
  dl "anime-36-scenic-x6128o.jpg" "https://w.wallhaven.cc/full/x6/wallhaven-x6128o.jpg"
  dl "anime-37-scenic-yjk6ml.jpg" "https://w.wallhaven.cc/full/yj/wallhaven-yjk6ml.jpg"
  dl "anime-38-scenic-72yzje.jpg" "https://w.wallhaven.cc/full/72/wallhaven-72yzje.jpg"
  dl "anime-39-scenic-oxkdd9.png" "https://w.wallhaven.cc/full/ox/wallhaven-oxkdd9.png"
  dl "anime-40-scenic-72lej9.png" "https://w.wallhaven.cc/full/72/wallhaven-72lej9.png"
  dl "anime-41-scenic-wq59xx.jpg" "https://w.wallhaven.cc/full/wq/wallhaven-wq59xx.jpg"
  dl "anime-42-scenic-vg7vk8.jpg" "https://w.wallhaven.cc/full/vg/wallhaven-vg7vk8.jpg"
  dl "anime-43-scenic-gp7mq3.jpg" "https://w.wallhaven.cc/full/gp/wallhaven-gp7mq3.jpg"
}

case "$MODE" in
  --live)  fetch_live ;;
  --cyber) fetch_cyber ;;
  --space) fetch_space ;;
  --anime) fetch_anime ;;
  --all)   fetch_nature; fetch_live; fetch_cyber; fetch_space; fetch_anime ;;
  *)       fetch_nature; fetch_live ;;
esac

echo "Done! Wallpapers saved to: $WALL_DIR"

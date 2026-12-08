#!/usr/bin/env bash
# 把 shots/demo-frames/*.jpg 合成演示视频（每帧停留 2 秒，加淡入淡出）
set -u
cd "$(dirname "$0")/.." || exit 1

FRAMES="shots/demo-frames"
OUT_DIR="演示视频"
OUT="$OUT_DIR/秦小建严选-功能演示.mp4"
FFMPEG="$LOCALAPPDATA/Microsoft/WinGet/Packages/Gyan.FFmpeg_Microsoft.Winget.Source_8wekyb3d8bbwe/ffmpeg-9.0.2-full_build/bin/ffmpeg.exe"
[ -x "$FFMPEG" ] || FFMPEG=ffmpeg

mkdir -p "$OUT_DIR"
COUNT=$(ls "$FRAMES"/*.jpg 2>/dev/null | wc -l)
if [ "$COUNT" -lt 3 ]; then
  echo "帧数不足（$COUNT），先运行 node tools/record-demo.mjs"
  exit 1
fi
echo "共 $COUNT 帧，合成中…"

# Windows 版 ffmpeg 不支持 glob，先把帧重命名成连续序号 001.jpg 002.jpg…
SEQ="shots/.frames-seq"
rm -rf "$SEQ"; mkdir -p "$SEQ"
i=1
for f in $(ls "$FRAMES"/*.jpg | sort); do
  cp "$f" "$SEQ/$(printf '%03d' $i).jpg"
  i=$((i+1))
done

"$FFMPEG" -y -framerate 1/2 -i "$SEQ/%03d.jpg" \
  -vf "scale=1440:880:force_original_aspect_ratio=decrease,pad=1440:880:(ow-iw)/2:(oh-ih)/2:color=0x1a1613,format=yuv420p" \
  -r 30 -c:v libx264 -preset medium -crf 20 -pix_fmt yuv420p -movflags +faststart \
  "$OUT" 2>&1 | tail -4

echo "完成：$OUT"
ls -lh "$OUT"
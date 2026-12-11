#!/usr/bin/env bash
# Senaryodan videoya tek komut:
#   scripts/video-yap.sh senaryolar/<ad>.json
# 1) Chatterbox ile seslendirir  2) WhisperX ile kelime zamanlarini cikarir
# 3) Remotion ile kelime kelime altyazili MP4 render eder -> cikti/<ad>.mp4
set -euo pipefail
cd "$(dirname "$0")/.."
SENARYO=${1:?kullanim: scripts/video-yap.sh senaryolar/<ad>.json}
AD=$(python3 -c "import json,sys;print(json.load(open(sys.argv[1],encoding='utf-8'))['ad'])" "$SENARYO")
IS="isler/$AD"
mkdir -p "$IS" cikti "motor/public/isler/$AD"
export HF_HUB_DISABLE_XET=1          # modelleri duz HTTPS ile indir (Xet sunucusuna gerek kalmaz)
export PYANNOTE_METRICS_ENABLED=0    # pyannote (WhisperX'in icinde) otel.pyannote.ai'ye kullanim verisi gondermesin
export HF_HUB_DISABLE_TELEMETRY=1

echo "== 1/3 seslendirme"
if [ -f "$IS/ses.wav" ] && [ "$IS/ses.wav" -nt "$SENARYO" ] && [ -z "${YENIDEN:-}" ]; then
  echo "   senaryo degismedi, mevcut ses kullaniliyor (yeniden uretmek icin: YENIDEN=1)"
else
  .venv-tts/bin/python scripts/seslendir.py "$SENARYO" "$IS"
fi
echo "== 2/3 hizalama"
.venv-stt/bin/python scripts/hizala.py "$IS"

python3 - "$SENARYO" "$IS" <<'PY'
import json, sys
s = json.load(open(sys.argv[1], encoding='utf-8')); d = sys.argv[2]
b = json.load(open(f'{d}/sahneler.json', encoding='utf-8'))
k = json.load(open(f'{d}/kelimeler.json', encoding='utf-8'))
props = {'ad': s['ad'], 'baslik': s.get('baslik', s['ad']), 'renk': s.get('renk', '#e8a33d'), 'format': s.get('format', '9x16'),
         'sure': b['sure'], 'sahneler': b['sahneler'], 'kelimeler': k}
json.dump(props, open(f'{d}/props.json', 'w', encoding='utf-8'), ensure_ascii=False)
PY
cp "$IS/ses.wav" "motor/public/isler/$AD/ses.wav"

echo "== 3/3 render"
TARAYICI=()
[ -n "${CHROME:-}" ] && TARAYICI=(--browser-executable="$CHROME")
(cd motor && npx remotion render src/index.ts anlatim "../cikti/$AD.mp4" --props="../$IS/props.json" "${TARAYICI[@]}" --log=error)
echo "hazir: cikti/$AD.mp4"

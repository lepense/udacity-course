# Video makinesi

Bir JSON senaryodan seslendirmeli, kelime kelime kinetik altyazılı MP4 üretir. Tek komut:

```bash
scripts/video-yap.sh senaryolar/sisifos.json     # -> cikti/sisifos.mp4
```

## Hat

```
senaryo.json ─► Chatterbox (seslendirme, Türkçe) ─► WhisperX (kelime zamanları) ─► Remotion (anlatım kompozisyonu) ─► MP4
```

| Parça | Ne | Nerede | Lisans |
|---|---|---|---|
| Motor | Remotion 4 + cinetic kiti | `motor/` | Remotion: bireyler ve ≤3 çalışanlı şirketler için ücretsiz; daha büyük şirket için lisans gerekir. cinetic: MIT |
| Seslendirme | Chatterbox Multilingual (23 dil) | `.venv-tts`, `scripts/seslendir.py` | MIT (proje Ağustos 2026'dan beri arşivde, bakım yok) |
| Hizalama | WhisperX + Türkçe wav2vec2 | `.venv-stt`, `scripts/hizala.py` | BSD-2 |
| Ajan skill'leri | cinetic, Remotion Skills (14), Motion Design | `.claude/skills/` | Sürümler: `.claude/skills/KAYNAKLAR.md` |

## Senaryo biçimi

```json
{
  "ad": "dosya-adi",
  "baslik": "Ekranda görünen başlık",
  "dil": "tr",
  "format": "9x16",          // 9x16 (Reels/Shorts/TikTok), 16x9 (YouTube), 1x1
  "renk": "#e8a33d",         // tek vurgu rengi
  "tohum": 42,               // aynı tohum = aynı ses
  "ses_ornegi": "benim-sesim.wav",   // isteğe bağlı: 5-10 sn kendi sesin; o sesle konuşur
  "ses_ayari": { "vurgu": 0.5, "cfg": 0.5 },
  "sahneler": [ { "metin": "Bir cümle ya da iki." } ]
}
```

Ses klonlamayı yalnızca kendi sesinle ya da izni alınmış seslerle kullan. Chatterbox ürettiği sese görünmez bir filigran (Perth) ekler.

## Kurulum (yeni makine)

```bash
# gereken: Node 22+, ffmpeg, uv, Python 3.12 (uv kurar)
cd motor && npm ci --ignore-scripts && cd ..
scripts/kurulum-ses.sh                       # NVIDIA GPU varsa: TORCH_INDEX=https://download.pytorch.org/whl/cu124 scripts/kurulum-ses.sh
```

İlk çalıştırmada modeller HuggingFace'ten iner (Chatterbox ~3 GB, Türkçe hizalama ~1.2 GB).

## Önizleme ve elle düzenleme

```bash
cd motor && npx remotion studio src/index.ts      # tarayıcıda tüm kompozisyonlar, cinetic örnek filmleri dahil
```

Ajanla (Claude Code) bu klasörde çalışırken `cinetic` ve `remotion-*` skill'leri otomatik devreye girer: "bu senaryoya bir açılış sahnesi ekle", "altyazı stilini değiştir" gibi istekler için.

## Gizlilik notu
WhisperX'in bağımlılığı **pyannote.audio** varsayılan olarak `otel.pyannote.ai` adresine kullanım verisi (telemetri) göndermeye çalışır. `video-yap.sh` bunu `PYANNOTE_METRICS_ENABLED=0` ile kapatır; `kurulum-ses.sh` de kalıcı olarak kapatır. HuggingFace telemetrisi de `HF_HUB_DISABLE_TELEMETRY=1` ile kapalıdır.

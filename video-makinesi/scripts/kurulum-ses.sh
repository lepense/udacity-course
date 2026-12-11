#!/usr/bin/env bash
# Ses katmanini kurar: iki ayri Python ortami (torch surumleri cakistigi icin).
#   .venv-tts : Chatterbox (metinden konusma, Turkce dahil)
#   .venv-stt : WhisperX   (kelime kelime zamanlama)
# Paketler incelenmis commit'lere sabitlenir. GPU yoksa CPU torch kullanilir.
set -euo pipefail
cd "$(dirname "$0")/.."
CHATTERBOX_SHA=ab55923c27757c90cfcc407baa57dc25a7d25217
WHISPERX_SHA=8d8e43bf3698dd1df4b011c0f1a8dd1d468ae365
TORCH_INDEX=${TORCH_INDEX:-https://download.pytorch.org/whl/cpu}   # NVIDIA icin: https://download.pytorch.org/whl/cu124

uv venv -q --python 3.12 .venv-tts
uv pip install -q --python .venv-tts --index-url "$TORCH_INDEX" "torch==2.6.0" "torchaudio==2.6.0"
uv pip install -q --python .venv-tts "chatterbox-tts @ git+https://github.com/resemble-ai/chatterbox@${CHATTERBOX_SHA}"

uv venv -q --python 3.12 .venv-stt
uv pip install -q --python .venv-stt --index-url "$TORCH_INDEX" "torch~=2.8.0" "torchaudio~=2.8.0" "torchvision~=0.23.0"
uv pip install -q --python .venv-stt "whisperx @ git+https://github.com/m-bain/whisperX@${WHISPERX_SHA}"
# WhisperX cumle bolme icin NLTK punkt_tab verisini ister; ortamin icine konur (indirme sirasinda takilmasin)
mkdir -p .venv-stt/nltk_data/tokenizers
curl -sfL --retry 3 https://raw.githubusercontent.com/nltk/nltk_data/gh-pages/packages/tokenizers/punkt_tab.zip -o .venv-stt/punkt_tab.zip
.venv-stt/bin/python -m zipfile -e .venv-stt/punkt_tab.zip .venv-stt/nltk_data/tokenizers/ && rm .venv-stt/punkt_tab.zip
# pyannote telemetrisini kalici olarak kapat (varsayilan acik, otel.pyannote.ai'ye gonderir)
PYANNOTE_METRICS_ENABLED=0 .venv-stt/bin/python -c "from pyannote.audio.telemetry.metrics import set_telemetry_metrics as s; s(False, save_choice_as_default=True)"
echo "ses katmani kuruldu"

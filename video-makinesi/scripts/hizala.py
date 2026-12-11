"""Bilinen metni sese hizalar (WhisperX, wav2vec2): her kelimenin baslangic ve bitis zamani.

Metni zaten bildigimiz icin yaziya dokme (transkripsiyon) yapilmaz; sadece hizalanir. Bu hem hizli hem
de altyazida yazim hatasi olmamasini saglar.

Kullanim: .venv-stt/bin/python scripts/hizala.py <is_klasoru>
Okur: ses.wav, sahneler.json   Yazar: kelimeler.json
"""
import json
import sys
from pathlib import Path

import whisperx


def main(is_klasoru: str) -> None:
    d = Path(is_klasoru)
    bilgi = json.loads((d / "sahneler.json").read_text(encoding="utf-8"))
    ses = whisperx.load_audio(str(d / "ses.wav"))
    model, meta = whisperx.load_align_model(language_code=bilgi["dil"], device="cpu")
    segmentler = [{"text": s["metin"], "start": s["baslangic"], "end": s["bitis"]} for s in bilgi["sahneler"]]
    sonuc = whisperx.align(segmentler, model, meta, ses, "cpu", return_char_alignments=False)

    kelimeler = []
    for si, seg in enumerate(sonuc["segments"]):
        sahne = bilgi["sahneler"][si] if si < len(bilgi["sahneler"]) else bilgi["sahneler"][-1]
        onceki_bitis = sahne["baslangic"]
        for w in seg.get("words", []):
            # hizalanamayan kelime (sayi, sembol) bir oncekinin bitisine yapistirilir
            bas = w.get("start", onceki_bitis)
            bit = w.get("end", bas + 0.25)
            kelimeler.append({"k": w["word"], "bas": round(bas, 3), "bit": round(bit, 3), "sahne": si})
            onceki_bitis = bit
    (d / "kelimeler.json").write_text(json.dumps(kelimeler, ensure_ascii=False, indent=1), encoding="utf-8")
    print(f"[hizala] {len(kelimeler)} kelime hizalandi -> {d / 'kelimeler.json'}")


if __name__ == "__main__":
    main(sys.argv[1])

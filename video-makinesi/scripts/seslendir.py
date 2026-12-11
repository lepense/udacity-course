"""Senaryodaki her sahneyi Chatterbox ile seslendirir ve tek bir ses dosyasina birlestirir.

Kullanim: .venv-tts/bin/python scripts/seslendir.py <senaryo.json> <is_klasoru>
Cikti:   <is_klasoru>/ses.wav ve <is_klasoru>/sahneler.json (her sahnenin metni, baslangici ve bitisi)
"""
import json
import sys
from pathlib import Path

import torch
import torchaudio as ta
from chatterbox.mtl_tts import ChatterboxMultilingualTTS

ARA = 0.35  # sahneler arasindaki sessizlik (saniye)


def main(senaryo_yolu: str, is_klasoru: str) -> None:
    senaryo = json.loads(Path(senaryo_yolu).read_text(encoding="utf-8"))
    out = Path(is_klasoru)
    out.mkdir(parents=True, exist_ok=True)
    dil = senaryo.get("dil", "tr")
    ornek = senaryo.get("ses_ornegi")  # kendi sesinden 5-10 sn'lik bir wav: o sesle konusur
    if ornek:
        ornek = str((Path(senaryo_yolu).parent / ornek).resolve())
    ayar = senaryo.get("ses_ayari", {})

    cihaz = "cuda" if torch.cuda.is_available() else ("mps" if torch.backends.mps.is_available() else "cpu")
    torch.manual_seed(int(senaryo.get("tohum", 42)))  # ayni senaryo ayni sesi verir
    model = ChatterboxMultilingualTTS.from_pretrained(device=cihaz)

    parcalar, sahneler, t = [], [], 0.0
    sessizlik = torch.zeros(1, int(model.sr * ARA))
    for i, sahne in enumerate(senaryo["sahneler"]):
        metin = sahne["metin"].strip()
        print(f"[seslendir] sahne {i + 1}/{len(senaryo['sahneler'])}: {metin[:60]}", flush=True)
        wav = model.generate(
            metin,
            language_id=dil,
            audio_prompt_path=ornek,
            exaggeration=ayar.get("vurgu", 0.5),
            cfg_weight=ayar.get("cfg", 0.5),
        ).cpu()
        sure = wav.shape[-1] / model.sr
        sahneler.append({"metin": metin, "baslangic": round(t, 3), "bitis": round(t + sure, 3), **{k: v for k, v in sahne.items() if k != "metin"}})
        parcalar += [wav, sessizlik]
        t += sure + ARA

    ses = torch.cat(parcalar, dim=-1)
    ta.save(str(out / "ses.wav"), ses, model.sr)
    (out / "sahneler.json").write_text(json.dumps({"dil": dil, "sure": round(t, 3), "sahneler": sahneler}, ensure_ascii=False, indent=2), encoding="utf-8")
    print(f"[seslendir] {t:.1f} sn ses yazildi -> {out / 'ses.wav'}")


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2])

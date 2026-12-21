#!/usr/bin/env python3
"""Efektlerin başındaki sessizliği kırpar: ses görüntüyle aynı anda başlasın.

Bir efekt olay anında (zıplama, vuruş, gıcırtı) çalınır; dosyanın başında
sessizlik varsa ses o kadar geç duyulur. Bu araç ilk vuruştan (tepe
genliğinin onda biri) 5 ms öncesinden keser ve tıkırtı olmasın diye 2 ms
yumuşak giriş ekler. Yeniden çalıştırmak zararsızdır (kırpılmış dosyada
kesilecek boşluk kalmaz).

    python3 tools/ses_bosluk_kirp.py assets/audio/jump.wav ...
"""

import array
import sys
import wave

PREROLL = 0.005
FADE = 0.002
THRESHOLD = 0.1


def trim(path: str) -> None:
    with wave.open(path) as w:
        params = w.getparams()
        if params.sampwidth != 2:
            print(f"{path}: 16 bit değil, atlandı")
            return
        frames = array.array("h", w.readframes(params.nframes))
    ch, sr = params.nchannels, params.framerate
    peak = max(abs(x) for x in frames) or 1
    first = next(i for i, x in enumerate(frames) if abs(x) > peak * THRESHOLD)
    start = max(0, first // ch - int(PREROLL * sr))
    if start == 0:
        print(f"{path}: boşluk yok")
        return
    out = frames[start * ch :]
    fade = int(FADE * sr)
    for i in range(min(fade, len(out) // ch)):
        k = i / fade
        for c in range(ch):
            out[i * ch + c] = int(out[i * ch + c] * k)
    with wave.open(path, "wb") as w:
        w.setparams(params)
        w.writeframes(out.tobytes())
    print(f"{path}: {start / sr * 1000:.0f} ms kırpıldı")


if __name__ == "__main__":
    for p in sys.argv[1:]:
        trim(p)

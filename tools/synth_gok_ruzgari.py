#!/usr/bin/env python3
"""Göğün ortam sesi (amb_sky): alçak uğultu ve yumuşak, uzak rüzgâr.

Eskisi 17 kHz'e dek uzanan beyaz gürültüydü; bölüm açılırken, anlatım
başlamadan önce cızırtı gibi duyuluyordu. Burada rüzgâr dar bantlardan
kurulur ve 1 kHz'in üstü dik biçimde kesilir. Bütün katmanlar döngü boyunca
periyodiktir (frekans düzleminde üretilir): dikiş duyulmaz.

  python3 tools/synth_gok_ruzgari.py   (numpy ister; ardından
  python3 tools/sesleri_sikistir.py ile sıkıştırılır)
"""
import pathlib
import wave

import numpy as np

SR = 44100
SURE = 24
N = SR * SURE
rng = np.random.default_rng(1660)
f = np.fft.rfftfreq(N, 1 / SR)
t = np.arange(N) / SR


def bant(orta, genis):
    """Ortası [orta] Hz olan, eteği yumuşak periyodik gürültü."""
    genlik = np.exp(-0.5 * (np.log2(np.maximum(f, 1) / orta) / genis) ** 2)
    genlik *= 1 / (1 + (f / 1100) ** 8)
    faz = rng.uniform(0, 2 * np.pi, len(f))
    x = np.fft.irfft(genlik * np.exp(1j * faz), N)
    return x / np.sqrt(np.mean(x**2))


def nefes(devir, faz, taban):
    """Döngüye tam sığan ağır yükselip alçalma (taban – 1)."""
    s = 0.5 + 0.5 * np.sin(2 * np.pi * devir * t / SURE + faz)
    s = s * (0.75 + 0.25 * np.sin(2 * np.pi * (devir * 2 + 1) * t / SURE + 1.3))
    return taban + (1 - taban) * s


# Uğultu: birbirine çok yakın alçak sesler, döngüye tam sığan frekanslarda.
ugultu = np.zeros(N)
for hz, g in ((73.4, 1.0), (73.6, 0.7), (110.1, 0.6), (146.8, 0.35), (220.2, 0.12)):
    ugultu += g * np.sin(2 * np.pi * round(hz * SURE) / SURE * t + rng.uniform(0, 6))
ugultu *= nefes(1, 0.4, 0.7)
ugultu /= np.sqrt(np.mean(ugultu**2))

ses = (
    0.55 * ugultu
    + 0.85 * bant(150, 0.7) * nefes(2, 0.0, 0.45)
    + 0.60 * bant(320, 0.45) * nefes(3, 1.1, 0.25)
    + 0.26 * bant(560, 0.28) * nefes(2, 3.4, 0.10)
)
ses *= 10 ** (-22 / 20) / np.sqrt(np.mean(ses**2))
assert np.max(np.abs(ses)) < 0.9
yol = pathlib.Path("assets_src/audio/amb_sky.wav")
with wave.open(str(yol), "wb") as w:
    w.setnchannels(1)
    w.setsampwidth(2)
    w.setframerate(SR)
    w.writeframes((ses * 32767).astype("<i2").tobytes())
print("yazıldı", yol)

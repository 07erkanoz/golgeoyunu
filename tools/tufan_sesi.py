"""Gemi'nin güvertesi: yağmur ve dalga döngüsü (assets/audio/tufan.ogg).

Dışarıdan kayıt kullanılmaz; ses burada üretilir. 28 saniye: geminin yedi
saniyelik yalpasının dört katı (dalga görüntüyle aynı ritimde kabarır).
Gürültü frekans uzayında süzüldüğü için döngünün eki duyulmaz.

    python3 tools/tufan_sesi.py assets/audio/tufan.ogg
"""
import subprocess
import sys

import numpy as np

SR, SN = 44100, 28
N = SR * SN
rng = np.random.default_rng(1661)
t = np.arange(N) / SR
f = np.fft.rfftfreq(N, 1 / SR)


def suz(egri):
    """Verilen frekans eğrisiyle dikişsiz gürültü (RMS 1)."""
    s = np.fft.irfft(np.fft.rfft(rng.standard_normal(N)) * egri, N)
    return s / np.sqrt(np.mean(s**2))


def bant(alt, ust, egim=1.0):
    g = np.maximum(f, 1.0)
    return (1 / (1 + (alt / g) ** 4)) * (1 / (1 + (g / ust) ** 4)) * g ** (-egim / 2)


# Yağmurun hışırtısı: orta ve tiz, ağır ağır açılıp kapanır.
yagmur = suz(bant(900, 7500, 0.7)) * (1 + 0.16 * np.sin(2 * np.pi * t * 3 / SN))
# Tahtaya düşen iri damlalar.
damla = np.zeros(N)
for _ in range(SN * 46):
    i, u = rng.integers(N), rng.integers(260, 900)
    k = np.arange(u)
    v = np.exp(-k / (u * 0.16)) * np.sin(2 * np.pi * rng.uniform(500, 1900) * k / SR)
    np.add.at(damla, (i + k) % N, v * rng.uniform(0.15, 1) ** 2)
damla /= np.sqrt(np.mean(damla**2))
# Dalga: yedi saniyede bir kabaran, köpürüp çekilen derin uğultu.
faz = (t / 7) % 1
kabar = np.where(faz < 0.3, np.sin(faz / 0.3 * np.pi / 2) ** 2, np.exp(-(faz - 0.3) * 4.2))
kabar = np.fft.irfft(np.fft.rfft(kabar) * np.exp(-((f / 2.0) ** 2)), N)
dalga = suz(bant(45, 420, 1.6)) * (0.35 + 0.9 * kabar)
kopuk = suz(bant(500, 4200, 1.0)) * np.clip(kabar, 0, None) ** 1.6
ruzgar = suz(bant(160, 520, 1.2)) * (0.7 + 0.3 * np.sin(2 * np.pi * t * 5 / SN + 1))

s = 0.42 * yagmur + 0.13 * damla + 0.75 * dalga + 0.42 * kopuk + 0.22 * ruzgar
s = np.tanh(s / np.max(np.abs(s)) * 1.7)
s *= 0.13 / np.sqrt(np.mean(s**2))
s = np.clip(s, -0.95, 0.95)
subprocess.run(
    ["ffmpeg", "-y", "-loglevel", "error", "-f", "s16le", "-ar", str(SR), "-ac", "1",
     "-i", "-", "-c:a", "libvorbis", "-q:a", "3", sys.argv[1]],
    input=(s * 32767).astype("<i2").tobytes(), check=True)

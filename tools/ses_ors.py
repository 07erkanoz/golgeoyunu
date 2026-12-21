#!/usr/bin/env python3
"""Örs sesi: çekicin kızgın demiri örsün üstünde dövüşü (sentez).

Yakından, birkaç adım öteden duyulan tek vuruş: keskin bir çarpma, ardından
örsün metal gövdesinin uyumsuz (harmonik olmayan) kısmi tınıları çınlar ve
söner; altında kütüğün kısa, boğuk gümlemesi. Demir yumuşak olduğu için
çınlama kısa kesilir. Üç ayrı vuruş (anvil_1..3): çekicin her inişi biraz
başka yere değer, tını hafifçe kayar.

    python3 tools/ses_ors.py   → assets/audio/anvil_1.wav ... anvil_3.wav
"""

import array
import math
import random
import wave

SR = 22050
DUR = 0.75

# Örs gövdesinin kısmi tınıları (Hz) ve sönüm süreleri (s): yüksekler
# daha çabuk söner.
PARTIALS = [
    (1020, 0.34, 1.0),
    (1710, 0.26, 0.7),
    (2580, 0.18, 0.55),
    (3470, 0.12, 0.4),
    (4630, 0.08, 0.3),
    (6120, 0.05, 0.18),
]


def take(seed: int) -> array.array:
    rnd = random.Random(seed)
    detune = 1 + (rnd.random() - 0.5) * 0.04
    n = int(SR * DUR)
    out = [0.0] * n
    for f, decay, amp in PARTIALS:
        f *= detune * (1 + (rnd.random() - 0.5) * 0.01)
        a = amp * (0.75 + 0.5 * rnd.random())
        ph = rnd.random() * 2 * math.pi
        for i in range(n):
            t = i / SR
            out[i] += a * math.exp(-t / decay) * math.sin(2 * math.pi * f * t + ph)
    # Çarpma: 4 ms'lik geniş bantlı tık (yüksek geçirgen gürültü).
    prev = 0.0
    for i in range(int(SR * 0.004)):
        t = i / SR
        x = rnd.uniform(-1, 1)
        hp = x - prev
        prev = x
        out[i] += 1.4 * hp * math.exp(-t / 0.0012)
    # Kütüğün gümlemesi: kısa, alçak.
    for i in range(int(SR * 0.12)):
        t = i / SR
        out[i] += 0.9 * math.exp(-t / 0.025) * math.sin(2 * math.pi * 150 * t)
    # Kuyruğu sessize indir (kesik bitmesin).
    tail = int(SR * 0.08)
    for i in range(tail):
        out[n - tail + i] *= 1 - i / tail
    peak = max(abs(x) for x in out)
    gain = 0.6 / peak
    return array.array("h", (int(x * gain * 32767) for x in out))


if __name__ == "__main__":
    for k in range(1, 4):
        path = f"assets/audio/anvil_{k}.wav"
        with wave.open(path, "wb") as w:
            w.setnchannels(1)
            w.setsampwidth(2)
            w.setframerate(SR)
            w.writeframes(take(1453 + k).tobytes())
        print(path)

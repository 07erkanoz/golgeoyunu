#version 460 core
#include <flutter/runtime_effect.glsl>

precision highp float;

// Su yüzü: altındaki yansımanın üstüne derinlikle koyulaşan su, uzaktan
// yakına irileşen dalga kırıkları ve ışığın suda dağılması.

uniform vec2 uKok;    // alanın sol üstü (yüzey)
uniform float uDerin; // etkinin derinliği
uniform float uX;     // uKok.x'in 2048'e göre kalanı (desen dünyaya sabit)
uniform float uT;
uniform float uCalk;  // çalkantı: 0 ayna, 1 dalgalı
uniform vec4 uUst;    // yüzeydeki su rengi, a: örtme
uniform vec4 uAlt;    // dipteki su rengi, a: örtme
uniform vec3 uIsik;   // dalga sırtının rengi
uniform vec2 uLam1;   // ışık: x (köke göre), güç
uniform vec3 uRenk1;
uniform vec2 uLam2;
uniform vec3 uRenk2;

out vec4 fragColor;

float kar(vec2 i, float n) {
  i.x = mod(i.x, n);
  vec3 p = fract(vec3(i.xyx) * 0.1031);
  p += dot(p, p.yzx + 33.33);
  return fract((p.x + p.y) * p.z);
}

float gur(vec2 p, float n) {
  vec2 i = floor(p);
  vec2 f = p - i;
  f = f * f * (3.0 - 2.0 * f);
  return mix(
    mix(kar(i, n), kar(i + vec2(1.0, 0.0), n), f.x),
    mix(kar(i + vec2(0.0, 1.0), n), kar(i + vec2(1.0, 1.0), n), f.x),
    f.y);
}

float dalga(float x, float v) {
  float u = x / 2048.0;
  return 0.50 * gur(vec2(u * 30.0 + uT * 0.14, v * 0.34 - uT * 0.30), 30.0)
       + 0.32 * gur(vec2(u * 72.0 - uT * 0.26, v * 0.72 - uT * 0.46), 72.0)
       + 0.18 * gur(vec2(u * 160.0 + uT * 0.48, v * 1.45 + uT * 0.36), 160.0);
}

void main() {
  vec2 q = FlutterFragCoord().xy - uKok;
  float x = q.x + uX;
  float kab = 0.7 + uCalk;
  float yuz = kab * (0.8 * sin(x * 0.0460194 + uT * 1.3)
                   + 0.5 * sin(x * 0.1196505 - uT * 1.9));
  float y = q.y - yuz;
  if (y < -1.2) {
    fragColor = vec4(0.0);
    return;
  }
  float d = clamp(y / uDerin, 0.0, 1.0);
  float v = 16.0 * log(1.0 + max(y, 0.0) / 16.0);
  float n = dalga(x, v);
  float s = n - dalga(x + 3.0, v + 0.55);

  // Su: yüzeyde yansımayı gösterir, derine doğru kendi rengine kapanır.
  vec4 su = mix(uUst, uAlt, smoothstep(0.0, 1.0, d));
  float ort = mix(uUst.a, uAlt.a, pow(d, 0.75));
  // Çukurlar koyu.
  float cukur = smoothstep(0.02, 0.16, -s) * (1.0 - d * 0.7);
  ort = clamp(ort + cukur * (0.20 + 0.22 * uCalk), 0.0, 1.0);
  vec3 renk = su.rgb * (1.0 - 0.35 * cukur);

  // Sırtlar ışık alır; ince ve yatay, yakında irileşir.
  float sirt = smoothstep(0.08, 0.20, s) * smoothstep(0.42, 0.66, n);
  float par = sirt * (1.0 - smoothstep(0.10, 0.80, d)) * (0.26 + 0.34 * uCalk);

  // Işıkların sudaki yolu: aşağı indikçe açılır, dalga sırtlarında kırılır.
  float kir = smoothstep(0.02, 0.13, s);
  float e1 = (q.x - uLam1.x) / (12.0 + 34.0 * d);
  float e2 = (q.x - uLam2.x) / (12.0 + 34.0 * d);
  float g1 = exp(-e1 * e1);
  float g2 = exp(-e2 * e2);
  float son = 1.0 - smoothstep(0.30, 0.90, d);
  vec3 lam = (uRenk1 * uLam1.y * g1 + uRenk2 * uLam2.y * g2)
           * (0.10 + 0.90 * kir) * son;

  // Suyun kıyısı: ince parlak zar, altında koyu gölge.
  float zar = 1.0 - smoothstep(0.0, 1.5, abs(y - 0.4));
  float par2 = zar * (0.36 + 0.34 * n);
  float golge = (1.0 - smoothstep(1.5, 7.0, y)) * 0.22;
  ort = clamp(ort + golge, 0.0, 1.0);

  vec3 c = renk * ort + uIsik * (par + par2) + lam;
  float a = clamp(ort + par + par2 + max(lam.r, max(lam.g, lam.b)) * 0.6, 0.0, 1.0);
  a *= smoothstep(-1.2, 0.0, y);
  fragColor = vec4(min(c, vec3(a)) , a);
}

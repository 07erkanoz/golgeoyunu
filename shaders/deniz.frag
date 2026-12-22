#version 460 core
#include <flutter/runtime_effect.glsl>

precision highp float;

// Denizin içi: yüzeyin alttan görünen kırık ışığı, süzülen huzmeler ve
// derinleştikçe koyulaşan su.

uniform float uYuz;  // su yüzünün dünya yüksekliği
uniform float uSol;  // alanın sol kenarı (dünya)
uniform float uX;    // sol kenarın 4096'ya göre kalanı
uniform float uT;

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
  float u = x / 4096.0;
  return 0.55 * gur(vec2(u * 52.0 + uT * 0.12, v * 0.40 + uT * 0.22), 52.0)
       + 0.30 * gur(vec2(u * 130.0 - uT * 0.24, v * 0.80 + uT * 0.34), 130.0)
       + 0.15 * gur(vec2(u * 300.0 + uT * 0.40, v * 1.60 - uT * 0.30), 300.0);
}

vec3 suRengi(float d) {
  vec3 c = mix(vec3(0.33, 0.66, 0.64), vec3(0.12, 0.42, 0.47),
               smoothstep(0.0, 260.0, d));
  c = mix(c, vec3(0.055, 0.255, 0.335), smoothstep(180.0, 700.0, d));
  c = mix(c, vec3(0.028, 0.135, 0.205), smoothstep(600.0, 1350.0, d));
  return mix(c, vec3(0.014, 0.066, 0.115), smoothstep(1200.0, 2100.0, d));
}

void main() {
  vec2 q = FlutterFragCoord().xy;
  float x = q.x - uSol + uX;
  float yuz = 1.7 * sin(x * 0.0306796 + uT * 1.1)
            + 1.0 * sin(x * 0.0797670 - uT * 1.6);
  float d = q.y - uYuz - yuz;
  if (d < -1.2) {
    fragColor = vec4(0.0);
    return;
  }
  d = max(d, 0.0);
  vec3 c = suRengi(d);
  float u = x / 4096.0;

  // Işığın büyük lekeleri: su her yerde aynı parlamaz.
  float leke = gur(vec2(u * 9.0 + uT * 0.012, d / 420.0), 9.0);
  c *= 0.80 + 0.42 * leke;

  // Huzmeler: eğik iner, birbirine karışır, derinde erir.
  if (d < 1300.0) {
    float a = u - d * 0.26 / 4096.0;
    float h1 = gur(vec2(a * 44.0 + uT * 0.035, uT * 0.10), 44.0);
    float h2 = gur(vec2(a * 118.0 - uT * 0.06, uT * 0.16 + 7.0), 118.0);
    float h = smoothstep(0.42, 0.95, h1 * 0.60 + h2 * 0.40) * 0.86;
    h *= exp(-d / 430.0) * smoothstep(0.0, 70.0, d);
    c += vec3(0.42, 0.68, 0.62) * h * 0.62;
  }

  // Yüzün altı: gümüş gibi kıpırdayan ayna.
  float yk = 1.0 - smoothstep(0.0, 95.0, d);
  if (yk > 0.0) {
    float v = 13.0 * log(1.0 + d / 13.0);
    float n = dalga(x, v);
    float s = n - dalga(x + 4.0, v + 0.6);
    float par = smoothstep(0.05, 0.20, s) * smoothstep(0.36, 0.64, n);
    float koy = smoothstep(0.03, 0.17, -s);
    c = mix(c, c * 0.62, koy * yk * 0.7);
    c += vec3(0.72, 0.92, 0.86) * par * yk * yk * 0.62;
    c += vec3(0.34, 0.50, 0.46) * exp(-d / 9.0) * 0.5;
  }
  // Kıyı zarı.
  float zar = 1.0 - smoothstep(0.0, 1.7, abs(q.y - uYuz - yuz - 0.5));
  c = mix(c, vec3(0.86, 0.98, 0.94), zar * 0.62);

  // Geçişte bant kalmasın.
  c += (fract(sin(dot(q, vec2(12.9898, 78.233))) * 43758.5453) - 0.5) / 255.0;
  float al = smoothstep(-1.2, 0.0, q.y - uYuz - yuz);
  fragColor = vec4(clamp(c, 0.0, 1.0) * al, al);
}

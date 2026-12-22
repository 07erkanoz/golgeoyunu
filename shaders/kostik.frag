#version 460 core
#include <flutter/runtime_effect.glsl>

precision highp float;

// Dalgaların topladığı güneş: kayaların üst yüzünde gezinen ışık ağı.

uniform vec2 uKok;
uniform float uX;
uniform float uBoy;
uniform float uT;
uniform float uGuc;

out vec4 fragColor;

void main() {
  vec2 q = FlutterFragCoord().xy - uKok;
  // Eğik görülen yüz: dikeyde sıkışık.
  vec2 p = vec2((q.x + uX) * 0.0306796, q.y * 0.085);
  float t = uT * 0.55;
  // Bükülmüş iki dalga ağının kesişimi: ince, parlak damarlar.
  vec2 w = p + 0.55 * vec2(sin(p.y * 1.7 + t * 1.3), cos(p.x * 1.0 - t));
  float a1 = abs(sin(w.x + 0.9 * sin(w.y * 1.3 + t)));
  float a2 = abs(sin(w.x * 2.0 - w.y * 1.6 - t * 1.2 + 1.1 * cos(w.y - t * 0.7)));
  float c = pow(1.0 - min(a1, 1.0), 5.0) + 0.8 * pow(1.0 - min(a2, 1.0), 5.0);
  float s = clamp(1.0 - q.y / uBoy, 0.0, 1.0);
  float a = clamp(c, 0.0, 1.0) * s * s * uGuc;
  fragColor = vec4(vec3(0.80, 1.0, 0.93) * a, a);
}

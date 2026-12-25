#version 460 core
#include <flutter/runtime_effect.glsl>

// One softly lit glass bubble. Its light comes from the top left, and bubbles next to it tint its
// edge. Drawn over the shadows, with a transparent background.
precision highp float;

uniform vec2 uCenter;
uniform float uRadius;
uniform float uDark;
uniform vec4 uColor;   // rgb, then 1 for clear glass
uniform vec2 uStretch; // squash along a direction after a bump
uniform vec4 uNear[8]; // direction to a neighbour, strength
uniform vec4 uTint[8]; // its colour

out vec4 fragColor;

void main() {
  vec2 q = FlutterFragCoord().xy - uCenter;
  q -= uStretch * dot(q, uStretch) * 0.5;
  float d = length(q) - uRadius;
  float cover = smoothstep(0.75, -0.75, d);
  if (cover <= 0.0) {
    fragColor = vec4(0.0);
    return;
  }
  vec2 v = q / uRadius;
  float len = min(length(v), 1.0);
  float z = sqrt(max(0.0, 1.0 - len * len));
  vec3 n = vec3(v, z);
  vec2 dir = v / max(len, 0.001);
  vec2 light = normalize(vec2(-0.52, -0.85));
  vec3 l = normalize(vec3(light * 0.86, 0.52));
  vec3 c = uColor.rgb;
  float clear = uColor.a;

  // Deep in the shaded half, lit from above, and glowing where the light leaves the glass.
  float wrap = dot(n, l) * 0.5 + 0.5;
  vec3 g = mix(c * c * 0.62 + c * 0.10, mix(c, vec3(1.0), 0.10), smoothstep(0.08, 0.95, wrap));
  float leaving = max(dot(dir, -light), 0.0);
  g += mix(c, vec3(1.0), 0.18) * pow(leaving, 2.2) * smoothstep(0.45, 1.0, len) * 0.50;
  float alpha = 1.0;

  // Clear glass only brightens what is behind it.
  float clearAlpha = mix(0.50, 0.10, uDark) + pow(len, 5.0) * mix(0.10, 0.08, uDark);
  g = mix(g, vec3(1.0), clear);
  alpha = mix(alpha, clearAlpha, clear);

  vec3 add = vec3(0.0);
  float rim = len * len * len * len * 0.34;
  for (int i = 0; i < 8; i++) {
    float facing = max(dot(dir, uNear[i].xy), 0.0);
    float facing2 = facing * facing;
    add += uTint[i].rgb * (uNear[i].z * facing2 * facing2 * facing * rim);
  }
  float white = pow(1.0 - z, 4.0) * mix(0.18, 0.08, uDark);
  white += smoothstep(0.70, 0.83, len) * (1.0 - smoothstep(0.88, 0.965, len)) *
      pow(max(dot(dir, light), 0.0), 5.0) * mix(0.24, 0.20, uDark);
  white += pow(max(dot(n, l), 0.0), 5.0) * 0.10 * (1.0 - clear);
  white += smoothstep(-1.9, -0.5, d) *
      (0.05 + 0.36 * pow(max(dot(dir, light), 0.0), 1.5) + 0.14 * pow(leaving, 3.0) + 0.12 * clear);
  add += vec3(white);

  vec3 rgb = min(g * alpha + add, vec3(1.0));
  alpha = min(1.0, max(alpha + white * clear, max(rgb.r, max(rgb.g, rgb.b)) * clear + (1.0 - clear)));
  fragColor = vec4(rgb, alpha) * cover;
}

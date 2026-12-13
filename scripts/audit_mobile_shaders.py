#!/usr/bin/env python3
"""Inventory compatibility GLSL that must be translated by a mobile GL provider."""
from pathlib import Path
import re
import collections

root = Path(__file__).resolve().parents[1] / "files/shaders"
features = {
    "fixed-function": r"\bgl_(Vertex|Normal|Color|MultiTexCoord\d+|ModelViewMatrix|ProjectionMatrix|ModelViewProjectionMatrix|NormalMatrix|Fog|LightSource)\b",
    "legacy-varyings": r"\b(attribute|varying|gl_FragColor|gl_TexCoord)\b",
    "desktop-samplers": r"\b(sampler2DArray|sampler2DShadow|samplerBuffer|sampler2DMS)\b",
}
totals = collections.Counter()
for path in sorted(root.rglob("*")):
    if path.suffix not in {".glsl", ".vert", ".frag", ".geom", ".comp", ".omwfx"}:
        continue
    text = path.read_text(errors="replace")
    found = [name for name, pattern in features.items() if re.search(pattern, text)]
    if found:
        totals.update(found)
        print(f"{path.relative_to(root)}: {', '.join(found)}")
print("Totals:", dict(totals))
print("Inventory only; this does not compile or translate shaders.")

#!/usr/bin/env python3
"""Converte os materiais de assets/models/skin.glb em vidro clínico translúcido
para que o corpo humano completo envolva os órgãos internos sem os ocultar."""
import json
import struct
from pathlib import Path

path = Path("assets/models/skin.glb")
data = path.read_bytes()
magic, version, total_len = struct.unpack("<4sII", data[:12])
assert magic == b"glTF" and version == 2, "skin.glb inválido"

json_len, json_type = struct.unpack("<I4s", data[12:20])
assert json_type == b"JSON"
gltf = json.loads(data[20 : 20 + json_len].decode("utf-8"))
rest = data[20 + json_len :]

materials = gltf.get("materials") or []
if not materials:
    materials = [{"name": "ClinicalBodyGlass"}]
    gltf["materials"] = materials

for mat in materials:
    pbr = mat.setdefault("pbrMetallicRoughness", {})
    pbr["baseColorFactor"] = [0.32, 0.56, 0.66, 0.22]
    pbr["metallicFactor"] = 0.05
    pbr["roughnessFactor"] = 0.35
    mat["alphaMode"] = "BLEND"
    mat["doubleSided"] = False

new_json = json.dumps(gltf, separators=(",", ":")).encode("utf-8")
while len(new_json) % 4 != 0:
    new_json += b" "

new_total = 12 + 8 + len(new_json) + len(rest)
out = (
    struct.pack("<4sII", b"glTF", 2, new_total)
    + struct.pack("<I4s", len(new_json), b"JSON")
    + new_json
    + rest
)
path.write_bytes(out)
print(f"Updated {path} ({len(materials)} material(s) -> translucent clinical glass)")

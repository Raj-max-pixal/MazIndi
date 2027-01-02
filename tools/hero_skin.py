"""Puts the skin pictures of freshly built outfits (build_characters.py) into the finished ones, which were worked on afterwards.
usage: python hero_skin.py <game/assets/characters> <folder with the fresh glb files>"""
import json, struct, sys, os
def read(p):
    d = open(p, "rb").read(); l = struct.unpack("<I", d[12:16])[0]; return json.loads(d[20:20 + l]), d[28 + l:]
def blob(j, b, i): v = j["bufferViews"][j["images"][i]["bufferView"]]; return b[v.get("byteOffset", 0):v.get("byteOffset", 0) + v["byteLength"]]
D, F = sys.argv[1:3]
for n in ("formal", "stripe", "jacket", "suit", "veshti"):
    p = f"{D}/hero_{n}.glb"; J, B = read(f"{F}/hero_{n}.glb"); NEW = {q: blob(J, B, [i["name"] for i in J["images"]].index(f"hero_{n}_{q}")) for q in ("skin", "skin_n")}; j, b = read(p); swap = {j["images"][i]["bufferView"]: NEW[q] for q in NEW for i, m in enumerate(j["images"]) if m["name"] == f"hero_{n}_{q}"}; assert len(swap) == 2
    out = bytearray()
    for k, v in enumerate(j["bufferViews"]):
        x = swap.get(k, b[v.get("byteOffset", 0):v.get("byteOffset", 0) + v["byteLength"]]); out += b"\0" * (-len(out) % 4); v["byteOffset"] = len(out); v["byteLength"] = len(x); out += x
    out += b"\0" * (-len(out) % 4); j["buffers"][0]["byteLength"] = len(out); h = json.dumps(j, separators=(",", ":")).encode(); h += b" " * (-len(h) % 4)
    open(p, "wb").write(struct.pack("<4sII", b"glTF", 2, 28 + len(h) + len(out)) + struct.pack("<I4s", len(h), b"JSON") + h + struct.pack("<I4s", len(out), b"BIN\0") + out); print(n, os.path.getsize(p) // 1024, "KB")

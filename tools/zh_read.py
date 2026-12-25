"""Reads the map files of C&C Generals Zero Hour that Electronic Arts published under the GPL v3
(https://github.com/electronicarts/CnC_Modding_Support, folder "Zero Hour/Maps/official"). Used by zh_maps.py."""
import struct
import numpy as np


def refpack(d):
    i = 2; big = d[0] & 0x80; k = 4 if big else 3; i += k; o = bytearray()
    while i < len(d):
        a = d[i]; i += 1
        if a < 0x80: b = d[i]; i += 1; p = a & 3; c = ((a >> 2) & 7) + 3; r = ((a & 0x60) << 3) + b + 1
        elif a < 0xC0: b, e = d[i], d[i + 1]; i += 2; p = b >> 6; c = (a & 0x3f) + 4; r = ((b & 0x3f) << 8) + e + 1
        elif a < 0xE0: b, e, g = d[i], d[i + 1], d[i + 2]; i += 3; p = a & 3; c = ((a & 0x0c) << 6) + g + 5; r = ((a & 0x10) << 12) + (b << 8) + e + 1
        elif a < 0xFC: p = ((a & 0x1f) + 1) * 4; o += d[i:i + p]; i += p; continue
        else: p = a & 3; o += d[i:i + p]; break
        o += d[i:i + p]; i += p; s = len(o) - r
        if r >= c: o += o[s:s + c]
        else:
            for q in range(c): o.append(o[s + q])
    return bytes(o)


class Reader:
    def __init__(s, d, i=0): s.d = d; s.i = i
    def get(s, f): v = struct.unpack_from("<" + f, s.d, s.i); s.i += struct.calcsize("<" + f); return v if len(v) > 1 else v[0]
    def text(s): n = s.get("H"); v = s.d[s.i:s.i + n].decode("latin1"); s.i += n; return v
    def array(s, t, n): a = np.frombuffer(s.d, t, n, s.i); s.i += a.nbytes; return a
    def fields(s, names):
        o = {}
        for _ in range(s.get("H")):
            k = s.get("I"); t = k & 255; n = names.get(k >> 8, "?")
            if t == 0: o[n] = s.get("B") != 0
            elif t == 1: o[n] = s.get("i")
            elif t == 2: o[n] = s.get("f")
            elif t == 3: o[n] = s.text()
            elif t == 4: q = s.get("H"); o[n] = s.d[s.i:s.i + 2 * q].decode("utf-16le"); s.i += 2 * q
            else: raise ValueError("field type %d" % t)
        return o


def read(path):
    d = open(path, "rb").read()
    if d[:4] == b"EAR\0": d = refpack(d[8:])
    assert d[:4] == b"CkMp", path
    r = Reader(d, 4); names = {}
    for _ in range(r.get("i")): n = r.get("B"); s = d[r.i:r.i + n].decode("latin1"); r.i += n; names[r.get("I")] = s
    m = {"objects": [], "areas": [], "world": {}}
    def walk(end):
        while r.i < end:
            i, ver, size = r.get("IHi"); stop = r.i + size; k = names[i]
            if k == "HeightMapData":
                m["w"], m["h"], m["border"] = r.get("iii"); m["edges"] = [r.get("ii") for _ in range(r.get("i"))] if ver >= 4 else []
                n = r.get("i"); m["height"] = r.array("u1", n).reshape(m["h"], m["w"])
            elif k == "BlendTileData":
                n = r.get("i"); w, h = m["w"], m["h"]; tile = r.array("<i2", n).reshape(h, w); r.array("<i2", n)
                if ver >= 6: r.array("<i2", n)
                if ver >= 5: r.array("<i2", n)
                if ver >= 7: r.i += h * ((w + (7 if ver >= 7 else 1)) // 8)
                r.get("i"); r.get("i")
                if ver >= 5: r.get("i")
                kinds = [];
                for _ in range(r.get("i")): a, c, _w, _m = r.get("iiii"); kinds.append((a, c, r.text()))
                look = np.full((h, w), -1); t = tile >> 2
                for q, (a, c, _n) in enumerate(kinds): look[(t >= a) & (t < a + c)] = q
                m["look"] = look; m["looks"] = [q[2] for q in kinds]
            elif k == "WorldInfo": m["world"] = r.fields(names)
            elif k == "ObjectsList": walk(stop)
            elif k == "Object":
                x, y, z = r.get("fff") if ver >= 3 else (*r.get("ff"), 0.0); a = r.get("f"); f = r.get("i"); n = r.text(); m["objects"].append({"x": x, "y": y, "z": z, "a": a, "flags": f, "name": n, "f": r.fields(names)})
            elif k == "PolygonTriggers":
                for _ in range(r.get("i")):
                    n = r.text()
                    if ver >= 4: r.text()
                    r.get("i"); water = ver >= 2 and r.get("B") != 0; river = ver >= 3 and r.get("B") != 0
                    if ver >= 3: r.get("i")
                    m["areas"].append({"name": n, "water": water, "river": river, "pts": [r.get("iii") for _ in range(r.get("i"))]})
            r.i = stop
    walk(len(d)); return m

"""Real human body (MakeHuman, CC0) -> uniformed soldier -> art/man.bin. Run with a Python that has Blender (pip install bpy)."""
import bpy, json, numpy as np, struct, sys
D = "/home/user/makehumancommunity/makehuman/makehuman/data/"
BONES = ["hips", "spine", "chest", "neck", "head", "clavL", "armL", "foreL", "handL", "clavR", "armR", "foreR", "handR", "thighL", "shinL", "footL", "toeL", "thighR", "shinR", "footR", "toeR"]
HEAD = {"hips": "root", "spine": "spine04", "chest": "spine02", "neck": "neck01", "head": "head", "clav": "clavicle", "arm": "upperarm01", "fore": "lowerarm01", "hand": "wrist", "thigh": "upperleg01", "shin": "lowerleg01", "foot": "foot", "toe": "toe2-1"}
SKIN, JACKET, TROUSERS, GLOVE, BOOT, SOLE, EYE = range(7)

def obj(path):
    v = []; f = []; g = ""
    for ln in open(path):
        w = ln.split()
        if not w: continue
        if w[0] == "v": v.append([float(x) for x in w[1:4]])
        elif w[0] == "g": g = w[1]
        elif w[0] == "f": f.append((g, [int(x.split("/")[0]) - 1 for x in w[1:]]))
    return np.array(v), f

def boots(v, boot, W, ix, rest):
    """Every point of the foot moves onto a boot shape: broad flat sole, round toe cap."""
    v = v.copy()
    for s, sg in (("L", -1), ("R", 1)):
        m = boot & (v[:, 0] * sg > 0) & (v[:, 1] < 0.125); f = v[m]; F = rest[ix["foot" + s]]; T = rest[ix["toe" + s]]; d = np.array([T[0] - F[0], 0, T[2] - F[2]]); d /= np.linalg.norm(d); sd = np.array([-d[2], 0, d[0]]); r = f - np.array([F[0], 0, F[2]]); a = r @ d; b = r @ sd; lo, hi = a.min(), a.max(); u = (a - lo) / (hi - lo); a2 = lo + 0.008 + u * (hi - lo - 0.004)
        edge = lambda x: np.sqrt(np.clip(1 - x * x, 0.03, 1)); wide = 0.043 * edge(np.clip((0.16 - u) / 0.17, 0, 1)) * edge(np.clip((u - 0.74) / 0.27, 0, 1)) + 0.007 * np.exp(-((u - 0.70) / 0.16) ** 2); top = np.interp(u, [0, 0.38, 0.55, 0.75, 0.90, 1.0], [0.125, 0.125, 0.098, 0.072, 0.062, 0.040])
        mid = 0.045; an = np.arctan2((f[:, 1] - mid) * 1.1, b); c, k = np.cos(an), np.sin(an); y = np.where(k > 0, mid + np.abs(k) ** 0.8 * (top - mid), mid - np.minimum(np.abs(k) ** 0.45, 1) * (mid - 0.004)); q = np.outer(a2, d) + np.outer(np.sign(c) * np.abs(c) ** 0.65 * wide, sd) + np.array([F[0], 0, F[2]]); q[:, 1] = y
        h = np.clip((0.125 - f[:, 1]) / 0.03, 0, 1)[:, None] * np.where(u < 0.42, 0.8, 1.0)[:, None]; v[m] = f * (1 - h) + q * h
    return v

def build(tris, muscle=0.55, weight=0.15):
    v, faces = obj(D + "3dobjs/base.obj")
    def add(n, k):
        for ln in open(D + "targets/macrodetails/" + n + ".target"):
            w = ln.split()
            if len(w) == 4 and w[0] != "#": v[int(w[0])] += k * np.array([float(x) for x in w[1:]])
    add("caucasian-male-young", 1.0); add("universal-male-young-averagemuscle-averageweight", 1 - muscle - weight); add("universal-male-young-maxmuscle-averageweight", muscle); add("universal-male-young-averagemuscle-maxweight", weight)
    sk = json.load(open(D + "rigs/default.mhskel")); J = {}
    body = [f for g, f in faces if g == "body"]; eye = [f for g, f in faces if g in ("helper-l-eye", "helper-r-eye")]
    used = np.unique(np.concatenate(body)); lo = v[used, 1].min(); k = 1.80 / (v[used, 1].max() - lo); v[:, 1] -= lo; v = v * k; v[:, 0] *= -1; v[:, 2] *= -1       # metres, looking towards -Z
    v[:, 2] += 0.055 - v[sk["joints"]["upperleg01.L____head"], 2].mean()
    for n, ids in sk["joints"].items(): J[n] = v[ids].mean(0)
    def side(n): return ("." + n[-1], n[:-1]) if n[-1] in "LR" and n[:-1] in HEAD else ("", n)
    rest = np.array([J[HEAD[side(b)[1]] + side(b)[0] + "____head"] for b in BONES]); toe_end = J["toe2-1.L____tail"]
    rest[0] = (rest[BONES.index('thighL')] + rest[BONES.index('thighR')]) / 2 + np.array([0, 0.07, 0])
    # weights of 139 bones -> ours
    par = {b: x["parent"] for b, x in sk["bones"].items()}; to = {HEAD[side(b)[1]] + side(b)[0]: i for i, b in enumerate(BONES)}
    def mine(b):
        if b.startswith("toe") and "-1." in b or b.startswith("toe"): return BONES.index("toe" + b[-1])
        while b not in to: b = par[b]
        return to[b]
    W = np.zeros((len(v), 21)); full = json.load(open(D + "rigs/default_weights.mhw"))["weights"]; wf = {}
    for b, l in full.items():
        a = np.array(l); W[a[:, 0].astype(int), mine(b)] += a[:, 1]; wf[b] = a
    # fingers close round a grip
    for s in "LR":
        palm = np.cross(J[f"finger2-1.{s}____head"] - J[f"wrist.{s}____head"], J[f"finger5-1.{s}____head"] - J[f"wrist.{s}____head"]); palm /= np.linalg.norm(palm)
        if s == "R": palm = -palm
        for fi in range(1, 6):
            for jn, ang in ((3, 32), (2, 62 if fi > 1 else 35), (1, 48 if fi > 1 else 18)):
                b = f"finger{fi}-{jn}.{s}"; h = J[b + "____head"]; d = J[b + "____tail"] - h; d /= np.linalg.norm(d); ax = np.cross(d, palm); ax /= np.linalg.norm(ax); a = np.radians(ang) * CURL; Kx = np.array([[0, -ax[2], ax[1]], [ax[2], 0, -ax[0]], [-ax[1], ax[0], 0]]); R = np.eye(3) + np.sin(a) * Kx + (1 - np.cos(a)) * Kx @ Kx
                w = np.zeros(len(v))
                for q in range(jn, 4):
                    if f"finger{fi}-{q}.{s}" in wf: x = wf[f"finger{fi}-{q}.{s}"]; w[x[:, 0].astype(int)] += x[:, 1]
                w = np.clip(w, 0, 1)[:, None]; v[:] = v * (1 - w) + ((v - h) @ R.T + h) * w
    W /= np.maximum(W.sum(1, keepdims=True), 1e-6)
    ix = {b: i for i, b in enumerate(BONES)}
    # neighbours, normals
    tri = np.array([t for f in body for t in ((f[0], f[1], f[2]), (f[0], f[2], f[3]))]); e = np.unique(np.sort(np.vstack([[(f[i], f[(i + 1) % 4]) for i in range(4)] for f in body]), 1), axis=0)
    deg = np.zeros(len(v)); np.add.at(deg, e.ravel(), 1); deg = np.maximum(deg, 1)[:, None]
    def smooth(p, k): q = np.zeros_like(p); np.add.at(q, e[:, 0], p[e[:, 1]]); np.add.at(q, e[:, 1], p[e[:, 0]]); return p + (q / deg - p) * k
    def normals(p):
        n = np.zeros_like(p); c = np.cross(p[tri[:, 1]] - p[tri[:, 0]], p[tri[:, 2]] - p[tri[:, 0]])
        for i in range(3): np.add.at(n, tri[:, i], c)
        n /= np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-12); return n
    nn = normals(v); out = np.sign(np.sum(nn[used] * (v[used] - np.array([0, 1.1, 0])), 1).sum())
    # what each point wears
    reg = np.full(len(v), JACKET); hd = W[:, [ix["head"], ix["neck"]]].sum(1); reg[(hd > 0.5) & (v[:, 1] > 1.50)] = SKIN
    for s in "LR":
        reg[W[:, ix["hand" + s]] > 0.5] = GLOVE; leg = W[:, [ix["thigh" + s], ix["shin" + s], ix["foot" + s], ix["toe" + s]]].sum(1) > 0.5; reg[leg] = TROUSERS; reg[(W[:, ix["shin" + s]] + W[:, ix["foot" + s]] + W[:, ix["toe" + s]] > 0.5) & (v[:, 1] < 0.265)] = BOOT
    reg[(reg == JACKET) & (v[:, 1] < rest[ix["hips"], 1] + 0.035) & (np.abs(v[:, 0]) < 0.24)] = TROUSERS
    cloth = np.isin(reg, (JACKET, TROUSERS)); boot = reg == BOOT; toes = W[:, [ix["toeL"], ix["toeR"]]].sum(1) > 0.3
    for i in range(14):
        q = smooth(v, 0.6); m = cloth | boot; v[m] = q[m]
        if i % 2: q = smooth(v, -0.45); v[m & ~toes] = q[m & ~toes]
    # how far the cloth stands off, and its folds
    n = normals(v) * out; off = np.zeros(len(v)); fold = np.zeros(len(v)); rng = np.random.default_rng(3)
    off[reg == JACKET] = 0.013; off[reg == TROUSERS] = 0.013; off[boot] = 0.011 + 0.010 * np.clip((v[boot, 1] - 0.09) / 0.05, 0, 1); off[reg == GLOVE] = 0.003
    bump = lambda x, c, w: np.exp(-((x - c) / w) ** 2)
    for a, b, wide, folds, isleg in [("arm", "fore", 0.012, 0.0065, 0), ("fore", "hand", 0.010, 0.0065, 0), ("thigh", "shin", 0.018, 0.008, 1), ("shin", "foot", 0.022, 0.010, 1)]:
        for s in "LR":
            A, B = rest[ix[a + s]], rest[ix[b + s]]; L = np.linalg.norm(B - A); d = (B - A) / L; w = W[:, ix[a + s]] * cloth; t = (v - A) @ d / L; r = v - A - np.outer(t * L, d); th = np.arctan2(r[:, 2], r[:, 0])
            low = bump(t, 0.92, 0.35) if a != "shin" else bump(t, 0.52, 0.22); up = bump(t, 0.05, 0.25) if a in ("fore", "shin") else 0
            off += w * (wide * (0.35 + 0.65 * np.sin(np.clip(t, 0, 1) * np.pi)) + (0.026 * bump(t, 0.50, 0.20) if a == "shin" else 0) + (0.010 * bump(t, 0.80, 0.12) if a == "fore" else 0))
            ph = rng.uniform(0, 6.3, 4); g = np.sin(2 * np.pi * (t * L / 0.062 + 0.55 * np.sin(th + ph[0]) + 0.25 * np.sin(2 * th + ph[1]))) + 0.6 * np.sin(2 * np.pi * (t * L / 0.041 - 0.6 * np.sin(th + ph[2]) + 0.2 * np.sin(3 * th + ph[3])))
            fold += w * folds * g * (0.30 + 1.0 * low + 0.9 * up)
    tr = W[:, [0, 1, 2]].sum(1) * cloth; th = np.arctan2(v[:, 2], v[:, 0]); fold += tr * 0.006 * (np.sin(2 * np.pi * (v[:, 1] / 0.075 + 0.5 * np.sin(2 * th + 1))) * bump(v[:, 1], 1.05, 0.12) + np.sin(2 * np.pi * (v[:, 1] / 0.055 + 0.8 * np.sin(th * 2))) * bump(v[:, 1], 0.90, 0.07)); off += tr * 0.008 * bump(v[:, 1], 1.02, 0.12)
    for _ in range(3): off = smooth(off[:, None], 0.5)[:, 0]
    v = v + n * (off + fold)[:, None]
    v[:] = boots(v, boot, W, ix, rest)
    # into Blender: every region is thinned out on its own share
    idx = np.full(len(v), -1); idx[used] = np.arange(len(used)); me = bpy.data.meshes.new("m"); me.from_pydata(v[used].tolist(), [], [[int(idx[i]) for i in f] for f in body]); ob = bpy.data.objects.new("m", me); bpy.context.collection.objects.link(ob)
    for i, b in enumerate(BONES):
        vg = ob.vertex_groups.new(name=b)
        for j in np.nonzero(W[used, i] > 0.01)[0]: vg.add([int(j)], float(W[used[j], i]), "REPLACE")
    keep = ob.vertex_groups.new(name="keep")                               # faces and hands stay finer, inside of the mouth and ears coarse
    for j, u in enumerate(used): keep.add([int(j)], {SKIN: 0.30, GLOVE: 0.16, BOOT: 0.15}.get(int(reg[u]), 0.0) if v[u, 1] < 1.72 else 0.0, "REPLACE")
    bpy.context.view_layer.objects.active = ob; ob.select_set(True)
    if tris < 26000: md = ob.modifiers.new("d", "DECIMATE"); md.ratio = tris / 26700; md.vertex_group = "keep"; md.vertex_group_factor = 1.0; md.invert_vertex_group = True; md.use_collapse_triangulate = True
    dg = bpy.context.evaluated_depsgraph_get(); m2 = bpy.data.meshes.new_from_object(ob.evaluated_get(dg)); m2.calc_loop_triangles(); V = np.array([x.co for x in m2.vertices]); N = np.array([x.normal for x in m2.vertices]); T = np.array([t.vertices for t in m2.loop_triangles]); w2 = np.zeros((len(V), 21))
    for i, x in enumerate(m2.vertices):
        for g in x.groups:
            if g.group < 21: w2[i, g.group] = g.weight
    from scipy.spatial import cKDTree
    R2 = reg[used][cKDTree(v[used]).query(V)[1]]; bpy.data.objects.remove(ob)
    c = np.cross(V[T[:, 1]] - V[T[:, 0]], V[T[:, 2]] - V[T[:, 0]]); s = np.sign((c * N[T].sum(1)).sum()); print("tris", len(T), "regions", np.bincount(R2[T[:, 0]]), "way", s)
    o = np.argsort(-w2, 1)[:, :2]; a = np.take_along_axis(w2, o, 1); a /= np.maximum(a.sum(1, keepdims=True), 1e-6); return V, N, T, R2, o, a[:, 0], rest, toe_end

if __name__ == "__main__":
    out = {}
    with open(sys.argv[1], "wb") as f:
        f.write(struct.pack("<I", 2))
        for t, CURL in ((9000, 1.0), (1300, 1.0)):
            V, N, T, R, B, w, rest, te = build(t); f.write(struct.pack("<II", len(V), len(T))); f.write(V.astype("<f4").tobytes()); f.write(N.astype("<f4").tobytes()); f.write(np.column_stack([B[:, 0], B[:, 1], w, R]).astype("<f4").tobytes()); f.write(T.astype("<i4").tobytes())
    np.savez(sys.argv[2], rest=rest, toe=te, bones=BONES)
    for b, r in zip(BONES, rest): print(b, np.round(r, 3))

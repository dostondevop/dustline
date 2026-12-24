"""Recorded movements -> pictures of bone places (art/moves.bin) that the graphics card reads. python3 bake.py REST.npz OUT.bin"""
import numpy as np, sys, struct, json, moves as M
Z = np.load(sys.argv[1]); REST = Z["rest"]; BONES = list(Z["bones"]); IX = {b: i for i, b in enumerate(BONES)}; NB = 22
PAR = [-1, 0, 1, 2, 3] + [2, 5, 6, 7, 2, 9, 10, 11] + [0, 13, 14, 15, 0, 17, 18, 19]
FROM = ["Hips", "Spine", "Spine1", "Neck1", "Head", "LeftShoulder", "LeftArm", "LeftForeArm", "LeftHand", "RightShoulder", "RightArm", "RightForeArm", "RightHand", "LeftUpLeg", "LeftLeg", "LeftFoot", "LeftToeBase", "RightUpLeg", "RightLeg", "RightFoot", "RightToeBase"]
unit = lambda v: v / np.maximum(np.linalg.norm(v, axis=-1, keepdims=True), 1e-9)
def rot(ax, deg): a = np.radians(deg); x = np.array(ax, float); x /= np.linalg.norm(x); K = np.array([[0, -x[2], x[1]], [x[2], 0, -x[0]], [-x[1], x[0], 0]]); return np.eye(3) + np.sin(a) * K + (1 - np.cos(a)) * K @ K
X, Y, Zz = (1, 0, 0), (0, 1, 0), (0, 0, 1)
def ortho(R): u, _, v = np.linalg.svd(R); return u @ v
def between(a, b):
    a = unit(np.array(a)); b = unit(np.array(b)); c = np.cross(a, b); d = a @ b
    if np.linalg.norm(c) < 1e-6: return np.eye(3)
    K = np.array([[0, -c[2], c[1]], [c[2], 0, -c[0]], [-c[1], c[0], 0]]); return np.eye(3) + K + K @ K / (1 + d)
def frame(d, n): d = unit(np.array(d, float)); n = np.array(n, float); n = unit(n - d * (n @ d)); return np.stack([d, n, np.cross(d, n)], -1)
CHILD = {"arm": "fore", "fore": "hand", "thigh": "shin", "shin": "foot"}
TIP = {"handL": REST[IX["handL"]] + unit(REST[IX["handL"]] - REST[IX["foreL"]]) * 0.1, "handR": REST[IX["handR"]] + unit(REST[IX["handR"]] - REST[IX["foreR"]]) * 0.1}
FEET = {"L": [np.array([REST[IX["footL"]][0], 0.012, REST[IX["footL"]][2] + 0.05]), np.array([REST[IX["toeL"]][0], 0.012, REST[IX["toeL"]][2] - 0.08])]}; FEET["R"] = [p * np.array([-1, 1, 1]) for p in FEET["L"]]

class Pose:
    """G[b] turns the resting body part to its new direction, p[b] is where its joint is."""
    def __init__(s, G, hip): s.G = G; s.p = np.zeros((21, 3)); s.p[0] = hip; s.fk()
    def fk(s, a=1):
        for b in range(a, 21): s.p[b] = s.p[PAR[b]] + s.G[PAR[b]] @ (REST[b] - REST[PAR[b]])
    def limb(s, top, mid, end, goal, pole):
        """Bends a two-part limb so that its end reaches the goal; pole = where knee or elbow points."""
        A = s.p[IX[top]]; l1 = np.linalg.norm(REST[IX[mid]] - REST[IX[top]]); l2 = np.linalg.norm(REST[IX[end]] - REST[IX[mid]]); d = goal - A; L = np.clip(np.linalg.norm(d), 0.05, (l1 + l2) * 0.999); u = unit(d); w = np.array(pole, float); w = unit(w - u * (w @ u)); x = (l1 * l1 - l2 * l2 + L * L) / (2 * L); y = np.sqrt(max(l1 * l1 - x * x, 0)); K = A + u * x + w * y; E = A + u * L
        for a, b, P, Q in ((top, mid, A, K), (mid, end, K, E)):
            r = REST[IX[b]] - REST[IX[a]]; s.G[IX[a]] = turn_to(r, Q - P, w if a == top else w)
        s.p[IX[mid]] = K; s.p[IX[end]] = E
    def low(s): return min((s.p[IX["foot" + q]] + s.G[IX["foot" + q]] @ (FEET[q][0] - REST[IX["foot" + q]]))[1] for q in "LR"), min((s.p[IX["toe" + q]] + s.G[IX["toe" + q]] @ (FEET[q][1] - REST[IX["toe" + q]]))[1] for q in "LR")
def turn_to(r, d, w):
    """Turns resting direction r to d and keeps the bend side towards w. At rest elbows bend backwards, knees forwards."""
    side = np.array([0, 0, 1.0]) if abs(r[0]) > 0.1 else np.array([0, 0, -1.0]); return frame(d, w) @ frame(r, side).T

def carry(m, i, arms=True):
    """One recorded picture -> Pose"""
    G = np.zeros((21, 3, 3)); tix = [m["ix"][n] for n in FROM]
    for b, j in enumerate(tix):
        D = m["R"][i, j] @ m["T"][j].T; n = BONES[b]; c = CHILD.get(n[:-1])
        if c: D = D @ between(REST[IX[c + n[-1]]] - REST[b], m["Tp"][m["ix"][FROM[IX[c + n[-1]]]]] - m["Tp"][j])
        elif n[:-1] == "hand": D = D @ between(REST[b] - REST[IX["fore" + n[-1]]], m["Tp"][j] - m["Tp"][m["ix"][FROM[IX["fore" + n[-1]]]]])
        G[b] = D
    k = 0.86 / 0.88; return Pose(G, m["P"][i, 0] * np.array([1, k, 1]))

# ---- the weapon in both hands. Weapon space: grip at 0, barrel to -Z.
HOLD = {"rifle": (np.array([0.0, 0.035, -0.30]), 0), "rpg": (np.array([-0.005, 0.0, -0.235]), 0), "pad": (np.array([-0.24, 0, 0.0]), 0)}
RH = {s: frame(REST[IX["hand" + s]] - REST[IX["fore" + s]], None or (np.array([0.75, -0.55, -0.1]) if s == "L" else np.array([-0.75, -0.55, -0.1]))) for s in "LR"}
def palm_rest(z):                                          # true palm direction at rest, from the body file
    pass
def hands(q, kind, Wr, Wp, el=(1.0, 1.0)):
    fore, _ = HOLD[kind]
    if kind == "pad": gr = [("R", np.array([0.10, -0.03, 0.06]), (-0.45, 0.25, -1), (-0.9, 0.3, 0.0)), ("L", np.array([-0.10, -0.03, 0.06]), (0.45, 0.25, -1), (0.9, 0.3, 0.0))]
    elif kind == "rpg": gr = [("R", np.array([0.03, -0.05, 0.075]), (-0.1, 0.45, -1), (-1, 0, 0.1)), ("L", fore + np.array([-0.035, -0.06, 0.07]), (0.25, 0.55, -1), (0.9, 0.3, 0.1))]
    else: gr = [("R", np.array([0.028, 0.0, 0.085]), (-0.12, -0.18, -1), (-1, 0.05, 0.1)), ("L", fore + np.array([-0.035, -0.055, 0.075]), (0.28, 0.25, -1), (0.55, 0.85, 0.2))]
    for s, at, d, n in gr:
        goal = Wp + Wr @ at; sg = 1 if s == "R" else -1; q.limb("arm" + s, "fore" + s, "hand" + s, goal, np.array([(0.42 if s == "R" else 0.22) * sg * el[0], -1.0 * el[1], 0.12])); q.G[IX["hand" + s]] = Wr @ frame(d, n) @ RH[s].T
def weapon(q, kind, mode, steady=None):
    """Where the weapon is, seen from the chest."""
    C = q.G[IX["chest"]]; o = q.p[IX["chest"]]; flat = steady if steady is not None else C
    if kind == "pad": q.G[IX["head"]] = q.G[IX["head"]] @ rot(X, -16 if mode == "low" else -4); return C, o + C @ np.array([0.0, -0.06, -0.36])
    if kind == "rpg": 
        R = flat @ rot(X, {"aim": 0, "low": 14, "run": 24, "prone": 0}[mode]); return R, o + C @ np.array([0.185, 0.165, -0.20])
    if mode == "aim" or mode == "prone": q.G[IX["head"]] = q.G[IX["head"]] @ rot(Zz, -9) @ rot(X, -7); return flat, o + C @ np.array([0.105, 0.205, -0.275])
    if mode == "low": return C @ rot(Y, 28) @ rot(X, -38), o + C @ np.array([0.13, 0.045, -0.235])
    return C @ rot(Y, 48) @ rot(X, -22) @ rot(Zz, 12), o + C @ np.array([0.15, 0.03, -0.215])
def pack(q, W): return np.array([np.column_stack([q.G[b], q.p[b] - q.G[b] @ REST[b]]) for b in range(21)] + [np.column_stack(W)])

def loop(F, n, k):
    """F has n + k pictures: the end melts into what came before the beginning, so it repeats without a jerk."""
    F = [f.copy() for f in F]; out = F[:n]
    for i in range(min(k, len(F) - n)):
        a = (i + 1) / (k + 1); a = a * a * (3 - 2 * a); f = F[i].copy()
        for b in range(NB):
            r = REST[b] if b < 21 else np.zeros(3); p = (F[n + i][b] @ np.append(r, 1)) * (1 - a) + (F[i][b] @ np.append(r, 1)) * a; f[b, :, :3] = ortho(F[n + i][b, :, :3] * (1 - a) + F[i][b, :, :3] * a); f[b, :, 3] = p - f[b, :, :3] @ r
        out[i] = f
    return out
def ground(qs):
    """The lowest foot stays on the floor."""
    lo = np.array([min(q.low()) for q in qs]); k = 9; s = np.array([lo[max(0, i - k):i + k + 1].min() for i in range(len(lo))]); return np.convolve(np.pad(s, 6, mode="edge"), np.ones(13) / 13, "valid")

def moving(name, kind, lo, hi, a0, a1, mode, lean=0.0, calm=1.0):
    m = M.straight(M.load(name)); a, n, e, dist = M.cycle(m, lo, hi, a0, a1); k = min(8, len(m["P"]) - a - n - 1); qs = [carry(m, a + i) for i in range(n + k)]; h0 = m["P"][a, 0]; hn = m["P"][a + n, 0]; g = ground(qs)
    if kind == "rifle": print(f"  {name} {mode}: {n / 60:.2f} s a cycle, {dist} m, error {e}")
    F = []
    for i, q in enumerate(qs):
        d = h0 + (hn - h0) * i / n; q.p[0] -= np.array([d[0], g[i], d[2]])
        if lean: q.G[:13] = rot(X, -lean) @ q.G[:13]
        q.fk(); W = weapon(q, kind, mode); hands(q, kind, *W); F.append(pack(q, W))
    return loop(F, n, k), dist
def still(name, kind, a, n, mode, legs=None, amount=1.0, hip=None, turn=0.0, lean=0.0):
    """Standing, kneeling, lying: placed legs, the small movements of the body are recorded ones."""
    m = M.load(name); k = 40; h = m["R"][:, 0] @ np.array([0, 0, -1.0]) + m["R"][:, m["ix"]["Spine1"]] @ np.array([0, 0, -1.0]); ya = np.unwrap(np.arctan2(-h[:, 0], -h[:, 2])); span = [np.ptp(ya[i:i + n + k]) for i in range(0, len(ya) - n - k, 10)]; a = 10 * int(np.argsort(span)[0 if hip is None else min(len(span) - 1, 6)])
    ps = [carry(m, a + i) for i in range(n + k)]; f = np.array([-(p.G[0] @ np.array([0, 0, 1.0]) + p.G[2] @ np.array([0, 0, 1.0])) for p in ps]); yw = np.unwrap(np.arctan2(-f[:, 0], -f[:, 2])); mid = np.median(yw)
    if kind == "rifle": print(f"  {name} {mode}: turns {np.degrees(yw.min() - mid):.0f}..{np.degrees(yw.max() - mid):.0f} degrees")
    for p, y in zip(ps, yw): R = rot(Y, -np.degrees(mid + 0.7 * (y - mid))); p.G = R @ p.G; p.p[0] = R @ p.p[0]; p.fk()
    mean = np.mean([p.G[:5] for p in ps], 0); mean = np.array([ortho(x) for x in mean]); hm = np.mean([p.p[0] for p in ps], 0); F = []; g = np.min([min(p.low()) for p in ps])
    for q in ps:
        for b in range(5): D = q.G[b] @ mean[b].T; D = ortho(np.eye(3) * (1 - amount) + D * amount); q.G[b] = D @ (rot(Y, turn * [1, 0.75, 0.45, 0.2, 0.0][b]) @ rot(X, lean * [0.5, 0.8, 1, 0.5, 0.0][b]) if hip is not None else mean[b])
        q.G[5] = q.G[2]; q.G[9] = q.G[2]
        if hip is None: q.p[0] -= np.array([hm[0], g, hm[2]])
        else: q.p[0] = np.array(hip) + (q.p[0] - hm) * amount * 0.5
        q.fk()
        if legs:
            for s, (foot, pole, tilt, toe) in legs.items(): q.limb("thigh" + s, "shin" + s, "foot" + s, np.array(foot, float), pole); q.G[IX["foot" + s]] = tilt; q.G[IX["toe" + s]] = toe
            for b in (IX["toeL"], IX["toeR"]): q.p[b] = q.p[PAR[b]] + q.G[PAR[b]] @ (REST[b] - REST[PAR[b]])
        W = weapon(q, kind, mode, np.eye(3) if mode in ("aim", "prone") else None); hands(q, kind, *W); F.append(pack(q, W))
    return loop(F, n, k)
def lying(kind, n=150):
    m = M.straight(M.load("137_28")); F = []
    for i in range(n + 40):
        s = carry(m, 300 + i); D = s.G[2] @ carry(m, 300).G[2].T; D = ortho(np.eye(3) * 0.75 + D * 0.25); G = np.stack([np.eye(3)] * 21); down = rot(X, -88)
        for b, a in enumerate((-90, -80, -66, -40, -18)): G[b] = (D if b > 1 else np.eye(3)) @ rot(X, a)
        G[5] = G[2]; G[9] = G[2]
        for sd, sg in (("L", 1), ("R", -1)):
            for b in ("thigh", "shin"): G[IX[b + sd]] = rot(Y, 13 * sg) @ rot(X, -90 if b == "thigh" else -93)
            G[IX["foot" + sd]] = rot(Y, 13 * sg) @ rot(Y, 55 * sg) @ rot(X, -150); G[IX["toe" + sd]] = G[IX["foot" + sd]]
        q = Pose(G, np.array([0.0, 0.135, 0.55])); W = weapon(q, kind, "prone", np.eye(3)); o = q.p[IX["chest"]]; W = (W[0], np.array([0.10, max(W[1][1], 0.27), W[1][2]])); hands(q, kind, *W, el=(0.9, 1.2)); F.append(pack(q, W))
    return loop(F, n, 40)
def falling(name, a, n, kind, turn=0.0):
    """Hit: the recorded fall, the weapon slips out of the hands."""
    m = M.straight(M.load(name)); st = weapon(carry(m, a), kind, "low"); h0 = m["P"][a, 0].copy(); F = []; W0 = None; v = 0.0
    for i in range(n):
        q = carry(m, min(a + i, len(m["P"]) - 1)); q.p[0] -= np.array([h0[0], 0, h0[2]]); q.G = rot(Y, turn) @ q.G; q.p[0] = rot(Y, turn) @ q.p[0]; q.fk()
        pts = np.array([q.p[b] for b in range(21)]); r = np.array([0.10, 0.11, 0.13, 0.07, 0.11, 0.06, 0.05, 0.045, 0.05, 0.06, 0.05, 0.045, 0.05, 0.09, 0.065, 0.07, 0.03, 0.09, 0.065, 0.07, 0.03]); lo = (pts[:, 1] - r).min(); q.p[0][1] -= lo if i > n * 0.4 or lo < 0 else lo; q.fk()
        w = weapon(q, kind, "low"); t = i / 60
        if i < 9: hands(q, kind, *w); W0 = w
        else: v += 9.8 / 60; p = W0[1] + np.array([0.25 * min(t - 0.15, 0.6), 0, -0.2 * min(t - 0.15, 0.6)]); y = max(0.05, W0[1][1] - 4.9 * (t - 0.15) ** 2); k = np.clip((W0[1][1] - y) / max(W0[1][1] - 0.05, 0.01), 0, 1); R1 = rot(Y, 60) @ rot(Zz, 88); R = ortho(W0[0] * (1 - k) + R1 * k); w = (R, np.array([p[0], y, p[2]]))
        F.append(pack(q, w))
    return F

I3 = np.eye(3)
def all_moves(kind):
    out = {}; low = "low"; ank = REST[IX["footL"]][1]
    kneel = {"L": ((-0.14, ank, -0.30), (-0.25, 0.7, -1), rot(Y, 8), rot(Y, 8)), "R": ((0.17, 0.125, 0.36), (0.25, -0.75, -0.8), rot(Y, -14) @ rot(X, -58), rot(Y, -14) @ rot(X, -8))}
    stand = {"L": ((-0.15, ank, -0.20), (-0.15, 0.2, -1), rot(Y, 4), rot(Y, 4)), "R": ((0.17, ank, 0.19), (0.45, 0.1, -1), rot(Y, -32), rot(Y, -32))}
    out["idle"] = still("137_28", kind, 300, 420, low), 0
    out["idle2"] = still("77_02", kind, 20, 380, low), 0
    out["walk"] = moving("137_29", kind, 55, 90, 120, 260, low, 3)
    out["run"] = moving("127_06", kind, 36, 52, 4, 30, "run", 4)
    out["run2"] = moving("16_45", kind, 34, 52, 4, 24, "run", 7)
    out["sneak"] = moving("136_09", kind, 60, 110, 120, 260, low, 8)
    out["kneel"] = still("137_28", kind, 700, 240, "aim", kneel, 0.35, (0.03, 0.475, 0.06), -22, -8), 0
    out["aim"] = still("137_28", kind, 1000, 240, "aim", stand, 0.35, (0.02, 0.925, 0.0), -26, -9), 0
    out["prone"] = lying(kind), 0
    out["die1"] = falling("90_18", 20, 110, kind), 0
    out["die2"] = falling("77_16", 0, 100, kind), 0
    return out
if __name__ == "__main__":
    from body_palm import PALM
    for s in "LR": RH[s] = frame(REST[IX["hand" + s]] - REST[IX["fore" + s]], PALM[s])
    rows = []; clips = {}
    for kind in ("rifle", "rpg", "pad"):
        for n, (F, dist) in all_moves(kind).items():
            fps = 60 if dist else 30; F = F if dist else F[::2]
            clips[f"{kind}_{n}"] = [len(rows), len(F), dist, fps, n.startswith("die")]; rows += F; rows.append(F[-1] if n.startswith("die") else F[0])
    A = np.array(rows, dtype=np.float32); H = A.reshape(len(A), NB * 3, 4).astype("<f2"); print("pictures", len(A), "size", H.nbytes // 1024, "KB")
    open(sys.argv[2], "wb").write(struct.pack("<II", NB * 3, len(A)) + H.tobytes()); json.dump(clips, open(sys.argv[2].replace(".bin", ".json"), "w")); print(json.dumps(clips)[:700])

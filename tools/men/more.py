"""Movements for wounded men and those who save them, made out of the recorded ones. Adds them to art/moves.bin; run again any time.
python3 tools/men/more.py art/moves.bin"""
import numpy as np, sys, struct, json, os, tempfile
BIN = sys.argv[1]; NEW = ["hurt", "crawl", "treat", "drag", "bear", "bearstand", "bearlow", "limp"]
b = open(BIN, "rb").read(); wd, n = struct.unpack("<II", b[:8]); A = np.frombuffer(b[8:], "<f2").reshape(n, 22, 3, 4).astype(np.float64); clips = json.load(open(BIN.replace(".bin", ".json")))
old = [k for k in clips if k.split("_", 1)[1] not in NEW]; n = max(clips[k][0] + clips[k][1] + 1 for k in old); A = A[:n]; clips = {k: clips[k] for k in old}

# where the joints are at rest: the one point both neighbours agree on in every picture
PAR = [-1, 0, 1, 2, 3] + [2, 5, 6, 7, 2, 9, 10, 11] + [0, 13, 14, 15, 0, 17, 18, 19]
BN = ["hips", "spine", "chest", "neck", "head", "clavL", "armL", "foreL", "handL", "clavR", "armR", "foreR", "handR", "thighL", "shinL", "footL", "toeL", "thighR", "shinR", "footR", "toeR"]
REST = np.zeros((21, 3))
for c in range(1, 21):
    M = A[:, PAR[c], :, :3] - A[:, c, :, :3]; t = A[:, c, :, 3] - A[:, PAR[c], :, 3]; x, *_ = np.linalg.lstsq(np.vstack([M.reshape(-1, 3), np.eye(3) * 0.01]), np.append(t.reshape(-1), [0, 0, 0]), rcond=None); REST[c] = x
REST[0] = (REST[13] + REST[17]) / 2 + [0, 0.05, 0]
for l, r in zip(range(5, 9), range(9, 13)): m = (REST[l] * [-1, 1, 1] + REST[r]) / 2; REST[l] = m * [-1, 1, 1]; REST[r] = m
for l, r in zip(range(13, 17), range(17, 21)): m = (REST[l] * [-1, 1, 1] + REST[r]) / 2; REST[l] = m * [-1, 1, 1]; REST[r] = m
if "-v" in sys.argv: [print(BN[i], REST[i].round(3)) for i in range(21)]
f = os.path.join(tempfile.mkdtemp(), "rest.npz"); np.savez(f, rest=REST, bones=np.array(BN)); sys.argv = [sys.argv[0], f, BIN]
from bake import *
from body_palm import PALM
import bake
for s in "LR": RH[s] = frame(REST[IX["hand" + s]] - REST[IX["fore" + s]], PALM[s])
I = np.eye(3)
def pose(clip, i): a = A[clips[clip][0] + i % clips[clip][1]]; q = Pose(a[:21, :, :3].copy(), np.zeros(3)); q.p = np.array([a[k, :, :3] @ REST[k] + a[k, :, 3] for k in range(21)]); return q
def straight(ang, hip, side=1.0): G = np.stack([I] * 21); [G.__setitem__(k, rot(X, a)) for k, a in enumerate(ang)]; G[5] = G[2]; G[9] = G[2]; return Pose(G, np.array(hip, float))
def hand(q, s, goal, pole, d, nrm): q.limb("arm" + s, "fore" + s, "hand" + s, np.array(goal, float), np.array(pole, float)); q.G[IX["hand" + s]] = frame(d, nrm) @ RH[s].T
def leg(q, s, goal, pole, foot, toe=None): q.limb("thigh" + s, "shin" + s, "foot" + s, np.array(goal, float), np.array(pole, float)); k = IX["foot" + s]; q.G[k] = foot; q.G[k + 1] = foot if toe is None else toe; q.p[k + 1] = q.p[k] + foot @ (REST[k + 1] - REST[k])
def slung(q): C = q.G[2]; return C @ rot(X, 90) @ rot(Y, 28) @ rot(Zz, 90), q.p[2] + C @ np.array([0.10, 0.02, 0.175])                       # rifle on the back
S = lambda t, k=1, ph=0.0: np.sin(2 * np.pi * (k * t + ph))
ank = REST[IX["footL"]][1]

def hurt(n=90):                                            # on his back, one knee up, holding the wound, breathing hard
    F = []
    for i in range(n):
        t = i / n; br = S(t, 2); q = straight((86, 84 - br, 77 - 2 * br, 62 - 2 * br, 58), (0, 0.115, 0)); q.G[4] = rot(Y, 0) @ rot(X, 60 - 3 * S(t)) @ rot(Y, 24 * S(t, 1, 0.1)); q.G[3] = rot(X, 66) @ rot(Y, 10 * S(t, 1, 0.1)); q.fk()
        leg(q, "R", (0.15 + 0.02 * S(t), ank + 0.01, -0.46 + 0.05 * S(t, 1, 0.3)), (0.25 + 0.35 * S(t, 1, 0.2), 1, 0.1), rot(Y, -12)); leg(q, "L", (-0.17, 0.075, -0.80 + 0.03 * S(t, 1, 0.6)), (-0.35, 1, 0), rot(Y, 25) @ rot(X, 72))
        c = q.p[1]; hand(q, "R", c + [0.03, 0.165 + 0.012 * br, 0.06], (1, 0.15, 0.1), (-0.95, -0.12, -0.25), (-0.1, -1, 0.1)); hand(q, "L", c + [-0.05 - 0.02 * S(t), 0.185 + 0.012 * br, -0.01], (-1, 0.1, 0.2), (0.95, -0.15, -0.2), (0.1, -1, 0))
        F.append(pack(q, (rot(Y, 70) @ rot(Zz, 88), np.array([0.62, 0.045, 0.10]))))
    return F, 0, 30, 2
def crawl(n=72):                                           # on his belly, arms pull, one leg pushes, the other drags behind
    F = []; D = 0.62
    for i in range(n):
        t = i / n; w = S(t); q = straight((-88, -78, -64, -40, -14), (0.02 * w, 0.13, 0.35)); tw = [rot(Y, -7 * w), rot(Y, 2 * w), rot(Y, 9 * w), rot(Y, 5 * w), rot(Y, -4 * w)]
        for k in range(5): q.G[k] = tw[k] @ q.G[k]
        q.G[5] = q.G[2]; q.G[9] = q.G[2]; q.fk()
        for s, sg, ph in (("L", -1, 0.0), ("R", 1, 0.5)):
            u = (t + ph) % 1.0; z = (-0.50 + 0.46 * (u / 0.62)) if u < 0.62 else (-0.04 - 0.46 * (0.5 - 0.5 * np.cos(np.pi * (u - 0.62) / 0.38))); y = 0.045 + (0.0 if u < 0.62 else 0.11 * np.sin(np.pi * (u - 0.62) / 0.38)); c = q.p[2]
            hand(q, s, (sg * (0.20 + 0.07 * (z + 0.3)), y, c[2] + z), (sg, -0.15, 0.7), (-0.25 * sg, -0.1, -1), (0, -1, 0.1))
        u = (t + 0.05) % 1.0; k = 0.5 - 0.5 * np.cos(2 * np.pi * u); leg(q, "R", (0.24 + 0.06 * k, 0.075, 1.17 - 0.30 * k), (1, 0.1, -0.5), rot(Y, -30) @ rot(X, -100)); leg(q, "L", (-0.15 - 0.02 * w, 0.075, 1.22), (-1, 0.12, 0), rot(Y, 35) @ rot(X, -140))
        F.append(pack(q, slung(q)))
    return F, D, 60, 0
def treat(n=96):                                           # on both knees over somebody, hands at work
    F = []
    for i in range(n):
        t = i / n; w = S(t); q = straight((-20, -34 - 3 * w, -46 - 3 * w, -40, -34 + 5 * S(t, 1, 0.2)), (0.02 * w, 0.46, 0.12))
        for k, a in ((2, 5), (3, 3), (4, -6)): q.G[k] = rot(Y, a * S(t, 1, 0.3)) @ q.G[k]
        q.G[5] = q.G[2]; q.G[9] = q.G[2]; q.fk()
        for s, sg in (("L", -1), ("R", 1)): leg(q, s, (sg * 0.17, 0.10, 0.34), (sg * 0.35, -0.5, -1), rot(X, -62), rot(X, -10))
        a = 2 * np.pi * t; hand(q, "R", (0.10 + 0.07 * np.cos(2 * a), 0.27 + 0.05 * np.sin(2 * a), -0.50 + 0.05 * np.sin(a)), (0.8, 0.2, 0.5), (-0.3, -0.45, -1), (-0.3, -1, 0.3)); hand(q, "L", (-0.09 - 0.03 * np.cos(a), 0.245 + 0.02 * np.sin(a), -0.47), (-0.8, 0.2, 0.5), (0.3, -0.45, -1), (0.3, -1, 0.3))
        F.append(pack(q, slung(q)))
    return F, 0, 30, 0
def legs_of(clip, bend, fix, lower=0.0):
    F = []; n = clips[clip][1]
    for i in range(n):
        q = pose(clip, i); feet = {s: (q.p[IX["foot" + s]].copy(), q.G[IX["foot" + s]].copy(), q.G[IX["toe" + s]].copy()) for s in "LR"}; h = q.p[0].copy(); h[1] -= lower
        for k, a in enumerate(bend): q.G[k] = rot(X, a) @ (q.G[k] if k < 3 else q.G[2] if False else q.G[k])
        q.G[5] = q.G[2]; q.G[9] = q.G[2]; q.p[0] = h; q.fk()
        for s in "LR": leg(q, s, feet[s][0], (0.12 if s == "R" else -0.12, 0.2, -1), feet[s][1], feet[s][2])
        F.append(pack(q, fix(q, i / n)))
    return F, clips[clip][2], clips[clip][3], 0
def reach(q, t):                                           # bent over, both hands under a man's arms
    for s, sg in (("L", -1), ("R", 1)): hand(q, s, (sg * 0.17, 0.36, q.p[2][2] - 0.36), (sg, 0.3, 0.6), (0, -0.5, -1), (-sg, -0.4, 0.2))
    return slung(q)
def bars(y):
    def fix(q, t):
        for s, sg in (("L", -1), ("R", 1)): hand(q, s, (sg * 0.29, y, 0.0), (sg * 0.7, 0, 1), (0, -1, -0.12), (-sg, 0, 0))
        return I, np.array([0.0, -3.0, 0.0])               # his weapon stays behind
    return fix
def squat(n=30):
    F = []
    for i in range(n):
        t = i / n; w = S(t); q = straight((-34, -42 - w, -48 - w, -30, -16), (0, 0.40, 0.20)); 
        for s, sg in (("L", -1), ("R", 1)): leg(q, s, (sg * 0.15, ank, -0.02 if s == "L" else 0.10), (sg * 0.4, 0.3, -1), rot(Y, -14 * sg))
        F.append(pack(q, bars(0.24)(q, t)))
    return F, 0, 30, 0
def limp():                                                # favours one leg, bent to that side
    F = []; n = clips["rifle_walk"][1]; st = [pose("rifle_walk", i) for i in range(n)]; mz = {s: np.mean([q.p[IX["foot" + s]][2] for q in st]) for s in "LR"}
    for i in range(n):
        q = st[i]; feet = {s: (q.p[IX["foot" + s]].copy(), q.G[IX["foot" + s]].copy(), q.G[IX["toe" + s]].copy()) for s in "LR"}; load = np.clip((mz["R"] + 0.12 - feet["R"][0][2]) * 0 + (1.0 if feet["R"][0][1] < ank + 0.03 else 0.0), 0, 1)
        F.append((q, feet, load))
    ld = np.array([f[2] for f in F]); k = np.ones(11) / 11; ld = np.convolve(np.concatenate([ld[-5:], ld, ld[:5]]), k, "valid"); out = []
    for i, (q, feet, _) in enumerate(F):
        d = ld[i]; W0 = np.linalg.inv(np.vstack([A[clips["rifle_walk"][0] + i][2], [0, 0, 0, 1]])) @ np.vstack([A[clips["rifle_walk"][0] + i][21], [0, 0, 0, 1]])
        q.p[0] = q.p[0] - np.array([0.045 * (1 - d) * 0, 0.035 + 0.045 * d, 0]); lean = [-4, -8, -13, -10, -4]
        for b in range(5): q.G[b] = rot(Zz, (3 + 5 * d) * [0.5, 0.8, 1, 0.8, 0.4][b]) @ rot(X, lean[b] - 4 * d) @ q.G[b]
        q.G[5] = q.G[2]; q.G[9] = q.G[2]; keep = {x: (q.G[IX[x]].copy()) for x in ("armL", "foreL", "handL", "armR", "foreR", "handR")}; q.fk()
        for s in "LR": g = feet[s][0].copy(); g[2] = mz[s] + (g[2] - mz[s]) * (0.72 if s == "R" else 0.9); g[1] = ank + (g[1] - ank) * (0.55 if s == "R" else 0.9); leg(q, s, g, (0.12 if s == "R" else -0.12, 0.2, -1), feet[s][1], feet[s][2])
        W = np.vstack([np.column_stack([q.G[2], q.p[2] - q.G[2] @ REST[2]]), [0, 0, 0, 1]]) @ W0; hands(q, "rifle", ortho(W[:3, :3]), W[:3, 3]); out.append(pack(q, (ortho(W[:3, :3]), W[:3, 3])))
    return out, clips["rifle_walk"][2] * 0.8, 60, 0

rows = list(A.astype(np.float32))
for name, (F, dist, fps, _) in {"hurt": hurt(), "crawl": crawl(), "treat": treat(), "drag": legs_of("rifle_sneak", (-16, -30, -44, -30, -8), reach, 0.10), "bear": legs_of("rifle_run", (2, 3, 4, 2, 0), bars(0.74)), "bearstand": legs_of("rifle_idle", (0, 0, 0, 0, 0), bars(0.74)), "bearlow": squat(), "limp": limp()}.items():
    if name == "bearstand": F = F[:120]; m = 24; F = [f.copy() for f in F]; F = loop(F, 96, m)
    e = [len(rows), len(F), dist, fps, False]; rows += [x.astype(np.float32) for x in F] + [F[0].astype(np.float32)]
    for kind in ("rifle", "rpg", "pad"):
        if name == "limp" and kind != "rifle": continue
        clips[f"{kind}_{name}"] = e
H = np.array(rows, np.float32).reshape(len(rows), 66, 4).astype("<f2"); open(BIN, "wb").write(struct.pack("<II", 66, len(rows)) + H.tobytes()); json.dump(clips, open(BIN.replace(".bin", ".json"), "w")); print("pictures", len(rows), {k: v for k, v in clips.items() if k.startswith("rifle_") and k[6:] in NEW})

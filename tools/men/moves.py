"""Reads recorded human movement (Carnegie Mellon motion capture, BVH files) and carries it over to our skeleton."""
import numpy as np, re
C = "/home/user/una-dinosauria/cmu-mocap/data"
FLIP = np.diag([-1.0, 1.0, -1.0])          # recordings face +Z, the game faces -Z

def euler(ch, a):
    a = np.radians(a); R = np.broadcast_to(np.eye(3), a.shape[:-1] + (3, 3)).copy()
    for i, c in enumerate(ch):
        s, k = np.sin(a[..., i]), np.cos(a[..., i]); m = np.zeros(a.shape[:-1] + (3, 3)); x, y, z = {"X": (0, 1, 2), "Y": (1, 2, 0), "Z": (2, 0, 1)}[c[0]]
        m[..., x, x] = 1; m[..., y, y] = k; m[..., z, z] = k; m[..., z, y] = s; m[..., y, z] = -s; R = R @ m
    return R

def load(name):
    """name like 127_03 -> dict: names, parent, world rotations [frame, bone, 3, 3], world places [frame, bone, 3] in metres; 60 pictures a second"""
    t = open(f"{C}/{name[:-3].zfill(3)}/{name}.bvh").read(); head, body = t.split("MOTION"); names = []; par = []; off = []; chan = []; st = []; skip = False
    for ln in head.split("\n"):
        w = ln.split()
        if not w: continue
        if w[0] in ("ROOT", "JOINT"): names.append(w[1]); par.append(st[-1] if st else -1); off.append([0, 0, 0]); chan.append([])
        elif w[0] == "End": skip = True
        elif w[0] == "{": st.append(-1 if skip else len(names) - 1)
        elif w[0] == "}": skip = False if st.pop() == -1 else skip
        elif w[0] == "OFFSET" and not skip: off[-1] = [float(x) for x in w[1:4]]
        elif w[0] == "CHANNELS": chan[-1] = w[2:]
    rows = body.strip().split("\n")[2:]; d = np.array([[float(x) for x in r.split()] for r in rows]); d = np.concatenate([d[:1], d[1::2]]); n = len(d); R = np.zeros((n, len(names), 3, 3)); P = np.zeros((n, len(names), 3)); k = 0
    for i, c in enumerate(chan):
        a = d[:, k:k + len(c)]; k += len(c); o = np.array(off[i])[None]
        if len(c) == 6: o = o + a[:, :3]; a = a[:, 3:]; c = c[3:]
        r = euler(c, a)
        if par[i] < 0: R[:, i] = r; P[:, i] = o
        else: R[:, i] = R[:, par[i]] @ r; P[:, i] = P[:, par[i]] + np.einsum("nij,nj->ni", R[:, par[i]], np.broadcast_to(o, (n, 3)))
    ix = {x: i for i, x in enumerate(names)}; leg = np.linalg.norm(P[0, ix["LeftUpLeg"]] - P[0, ix["LeftLeg"]]) + np.linalg.norm(P[0, ix["LeftLeg"]] - P[0, ix["LeftFoot"]])
    R = FLIP @ R @ FLIP; P = P @ FLIP * (0.86 / leg)
    return {"ix": ix, "T": R[0], "Tp": P[0], "R": R[1:], "P": P[1:], "name": name}

def yaw(a): s, c = np.sin(a), np.cos(a); return np.array([[c, 0, s], [0, 1, 0], [-s, 0, c]])

def straight(m):
    """Turns the whole recording so that it moves (or, standing, looks) towards -Z."""
    h = m["P"][:, 0]; d = h[-1] - h[0]
    if np.hypot(d[0], d[2]) < 1.0: d = (m["R"][:, 0] @ np.array([0, 0, -1.0])).mean(0)
    Y = yaw(-np.arctan2(-d[0], -d[2])); m["R"] = Y @ m["R"]; m["P"] = m["P"] @ Y.T; return m

def cut(m, a, b): return {**m, "R": m["R"][a:b], "P": m["P"][a:b]}

def cycle(m, lo, hi, a0=0, a1=None):
    """Finds two steps that repeat best: (start, length, error, metres)."""
    ix = m["ix"]; js = [ix[k] for k in ("LeftLeg", "LeftFoot", "RightLeg", "RightFoot", "LeftArm", "RightArm", "Head", "LeftForeArm", "RightForeArm")]; Q = (m["P"][:, js] - m["P"][:, :1]).reshape(len(m["P"]), -1); V = np.gradient(Q, axis=0) * 6; F = np.hstack([Q, V]); best = (9e9,)
    for a in range(a0, min(a1 or 10 ** 6, len(F) - lo)):
        for n in range(lo, min(hi, len(F) - a - 1)):
            e = np.abs(F[a] - F[a + n]).mean()
            if e < best[0]: best = (e, a, n)
    e, a, n = best; d = m["P"][a + n, 0] - m["P"][a, 0]; return a, n, round(float(e), 4), round(float(np.hypot(d[0], d[2])), 2)

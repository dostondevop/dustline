# palm directions at rest, written to body_palm.py
import json, numpy as np, body as B
v, _ = B.obj(B.D + "3dobjs/base.obj"); v = v * np.array([-1, 1, -1]); J = {n: v[i].mean(0) for n, i in json.load(open(B.D + "rigs/default.mhskel"))["joints"].items()}; o = {}
for s in "LR":
    w = J[f"wrist.{s}____head"]; p = np.cross(J[f"finger2-1.{s}____head"] - w, J[f"finger5-1.{s}____head"] - w); p /= np.linalg.norm(p); o[s] = [round(float(x), 3) for x in (p if p[1] < 0 else -p)]
open("body_palm.py", "w").write(f"PALM = {o}\n"); print(o)

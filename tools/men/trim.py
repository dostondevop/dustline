# Removes the inside of the mouth from art/man.bin: nobody sees it, and it throws a shadow through the chin.
import struct, sys, numpy as np
p = sys.argv[1]; f = open(p, 'rb'); n = struct.unpack('<I', f.read(4))[0]; out = struct.pack('<I', n)
for _ in range(n):
    nv, nt = struct.unpack('<II', f.read(8)); vb = f.read(nv * 12); nb = f.read(nv * 12); bb = f.read(nv * 16); t = np.frombuffer(f.read(nt * 12), '<i4').reshape(-1, 3)
    v = np.frombuffer(vb, '<f4').reshape(-1, 3); A, B, C = v[t[:, 0]], v[t[:, 1]], v[t[:, 2]]; c = (A + B + C) / 3; keep = np.ones(nt, bool)
    box = np.where((c[:, 1] > 1.55) & (c[:, 1] < 1.70) & (np.abs(c[:, 0]) < 0.06) & (c[:, 2] < 0.045) & (c[:, 2] > -0.125))[0]
    den = (B[:, 1] - C[:, 1]) * (A[:, 0] - C[:, 0]) + (C[:, 0] - B[:, 0]) * (A[:, 1] - C[:, 1]); den = np.where(np.abs(den) < 1e-12, 1e-12, den)
    def hidden(q, skip):
        l1 = ((B[:, 1] - C[:, 1]) * (q[0] - C[:, 0]) + (C[:, 0] - B[:, 0]) * (q[1] - C[:, 1])) / den; l2 = ((C[:, 1] - A[:, 1]) * (q[0] - C[:, 0]) + (A[:, 0] - C[:, 0]) * (q[1] - C[:, 1])) / den; l3 = 1 - l1 - l2
        m = (l1 >= 0) & (l2 >= 0) & (l3 >= 0); m[skip] = False; z = (l1 * A[:, 2] + l2 * B[:, 2] + l3 * C[:, 2])[m]; return (z < q[2] - 0.004).any() and (z > q[2] + 0.004).any()
    for i in box:
        if all(hidden(c[i] * 0.6 + v[k] * 0.4, i) for k in t[i]): keep[i] = False
    t = t[keep]; print('triangles', nt, '->', len(t)); out += struct.pack('<II', nv, len(t)) + vb + nb + bb + t.astype('<i4').tobytes()
f.close(); open(p, 'wb').write(out)

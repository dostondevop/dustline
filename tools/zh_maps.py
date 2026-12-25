"""Turns the Zero Hour maps that Electronic Arts published (GPL v3) into Dustline battlefields.
  python3 -I tools/zh_maps.py FOLDER_WITH_EA_MAPS OUTDIR [name,name]     then:  godot --headless --path . -- test=zh_bake from=OUTDIR
Only the layout is used: heights, water, roads, bridges, supplies, start places, plants and where buildings stand.
Ground pictures, models and rules are Dustline's own. One cell of the original (10 feet) is one step of our ground (1.6 m), smaller on big maps.
Needs numpy and scipy."""
import json, math, os, re, sys, zlib
import numpy as np
from scipy import ndimage as nd
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import dijkstra
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from zh_read import read

CELL, WATER, PX, FOOT = 1.6, -0.8, 0.625, 0.16
NAMES = {"BarrenBadlands": "Barren Badlands", "Defcon6": "Defcon 6", "DogsOfWar": "Dogs of War", "FloodedPlains": "Flooded Plains", "ForgottenForestZH": "Forgotten Forest", "MountainFox": "Mountain Fox",
         "NorthAmerica": "North America", "TheFrontline": "The Frontline", "TournamentA": "Tournament A", "TournamentB": "Tournament B"}
TECH = ("TechOilDerrick", "TechOilRefinery", "TechHospital", "TechRepairbay", "TechArtilleryPlatform", "TechReinforcementPad")
BIG = re.compile(r"Highrise|Apartment|Hotel|Office|Government|TownHall|Parking|School|Bank|SovietBuilding|TallTower|TVStatio|NightClub|Castle|Stadium.*(Entrance|Side)|TrainStation|MainTemple|Arcade")
WORKS = re.compile(r"Wherehouse|Warehouse|Industrial|Hanger|Hangar|Quonset|Factory|ValveStation|StorageTank|OilTank|OilDepot|DockCommercial|CivilianTER|NuclearBunker")
HOUSE = re.compile(r"House\d|TownHouse|RiverHouse|FarmHouse|ArchedHouse|Hut\d|Cotage|Cottage|Pub\d|Shop|Retail|Store|Restaurant|Barn|Shack|Chalet|Garage|GasStation|Dome|Mogadishu(Tower|Small)|WindMill|JunkDealer$|CivilianBunker|TempleOf|FortressWallBuilding|Crypt|OutPost|Sectional")
TREE = re.compile(r"^(CINE)?Tree|^GenericTree")
CONE = re.compile(r"Pine|Fir|Spruce|Cypress")
BUSH = re.compile(r"^Bush|Shrub|ArborVitae|^Hedge|Vines|GrassStrip|CropBundle")
ROCK = re.compile(r"^Rock|Boulders|CementChunks|BurntRubble|RubbleMound")
WALL = re.compile(r"(Stone|Brick|Concrete|Wood|SandBag|Sandbag|Fortress|Broken)Wall|ChainLinkFence|PicketFence|GreatWall|BrokenWallPiece")
CAR = re.compile(r"^Car[A-Z](?!t)|TourBus|BigRig|^Truck|Tractor|Firetruck|FarmerChicken")
LAMP = re.compile(r"Lantern|Torches|StreetL|LampPost|Lamppost|StopLight|StreetLight|SearchLight")
POLE = re.compile(r"TelephonePol|ElectricalTransformer|Billboard")
TRAP = re.compile(r"TireObstacle|RoadBarricade|ConstructionBarricade")
PAVED = re.compile(r"Lane|Highway|Asphalt|Cobble")
TRACK = re.compile(r"Dirt|Gravel|Sand")
SKIP_ROAD = re.compile(r"DirtPath|Line|Sidewalk|Cross|Caution|Track\d?$|TrainTrack")


def smooth(a, b, x): t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)
def is_road(n): return bool(PAVED.search(n) or TRACK.search(n)) and not re.search(r"DirtPath|Dashed|SingleWhite|ThickLine|ParkingLines|ParkLines|CrossWalk|Sidewalk|Caution|TrainTrack", n)


class Convert:
    def __init__(s, path):
        s.src = os.path.basename(os.path.dirname(path)); s.name = NAMES.get(s.src, s.src); s.id = "zh_" + re.sub(r"\W+", "_", s.name.lower()); s.m = m = read(path); s.log = []
        s.rng = np.random.default_rng(zlib.crc32(s.id.encode())); w, h = max(m["edges"], key=lambda e: e[0] * e[1]); s.ew, s.eh = w, h
        s.k = 1.0; need = max(w, h) * CELL / 2
        s.half = next((q for q in (160.0, 200.0, 240.0, 280.0) if q >= need - 4), 280.0)
        if need > s.half: s.k = s.half / need
        s.f = FOOT * s.k; s.gh = s.half + 40.0; s.gn = int(round(2 * s.gh / CELL)) + 1; s.sn = int(round(2 * s.half / PX))
        ax = np.arange(s.gn) * CELL - s.gh; s.X, s.Z = np.meshgrid(ax, ax)
        s.obj = [dict(o, p=s.at(o["x"], o["y"])) for o in m["objects"]]
        s.starts = [o["p"] for i in range(1, 9) for o in s.obj if str(o["f"].get("waypointName")) == "Player_%d_Start" % i][:8]
        s.snow = m["world"].get("weather", 0) == 1

    def at(s, x, y): return np.array([(x - s.ew * 5) * s.f, (s.eh * 5 - y) * s.f])
    def cells(s, X, Z): b = s.m["border"]; return (X / s.f + s.ew * 5) / 10 + b, (s.eh * 5 - Z / s.f) / 10 + b      # column and row in the original grid
    def near(s, p): return np.hypot(s.X - p[0], s.Z - p[1])
    def level(s, p, r=3.0): q = s.near(p) < r; return float(s.y[q].mean()) if q.any() else 0.0
    def ground(s, p): return float(nd.map_coordinates(s.y, [[(p[1] + s.gh) / CELL], [(p[0] + s.gh) / CELL]], order=1, mode="nearest")[0])
    def inside(s, p, m=4.0): return max(abs(p[0]), abs(p[1])) < s.half - m and abs(p[0]) < s.ew * 5 * s.f - m and abs(p[1]) < s.eh * 5 * s.f - m

    def heights(s):
        m = s.m; cx, cy = s.cells(s.X, s.Z); raw = nd.map_coordinates(m["height"].astype(float), [cy, cx], order=1, mode="nearest") * 0.625
        raw = nd.gaussian_filter(raw, 0.6); s.play = (abs(s.X) < s.ew * 5 * s.f) & (abs(s.Z) < s.eh * 5 * s.f)
        lake = np.full(raw.shape, -1e9)
        for a in m["areas"]:
            if not a["water"] or len(a["pts"]) < 3: continue
            q = np.array(a["pts"], float); inp = s.poly(np.c_[(q[:, 0] - s.ew * 5) * s.f, (s.eh * 5 - q[:, 1]) * s.f]); lake[inp] = np.maximum(lake[inp], q[:, 2].mean())
        wet = raw < lake - 0.4; lab, n = nd.label(wet)                          # puddles are left out
        if n: big = nd.sum(wet, lab, range(1, n + 1)) >= 24; wet = np.isin(lab, np.nonzero(big)[0] + 1)
        seen = wet & s.play
        if seen.sum() > 20: v = np.round(lake[seen], 1); u, c = np.unique(v, return_counts=True); main = float(u[c.argmax()])
        else: main = None; wet[:] = False
        if main is None: y = (raw - np.percentile(raw[s.play], 4)) * s.f + 0.7
        else: y = (raw - main) * s.f + WATER
        dry = ~wet; y[dry] = np.where(y[dry] < 0.45, 0.45 - 0.12 * np.tanh((0.45 - y[dry]) / 2), y[dry])                     # land never lies under our one water level
        if wet.any():
            d = nd.distance_transform_edt(wet) * CELL; dep = (lake - raw) * s.f; y[wet] = (WATER - np.minimum(np.maximum(dep, 0.7 * d), 3.4))[wet]
            lab, n = nd.label(wet); s.sea = False
            for i in range(1, n + 1):
                q = lab == i
                if (q & s.play).sum() * CELL * CELL > 14000 and (d[q & s.play] > 17).sum() * CELL * CELL > 3500: s.sea = True; y[q] = np.minimum(y, WATER - 4.6 * smooth(2, 18, d))[q]
            out = nd.distance_transform_edt(~wet) * CELL; far = nd.gaussian_filter(np.where(wet, 0.5, y), 2.5); t = smooth(9, 1, out); y = np.where(wet, y, np.maximum(y * (1 - t * 0.6) + far * t * 0.6, 0.12))     # soft banks
        else: s.sea = False
        s.y, s.wet = y, wet

    def poly(s, q):
        r = np.zeros(s.X.shape, bool); n = len(q)
        for i in range(n):
            (x1, z1), (x2, z2) = q[i], q[(i + 1) % n]
            if z1 != z2: r ^= ((s.Z < z1) != (s.Z < z2)) & (s.X < (x2 - x1) * (s.Z - z1) / (z2 - z1) + x1)
        return r

    def rim(s):                                                                 # hills around the battlefield, as on our other maps
        ex = np.maximum(abs(s.X) - min(s.ew * 5 * s.f, s.half), abs(s.Z) - min(s.eh * 5 * s.f, s.half)); n = nd.gaussian_filter(s.rng.standard_normal(s.y.shape), 5); n /= n.std()
        t = smooth(-3, 7, ex); s.y = np.where(ex > -3, np.where(s.wet, s.y, s.y + t * 5.5 + smooth(4, 34, ex) * (6 + 2.2 * n)), s.y); s.ex = ex

    def flatten(s, p, r1, r2, amount, y=None):
        d = s.near(p); q = s.y[(d < r1) & ~s.wet]; y = (float(np.median(q)) if len(q) else 0.6) if y is None else y
        a = smooth(r2, r1, d) * amount; s.y = np.where(s.wet, s.y, s.y * (1 - a) + y * a)

    def roads(s):
        s.lines = []; o = s.obj; i = 0
        while i < len(o) - 1:
            a, b = o[i], o[i + 1]
            if a["flags"] & 2 and b["flags"] & 4:
                if is_road(a["name"]): s.lines.append((a["p"], b["p"], bool(PAVED.search(a["name"])), 1.55 if "FourLane" in a["name"] else 1.0, bool(b["flags"] & 0x48 or a["flags"] & 0x48)))
                i += 1
            i += 1
        ends = {}                                                               # round the corners
        key = lambda p: (round(p[0], 1), round(p[1], 1))
        for n, l in enumerate(s.lines): ends.setdefault(key(l[0]), []).append((n, 0)); ends.setdefault(key(l[1]), []).append((n, 1))
        extra = []; ln = [list(l) for l in s.lines]
        for k, v in ends.items():
            if len(v) != 2 or v[0][0] == v[1][0]: continue
            (a, ea), (b, eb) = v; pa, pb = ln[a][1 - ea], ln[b][1 - eb]; c = np.array(ln[a][ea]); la, lb = np.hypot(*(pa - c)), np.hypot(*(pb - c)); cut = min(9.0, la * 0.45, lb * 0.45)
            if cut < 1: continue
            u, w = c + (pa - c) / la * cut, c + (pb - c) / lb * cut; ln[a][ea] = u; ln[b][eb] = w; last = u
            for t in (0.25, 0.5, 0.75, 1.0): q = (1 - t) ** 2 * u + 2 * t * (1 - t) * c + t * t * w; extra.append([last, q, ln[a][2], ln[a][3], 0]); last = q
        s.lines = ln + extra; rd = np.full((s.sn, s.sn), 1e6); pv = np.zeros((s.sn, s.sn), bool); ax = (np.arange(s.sn) + 0.5) * PX - s.half
        for a, b, paved, wide, _ in s.lines:
            lo, hi = np.minimum(a, b) - 14, np.maximum(a, b) + 14; i0, i1 = np.clip(((np.array([lo[0], hi[0]]) + s.half) / PX).astype(int), 0, s.sn); j0, j1 = np.clip(((np.array([lo[1], hi[1]]) + s.half) / PX).astype(int), 0, s.sn)
            if i0 >= i1 or j0 >= j1: continue
            x, z = np.meshgrid(ax[i0:i1], ax[j0:j1]); d = b - a; t = np.clip(((x - a[0]) * d[0] + (z - a[1]) * d[1]) / max(d @ d, 1e-6), 0, 1); q = np.hypot(x - a[0] - t * d[0], z - a[1] - t * d[1]) / wide
            v = rd[j0:j1, i0:i1]; c = q < v; v[c] = q[c]; pv[j0:j1, i0:i1][c] = paved
        s.rd, s.pv = rd, pv
        for a, b, *_ in s.lines:                                                # roads lie a little smoother than the land
            n = int(np.hypot(*(b - a)) / 4)
            for t in range(n + 1): p = a + (b - a) * t / max(n, 1); s.inside(p, 0) and s.flatten(p, 2.5, 7.0, 0.55)

    def road_at(s, p): i, j = int((p[0] + s.half) / PX), int((p[1] + s.half) / PX); return s.rd[j, i] if 0 <= i < s.sn and 0 <= j < s.sn else 99.0

    def spans(s):
        s.bridges = []; o = s.obj
        for i in range(len(o) - 1):
            if not (o[i]["flags"] & 0x10 and o[i + 1]["flags"] & 0x20): continue
            a, b = o[i]["p"], o[i + 1]["p"]; ln = float(np.hypot(*(b - a))); al = (b - a) / max(ln, 1e-6)
            if ln < 6 or not s.inside((a + b) / 2): continue
            ln += 3.0; mid = (a + b) / 2; e1, e2 = mid - al * ln / 2, mid + al * ln / 2; wide = 10.0 if re.search(r"Wide|TwoLane|Kandahar", o[i]["name"]) else 9.0
            g = max(0.5, float(np.median([s.level(e1 - al * 5), s.level(e2 + al * 5)])))
            for e, d in ((e1, -al), (e2, al)):                                  # both ends at one height, with a gentle way up
                u = (s.X - e[0]) * d[0] + (s.Z - e[1]) * d[1]; v = abs(-(s.X - e[0]) * d[1] + (s.Z - e[1]) * d[0]); t = smooth(-5, -1, u) * smooth(34, 7, u) * smooth(13, 6.5, v); s.y = s.y * (1 - t) + g * t
                s.wet &= ~((t > 0.6) & (u > 0))
            u = abs((s.X - mid[0]) * al[0] + (s.Z - mid[1]) * al[1]); v = abs(-(s.X - mid[0]) * al[1] + (s.Z - mid[1]) * al[0]); q = (u < ln / 2 - 2) & (v < wide / 2 + 2); s.y[q] = np.minimum(s.y[q], g - 0.4)
            s.bridges.append({"p": mid, "along": al, "len": ln, "wide": wide, "y": g + 0.7})

    def places(s):
        s.dumps = []
        for o in s.obj:
            if re.match(r"Supply(Dock|Pile|Ware)|ConstructionSupply", o["name"]) and s.inside(o["p"], 8):
                p = o["p"]
                for st in s.starts:                                             # leave room for the first buildings
                    d = np.hypot(*(p - st))
                    if d < 24: p = st + (p - st) / max(d, 0.1) * 26
                if s.inside(p, 8) and all(np.hypot(*(p - q)) > 12 for q in s.dumps): s.dumps.append(p)
        for p in s.starts:                                                      # the home dock stands about 80 m away in the original; our trucks start closer
            d = [np.hypot(*(p - q)) for q in s.dumps]; i = int(np.argmin(d)) if d else 0
            if d and 56 < d[i] < 110:
                for far in (50, 44, 55, 38):
                    a0 = math.atan2(*(s.dumps[i] - p)[::-1]); spots = [p + far * np.array([math.cos(a0 + t), math.sin(a0 + t)]) for t in (0, 0.3, -0.3, 0.6, -0.6)]
                    spots = [q for q in spots if s.inside(q, 10) and not s.wet[s.near(q) < 9].any() and np.ptp(s.y[s.near(q) < 6]) < 2.6]
                    if spots: s.dumps[i] = spots[0]; break
        s.towns = []; tech = [o["p"] for t in TECH for o in s.obj if o["name"] == t and s.inside(o["p"], 10)]
        def add(p, start=44, other=34):
            if all(np.hypot(*(p - q)) > start for q in s.starts) and all(np.hypot(*(p - q)) > other for q in s.towns) and all(np.hypot(*(p - q)) > 13 for q in s.dumps) and s.road_at(p) > -1: s.towns.append(p); return True
        for p in tech: len(s.towns) < 3 * len(s.starts) and add(p)
        hs = np.array([o["p"] for o in s.obj if s.kind(o["name"]) and s.inside(o["p"], 14)] or [[0.0, 0.0]])
        n = np.array([(np.hypot(*(hs - q).T) < 22).sum() for q in hs])
        for i in np.argsort(-n):                                                # villages, where there are too few places to take
            if len(s.towns) >= max(4, len(s.starts) + 1): break
            add(hs[i], 60, 52)
        for r in (0.0, 0.35, 0.6):
            for a in range(8):
                if len(s.towns) < 2: q = np.array([math.cos(a * math.pi / 4), math.sin(a * math.pi / 4)]) * r * s.half; s.inside(q, 14) and not s.wet[s.near(q) < 6].any() and add(q)
        for p in s.starts:
            if not any(np.hypot(*(p - q)) < 58 for q in s.dumps):
                for a in np.linspace(0, 2 * math.pi, 16, endpoint=False):
                    q = p + np.array([math.cos(a), math.sin(a)]) * 38
                    if s.inside(q, 10) and not s.wet[s.near(q) < 9].any() and np.ptp(s.y[s.near(q) < 6]) < 2.5: s.dumps.append(q); s.log.append("supply added"); break
        for p in s.starts: s.flatten(p, 27, 50, 0.85)
        for p in s.dumps: s.flatten(p, 6, 13, 0.8)
        for p in s.towns: s.flatten(p, 6, 13, 0.8)

    def kind(s, n):
        if "Bib" in n or n.startswith(("Amb_", "Tree", "Tech")): return ""
        i = zlib.crc32(n.encode())
        if BIG.search(n): return "block%d" % (i % 4)
        if WORKS.search(n): return "works%d" % (i % 4)
        return "house%d" % (i % 8) if HOUSE.search(n) else ""

    def nav(s):
        nc = int(s.half); ax = (np.arange(nc) + 0.5) * 2 - s.half; x, z = np.meshgrid(ax, ax); g = lambda a, b: nd.map_coordinates(s.y, [(b + s.gh) / CELL, (a + s.gh) / CELL], order=1, mode="nearest")
        y = g(x, z); st = np.maximum(abs(g(x + 1.6, z) - g(x - 1.6, z)), abs(g(x, z + 1.6) - g(x, z - 1.6))); br = np.zeros(y.shape, bool)
        for b in s.bridges: u = abs((x - b["p"][0]) * b["along"][0] + (z - b["p"][1]) * b["along"][1]); v = abs(-(x - b["p"][0]) * b["along"][1] + (z - b["p"][1]) * b["along"][0]); br |= (u < b["len"] / 2 + 5) & (v < b["wide"] / 2)
        ok = ((y > WATER - 0.45) & (st < 2.2)) | br; ok[:2] = ok[-2:] = False; ok[:, :2] = ok[:, -2:] = False
        ok = nd.binary_opening(ok, np.ones((2, 2))) | br; return ok, y, x, z

    def connect(s):                                                             # every base, supply and town must be reachable, as in the original
        for turn in range(14):
            ok, y, x, z = s.nav(); lab, _ = nd.label(ok); nc = len(y); c = lambda p: (int(np.clip((p[1] + s.half) / 2, 0, nc - 1)), int(np.clip((p[0] + s.half) / 2, 0, nc - 1)))
            def mark(p): i, j = c(p); v = lab[max(0, i - 2):i + 3, max(0, j - 2):j + 3]; v = v[v > 0]; return int(np.bincount(v).argmax()) if len(v) else 0
            home = mark(s.starts[0]); lost = [p for p in list(s.starts[1:]) + s.dumps + s.towns if mark(p) != home or home == 0]
            if not lost: return True
            cost = np.where(ok, 1.0, np.where(y < WATER - 0.3, 26.0, 7.0)); idx = np.arange(nc * nc).reshape(nc, nc); r, q, w = [], [], []
            for (a, b) in ((idx[:, :-1], idx[:, 1:]), (idx[:-1], idx[1:])): v = (cost.ravel()[a] + cost.ravel()[b]) / 2; r += [a.ravel(), b.ravel()]; q += [b.ravel(), a.ravel()]; w += [v.ravel()] * 2
            m = coo_matrix((np.concatenate(w), (np.concatenate(r), np.concatenate(q))), shape=(nc * nc,) * 2).tocsr(); p = lost[0]; a, b = idx[c(s.starts[0])], idx[c(p)]; _, pre = dijkstra(m, indices=a, return_predecessors=True)
            way = [b]
            while way[-1] != a and pre[way[-1]] >= 0: way.append(pre[way[-1]])
            pts = np.c_[x.ravel()[way], z.ravel()[way]]; bad = ~ok.ravel()[way]; bad = nd.binary_dilation(bad, iterations=8); h = np.array([max(s.ground(t), WATER - 0.35) for t in pts]); s.log.append("way opened")
            h2 = h.copy()
            for _ in range(60): h2[1:-1] = np.where(bad[1:-1], (h2[:-2] + h2[2:]) / 2, h2[1:-1])
            for t, hh, bb in zip(pts, h2, bad):
                if bb: d = s.near(t); e = smooth(7.5, 4.0, d); s.y = s.y * (1 - e) + max(hh, WATER - 0.35) * e; s.wet &= ~((d < 3.5) & (s.y > WATER))
        return False

    def paint(s):
        ax = (np.arange(s.sn) + 0.5) * PX - s.half; x, z = np.meshgrid(ax, ax); cx, cy = s.cells(x, z); m = s.m; look = m["look"]; h, w = look.shape
        jx, jz = [nd.gaussian_filter(s.rng.standard_normal(x.shape), 2.2) * 4.2 for _ in range(2)]; ix = np.clip(cx + jx, 0, w - 1).astype(int); iy = np.clip(cy + jz, 0, h - 1).astype(int)
        def value(n):                                                           # vegetation, bare earth, concrete, beach, rows of crops
            snow = "now" in n
            if n.startswith("Grass"): return (0.45 if snow else 0.85, 0, 0, 0, 0)
            if "Crop" in n: return (0.9, 0, 0, 0, 1)
            if re.match(r"Asphalt|Concrete|Cobble|Brick|Parking|BridgeAsph|WoodType", n): return (0, 0.62, 1, 0, 0)
            if "rassy" in n: return (0.5, 0.1, 0, 0, 0)
            if n.startswith("Dirt"): return (0.12, 0.6, 0, 0, 0)
            if n.startswith("Snow"): return (0.25, 0, 0, 0, 0)
            if "wet" in n or n.startswith("Greece"): return (0, 0, 0, 0.7, 0)
            return (0.05, 0.08, 0, 0, 0)
        tab = np.array([value(n) for n in m["looks"]] + [(0.3, 0.1, 0, 0, 0)]); v = tab[look[iy, ix]].transpose(2, 0, 1); veg, tr, city, beach, rows = [nd.gaussian_filter(q, 1.6) for q in v]
        area = {}
        for i, n in enumerate(m["looks"]): area[n] = int((look == i).sum())
        sand = sum(a for n, a in area.items() if re.match("Sand|Greece", n) and "Snow" not in n); green = sum(a for n, a in area.items() if n.startswith(("Grass", "Snow", "Crop")) or "now" in n); s.biome = "desert" if sand > green and not s.snow else "green"
        n1 = nd.gaussian_filter(s.rng.standard_normal(x.shape), 5); n1 /= n1.std(); n2 = nd.gaussian_filter(s.rng.standard_normal(x.shape), 1.5); n2 /= n2.std(); rd = s.rd + 0; wetd = nd.map_coordinates(nd.distance_transform_edt(~s.wet) * CELL if s.wet.any() else np.full(s.y.shape, 99.0), [(z + s.gh) / CELL, (x + s.gh) / CELL], order=1)
        veg = np.clip(veg + n1 * 0.13 * (veg > 0.1), 0, 1) * smooth(1.5, 6, wetd); asph = np.where(s.pv, smooth(3.4, 2.9, rd), 0.0); edge = 3.1 + n2 * 0.6
        tr = np.maximum(tr, np.where(s.pv, 0.75 * smooth(5.6, 3.0, rd + n2 * 0.7), 0.85 * smooth(edge + 1.4, edge - 1.2, rd)))
        for p in s.starts: tr = np.maximum(tr, 0.5 * smooth(34, 14, np.hypot(x - p[0], z - p[1]) + n1 * 4))
        for p in s.dumps + s.towns: tr = np.maximum(tr, 0.65 * smooth(11, 5, np.hypot(x - p[0], z - p[1]) + n2 * 2))
        # The road strip is drawn as an earth track wherever asphalt is missing, so lines are kept only near roads.
        # 32 steps are enough and make the files half as large
        b = lambda q: (np.round(np.clip(q, 0, 1) * 31) * 255 / 31).astype("u1"); s.s1 = np.stack([b(tr), np.zeros(x.shape, "u1"), b(veg * (1 - tr * 0.8)), b((rows > 0.5) & (rd > 4))], -1)
        s.s2 = np.stack([b(asph), b(np.maximum(beach, smooth(7, 1, wetd + n2 * 1.5))), (np.clip(rd / 8, 0, 1) * 255).astype("u1"), b((city > 0.4) & (s.pv | (rd > 6)))], -1); s.vegmap = veg
        return x, z

    def things(s):
        P = {k: [] for k in ("tree", "pine", "bush", "rock", "wall", "pole", "car", "lamp", "hedgehog", "reed")}; H = []; size = lambda k: (26, 11) if k[:5] == "block" else (22, 14) if k[:5] == "works" else (9.0 + int(k[-1]) % 3 * 1.5, 8.0 + int(k[-1]) % 2 * 1.5)
        away = lambda p, r1, r2, r3: all(np.hypot(*(p - q)) > r1 for q in s.starts) and all(np.hypot(*(p - q)) > r2 for q in s.dumps) and all(np.hypot(*(p - q)) > r3 for q in s.towns)
        off = lambda p, r: all(abs((p - b["p"]) @ [-b["along"][1], b["along"][0]]) > b["wide"] / 2 + r or abs((p - b["p"]) @ b["along"]) > b["len"] / 2 + 14 for b in s.bridges)
        def fits(p, k, a):
            w, d = size(k); r = math.hypot(w, d) / 2; c, n = math.cos(a), math.sin(a); cor = [p + np.array([u * w / 2 * c + v * d / 2 * n, -u * w / 2 * n + v * d / 2 * c]) for u in (-1, 0, 1) for v in (-1, 0, 1)]
            if not s.inside(p, r + 3) or not away(p, 44, 11 + r, 6 + d / 2) or not off(p, d / 2 + 2): return False
            if min(s.road_at(q) for q in cor) < 3.6 or min(s.ground(q) for q in cor) < 0.0 or np.ptp([s.ground(q) for q in cor]) > 3.4: return False
            for o in H:
                e = o["p"] - p; q = abs(np.array([e[0] * c - e[1] * n, e[0] * n + e[1] * c])); w2, d2 = size(o["kind"]); t = o["rot"] - a; ex, ez = abs(math.cos(t)) * w2 / 2 + abs(math.sin(t)) * d2 / 2, abs(math.sin(t)) * w2 / 2 + abs(math.cos(t)) * d2 / 2
                if q[0] < w / 2 + ex + 1.0 and q[1] < d / 2 + ez + 1.0: return False
            return True
        for o in s.obj:
            k = s.kind(o["name"])
            if not k: continue
            for kk in (k, "house%d" % (zlib.crc32(o["name"].encode()) % 8)):
                spot = next((q for q in [o["p"] + rr * np.array([math.cos(u), math.sin(u)]) for rr in (0, 2.5, 5, 7.5, 10, 13) for u in (np.arange(8) * math.pi / 4 if rr else [0])] if fits(q, kk, o["a"])), None)
                if spot is not None: o["p"] = spot; H.append({"p": o["p"], "kind": kk, "rot": float(o["a"]), "r": 14.6 if kk[:5] != "house" else 7.6}); s.flatten(o["p"], max(size(kk)) * 0.55, max(size(kk)) * 0.55 + 6, 0.9); break
        tries = 0
        while len(H) < 8 and tries < 4000:                                      # wild places get a few huts beside the towns, for cover
            tries += 1; t = s.towns[tries % len(s.towns)]; p = t + s.rng.uniform(-26, 26, 2); k = "house%d" % s.rng.integers(8)
            if fits(p, k, 0.0): H.append({"p": p, "kind": k, "rot": 0.0, "r": 7.6}); s.flatten(p, 7, 13, 0.9)
        free = lambda p, r: away(p, 40, 10, 6) and off(p, r + 2) and all(np.hypot(*(p - h["p"])) > h["r"] * 0.75 + r for h in H) and max(abs(p[0]), abs(p[1])) < s.gh - 6
        for o in s.obj:
            n, p, a = o["name"], o["p"], float(o["a"]); q = [round(float(p[0]), 2), round(float(p[1]), 2)]
            if max(abs(p)) > s.gh - 6 or n.startswith("Amb_") or s.ground(p) < WATER + 0.5: continue
            z = float(s.rng.uniform(0.8, 1.25))
            if TREE.search(n):
                if free(p, 1.2) and s.road_at(p) > 3.9 and "Stump" not in n: P["pine" if CONE.search(n) else "tree"].append(q + [a, z])
            elif BUSH.search(n): free(p, 0.4) and s.road_at(p) > 3.6 and P["bush"].append(q + [a, z])
            elif ROCK.search(n): free(p, 1.0) and s.road_at(p) > 4.4 and P["rock"].append(q + [a, 1.9 * z if "Large" in n else 1.2 * z if "Medium" in n else 0.7 * z])
            elif WALL.search(n):
                for t in (-1.0, 1.0):
                    e = p + np.array([math.cos(a), -math.sin(a)]) * t
                    if away(e, 40, 9, 5) and s.road_at(e) > 3.6 and off(e, 2) and all(np.hypot(*(e - h["p"])) > h["r"] * 0.6 for h in H): P["wall"].append([round(float(e[0]), 2), round(float(e[1]), 2), a, 1.0])
            elif CAR.search(n): free(p, 1.4) and s.inside(p) and P["car"].append(q + [a + math.pi / 2, 1.0])
            elif LAMP.search(n): free(p, 0) and s.inside(p) and s.road_at(p) > 3.3 and P["lamp"].append(q + [a, 1.0])
            elif POLE.search(n): free(p, 0) and s.inside(p) and s.road_at(p) > 3.3 and P["pole"].append(q + [a, 1.0])
            elif TRAP.search(n): free(p, 0) and s.inside(p) and s.road_at(p) > 2.5 and P["hedgehog"].append(q + [a, 1.0])
        cap = 1150; n = len(P["tree"]) + len(P["pine"])
        if n > cap:
            for k in ("tree", "pine"): m = int(len(P[k]) * cap / n); P[k] = [P[k][i] for i in sorted(s.rng.permutation(len(P[k]))[:m])]
        area = (s.gh * 2) ** 2 / 160000; steep = nd.maximum_filter(abs(np.gradient(s.y)[0]) + abs(np.gradient(s.y)[1]), 5)
        veg = lambda p: s.vegmap[int(np.clip((p[1] + s.half) / PX, 0, s.sn - 1)), int(np.clip((p[0] + s.half) / PX, 0, s.sn - 1))]; cell = lambda f, p: f[int((p[1] + s.gh) / CELL), int((p[0] + s.gh) / CELL)]
        for _ in range(int(1900 * area)):
            p = s.rng.uniform(-s.gh + 7, s.gh - 7, 2); g = s.ground(p); q = [round(float(p[0]), 2), round(float(p[1]), 2), float(s.rng.uniform(0, 6.28))]
            if g < WATER + 0.5 or s.road_at(p) < 4: continue
            r = s.rng.random(); rim = cell(s.ex, p) > 2
            if cell(steep, p) > 0.9 and r < 0.35: free(p, 1) and P["rock"].append(q + [float(s.rng.uniform(0.5, 1.7))])
            elif rim and r < (0.42 if s.biome == "green" else 0.12): P["pine" if s.snow or r < 0.25 else "tree"].append(q + [float(s.rng.uniform(0.8, 1.3))])
            elif r < 0.12 + 0.6 * veg(p): free(p, 0.3) and P["bush"].append(q + [float(s.rng.uniform(0.8, 1.8))])
            elif r > 0.93: free(p, 0.5) and P["rock"].append(q + [float(s.rng.uniform(0.2, 0.55))])
        if s.wet.any():
            d = nd.distance_transform_edt(~s.wet); j, i = np.nonzero((d > 0) & (d < 2.2)); 
            for t in s.rng.permutation(len(j))[:int(220 * area)]: p = np.array([i[t] * CELL - s.gh, j[t] * CELL - s.gh]); s.inside(p) and s.y[j[t], i[t]] < 1.2 and off(p, 3) and P["reed"].append([float(p[0]), float(p[1]), float(s.rng.uniform(0, 6)), float(s.rng.uniform(0.8, 1.4))])
        s.houses, s.props = H, P

    def order(s):                                                               # places 1 and 2, 3 and 4 and so on lie far apart
        l = list(s.starts); o = []
        while l: a = l.pop(0); o.append(a); l and o.append(l.pop(int(np.argmax([np.hypot(*(a - q)) for q in l]))))
        s.starts = o

    def run(s, out):
        s.heights(); s.roads(); s.spans(); s.places(); s.rim(); good = s.connect(); s.order(); s.paint(); s.things(); good &= s.connect()
        v = lambda p: [round(float(p[0]), 2), round(float(p[1]), 2)]; far = min(np.hypot(*(a - b)) for i, a in enumerate(s.starts) for b in s.starts[:i])
        about = "Original battlefield of Zero Hour. %d supply places, %d towns to take%s%s." % (len(s.dumps), len(s.towns), ", a sea for ships" if s.sea else ", water" if s.wet.any() else "", ". Made for winter" if s.snow else "")
        d = {"id": s.id, "name": s.name, "src": s.src, "about": about, "half": s.half, "gn": s.gn, "sn": s.sn, "biome": s.biome, "snow": s.snow, "water": bool(s.wet.any()), "sea": bool(s.sea), "starts": [v(p) for p in s.starts], "dumps": [v(p) for p in s.dumps], "towns": [v(p) for p in s.towns],
             "houses": [{"p": v(h["p"]), "kind": h["kind"], "rot": h["rot"], "r": h["r"]} for h in s.houses], "bridges": [{"p": v(b["p"]), "along": [float(q) for q in b["along"]], "len": b["len"], "wide": b["wide"], "y": round(b["y"], 3)} for b in s.bridges], "props": s.props}
        json.dump(d, open(f"{out}/{s.id}.json", "w")); open(f"{out}/{s.id}.raw", "wb").write((np.round(s.y * 64) / 64).astype("<f4").tobytes() + s.s1.tobytes() + s.s2.tobytes())
        print(f"{s.id:26} {'ok ' if good else 'BAD'} players {len(s.starts)} half {s.half:.0f} scale {s.k:.2f} nearest {far:.0f} {s.biome}{' snow' if s.snow else ''}{' sea' if s.sea else ''} supplies {len(s.dumps)} towns {len(s.towns)} houses {len(s.houses)} bridges {len(s.bridges)} trees {len(s.props['tree']) + len(s.props['pine'])} hi {s.y[s.play].max():.0f} {sorted(set(s.log))} x{s.log.count('way opened')}", flush=True)


if __name__ == "__main__":
    src, out = sys.argv[1:3]; os.makedirs(out, exist_ok=True); only = sys.argv[3].split(",") if len(sys.argv) > 3 else None
    bad = re.compile(r"^(MD_|GC_|USA0|Shell|AllBuild|BUG_|_Art|Flash Effect|Hovercraft)")
    todo = sorted(n for n in os.listdir(src) if not bad.match(n) and os.path.exists(f"{src}/{n}/{n}.map") and (not only or n in only))
    part, parts = (int(x) for x in os.environ.get("PART", "0/1").split("/"))
    for n in todo[part::parts]: Convert(f"{src}/{n}/{n}.map").run(out)

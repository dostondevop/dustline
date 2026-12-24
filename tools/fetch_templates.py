"""Download the Step 1 archives in resumable segments, then check SHA-256.
Same URLs and checksums as setup.ps1. Safe to run again: finished segments are kept."""
import concurrent.futures as cf, hashlib, pathlib, re, subprocess, sys, time

OUT = pathlib.Path(r"D:\tools\downloads")
PARTS = OUT / "parts"
SEG = 16 * 1024 * 1024
WORKERS = 12
ITEMS = [("templates.tpz", "https://github.com/godotengine/godot/releases/download/4.8-stable/Godot_v4.8-stable_export_templates.tpz",
          "b8469c093e25fab3b78c8e3e12474cd962550116ba363eac7bb83adc9c730c78")]


def sha(path):
    h = hashlib.sha256()
    with open(path, "rb") as f:
        while chunk := f.read(1 << 20):
            h.update(chunk)
    return h.hexdigest()


def size_of(url):
    head = subprocess.run(["curl.exe", "-sSL", "--fail", "-r", "0-0", "-D", "-", "-o", "NUL", url],
                          capture_output=True, text=True, check=True).stdout
    return int(re.findall(r"(?i)content-range: bytes 0-0/(\d+)", head)[-1])


def segment(url, path, start, end):
    want = end - start + 1
    for attempt in range(8):
        have = path.stat().st_size if path.exists() else 0
        if have == want:
            return
        if have > want:
            path.unlink(); have = 0
        # append what is missing; give up on a stalled connection and reconnect
        with open(path, "ab") as f:
            subprocess.run(["curl.exe", "-sSL", "--fail", "--speed-limit", "5000", "--speed-time", "20",
                            "-r", f"{start + have}-{end}", url], stdout=f)
        time.sleep(1)
    if path.stat().st_size != want:
        raise RuntimeError(f"{path.name}: incomplete")


def main():
    PARTS.mkdir(parents=True, exist_ok=True)
    todo = []
    for name, url, digest in ITEMS:
        target = OUT / name
        if target.exists() and sha(target) == digest:
            print(name, "already complete", flush=True); continue
        size = size_of(url)
        segs = [(PARTS / f"{name}.{i:03}", s, min(s + SEG, size) - 1)
                for i, s in enumerate(range(0, size, SEG))]
        todo.append((name, url, digest, size, segs))
    began = time.time()
    with cf.ThreadPoolExecutor(WORKERS) as pool:
        jobs = [pool.submit(segment, url, p, a, b) for _, url, _, _, segs in todo for p, a, b in segs]
        for n, job in enumerate(cf.as_completed(jobs), 1):
            job.result(); print(f"segment {n}/{len(jobs)} at {time.time() - began:.0f}s", flush=True)
    for name, _, digest, size, segs in todo:
        target = OUT / name
        with open(target, "wb") as out:
            for p, _, _ in segs:
                out.write(p.read_bytes())
        if target.stat().st_size != size or sha(target) != digest:
            sys.exit(f"{name}: CHECKSUM DOES NOT MATCH. Stop and ask the user.")
        for p, _, _ in segs:
            p.unlink()
        print(name, "checksum OK", flush=True)


main()
import zipfile
DEST = pathlib.Path(r"D:\tools\godot\editor_data\export_templates\4.8.stable"); DEST.mkdir(parents=True, exist_ok=True)
with zipfile.ZipFile(OUT / "templates.tpz") as z:
    for n in z.namelist():
        if n.startswith("templates/") and not n.endswith("/") and "/" not in n[10:]:
            (DEST / n[10:]).write_bytes(z.read(n))
print("templates installed", len(list(DEST.iterdir())))

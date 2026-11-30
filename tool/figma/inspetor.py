# Inspetor de PNG do Figma: lista blocos (cor, posição, tamanho) em 2 níveis.
# Uso: python3 inspetor.py tela.png escala [area_minima]
import subprocess, sys
from collections import Counter, deque

path, esc = sys.argv[1], float(sys.argv[2])
amin = int(sys.argv[3]) if len(sys.argv) > 3 else 40
o = subprocess.run(["ffprobe", "-v", "error", "-select_streams", "v:0", "-show_entries", "stream=width,height", "-of", "csv=p=0", path], capture_output=True, text=True).stdout.strip().split(",")
W, H = int(o[0]), int(o[1])
raw = subprocess.run(["ffmpeg", "-v", "error", "-i", path, "-f", "rawvideo", "-pix_fmt", "rgb24", "-"], capture_output=True).stdout
P = [tuple(raw[i:i + 3]) for i in range(0, len(raw), 3)]
hexc = lambda c: '#%02X%02X%02X' % c
near = lambda a, b, t: abs(a[0] - b[0]) <= t and abs(a[1] - b[1]) <= t and abs(a[2] - b[2]) <= t
bg = Counter(P).most_common(1)[0][0]

def comps(mask_fn, x0, y0, x1, y1):
    seen = set(); out = []
    for y in range(y0, y1):
        for x in range(x0, x1):
            i = y * W + x
            if i in seen or not mask_fn(i): continue
            q = deque([i]); seen.add(i); pix = []
            while q:
                j = q.popleft(); pix.append(j); jx, jy = j % W, j // W
                for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                    nx, ny = jx + dx, jy + dy
                    if x0 <= nx < x1 and y0 <= ny < y1:
                        k = ny * W + nx
                        if k not in seen and mask_fn(k): seen.add(k); q.append(k)
            if len(pix) >= amin: out.append(pix)
    return out

def box(pix):
    xs = [j % W for j in pix]; ys = [j // W for j in pix]
    return min(xs), min(ys), max(xs) + 1, max(ys) + 1

def f(v): return f"{v / esc:.1f}"
print(f"fundo {hexc(bg)}  ({W}x{H} px, escala {esc})")
top = comps(lambda i: not near(P[i], bg, 6), 0, 0, W, H)
for pix in sorted(top, key=lambda p: box(p)[1]):
    x0, y0, x1, y1 = box(pix)
    dom = Counter(P[j] for j in pix).most_common(1)[0][0]
    print(f"BLOCO x={f(x0)} y={f(y0)} w={f(x1 - x0)} h={f(y1 - y0)} cor={hexc(dom)} area={len(pix)}")
    inside = set(pix)
    subs = comps(lambda i: i in inside and not near(P[i], dom, 14), x0, y0, x1, y1)
    for sp in sorted(subs, key=lambda p: (box(p)[1], box(p)[0]))[:40]:
        a0, b0, a1, b1 = box(sp)
        sd = Counter(P[j] for j in sp).most_common(1)[0][0]
        print(f"   - x={f(a0)} y={f(b0)} w={f(a1 - a0)} h={f(b1 - b0)} cor={hexc(sd)} area={len(sp)}")

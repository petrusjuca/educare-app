# Mede caixas (bbox) de cores num PNG do Figma. Uso: python3 medir.py arquivo.png escala "nome:#RRGGBB:tol[:x0,y0,x1,y1]" ...
import subprocess, sys
path, esc = sys.argv[1], float(sys.argv[2])
out = subprocess.run(["ffprobe","-v","error","-select_streams","v:0","-show_entries","stream=width,height","-of","csv=p=0",path],capture_output=True,text=True).stdout.strip().split(",")
W,H = int(out[0]), int(out[1])
raw = subprocess.run(["ffmpeg","-v","error","-i",path,"-f","rawvideo","-pix_fmt","rgb24","-"],capture_output=True).stdout
def px(x,y):
    i=(y*W+x)*3; return raw[i],raw[i+1],raw[i+2]
for spec in sys.argv[3:]:
    parts = spec.split(":")
    nome, cor, tol = parts[0], parts[1], int(parts[2])
    r0,g0,b0 = int(cor[1:3],16),int(cor[3:5],16),int(cor[5:7],16)
    x0,y0,x1,y1 = (0,0,W,H) if len(parts)<4 else [int(float(v)*esc) for v in parts[3].split(",")]
    xs=[];ys=[]
    for y in range(y0,min(y1,H)):
        for x in range(x0,min(x1,W)):
            r,g,b=px(x,y)
            ok = abs(r-r0)<=tol and abs(g-g0)<=tol and abs(b-b0)<=tol
            if (not ok) if nome.startswith("!") else ok: xs.append(x); ys.append(y)
    if xs: print(f"{nome}: x {min(xs)/esc:.1f}-{max(xs)/esc:.1f}  y {min(ys)/esc:.1f}-{max(ys)/esc:.1f}  (n={len(xs)})")
    else: print(f"{nome}: nada")

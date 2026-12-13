# Measures a COLMAP text model in units of "camera height above the floor" and draws a levelled top-down map.
# usage: blender -b --python measure_scale.py -- <model_txt_dir> <out_png> [grid_step_in_camera_heights]
import bpy, sys, numpy as np
args = sys.argv[sys.argv.index('--') + 1:]
src, out_png = args[0], args[1]
rng = np.random.default_rng(3)

def quat_R(q):
    w, x, y, z = q
    return np.array([[1 - 2 * (y * y + z * z), 2 * (x * y - z * w), 2 * (x * z + y * w)],
                     [2 * (x * y + z * w), 1 - 2 * (x * x + z * z), 2 * (y * z - x * w)],
                     [2 * (x * z - y * w), 2 * (y * z + x * w), 1 - 2 * (x * x + y * y)]])
C, U, F, names = [], [], [], []
lines = [l for l in open(src + '/images.txt') if not l.startswith('#')]
for l in lines[::2]:
    f = l.split()
    if len(f) < 10: continue
    R = quat_R(list(map(float, f[1:5]))); t = np.array(list(map(float, f[5:8])))
    C.append(-R.T @ t); U.append(-R[1]); F.append(R[2]); names.append(f[9])
order = np.argsort(names); C = np.array(C)[order]; U = np.array(U)[order]; F = np.array(F)[order]; names = [names[i] for i in order]
P = []
for l in open(src + '/points3D.txt'):
    if l.startswith('#'): continue
    f = l.split()
    if float(f[7]) < 2.0 and (len(f) - 8) // 2 >= 3: P.append([float(f[1]), float(f[2]), float(f[3])])
P = np.array(P)
up0 = U.mean(0); up0 /= np.linalg.norm(up0)
print('RESULT cameras', len(C), 'points', len(P))
# refine up with the biggest near-horizontal plane (floor or ceiling)
ext = np.percentile(np.linalg.norm(P - np.median(P, 0), axis=1), 50)
tol = ext * 0.004
best = (0, up0)
for _ in range(3000):
    a, b, c = P[rng.choice(len(P), 3, replace=False)]
    n = np.cross(b - a, c - a); nn = np.linalg.norm(n)
    if nn < 1e-12: continue
    n /= nn
    if abs(n @ up0) < 0.94: continue
    cnt = int(np.sum(np.abs((P - a) @ n) < tol))
    if cnt > best[0]: best = (cnt, n if n @ up0 > 0 else -n)
up = best[1]
print('RESULT plane inliers', best[0], 'tilt of refined up vs camera up (deg)', round(float(np.degrees(np.arccos(min(1.0, up @ up0)))), 2))
ex = np.cross(up, [1, 0, 0]); ex /= np.linalg.norm(ex); ey = np.cross(up, ex)
ph = P @ up; ch = C @ up
pxy = np.stack([P @ ex, P @ ey], 1); cxy = np.stack([C @ ex, C @ ey], 1)
# first guess of camera height: cameras against the lowest dense layer of all points
g = np.median(ch) - np.percentile(ph, 3)
camh, ceil = [], []
for it in range(2):
    camh, ceil = [], []
    for i in range(0, len(C), 2):
        d = np.linalg.norm(pxy - cxy[i], axis=1)
        loc = ph[d < 2.0 * g]
        if len(loc) < 80: continue
        below = loc[loc < ch[i]]; above = loc[loc > ch[i]]
        if len(below) < 25 or len(above) < 25: continue
        fl = np.percentile(below, 4); ce = np.percentile(above, 96)
        camh.append(ch[i] - fl); ceil.append(ce - fl)
    g = float(np.median(camh))
camh = np.array(camh); ceil = np.array(ceil)
print('RESULT camera height above floor (model units): median', round(g, 4), 'p25', round(float(np.percentile(camh, 25)), 4), 'p75', round(float(np.percentile(camh, 75)), 4), 'n', len(camh))
print('RESULT floor-to-ceiling / camera height: median', round(float(np.median(ceil) / g), 3), 'p25', round(float(np.percentile(ceil / g, 25)), 3), 'p75', round(float(np.percentile(ceil / g, 75)), 3))
# path length and extents in camera heights
seg = np.linalg.norm(np.diff(cxy, axis=0), axis=1); seg = seg[seg < 1.0 * g]
print('RESULT camera path length / camera height', round(float(seg.sum() / g), 1))
band = (ph > np.median(ch) - 0.75 * g) & (ph < np.median(ch) + 0.6 * g)
# principal wall direction: histogram of point-pair-free approach, test angles for the sharpest projection
B = pxy[band]
bestang, bestscore = 0.0, -1
for ang in np.arange(0, 90, 0.5):
    a = np.radians(ang); r = B @ np.array([np.cos(a), np.sin(a)]); s = B @ np.array([-np.sin(a), np.cos(a)])
    h1, _ = np.histogram(r, bins=int((r.max() - r.min()) / (0.08 * g)) + 1); h2, _ = np.histogram(s, bins=int((s.max() - s.min()) / (0.08 * g)) + 1)
    sc = float((h1.astype(float) ** 2).sum() + (h2.astype(float) ** 2).sum())
    if sc > bestscore: bestscore, bestang = sc, ang
a = np.radians(bestang); Rm = np.array([[np.cos(a), np.sin(a)], [-np.sin(a), np.cos(a)]])
B = (B @ Rm.T) / g; Cc = (cxy @ Rm.T) / g
x0, y0 = np.percentile(B[:, 0], 0.5), np.percentile(B[:, 1], 0.5); x1, y1 = np.percentile(B[:, 0], 99.5), np.percentile(B[:, 1], 99.5)
print('RESULT wall-band extent in camera heights: %.2f x %.2f (rotated %.1f deg)' % (x1 - x0, y1 - y0, bestang))
N = 1400; m = 0.6; s = max(x1 - x0, y1 - y0) + 2 * m; ppu = N / s
img = np.zeros((N, N, 3), dtype=np.float32) + 1.0
Hh, _, _ = np.histogram2d(B[:, 0], B[:, 1], bins=N, range=[[x0 - m, x0 - m + s], [y0 - m, y0 - m + s]])
dens = np.clip(np.log1p(Hh) / 2.2, 0, 1).T
for k in range(3): img[..., k] = 1 - dens
step = float(args[2]) if len(args) > 2 else 1.0
gx = x0 - m
while gx < x0 - m + s:
    j = int((gx - (x0 - m)) * ppu)
    if 0 <= j < N: img[:, j, :] *= np.array([0.8, 0.9, 1.0])
    gx += step
gy = y0 - m
while gy < y0 - m + s:
    j = int((gy - (y0 - m)) * ppu)
    if 0 <= j < N: img[j, :, :] *= np.array([0.8, 0.9, 1.0])
    gy += step
for i, c in enumerate(Cc):
    u = int((c[0] - (x0 - m)) * ppu); v = int((c[1] - (y0 - m)) * ppu)
    if 1 <= u < N - 1 and 1 <= v < N - 1:
        t = i / max(1, len(Cc) - 1)
        img[v - 1:v + 2, u - 1:u + 2, :] = np.array([1.0 - t, 0.15, t])     # path: red at the start, blue at the end
rgba = np.ones((N, N, 4), dtype=np.float32); rgba[..., :3] = img
im = bpy.data.images.new('plan', N, N, alpha=True); im.pixels = rgba.ravel(); im.filepath_raw = out_png; im.file_format = 'PNG'; im.save()
print('RESULT map', out_png, 'pixels per camera height', round(ppu, 2), 'grid step', step, 'first frame', names[0], 'last', names[-1])

# Levelled top-down map of a COLMAP text model, in units of camera height above the floor.
# Heights are taken relative to the nearest camera, so slow vertical drift along the walk does not matter.
# usage: blender -b --python measure2.py -- <model_txt_dir> <out_png> [floor_peak_override_in_model_units]
import bpy, sys, numpy as np
args = sys.argv[sys.argv.index('--') + 1:]
src, out_png = args[0], args[1]
def quat_R(q):
    w, x, y, z = q
    return np.array([[1 - 2 * (y * y + z * z), 2 * (x * y - z * w), 2 * (x * z + y * w)],
                     [2 * (x * y + z * w), 1 - 2 * (x * x + z * z), 2 * (y * z - x * w)],
                     [2 * (x * z - y * w), 2 * (y * z + x * w), 1 - 2 * (x * x + y * y)]])
C, U, names = [], [], []
lines = [l for l in open(src + '/images.txt') if not l.startswith('#')]
for l in lines:
    f = l.split()
    if len(f) != 10 or not f[9].lower().endswith('.jpg'): continue
    R = quat_R(list(map(float, f[1:5]))); t = np.array(list(map(float, f[5:8])))
    C.append(-R.T @ t); U.append(-R[1]); names.append(f[9])
o = np.argsort(names); C = np.array(C)[o]; U = np.array(U)[o]; names = [names[i] for i in o]
P = []
for l in open(src + '/points3D.txt'):
    if l.startswith('#'): continue
    f = l.split()
    if float(f[7]) < 2.0 and (len(f) - 8) // 2 >= 3: P.append([float(f[1]), float(f[2]), float(f[3])])
P = np.array(P)
up = U.mean(0); up /= np.linalg.norm(up)
ex = np.cross(up, [1, 0, 0]); ex /= np.linalg.norm(ex); ey = np.cross(up, ex)
ch = C @ up; ph = P @ up
cxy = np.stack([C @ ex, C @ ey], 1); pxy = np.stack([P @ ex, P @ ey], 1)
step = np.linalg.norm(np.diff(C, axis=0), axis=1); ms = float(np.median(step[step > 0]))
# nearest camera for every point
near = np.empty(len(P), dtype=int); nd = np.empty(len(P))
for a in range(0, len(P), 4000):
    d = np.linalg.norm(pxy[a:a + 4000, None, :] - cxy[None, :, :], axis=2)
    near[a:a + 4000] = d.argmin(1); nd[a:a + 4000] = d.min(1)
rel = ph - ch[near]
close = nd < 25 * ms
h, e = np.histogram(rel[close & (rel < 0)], bins=80)
cen = (e[:-1] + e[1:]) / 2
strong = np.where(h > 0.3 * h.max())[0]
floor = float(cen[strong[0]])
if len(args) > 2: floor = float(args[2])
g = -floor
above = rel[close & (rel > 0.3 * g)]
print('RESULT', src, 'cameras', len(C), names[0], '..', names[-1], 'points', len(P))
print('RESULT camera height (model units)', round(g, 3), 'strong layers below camera, in camera heights:', np.round(cen[strong] / g, 2))
if len(above) > 50:
    ha, ea = np.histogram(above / g, bins=30, range=(0.3, 3.3))
    print('RESULT layers above camera (camera heights: count):', ' '.join('%.1f:%d' % ((ea[k] + ea[k + 1]) / 2, ha[k]) for k in range(30) if ha[k] > 0.25 * ha.max()))
seg = step[step < 15 * ms]
print('RESULT path length in camera heights', round(float(seg.sum() / g), 1), ' camera height drift (std, in camera heights)', round(float(ch.std() / g), 2))
band = close & (rel > -0.8 * g) & (rel < 0.9 * g)
B = pxy[band]
bestang, bestscore = 0.0, -1
for ang in np.arange(0, 90, 0.5):
    a = np.radians(ang); r = B @ np.array([np.cos(a), np.sin(a)]); s = B @ np.array([-np.sin(a), np.cos(a)])
    h1, _ = np.histogram(r, bins=int((r.max() - r.min()) / (0.06 * g)) + 1); h2, _ = np.histogram(s, bins=int((s.max() - s.min()) / (0.06 * g)) + 1)
    sc = float((h1.astype(float) ** 2).sum() + (h2.astype(float) ** 2).sum())
    if sc > bestscore: bestscore, bestang = sc, ang
a = np.radians(bestang); Rm = np.array([[np.cos(a), np.sin(a)], [-np.sin(a), np.cos(a)]])
B = (B @ Rm.T) / g; Cc = (cxy @ Rm.T) / g
lo = np.minimum(np.percentile(B, 1, axis=0), np.percentile(Cc, 1, axis=0)); hi = np.maximum(np.percentile(B, 99, axis=0), np.percentile(Cc, 99, axis=0))
print('RESULT extent of walls and path in camera heights: %.1f x %.1f' % (hi[0] - lo[0], hi[1] - lo[1]))
N = 1400; m = 0.5; s = max(hi[0] - lo[0], hi[1] - lo[1]) + 2 * m; ppu = N / s
img = np.ones((N, N, 3), dtype=np.float32)
Hh, _, _ = np.histogram2d(B[:, 0], B[:, 1], bins=N // 2, range=[[lo[0] - m, lo[0] - m + s], [lo[1] - m, lo[1] - m + s]])
dens = np.clip(np.log1p(Hh) / 1.6, 0, 1).T
dens = np.repeat(np.repeat(dens, 2, 0), 2, 1)
for k in range(3): img[..., k] = 1 - dens
gi = 0
gx = np.floor(lo[0] - m)
while gx < lo[0] - m + s:
    j = int((gx - (lo[0] - m)) * ppu)
    if 0 <= j < N: img[:, j, :] *= np.array([0.6, 0.8, 1.0]) if int(round(gx)) % 5 == 0 else np.array([0.85, 0.93, 1.0])
    gx += 1.0
gy = np.floor(lo[1] - m)
while gy < lo[1] - m + s:
    j = int((gy - (lo[1] - m)) * ppu)
    if 0 <= j < N: img[j, :, :] *= np.array([0.6, 0.8, 1.0]) if int(round(gy)) % 5 == 0 else np.array([0.85, 0.93, 1.0])
    gy += 1.0
for i, c in enumerate(Cc):
    u = int((c[0] - (lo[0] - m)) * ppu); v = int((c[1] - (lo[1] - m)) * ppu)
    if 1 <= u < N - 1 and 1 <= v < N - 1:
        t = i / max(1, len(Cc) - 1)
        img[v - 1:v + 2, u - 1:u + 2, :] = np.array([1.0 - t, 0.1, t])
rgba = np.ones((N, N, 4), dtype=np.float32); rgba[..., :3] = img[::-1]
im = bpy.data.images.new('plan', N, N, alpha=True); im.pixels = rgba.ravel(); im.filepath_raw = out_png; im.file_format = 'PNG'; im.save()
print('RESULT map pixels per camera height', round(ppu, 1))

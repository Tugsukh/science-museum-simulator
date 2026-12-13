import bpy, sys, numpy as np
src = sys.argv[sys.argv.index('--') + 1]
def quat_R(q):
    w, x, y, z = q
    return np.array([[1 - 2 * (y * y + z * z), 2 * (x * y - z * w), 2 * (x * z + y * w)],
                     [2 * (x * y + z * w), 1 - 2 * (x * x + z * z), 2 * (y * z - x * w)],
                     [2 * (x * z - y * w), 2 * (y * z + x * w), 1 - 2 * (x * x + y * y)]])
C, U, names = [], [], []
lines = [l for l in open(src + '/images.txt') if not l.startswith('#')]
for l in lines[::2]:
    f = l.split()
    if len(f) < 10: continue
    R = quat_R(list(map(float, f[1:5]))); t = np.array(list(map(float, f[5:8])))
    C.append(-R.T @ t); U.append(-R[1]); names.append(f[9])
o = np.argsort(names); C = np.array(C)[o]; U = np.array(U)[o]
P = []
for l in open(src + '/points3D.txt'):
    if l.startswith('#'): continue
    f = l.split()
    if float(f[7]) < 2.0 and (len(f) - 8) // 2 >= 3: P.append([float(f[1]), float(f[2]), float(f[3])])
P = np.array(P)
up = U.mean(0); print('RESULT mean up norm', round(float(np.linalg.norm(up)), 3)); up /= np.linalg.norm(up)
# PCA of camera centres: the walk is roughly planar, the smallest axis should be near up
cc = C - C.mean(0); w, v = np.linalg.eigh(cc.T @ cc / len(C))
print('RESULT camera PCA sqrt-eig', np.round(np.sqrt(w), 3), 'smallest axis vs up (deg)', round(float(np.degrees(np.arccos(abs(v[:, 0] @ up)))), 1))
ex = np.cross(up, [1, 0, 0]); ex /= np.linalg.norm(ex); ey = np.cross(up, ex)
ch = C @ up; ph = P @ up
cxy = np.stack([C @ ex, C @ ey], 1); pxy = np.stack([P @ ex, P @ ey], 1)
step = np.linalg.norm(np.diff(C, axis=0), axis=1)
print('RESULT step median', round(float(np.median(step)), 4), 'path length', round(float(step[step < 10 * np.median(step)].sum()), 2), 'cam xy extent', np.round(cxy.max(0) - cxy.min(0), 2), 'cam height range', round(float(ch.max() - ch.min()), 3), 'std', round(float(ch.std()), 3))
# relative heights of points to the nearest camera (horizontal), for points near the path
rad = 12 * np.median(step)
rel = []
idx = np.arange(0, len(P), max(1, len(P) // 20000))
for i in idx:
    d = np.linalg.norm(cxy - pxy[i], axis=1); j = int(np.argmin(d))
    if d[j] < rad: rel.append(ph[i] - ch[j])
rel = np.array(rel)
unit = 12 * np.median(step)
print('RESULT rel heights n', len(rel), 'radius', round(float(rad), 3), 'percentiles 1,5,25,50,75,95,99:', np.round(np.percentile(rel, [1, 5, 25, 50, 75, 95, 99]), 3))
h, e = np.histogram(rel, bins=60, range=(np.percentile(rel, 0.5), np.percentile(rel, 99.5)))
for k in range(60): print('H %8.3f %5d %s' % ((e[k] + e[k + 1]) / 2, h[k], '#' * int(60 * h[k] / h.max())))

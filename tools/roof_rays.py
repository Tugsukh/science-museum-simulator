# Rooftop survey from a 360-degree pan made standing in one spot: the camera rotations from COLMAP are reliable
# even without parallax, so a pixel on the ground gives a ground position once the camera height is assumed.
# usage: blender -b --python roof_rays.py -- <model_txt_dir> list            -> frames with azimuth and pitch
#        blender -b --python roof_rays.py -- <model_txt_dir> picks.json      -> ground positions of picked pixels
import sys, json, numpy as np
src, mode = sys.argv[sys.argv.index('--') + 1:][:2]
cam = [l.split() for l in open(src + '/cameras.txt') if not l.startswith('#')][0]
fx, fy, cx, cy, k1, k2, p1, p2 = map(float, cam[4:12])
def quat_R(q):
    w, x, y, z = q
    return np.array([[1 - 2 * (y * y + z * z), 2 * (x * y - z * w), 2 * (x * z + y * w)],
                     [2 * (x * y + z * w), 1 - 2 * (x * x + z * z), 2 * (y * z - x * w)],
                     [2 * (x * z - y * w), 2 * (y * z + x * w), 1 - 2 * (x * x + y * y)]])
Rs, C = {}, {}
for l in open(src + '/images.txt'):
    f = l.split()
    if l.startswith('#') or len(f) != 10 or not f[9].lower().endswith('.jpg'): continue
    R = quat_R(list(map(float, f[1:5]))); t = np.array(list(map(float, f[5:8])))
    Rs[f[9]] = R; C[f[9]] = -R.T @ t
names = sorted(Rs)
med = np.median(np.array([C[n] for n in names]), 0)
still = [n for n in names if np.linalg.norm(C[n] - med) < 0.05]
up = np.mean([-Rs[n][1] for n in still], 0); up /= np.linalg.norm(up)
ex = np.cross(up, [0, 0, 1]); ex /= np.linalg.norm(ex); ey = np.cross(up, ex)
def azp(n):
    F = Rs[n][2]
    return float(np.degrees(np.arctan2(F @ ey, F @ ex))), float(np.degrees(np.arcsin(F @ up))), float(np.degrees(np.arcsin(Rs[n][0] @ up)))
if mode == 'list':
    print('RESULT still frames', len(still), 'of', len(names))
    for n in still: print('F %s az %7.1f pitch %6.1f roll %5.1f' % ((n,) + azp(n)))
else:
    picks = json.load(open(mode)); H = picks.get('camera_height', 1.5)
    for p in picks['points']:
        n, u, v, label = p
        x = (u - cx) / fx; y = (v - cy) / fy
        xu, yu = x, y
        for _ in range(8):      # undo lens distortion
            r2 = xu * xu + yu * yu; rad = 1 + k1 * r2 + k2 * r2 * r2
            dx = 2 * p1 * xu * yu + p2 * (r2 + 2 * xu * xu); dy = p1 * (r2 + 2 * yu * yu) + 2 * p2 * xu * yu
            xu = (x - dx) / rad; yu = (y - dy) / rad
        d = Rs[n].T @ np.array([xu, yu, 1.0]); d /= np.linalg.norm(d)
        down = -(d @ up)
        if down <= 0.005: print('P %-28s above the horizon' % label); continue
        g = d * (H / down)
        print('P %-28s east %7.2f  north %7.2f  dist %6.2f m  (angle below horizon %.2f deg, +-0.5 deg -> %.1f..%.1f m)' % (label, g @ ex, g @ ey, np.hypot(g @ ex, g @ ey), np.degrees(np.arcsin(down)), H / np.tan(np.arcsin(down) + 0.0087), H / np.tan(max(np.arcsin(down) - 0.0087, 0.001))))

import sys, numpy as np
src = sys.argv[sys.argv.index('--') + 1]
def quat_R(q):
    w, x, y, z = q
    return np.array([[1 - 2 * (y * y + z * z), 2 * (x * y - z * w), 2 * (x * z + y * w)],
                     [2 * (x * y + z * w), 1 - 2 * (x * x + z * z), 2 * (y * z - x * w)],
                     [2 * (x * z - y * w), 2 * (y * z + x * w), 1 - 2 * (x * x + y * y)]])
C, U, names = [], [], []
for l in open(src + '/images.txt'):
    f = l.split()
    if l.startswith('#') or len(f) != 10 or not f[9].lower().endswith('.jpg'): continue
    R = quat_R(list(map(float, f[1:5]))); t = np.array(list(map(float, f[5:8])))
    C.append(-R.T @ t); U.append(-R[1]); names.append(f[9])
o = np.argsort(names); C = np.array(C)[o]; U = np.array(U)[o]; names = [names[i] for i in o]
step = np.linalg.norm(np.diff(C, axis=0), axis=1)
print('RESULT n', len(C), 'steps pct 10,25,50,75,90,99', np.round(np.percentile(step, [10, 25, 50, 75, 90, 99]), 4))
up = U.mean(0); up /= np.linalg.norm(up)
ch = C @ up
print('RESULT cam height pct 1,10,50,90,99', np.round(np.percentile(ch, [1, 10, 50, 90, 99]), 3))
med = np.median(C, 0); d = np.linalg.norm(C - med, axis=1)
print('RESULT dist from median centre pct 50,90,99,max', np.round(np.percentile(d, [50, 90, 99, 100]), 3))
for i in range(0, len(C), 17): print('C', names[i], np.round(C[i], 3))

#!/usr/bin/env python3
"""bas.py <bekleme sn> [dx dy] — ekranda kehribar renkli ana düğme görünene dek bekler, ortasına (dx,dy mantıksal px kaydırarak) dokunur."""
import subprocess, sys, time, io
import numpy as np
from PIL import Image
son = time.time() + float(sys.argv[1]); dx, dy = (float(a) for a in sys.argv[2:4]) if len(sys.argv) > 3 else (0, 0)
while time.time() < son:
    if not subprocess.run(['adb', 'shell', 'pidof', 'com.istanbulsemalari.ucus'], capture_output=True).stdout.strip(): print('oyun çalışmıyor', flush=True); sys.exit(3)
    b = subprocess.run(['adb', 'exec-out', 'screencap', '-p'], capture_output=True).stdout
    try: a = np.asarray(Image.open(io.BytesIO(b)).convert('RGB')).astype(int)
    except Exception: time.sleep(3); continue
    b2 = (a.min(2) > 232) & (a.max(2) - a.min(2) < 8); q = b2.mean()                    # emülatörün "yanıt vermiyor" penceresi
    if q > 0.18:
        yy, xx = np.where(b2); x0, x1, y0, y1 = np.percentile(xx, 1), np.percentile(xx, 99), np.percentile(yy, 1), np.percentile(yy, 99)
        print('sistem penceresi kapatılıyor', flush=True); subprocess.run(['adb', 'shell', 'input', 'tap', str(int(x0 + .4 * (x1 - x0))), str(int(y0 + .80 * (y1 - y0)))]); time.sleep(4); continue
    m = (abs(a[..., 0] - 245) < 14) & (abs(a[..., 1] - 181) < 16) & (abs(a[..., 2] - 53) < 26); sat = m.sum(1); H, W = m.shape; olc = H / 720
    y = np.where(sat > 140 * olc)[0]
    if len(y) > 30 * olc:
        x = np.where(m[y[0]:y[-1] + 1].sum(0) > len(y) * 0.5)[0]
        if len(x) > 100 * olc:
            px, py = int(x.mean() + dx * olc), int((y[0] + y[-1]) / 2 + dy * olc); print('dokun', px, py, 'ekran', W, H, flush=True)
            subprocess.run(['adb', 'shell', 'input', 'tap', str(px), str(py)]); sys.exit(0)
    time.sleep(4)
print('ana düğme bulunamadı', flush=True); sys.exit(1)

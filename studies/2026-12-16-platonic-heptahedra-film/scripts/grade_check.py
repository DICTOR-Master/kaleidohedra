# The grade check (as the Penta-die film's "Grade matched to DICTO's screenshots", studies/2026-12-06-penta-die-film): mean HSV
# saturation and brightness (value) of the shape pixels (value > 0.12; the black sky and faint stars left out) of each image, so the
# graded frames can be held against the measured targets of DICTO's screenshots (saturation 0.25-0.29, brightness 0.29-0.33).
# Usage: grade_check.py IMAGE...   prints one line per image and the range over all of them. With Claude (Anthropic).
import sys, numpy as np
from PIL import Image
S, V = [], []
for f in sys.argv[1:]:
    a = np.asarray(Image.open(f).convert('RGB'), float) / 255; mx, mn = a.max(2), a.min(2)
    m = mx > 0.12; s = np.where(mx > 0, (mx - mn) / np.maximum(mx, 1e-9), 0)
    S.append(s[m].mean() if m.any() else 0.0); V.append(mx[m].mean() if m.any() else 0.0)
    print(f'{f.rsplit("/", 1)[-1]}: shape pixels {100 * m.mean():.1f}%, saturation {S[-1]:.3f}, brightness {V[-1]:.3f}')
print(f'RANGE saturation {min(S):.3f}-{max(S):.3f}, brightness {min(V):.3f}-{max(V):.3f} ({len(S)} images)')

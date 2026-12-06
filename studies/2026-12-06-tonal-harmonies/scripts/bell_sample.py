# A ~21 s bell sample for DICTO: the Penta-die's symmetry heptahedron struck alone, then alternating with the R piece, then both
# together. Timbre and reverb exactly as studies/2026-12-06-penta-die-music/scripts/score.py (bell(): the shape's own eight
# tones, the struck tone brought out, the others soft, higher ones dying sooner; reverb(): exponential noise tail 2.8 s, darker as it
# decays); pitches on the score's scale (R's lowest tone = 220 Hz). With Claude (Anthropic).
# Usage: bell_sample.py symmetry_tones.json music_tones_n24.json OUT_PREFIX
import sys, json, numpy as np
from scipy.signal import fftconvolve, butter, sosfiltfilt
from scipy.io import wavfile
SR, ANCHOR = 48000, 220.0
S = json.load(open(sys.argv[1])); T = json.load(open(sys.argv[2]))['shapes']; OUT = sys.argv[3]
lR = np.array(T['R']['lambda_true']); lS = np.array(S['symmetry']['lambda'][-1])   # finest level (Delaunay meshes are not nested; extrapolation only a cross-check)
TONE = {'R': ANCHOR * np.sqrt(lR[1:9] / lR[1]), 'Sym': ANCHOR * np.sqrt(lS[1:9] / lR[1])}
rng = np.random.default_rng(20261206)
def bell(K, k=1):                                       # score.py bell(), struck tone k of shape K, octave 1
    f = TONE[K]; fk = f[k - 1]; tau1 = float(np.clip(6.0 * (fk / 220) ** -0.5, 2.2, 9.0))
    L = int(min(4.5 * tau1, 22) * SR); t = np.arange(L) / SR; h = np.zeros(L)
    for j, fj in enumerate(f):
        if fj > 9000 or fj < 30: continue
        a = (1.0 if j == k - 1 else 0.2 * (j + 1) ** -0.6) / (1 + (fj / 3500) ** 2); tau = tau1 * (fk / fj) ** 0.8
        h += a * np.sin(2 * np.pi * fj * t) * np.exp(-t / tau)
    att = int(0.006 * SR); h[:att] *= 0.5 - 0.5 * np.cos(np.pi * np.arange(att) / att)
    h[-int(0.5 * SR):] *= np.linspace(1, 0, int(0.5 * SR)); return h / np.max(np.abs(h))
def reverb(x, rt60=2.8, wet=0.33):                      # score.py reverb()
    L = int(rt60 * 1.2 * SR); t = np.arange(L) / SR; y = np.zeros_like(x)
    for c in (0, 1):
        ir = rng.standard_normal(L) * np.exp(-6.9 * t / rt60)
        early = sosfiltfilt(butter(1, 5000, 'low', fs=SR, output='sos'), ir); late = sosfiltfilt(butter(1, 1500, 'low', fs=SR, output='sos'), ir)
        w = np.exp(-t / 0.6); z = w * early + (1 - w) * late; z[:int(0.018 * SR)] = 0; z /= np.sqrt(np.sum(z ** 2))
        y[c] = fftconvolve(x[c], z)[:x.shape[1]]
    return (1 - wet) * x + wet * y * 2.2
DUR = 21.0; N = int(DUR * SR); out = np.zeros((2, N))
PAN = {'Sym': -0.35, 'R': 0.35}
plan = [(0.5, 'Sym', 1.0), (3.0, 'Sym', 0.9), (5.5, 'Sym', 0.9),                       # the symmetry heptahedron alone
        (8.0, 'R', 0.9), (10.0, 'Sym', 0.9), (12.0, 'R', 0.9), (14.0, 'Sym', 0.9),       # alternating with R
        (16.5, 'Sym', 0.8), (16.5, 'R', 0.8)]                                            # together
for t0, K, g in plan:
    h = bell(K); i = int(t0 * SR); n = min(len(h), N - i); p = np.clip(PAN[K], -0.85, 0.85)
    gl, gr = np.cos((p + 1) * np.pi / 4), np.sin((p + 1) * np.pi / 4)
    out[0, i:i + n] += g * gl * h[:n]; out[1, i:i + n] += g * gr * h[:n]
mix = reverb(out); mix = sosfiltfilt(butter(2, [35, 11000], 'bandpass', fs=SR, output='sos'), mix, axis=1)
tt = np.arange(N) / SR; fo = tt > DUR - 2.5; mix[:, fo] *= np.cos(np.clip((tt[fo] - (DUR - 2.5)) / 2.5, 0, 1) * np.pi / 2) ** 2
mix *= 10 ** (-1 / 20) / np.max(np.abs(mix))
q = np.round(mix * 32767 + rng.triangular(-1, 0, 1, mix.shape)).clip(-32768, 32767).astype(np.int16)
wavfile.write(OUT + '.wav', SR, q.T.copy())
peak = 20 * np.log10(np.max(np.abs(q)) / 32768); clip = int(np.sum(np.abs(q.astype(int)) >= 32767)); rms = 20 * np.log10(np.sqrt(np.mean((q / 32768.) ** 2)))
print('Sym tones (Hz):', np.round(TONE['Sym'], 2).tolist()); print('R tones (Hz):', np.round(TONE['R'], 2).tolist())
print(f'{OUT}.wav: {DUR:.1f} s, 48 kHz stereo 16-bit; peak {peak:.2f} dBFS, RMS {rms:.1f} dBFS, clipped samples {clip}')
print('FINAL ok' if clip == 0 and abs(peak + 1) < 0.05 else 'FINAL FAIL')

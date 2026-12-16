"""7-V own type 5 (0,1): the finitely many members (b1, b2) left by the resultant chain (incl_sown5_res.py saves h_01_ab.txt).
Res_{b2}(h_a, h_b) in Singular, factored over Q: a polynomial in b1 alone; its real roots in the family's range are the only candidate
b1. With Claude (Anthropic). Usage: incl_sown5_pts.py h_file_1 h_file_2"""
import sys, os, glob, subprocess, time
SING = glob.glob(os.path.join(sys.prefix, 'lib/python3*/site-packages/sage_wheels/bin/Singular'))[0]
h1, h2 = (open(f).read().replace('**', '^') for f in sys.argv[1:3])
script = ('ring R = 0, (b1, b2), dp;\npoly h1 = ' + h1 + ';\npoly h2 = ' + h2 + ';\n'
          'poly g = gcd(h1, h2); print("GCD"); g;\npoly e = resultant(h1, h2, b2); print("DEG"); deg(e);\n'
          'list f = factorize(e); int i; print("FACTORS");\nfor (i = 1; i <= size(f[1]); i++) { print(string(deg(f[1][i])) + " ^" + string(f[2][i]) + " : " + string(f[1][i])[1,300]); }\nquit;\n')
t0 = time.time()
out = subprocess.run([SING, '-q', '--no-tty'], input=script, capture_output=True, text=True).stdout
print(out[:20000]); print(f'({time.time()-t0:.0f} s)'); print('run complete (read by hand)')

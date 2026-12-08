# DICTO · dictospheres.com — the #8 card of the partial Vacuus (shots of partial_vacuus_scenes.py), house style of ekp_compose_v4.py.
# With Claude (Anthropic).
import os
src = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'ekp_compose_v4.py')).read()
exec(src[:src.index("a = card(")].replace("s = lambda i: os.path.join(R, 'ekp4', f'p{i}.png')", "s = lambda i: os.path.join(R, 'pv', f'p{i}.png')"))
ok = card('ekp-partial-vacuus.png', 'From the dodecahedron to its Vacuus',
          "each face dug in as a pit, tip on the face's axis at a fraction t of its distance from the centre: Vacuus-Solid (dodecahedron, t) · exact depths",
          [0, 1, 2, 3, 4], ['t = 1', 't = √5/3', 't = 5 − 2√5 (tips: the icosahedron)', 't = (10 − 3√5)/11', 't = 0'],
          ['the dodecahedron', 'walls on the deltoidal hexecontahedron', 'the excavated dodecahedron', 'walls on the triakis icosahedron', 'the Vacuus: fins to every edge'],
          [(VIO, 'dodecahedron, its pits and fins')], 420 * K)
print('FINAL ok' if ok else 'FINAL FAIL')

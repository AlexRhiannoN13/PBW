"""Genera fuentes/Simbolos.ttf: los signos que no trae Fredoka y que en la web no aporta el sistema.
Dibujos propios. Necesita fonttools."""
import math, pathlib
from fontTools.fontBuilder import FontBuilder
from fontTools.pens.ttGlyphPen import TTGlyphPen
def area(p): return sum(a[0]*b[1]-b[0]*a[1] for a, b in zip(p, p[1:]+p[:1]))
def shape(*polys):
    pen = TTGlyphPen(None)
    for p in polys:
        p = [(round(x), round(y)) for x, y in p]
        if area(p) > 0: p.reverse()
        pen.moveTo(p[0]); [pen.lineTo(q) for q in p[1:]]; pen.closePath()
    return pen.glyph()
def star(n, r, inner, turn=math.pi/2, c=(400, 340)):
    return [(c[0]+(r if i % 2 == 0 else inner)*math.cos(turn+math.pi*i/n), c[1]+(r if i % 2 == 0 else inner)*math.sin(turn+math.pi*i/n)) for i in range(2*n)]
def disc(r, c=(400, 340), n=40): return [(c[0]+r*math.cos(math.tau*i/n), c[1]+r*math.sin(math.tau*i/n)) for i in range(n)]
heart = []
for i in range(60):
    t = math.tau*i/60
    heart.append((400+20*16*math.sin(t)**3, 370+20*(13*math.cos(t)-5*math.cos(2*t)-2*math.cos(3*t)-math.cos(4*t))))
rays = [[(400+a*math.cos(t+d), 340+a*math.sin(t+d)) for a, d in [(230, -.13), (340, -.09), (340, .09), (230, .13)]] for t in [math.tau*i/8 for i in range(8)]]
art = {'♥': [heart], '★': [star(5, 360, 160)], '✦': [star(4, 350, 105)], '●': [disc(250)], '☀': [disc(180)]+rays,
       '▸': [[(230, 100), (600, 340), (230, 580)]], '→': [[(80, 290), (470, 290), (470, 130), (740, 340), (470, 550), (470, 390), (80, 390)]],
       '✓': [[(90, 330), (170, 420), (330, 260), (640, 600), (720, 520), (330, 100)]]}
order = ['.notdef']+['u%04X' % ord(k) for k in art]
fb = FontBuilder(1000, isTTF=True)
fb.setupGlyphOrder(order)
fb.setupCharacterMap({ord(k): 'u%04X' % ord(k) for k in art})
fb.setupGlyf({'.notdef': shape(), **{'u%04X' % ord(k): shape(*v) for k, v in art.items()}})
fb.setupHorizontalMetrics({k: (800, 0) for k in order})
fb.setupHorizontalHeader(ascent=800, descent=-200)
fb.setupNameTable({'familyName': 'PBW Simbolos', 'styleName': 'Regular'})
fb.setupOS2(sTypoAscender=800, usWinAscent=800, usWinDescent=200)
fb.setupPost()
fb.save(pathlib.Path(__file__).resolve().parents[1]/'fuentes/Simbolos.ttf')

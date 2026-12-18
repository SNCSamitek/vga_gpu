import math, time, serial
from triangle import Triangle

CX, CY = 320, 240          # screen centre
D, F = 4.0, 220            # camera distance and zoom
LIGHT = (-0.4, -0.6, -0.7) # direction towards the light
DARK_GREEN, LIGHT_GREEN = 5, 9

VERTS = [(-1,-1,-1),(1,-1,-1),(1,1,-1),(-1,1,-1),
         (-1,-1, 1),(1,-1, 1),(1,1, 1),(-1,1, 1)]
FACES = [(0,1,2,3),(4,5,6,7),(0,3,7,4),(1,2,6,5),(0,1,5,4),(3,2,6,7)]

def initCommand(case='none'):
    match case.lower():
        case 'draw': return b'\xDD'
        case 'clear': return b'\xCC'
        case _: return b'\x00'

def wait(s):                         # precise short wait (time.sleep is ~15 ms on Windows)
    end = time.perf_counter() + s
    while time.perf_counter() < end: pass

def clamp(v, hi): return max(0, min(hi, int(round(v))))

def send(pts, colour):
    xs, ys = pts[0::2], pts[1::2]
    area = (max(xs)-min(xs)+1) * (max(ys)-min(ys)+1)
    ser.write(initCommand('draw'))
    ser.write(Triangle(*pts, colour).get_bytes())
    ser.flush()
    wait(area * 10e-9 * 1.3 + 0.0005)   # let the rasterizer finish its sweep

def rotate(p, a, b):
    x, y, z = p
    x, z = x*math.cos(a) + z*math.sin(a), -x*math.sin(a) + z*math.cos(a)   # spin around Y
    y, z = y*math.cos(b) - z*math.sin(b),  y*math.sin(b) + z*math.cos(b)   # tilt around X
    return (x, y, z)

def project(p):
    s = F / (p[2] + D)
    return (clamp(CX + p[0]*s, 639), clamp(CY + p[1]*s, 479))

def sub(u, v):   return (u[0]-v[0], u[1]-v[1], u[2]-v[2])
def dot(u, v):   return u[0]*v[0] + u[1]*v[1] + u[2]*v[2]
def cross(u, v): return (u[1]*v[2]-u[2]*v[1], u[2]*v[0]-u[0]*v[2], u[0]*v[1]-u[1]*v[0])

L, R, T, B = 140, 500, 60, 420        # box that always contains the cube
a = b = 0.0
ser = serial.Serial('COM6', 115200)
try:
    while True:
        # erase the old cube: two black triangles over its box
        #send((L,T, R,T, L,B), 0)
        #send((R,T, L,B, R,B), 0)

        rv = [rotate(v, a, b) for v in VERTS]
        for f in FACES:
            p = [rv[i] for i in f]
            c = tuple(sum(q[k] for q in p) / 4 for k in range(3))   # face centre
            n = cross(sub(p[1], p[0]), sub(p[2], p[0]))
            if dot(n, c) < 0: n = (-n[0], -n[1], -n[2])             # make it point outward
            if dot(n, sub((0, 0, -D), c)) <= 0: continue            # facing away: skip
            length = math.sqrt(dot(n, n))
            light = max(0, dot(n, LIGHT) / length)
            colour = LIGHT_GREEN if light > 0.5 else DARK_GREEN
            s = [project(q) for q in p]
            send((*s[0], *s[1], *s[2]), colour)
            send((*s[0], *s[2], *s[3]), colour)
        a += 0.07
        b += 0.04
except KeyboardInterrupt:
    pass
finally:
    ser.close()
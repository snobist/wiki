#!/usr/bin/env python3
"""Build frontend/src/app/favicon.ico (16/32/48 px, PNG-in-ICO) from the shapes of icon.svg. No dependencies.
Usage: stillcasting-favicon.py OUT.ico   — re-run and edit the constants below if icon.svg changes."""
import struct, sys, zlib, math
C0, C1 = (0xff, 0x9d, 0x68), (0xe8, 0x64, 0x2a)          # gradient stops of icon.svg
PTS = [(10, 32), (21, 32), (28, 14), (37, 50), (44, 32), (54, 32)]  # the pulse line, stroke 5, round caps
RX, HALF, SS = 15.0, 2.5, 5

def seg_dist(px, py, a, b):
    ax, ay = a; bx, by = b; dx, dy = bx - ax, by - ay
    t = max(0.0, min(1.0, ((px - ax) * dx + (py - ay) * dy) / (dx * dx + dy * dy)))
    return math.hypot(px - ax - t * dx, py - ay - t * dy)

def sample(x, y):
    cx, cy = min(max(x, RX), 64 - RX), min(max(y, RX), 64 - RX)
    if math.hypot(x - cx, y - cy) > RX: return None
    if min(seg_dist(x, y, PTS[i], PTS[i + 1]) for i in range(len(PTS) - 1)) <= HALF: return (255, 255, 255)
    t = (x + y) / 128.0
    return tuple(C0[i] + (C1[i] - C0[i]) * t for i in range(3))

def png(n):
    rows = b''
    for j in range(n):
        rows += b'\0'
        for i in range(n):
            r = g = b = a = 0.0
            for sj in range(SS):
                for si in range(SS):
                    c = sample((i + (si + .5) / SS) * 64 / n, (j + (sj + .5) / SS) * 64 / n)
                    if c: r += c[0]; g += c[1]; b += c[2]; a += 1
            rows += bytes([round(r / a), round(g / a), round(b / a), round(255 * a / SS / SS)]) if a else b'\0\0\0\0'
    def chunk(t, d): return struct.pack('>I', len(d)) + t + d + struct.pack('>I', zlib.crc32(t + d))
    return b'\x89PNG\r\n\x1a\n' + chunk(b'IHDR', struct.pack('>IIBBBBB', n, n, 8, 6, 0, 0, 0)) + chunk(b'IDAT', zlib.compress(rows, 9)) + chunk(b'IEND', b'')

sizes = [16, 32, 48]; imgs = [png(n) for n in sizes]
out = struct.pack('<HHH', 0, 1, len(sizes)); off = 6 + 16 * len(sizes)
for n, d in zip(sizes, imgs):
    out += struct.pack('<BBBBHHII', n, n, 0, 0, 1, 32, len(d), off); off += len(d)
open(sys.argv[1], 'wb').write(out + b''.join(imgs))

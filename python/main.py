import serial
import time
import math
from triangle import Triangle

def clearScreen():
    ser.write(b'\xDD')
    triangle = Triangle(0,0,   639,0,   0,479,   0)
    ser.write(triangle.get_bytes())

    ser.flush()
    time.sleep(0.02)

    ser.write(b'\xDD')
    triangle = Triangle(639,0, 0,479,   639,479, 0)
    ser.write(triangle.get_bytes())

def send_triangle(tri):
    ser.write(b'\xDD')
    ser.write(tri.get_bytes())
    ser.flush()

def rotated_triangle(angle, cx=320, cy=240, r=200, colour=15):   # r was 200
    pts = []
    for k in range(3):
        a = angle + k * 2 * math.pi / 3
        pts += [int(round(cx + r * math.cos(a))), int(round(cy + r * math.sin(a)))]
    return Triangle(*pts, colour)

ser = serial.Serial('COM6', 115200)

try:
    angle = 0.0
    prev_angle = None
    while ser.is_open:
        if prev_angle is not None:
            send_triangle(rotated_triangle(prev_angle, colour=0))   # erase old
        send_triangle(rotated_triangle(angle, colour=15))           # draw new
        prev_angle = angle
        angle = (angle + math.radians(3)) % (2 * math.pi)
        time.sleep(1/60)   # pace the animation to ~60 fps
finally:
    ser.close()
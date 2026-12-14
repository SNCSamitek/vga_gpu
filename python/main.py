import serial
import random
from triangle import Triangle
import numpy as np

NUM_OF_TRIANGLES = 15
random.seed(42)

def initCommand(case='none'):
    match case.lower():
        case 'draw': return b'\xDD'
        case 'clear': return b'\xCC'
        case _: return b'\x00'

triangles = []

for _ in range(NUM_OF_TRIANGLES):
    triangle = Triangle(random.randint(0,1023), random.randint(0,1023),
                        random.randint(0,1023), random.randint(0,1023),
                        random.randint(0,1023), random.randint(0,1023),
                        random.randint(0,255))
    triangles.append(triangle)
    print(triangle)

ser = serial.Serial('COM6', 115200)

if(ser.is_open):
    ser.write(initCommand('none'))

    for triangle in triangles:
        ser.write(triangle.get_bytes())

ser.close()

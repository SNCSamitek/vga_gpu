import serial
import random
from triangle import Triangle
import numpy as np

NUM_OF_TRIANGLES = 15

def init_command(command):
    arr = np.array([command], dtype='uint8')
    return arr

triangles = []

for _ in range(NUM_OF_TRIANGLES):
    triangle = Triangle(random.randint(0,1023), random.randint(0,1023),
                        random.randint(0,1023), random.randint(0,1023),
                        random.randint(0,1023), random.randint(0,1023),
                        random.randint(0,255))
    triangles.append(triangle)
    print(triangle)

ser = serial.Serial('COM3', 115200)

if(ser.is_open):
    com_pack = init_command(1)
    ser.write(com_pack.tobytes())

    for triangle in triangles:
        ser.write(triangle.get_bytes())

ser.close()

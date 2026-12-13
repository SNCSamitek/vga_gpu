import struct
import numpy as np

def lower(ax):
    arr = struct.pack('<h', ax)
    return arr[0]

def higher(ax):
    arr = struct.pack('<h', ax)
    return arr[1]

class Triangle():
    def __init__(self, ax, ay, bx, by, cx, cy, colour):
        self.point_one = np.array([lower(ax), higher(ax), lower(ay), higher(ay)], dtype='uint8')
        self.point_two = np.array([lower(bx), higher(bx), lower(by), higher(by)], dtype='uint8')
        self.point_three = np.array([lower(cx), higher(cx), lower(cy), higher(cy)], dtype='uint8')
        self.tri_col = np.array([colour], dtype='uint8')
        self.array = np.concatenate([self.point_one, self.point_two, self.point_three, self.tri_col], dtype='uint8')

    def get_bytes(self):
        return self.array.tobytes()

    def __str__(self):
        return f"Number of Bytes: {self.array.size}\n Bytes: {self.array}\n\n"

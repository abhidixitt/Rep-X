"""Generate the REP X rising-rep progress launcher icon using stdlib only."""
import math
import struct
import zlib
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def chunk(kind, data):
    return struct.pack("!I", len(data)) + kind + data + struct.pack("!I", zlib.crc32(kind + data) & 0xFFFFFFFF)


def png(size):
    scale = 4
    width = height = size * scale
    pixels = bytearray(bytes((8, 12, 20, 255)) * (width * height))

    def logical(x, y):
        return (x / scale) * 128 / size, (y / scale) * 128 / size

    # A broken circular progress ring, open at the upper-right, with a bright endpoint.
    for y in range(height):
        for x in range(width):
            lx, ly = logical(x, y)
            dx, dy = lx - 64, ly - 64
            radius = math.hypot(dx, dy)
            angle = math.degrees(math.atan2(dy, dx)) % 360
            if 36 <= radius <= 42 and not 300 <= angle <= 340:
                if ly < 64:
                    color = (0, 184, 255, 255)
                else:
                    color = (41, 121, 255, 255)
                offset = (y * width + x) * 4
                pixels[offset : offset + 4] = bytes(color)

    def rounded_bar(left, top, right, bottom, radius, color):
        x0, y0 = round(left * size / 128 * scale), round(top * size / 128 * scale)
        x1, y1 = round(right * size / 128 * scale), round(bottom * size / 128 * scale)
        r = radius * size / 128
        for y in range(y0, y1):
            for x in range(x0, x1):
                lx, ly = logical(x, y)
                cx = min(max(lx, left + r), right - r)
                cy = min(max(ly, top + r), bottom - r)
                if (lx - cx) ** 2 + (ly - cy) ** 2 <= r**2:
                    offset = (y * width + x) * 4
                    pixels[offset : offset + 4] = bytes(color)

    cyan = (0, 184, 255, 255)
    blue = (41, 121, 255, 255)
    rounded_bar(43, 69, 53, 87, 5, blue)
    rounded_bar(59, 56, 69, 87, 5, cyan)
    rounded_bar(75, 42, 85, 87, 5, blue)

    # Small endpoint node makes the open ring read as a completed rep cycle.
    for y in range(height):
        for x in range(width):
            lx, ly = logical(x, y)
            if (lx - 89) ** 2 + (ly - 37) ** 2 <= 5**2:
                offset = (y * width + x) * 4
                pixels[offset : offset + 4] = bytes(cyan)

    # Box-average the supersampled drawing for clean launcher edges.
    output = bytearray()
    for y in range(size):
        output.append(0)
        for x in range(size):
            sums = [0, 0, 0, 0]
            for dy in range(scale):
                for dx in range(scale):
                    offset = (((y * scale + dy) * width) + (x * scale + dx)) * 4
                    for channel in range(4):
                        sums[channel] += pixels[offset + channel]
            output.extend(bytes(round(value / (scale * scale)) for value in sums))

    header = struct.pack("!2I5B", size, size, 8, 6, 0, 0, 0)
    return b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", header) + chunk(b"IDAT", zlib.compress(bytes(output), 9)) + chunk(b"IEND", b"")


for folder, size in {
    "mipmap-mdpi": 48,
    "mipmap-hdpi": 72,
    "mipmap-xhdpi": 96,
    "mipmap-xxhdpi": 144,
    "mipmap-xxxhdpi": 192,
}.items():
    target = ROOT / "android/app/src/main/res" / folder / "ic_launcher.png"
    target.parent.mkdir(parents=True, exist_ok=True)
    target.write_bytes(png(size))

print("Generated 5 launcher sizes with the rising-rep progress mark")

#!/usr/bin/env python3
"""生成「显示 / 隐藏密码」的两个像素图标。

输出：Images/show_password.png、Images/hide_password.png

规格：
  * 画布 24x24（1x 逻辑尺寸），高度与 PixelTextField 输入框一致
    （输入框在 Scale=2 下实测 48px，即 24 逻辑像素）
  * 主体色 #4E28CC（与 keyboard.png / shutdown.png / arrow_*.png 相同），
    背景透明，不做抗锯齿（主题里用 smooth: false 放大）
  * 画法沿用 shutdown.png 的"每 1 个美术像素 = 2x2"的手感，
    所以下面是 12x12 的美术网格，输出时放大 2 倍
"""
import struct
import zlib

ART = 12          # 美术网格边长
SCALE = 2         # 放大倍数 -> 24x24
COLOR = (0x4E, 0x28, 0xCC)

# 眼睛本体（6 行 + 中间 4x2 的瞳孔），放在 12x12 美术网格的第 3..8 行
_EYE = [
    "............",
    "............",
    "............",
    "...######...",
    ".##......##.",
    "#...####...#",
    "#...####...#",
    ".##......##.",
    "...######...",
    "............",
    "............",
    "............",
]


def parse(rows):
    return [[c == "#" for c in r] for r in rows]


def add_slash(grid):
    """在眼睛上画一条左下到右上的斜杠，两侧各抠掉 1 个美术像素"""
    out = [row[:] for row in grid]
    slash = []
    for row in range(1, ART - 1):          # 斜杠在两端的行列范围内
        col = ART - 1 - row                # col + row == 11，即反对角线
        slash.append((col, row))
    # 先抠掉斜杠两侧的眼睛像素，保证斜杠看得清
    for row in range(ART):
        for col in range(ART):
            if abs((col + row) - (ART - 1)) <= 1:
                out[row][col] = False
    # 再画斜杠本体
    for col, row in slash:
        out[row][col] = True
    return out


def write_png(path, grid):
    w = h = ART * SCALE
    raw = bytearray()
    for y in range(h):
        raw.append(0)  # filter type 0
        for x in range(w):
            if grid[y // SCALE][x // SCALE]:
                raw += bytes((COLOR[0], COLOR[1], COLOR[2], 255))
            else:
                raw += b"\x00\x00\x00\x00"

    def chunk(tag, data):
        c = struct.pack(">I", len(data)) + tag + data
        return c + struct.pack(">I", zlib.crc32(tag + data) & 0xFFFFFFFF)

    png = b"\x89PNG\r\n\x1a\n"
    png += chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 6, 0, 0, 0))
    png += chunk(b"IDAT", zlib.compress(bytes(raw), 9))
    png += chunk(b"IEND", b"")
    open(path, "wb").write(png)


def preview(grid, title):
    print("\n== %s  (%dx%d)" % (title, ART * SCALE, ART * SCALE))
    for row in grid:
        line = "".join("#" if c else "." for c in row)
        print("   " + "".join(ch * SCALE for ch in line))


eye = parse(_EYE)
hidden = add_slash(eye)

preview(eye, "show_password")
preview(hidden, "hide_password")

write_png("Images/show_password.png", eye)
write_png("Images/hide_password.png", hidden)
print("\nwritten: Images/show_password.png  Images/hide_password.png")

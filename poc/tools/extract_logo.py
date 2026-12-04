import sys
from collections import deque
from PIL import Image, ImageFilter
import numpy as np

source = sys.argv[1]
target = sys.argv[2]
box = (60, 4, 340, 196)

image = Image.open(source).convert("RGB").crop(box)
pixels = np.asarray(image).astype(np.int16)
height, width, _ = pixels.shape
red, green, blue = pixels[..., 0], pixels[..., 1], pixels[..., 2]
background = (green - red >= 10) & (green - blue >= 12) & (green < 100)

visited = np.zeros((height, width), dtype=bool)
queue: deque[tuple[int, int]] = deque()
for x in range(width):
    for y in (0, height - 1):
        if background[y, x] and not visited[y, x]:
            visited[y, x] = True
            queue.append((y, x))
for y in range(height):
    for x in (0, width - 1):
        if background[y, x] and not visited[y, x]:
            visited[y, x] = True
            queue.append((y, x))
while queue:
    y, x = queue.popleft()
    for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
        ny, nx = y + dy, x + dx
        if 0 <= ny < height and 0 <= nx < width and background[ny, nx] and not visited[ny, nx]:
            visited[ny, nx] = True
            queue.append((ny, nx))

alpha = Image.fromarray(np.where(visited, 0, 255).astype(np.uint8), "L")
alpha = alpha.filter(ImageFilter.MinFilter(3)).filter(ImageFilter.GaussianBlur(0.8))
ys, xs = np.where(np.asarray(alpha) > 8)
crop = (xs.min(), ys.min(), xs.max() + 1, ys.max() + 1)
scale = 2
rgb = image.crop(crop).resize(((crop[2] - crop[0]) * scale, (crop[3] - crop[1]) * scale), Image.LANCZOS)
mask = alpha.crop(crop).resize(rgb.size, Image.LANCZOS)
rgb.putalpha(mask)
rgb.save(target)
print(rgb.size, crop)

#!/usr/bin/env python3

from __future__ import annotations

import argparse
from collections import deque
from pathlib import Path

from PIL import Image


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Remove border-connected matte/checkerboard residue from a sprite and crop to the live bounds."
    )
    parser.add_argument("input_path")
    parser.add_argument("output_path")
    parser.add_argument("--padding-ratio", type=float, default=0.025)
    parser.add_argument("--background-luma-min", type=int, default=118)
    parser.add_argument("--background-chroma-max", type=int, default=22)
    return parser.parse_args()


def is_background_candidate(pixel: tuple[int, int, int, int], luma_min: int, chroma_max: int) -> bool:
    r, g, b, a = pixel
    if a == 0:
        return True
    if g >= 96 and (g - max(r, b)) >= 48 and r <= 160 and b <= 160:
        return True
    channel_max = max(r, g, b)
    channel_min = min(r, g, b)
    luma = (r + g + b) // 3
    chroma = channel_max - channel_min
    return luma >= luma_min and chroma <= chroma_max


def flood_remove_background(image: Image.Image, luma_min: int, chroma_max: int) -> Image.Image:
    rgba = image.convert("RGBA")
    width, height = rgba.size
    pixels = rgba.load()
    visited = [[False for _ in range(height)] for _ in range(width)]
    queue: deque[tuple[int, int]] = deque()

    def enqueue(x: int, y: int) -> None:
        if visited[x][y]:
            return
        visited[x][y] = True
        if is_background_candidate(pixels[x, y], luma_min, chroma_max):
            queue.append((x, y))

    for x in range(width):
        enqueue(x, 0)
        enqueue(x, height - 1)
    for y in range(height):
        enqueue(0, y)
        enqueue(width - 1, y)

    while queue:
        x, y = queue.popleft()
        r, g, b, _a = pixels[x, y]
        pixels[x, y] = (r, g, b, 0)
        for nx, ny in ((x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)):
            if 0 <= nx < width and 0 <= ny < height and not visited[nx][ny]:
                visited[nx][ny] = True
                if is_background_candidate(pixels[nx, ny], luma_min, chroma_max):
                    queue.append((nx, ny))

    return rgba


def crop_to_live_bounds(image: Image.Image, padding_ratio: float) -> Image.Image:
    alpha = image.getchannel("A")
    bounds = alpha.getbbox()
    if bounds is None:
        return image

    width, height = image.size
    pad = max(4, round(max(width, height) * padding_ratio))
    left = max(0, bounds[0] - pad)
    top = max(0, bounds[1] - pad)
    right = min(width, bounds[2] + pad)
    bottom = min(height, bounds[3] + pad)
    return image.crop((left, top, right, bottom))


def bleed_edge_colors(image: Image.Image, max_passes: int = 24) -> Image.Image:
    rgba = image.convert("RGBA")
    width, height = rgba.size
    pixels = rgba.load()

    for _ in range(max_passes):
        changes: list[tuple[int, int, tuple[int, int, int, int]]] = []
        for x in range(width):
            for y in range(height):
                r, g, b, a = pixels[x, y]
                if a != 0:
                    continue
                neighbors = []
                for nx, ny in (
                    (x - 1, y),
                    (x + 1, y),
                    (x, y - 1),
                    (x, y + 1),
                    (x - 1, y - 1),
                    (x + 1, y - 1),
                    (x - 1, y + 1),
                    (x + 1, y + 1),
                ):
                    if 0 <= nx < width and 0 <= ny < height:
                        nr, ng, nb, na = pixels[nx, ny]
                        if na > 0:
                            neighbors.append((nr, ng, nb))
                if not neighbors:
                    continue
                count = len(neighbors)
                avg = (
                    sum(value[0] for value in neighbors) // count,
                    sum(value[1] for value in neighbors) // count,
                    sum(value[2] for value in neighbors) // count,
                    0,
                )
                if (r, g, b, a) != avg:
                    changes.append((x, y, avg))
        if not changes:
            break
        for x, y, value in changes:
            pixels[x, y] = value

    return rgba


def despill_green_edges(image: Image.Image, band_radius: int = 2) -> Image.Image:
    rgba = image.convert("RGBA")
    width, height = rgba.size
    pixels = rgba.load()
    changes: list[tuple[int, int, tuple[int, int, int, int]]] = []

    for x in range(width):
        for y in range(height):
            r, g, b, a = pixels[x, y]
            if a == 0:
                continue
            if g - max(r, b) < 10:
                continue

            touches_transparent = False
            for dx in range(-band_radius, band_radius + 1):
                for dy in range(-band_radius, band_radius + 1):
                    nx = x + dx
                    ny = y + dy
                    if 0 <= nx < width and 0 <= ny < height and pixels[nx, ny][3] == 0:
                        touches_transparent = True
                        break
                if touches_transparent:
                    break

            if not touches_transparent:
                continue

            max_rb = max(r, b)
            changes.append((x, y, (r, max_rb, b, a)))

    for x, y, value in changes:
        pixels[x, y] = value

    return rgba


def save_image(image: Image.Image, output_path: Path) -> None:
    output_path.parent.mkdir(parents=True, exist_ok=True)
    suffix = output_path.suffix.lower()
    if suffix == ".png":
        image.save(output_path, format="PNG", optimize=True)
    elif suffix == ".webp":
        image.save(output_path, format="WEBP", lossless=True, method=6)
    else:
        image.save(output_path)


def main() -> int:
    args = parse_args()
    source = Path(args.input_path)
    target = Path(args.output_path)
    image = Image.open(source).convert("RGBA")
    cleaned = flood_remove_background(
        image,
        luma_min=args.background_luma_min,
        chroma_max=args.background_chroma_max,
    )
    cropped = crop_to_live_bounds(cleaned, padding_ratio=args.padding_ratio)
    despelled = despill_green_edges(cropped)
    decontaminated = bleed_edge_colors(despelled)
    save_image(decontaminated, target)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

#!/usr/bin/env python3

from __future__ import annotations

import argparse
from pathlib import Path

from PIL import Image


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Pad an image to the next multiple for KT image.edit source compatibility."
    )
    parser.add_argument("input_path")
    parser.add_argument("output_path")
    parser.add_argument("--multiple", type=int, default=32)
    return parser.parse_args()


def round_up(value: int, multiple: int) -> int:
    return ((value + multiple - 1) // multiple) * multiple


def main() -> int:
    args = parse_args()
    source = Path(args.input_path)
    target = Path(args.output_path)
    image = Image.open(source).convert("RGBA")
    width, height = image.size
    target_width = round_up(width, args.multiple)
    target_height = round_up(height, args.multiple)
    canvas = Image.new("RGBA", (target_width, target_height), (0, 0, 0, 0))
    offset = ((target_width - width) // 2, (target_height - height) // 2)
    canvas.paste(image, offset, image)
    target.parent.mkdir(parents=True, exist_ok=True)
    canvas.save(target, format="PNG", optimize=True)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

#!/usr/bin/env python3

from __future__ import annotations

import argparse
import subprocess
import sys
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
POSTPROCESS = ROOT / "tools" / "postprocess_sprite.py"


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Run sprite postprocessing over one or more files in place."
    )
    parser.add_argument("paths", nargs="+")
    return parser.parse_args()


def main() -> int:
    args = parse_args()
    for raw_path in args.paths:
        source = Path(raw_path).resolve()
        temp = source.with_suffix(f".postprocess{source.suffix}")
        subprocess.run(
            [sys.executable, str(POSTPROCESS), str(source), str(temp)],
            check=True,
        )
        temp.replace(source)
        print(f"repaired {source}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

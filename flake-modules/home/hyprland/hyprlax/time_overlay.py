#!/usr/bin/env python3
"""Render the current time to a transparent PNG and keep it as a hyprlax overlay layer.

The image is a fixed 16:9 canvas with the time centered; hyprlax renders each
layer once per output (fit=cover), so the clock appears centered on every
monitor. Updates remove any existing overlay layer and re-add it (hyprlax 2.x
`ctl modify` cannot change a layer's image path).
"""
import argparse
import json
import os
import subprocess
import sys
from datetime import datetime

from PIL import Image, ImageDraw, ImageFont


def run(cmd):
    return subprocess.run(cmd, capture_output=True, text=True)


def parse_color(s):
    s = s.lstrip("#")
    return (int(s[0:2], 16), int(s[2:4], 16), int(s[4:6], 16))


def main():
    ap = argparse.ArgumentParser(description="hyprlax time overlay")
    ap.add_argument("--hyprlax", required=True, help="path to hyprlax binary")
    ap.add_argument("--font", required=True, help="path to a TTF/OTF font")
    ap.add_argument("--out", required=True, help="stable absolute path for the overlay PNG")
    ap.add_argument("--width", type=int, default=2560)
    ap.add_argument("--height", type=int, default=1440)
    ap.add_argument("--size", type=int, default=220, help="font size in px")
    ap.add_argument("--position", default="center",
                    choices=["center", "top-left", "top-right", "bottom-left", "bottom-right"])
    ap.add_argument("--color", default="#ffffff")
    ap.add_argument("--layer-z", type=int, default=5)
    ap.add_argument("--y-offset", type=int, default=0, help="vertical offset in px (negative moves up)")
    ap.add_argument("--dry-run", action="store_true", help="only render the PNG, no IPC")
    args = ap.parse_args()

    now = datetime.now().strftime("%H:%M")
    w, h = args.width, args.height

    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)
    font = ImageFont.truetype(args.font, args.size)
    bbox = draw.textbbox((0, 0), now, font=font)
    tw = bbox[2] - bbox[0]
    th = bbox[3] - bbox[1]
    margin = 120

    if args.position == "center":
        tx, ty = (w - tw) / 2, (h - th) / 2
    else:
        tx, ty = {
            "top-left": (margin, margin),
            "top-right": (w - tw - margin, margin),
            "bottom-left": (margin, h - th - margin),
            "bottom-right": (w - tw - margin, h - th - margin),
        }[args.position]

    tx -= bbox[0]
    ty -= bbox[1]
    ty += args.y_offset
    draw.text((tx + 4, ty + 4), now, font=font, fill=(0, 0, 0, 180))  # shadow
    draw.text((tx, ty), now, font=font, fill=parse_color(args.color) + (255,))

    os.makedirs(os.path.dirname(args.out), exist_ok=True)
    img.save(args.out)

    if args.dry_run:
        print(f"rendered {now} -> {args.out} ({w}x{h})")
        return

    lst = run([args.hyprlax, "ctl", "list", "--json", "--filter", "path~=time_overlay"])
    if lst.returncode == 0:
        try:
            layers = json.loads(lst.stdout)
            if isinstance(layers, dict):
                layers = layers.get("layers", [])
            for layer in layers:
                lid = layer.get("id") if isinstance(layer, dict) else None
                if lid is not None:
                    run([args.hyprlax, "ctl", "remove", str(lid)])
        except json.JSONDecodeError:
            pass

    add = run([args.hyprlax, "ctl", "add", args.out,
               "scale=0.3", "opacity=1.0", f"z={args.layer_z}", "fit=cover"])
    if add.returncode != 0:
        print(f"hyprlax ctl add failed: {add.stderr}", file=sys.stderr)
        sys.exit(1)
    print(f"time overlay updated: {now}")


if __name__ == "__main__":
    main()

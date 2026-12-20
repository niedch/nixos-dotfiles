#!/usr/bin/env nix-shell
#!nix-shell -i python3 -p "python3.withPackages (ps: [ ps.rembg ps.opencv4 ps.numpy ps.pillow ])"

import sys
import os
import cv2
import numpy as np
from PIL import Image
from rembg import remove

def main():
    if len(sys.argv) < 2:
        print(f"Usage: {sys.argv[0]} <input-image> [output-dir]")
        sys.exit(1)

    input_path = sys.argv[1]
    out_dir = sys.argv[2] if len(sys.argv) > 2 else "."
    os.makedirs(out_dir, exist_ok=True)

    base_name = os.path.splitext(os.path.basename(input_path))[0]
    fg_path = os.path.join(out_dir, f"{base_name}_foreground.png")
    bg_path = os.path.join(out_dir, f"{base_name}_background.png")

    print("1/3 Extracting foreground...")
    orig_pil = Image.open(input_path).convert("RGBA")
    # Force CPU provider: rembg auto-selects OpenVINO when it's available, but the
    # bria-rmbg model fails to load under OpenVINO ("the graph is not acyclic").
    fg_pil = remove(orig_pil, providers=["CPUExecutionProvider"])
    fg_pil.save(fg_path)

    print("2/3 Generating inpaint mask...")
    fg_np = np.array(fg_pil)
    alpha = fg_np[:, :, 3]
    # Threshold alpha to create a clean binary mask of the subject
    _, mask = cv2.threshold(alpha, 10, 255, cv2.THRESH_BINARY)
    # Dilate the mask slightly so edge halos don't bleed into the background
    kernel = np.ones((7, 7), np.uint8)
    mask = cv2.dilate(mask, kernel, iterations=8)

    print("3/3 Inpainting background...")
    orig_bgr = cv2.cvtColor(np.array(orig_pil.convert("RGB")), cv2.COLOR_RGB2BGR)
    bg_bgr = cv2.inpaint(orig_bgr, mask, inpaintRadius=2, flags=cv2.INPAINT_TELEA)
    cv2.imwrite(bg_path, bg_bgr)

    print(f"Done!\n -> {fg_path}\n -> {bg_path}")

if __name__ == "__main__":
    main()

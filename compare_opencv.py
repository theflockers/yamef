#!/usr/bin/python3

import argparse
import sys
import cv2
import numpy as np


def main():
    parser = argparse.ArgumentParser(
        description="Precision OpenCV replica of ImageMagick subimage-search"
    )
    parser.add_argument(
        "-metric", type=str, choices=["RMSE"], required=True
    )
    parser.add_argument("-subimage-search", action="store_true", required=True)
    parser.add_argument("-dissimilarity-threshold", type=float, default=0.5)
    parser.add_argument("image", type=str)
    parser.add_argument("template", type=str)
    parser.add_argument("output", type=str)

    args = parser.parse_args()

    # 1. Load main image and force RGB color space interpretation
    img_bgr = cv2.imread(args.image)
    if img_bgr is None:
        print(f"Error: Could not load image {args.image}")
        sys.exit(1)
    img_rgb = cv2.cvtColor(img_bgr, cv2.COLOR_BGR2RGB)

    # 2. Load template preserving the Alpha transparency layer (IMREAD_UNCHANGED)
    template_raw = cv2.imread(args.template, cv2.IMREAD_UNCHANGED)
    if template_raw is None:
        print(f"Error: Could not load template {args.template}")
        sys.exit(1)

    # 3. Separate Alpha Mask to eliminate offset drag caused by transparency
    if template_raw.shape[2] == 4:
        # Template has an alpha channel
        template_rgb = cv2.cvtColor(template_raw, cv2.COLOR_BGRA2RGB)
        mask = template_raw[:, :, 3]  # Extract 4th channel (Alpha)
    else:
        # Template is standard 3-channel
        template_rgb = cv2.cvtColor(template_raw, cv2.COLOR_BGR2RGB)
        mask = None

    # Size verification
    if (
        template_rgb.shape[0] > img_rgb.shape[0]
        or template_rgb.shape[1] > img_rgb.shape[1]
    ):
        print("Error: Template is larger than source frame.")
        sys.exit(1)

    # 4. Perform Masked/Normalized Template Matching
    # SQDIFF_NORMED maps 0.0 as a flawless pixel-perfect match (Identical to 0 RMSE)
    if mask is not None:
        # If transparency exists, pass the alpha mask so OpenCV ignores transparent regions
        result = cv2.matchTemplate(
            img_rgb, template_rgb, cv2.TM_SQDIFF_NORMED, mask=mask
        )
    else:
        result = cv2.matchTemplate(img_rgb, template_rgb, cv2.TM_SQDIFF_NORMED)

    min_val, max_val, min_loc, max_loc = cv2.minMaxLoc(result)

    # Map variables based on SQDIFF metrics (Minimum value = exact spatial match)
    rmse_score = np.sqrt(min_val)
    best_match_location = min_loc

    # 5. Handle Output visualization map
    if args.output.lower() != "null:":
        h, w, _ = template_rgb.shape
        top_left = best_match_location
        bottom_right = (top_left[0] + w, top_left[1] + h)

        # Draw box onto the original BGR frame array to verify layout
        cv2.rectangle(img_bgr, top_left, bottom_right, (0, 0, 255), 2)
        cv2.imwrite(args.output, img_bgr)

    # Output details formatted exactly like ImageMagick stdout
    print(
        f"{rmse_score:.6f} ({rmse_score}) @ {best_match_location[0]},{best_match_location[1]}"
    )

    if rmse_score <= args.dissimilarity_threshold:
        sys.exit(0)
    else:
        sys.exit(1)


if __name__ == "__main__":
    main()

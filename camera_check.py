#!/usr/bin/env python3
"""Check that a camera can open and decode consecutive frames."""

from __future__ import annotations

import argparse
import time

import cv2


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--camera", required=True)
    parser.add_argument("--width", type=int, required=True)
    parser.add_argument("--height", type=int, required=True)
    parser.add_argument("--fps", type=int, required=True)
    parser.add_argument("--pixel-format", choices=("MJPG", "YUYV"), required=True)
    parser.add_argument("--frames", type=int, default=10)
    parser.add_argument("--timeout", type=float, default=8.0)
    args = parser.parse_args()

    capture = cv2.VideoCapture(args.camera, cv2.CAP_V4L2)
    capture.set(cv2.CAP_PROP_FOURCC, cv2.VideoWriter_fourcc(*args.pixel_format))
    capture.set(cv2.CAP_PROP_FRAME_WIDTH, args.width)
    capture.set(cv2.CAP_PROP_FRAME_HEIGHT, args.height)
    capture.set(cv2.CAP_PROP_FPS, args.fps)
    capture.set(cv2.CAP_PROP_BUFFERSIZE, 1)
    if not capture.isOpened():
        print("Camera check failed: unable to open {}".format(args.camera))
        return 1

    valid_frames = 0
    deadline = time.monotonic() + args.timeout
    try:
        while valid_frames < args.frames and time.monotonic() < deadline:
            ok, frame = capture.read()
            if ok and frame is not None and frame.size > 0:
                valid_frames += 1
    finally:
        capture.release()

    if valid_frames < args.frames:
        print(
            "Camera check failed: decoded {}/{} frames from {}".format(
                valid_frames, args.frames, args.camera
            )
        )
        return 1

    print(
        "Camera OK: {} frames, {}x{} {}, target {} FPS".format(
            valid_frames, args.width, args.height, args.pixel_format, args.fps
        )
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

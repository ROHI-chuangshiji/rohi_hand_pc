#!/usr/bin/env bash

ORCA_SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
ORCA_ENV_FILE="${ORCA_ENV_FILE:-$ORCA_SCRIPT_DIR/orca-hand.env}"
if [[ -f "$ORCA_ENV_FILE" ]]; then
    # shellcheck disable=SC1090
    source "$ORCA_ENV_FILE"
fi

ORCA_ROOT="${ORCA_ROOT:-$ORCA_SCRIPT_DIR}"
ORCA_PYTHON="${ORCA_PYTHON:-$ORCA_ROOT/venv/bin/python}"

ORCA_CONFIG="${ORCA_CONFIG:-$ORCA_ROOT/orca_core/models/v1/orcahand-left/config.yaml}"
ORCA_MODEL="${ORCA_MODEL:-$ORCA_ROOT/hand_landmarker.task}"
ORCA_CAMERA="${ORCA_CAMERA:-/dev/video0}"
ORCA_CAMERA_WIDTH="${ORCA_CAMERA_WIDTH:-320}"
ORCA_CAMERA_HEIGHT="${ORCA_CAMERA_HEIGHT:-240}"
ORCA_CAMERA_FPS="${ORCA_CAMERA_FPS:-30}"
ORCA_CAMERA_PIXEL_FORMAT="${ORCA_CAMERA_PIXEL_FORMAT:-MJPG}"
ORCA_CAMERA_TEST_TIMEOUT="${ORCA_CAMERA_TEST_TIMEOUT:-10}"
ORCA_CAMERA_TEST_FRAMES="${ORCA_CAMERA_TEST_FRAMES:-10}"
ORCA_VISION_CALIBRATION="${ORCA_VISION_CALIBRATION:-$ORCA_ROOT/vision_calibration.yaml}"
ORCA_DIAGNOSTIC_LOG="${ORCA_DIAGNOSTIC_LOG:-$ORCA_ROOT/vision_diagnostics.jsonl}"
ORCA_THUMB_CLOSED_POSE="${ORCA_THUMB_CLOSED_POSE:-$ORCA_ROOT/thumb_closed_pose.yaml}"
if [[ -z "${ORCA_DISPLAY_HOST:-}" ]]; then
    ORCA_DISPLAY_HOST="$(hostname -I 2>/dev/null | awk '{print $1}')"
fi
ORCA_DISPLAY_HOST="${ORCA_DISPLAY_HOST:-localhost}"
ORCA_RUN_DIR="${ORCA_RUN_DIR:-$ORCA_ROOT/run}"

export ORCA_ROOT ORCA_PYTHON ORCA_CONFIG ORCA_MODEL ORCA_CAMERA
export ORCA_CAMERA_WIDTH ORCA_CAMERA_HEIGHT ORCA_CAMERA_FPS
export ORCA_CAMERA_PIXEL_FORMAT ORCA_CAMERA_TEST_TIMEOUT ORCA_CAMERA_TEST_FRAMES
export ORCA_VISION_CALIBRATION ORCA_DIAGNOSTIC_LOG ORCA_THUMB_CLOSED_POSE
export ORCA_DISPLAY_HOST ORCA_RUN_DIR

orca_camera_capture_test() {
    local pixel_format="$1"
    timeout "$ORCA_CAMERA_TEST_TIMEOUT" "$ORCA_PYTHON" "$ORCA_ROOT/camera_check.py" \
        --camera "$ORCA_CAMERA" \
        --width "$ORCA_CAMERA_WIDTH" \
        --height "$ORCA_CAMERA_HEIGHT" \
        --fps "$ORCA_CAMERA_FPS" \
        --pixel-format "$pixel_format" \
        --frames "$ORCA_CAMERA_TEST_FRAMES" >/dev/null 2>&1
}

orca_camera_preflight() {
    command -v v4l2-ctl >/dev/null 2>&1 || {
        echo "Camera check failed: v4l2-ctl is not installed." >&2
        return 1
    }
    [[ -e "$ORCA_CAMERA" ]] || {
        echo "Camera check failed: device not found: $ORCA_CAMERA" >&2
        echo "Set ORCA_CAMERA in $ORCA_ENV_FILE to the capture device." >&2
        return 1
    }
    if orca_camera_capture_test "$ORCA_CAMERA_PIXEL_FORMAT"; then
        return 0
    fi
    sleep 0.2
    if [[ "$ORCA_CAMERA_PIXEL_FORMAT" != "MJPG" ]] && orca_camera_capture_test MJPG; then
        echo "Camera warning: $ORCA_CAMERA_PIXEL_FORMAT failed; using MJPG." >&2
        ORCA_CAMERA_PIXEL_FORMAT=MJPG
        return 0
    fi
    echo "Camera check failed: no video frames from $ORCA_CAMERA." >&2
    echo "Check VirtualBox USB 3.x/xHCI passthrough and camera ownership." >&2
    return 1
}

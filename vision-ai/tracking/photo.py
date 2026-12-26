"""One photo -> the points of the face, as one line of JSON on stdout. Offline; nothing is written or sent."""
import json
from pathlib import Path

import cv2
import mediapipe as mp
import numpy as np
from mediapipe.tasks.python import BaseOptions, vision

MODEL = Path(__file__).resolve().parent.parent / "models" / "face_landmarker.task"
# seen from the front: "l" is the left side of the picture
POINTS = {
    "eye_lo": 33, "eye_li": 133, "eye_ri": 362, "eye_ro": 263, "lid_lt": 159, "lid_lb": 145, "lid_rt": 386, "lid_rb": 374,
    "brow_l": 105, "brow_r": 334, "nose_l": 129, "nose_r": 358, "nose_b": 2, "nose_t": 1, "mouth_l": 61, "mouth_r": 291,
    "lip_t": 0, "lip_b": 17, "lip_ti": 13, "lip_bi": 14, "chin": 152, "top": 10, "side_l": 234, "side_r": 454,
    "low_l": 58, "low_r": 288, "jaw_l": 150, "jaw_r": 379, "cheek_l": 205, "cheek_r": 425,
}


def points(path):
    raw = np.frombuffer(Path(path).read_bytes(), np.uint8)
    bgr = cv2.imdecode(raw, cv2.IMREAD_COLOR)  # turns the picture the way the camera noted it
    if bgr is None:
        return {"ok": False, "why": "file"}
    h, w = bgr.shape[:2]
    opt = vision.FaceLandmarkerOptions(base_options=BaseOptions(model_asset_buffer=MODEL.read_bytes()),
                                       running_mode=vision.RunningMode.IMAGE, num_faces=2)
    with vision.FaceLandmarker.create_from_options(opt) as f:
        r = f.detect(mp.Image(image_format=mp.ImageFormat.SRGB, data=cv2.cvtColor(bgr, cv2.COLOR_BGR2RGB)))
    if not r.face_landmarks:
        return {"ok": False, "why": "none"}
    face = max(r.face_landmarks, key=lambda p: abs(p[454].x - p[234].x))
    return {"ok": True, "w": w, "h": h, "faces": len(r.face_landmarks),
            "p": {k: [round(face[i].x * w, 2), round(face[i].y * h, 2)] for k, i in POINTS.items()}}


def main(path):
    try:
        out = points(path)
    except Exception as e:  # the game then looks at the picture by itself
        out = {"ok": False, "why": type(e).__name__}
    print("FACE " + json.dumps(out), flush=True)

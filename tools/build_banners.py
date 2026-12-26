"""Cloth banners that hang across the roads: four for each language, drawn by the browser so that every script is joined correctly. Own words, no brand, no party.
usage: python build_banners.py <out jpg>     (Chromium and Pillow)"""
import subprocess, sys, tempfile
from pathlib import Path
F = Path(__file__).resolve().parents[1] / "game/assets/fonts"
ROWS = [("AnekTamil", ["பொங்கல் நல்வாழ்த்துகள்", "ஆடித் தள்ளுபடி 50%", "திருவிழாவிற்கு வருக", "புதிய கடை திறப்பு விழா"]), ("AnekMalayalam", ["ഓണാശംസകൾ", "വൻ വിലക്കുറവ് 50%", "ഉത്സവത്തിന് സ്വാഗതം", "പുതിയ കട ഉദ്ഘാടനം"]), ("AnekKannada", ["ದಸರಾ ಶುಭಾಶಯಗಳು", "ಭಾರಿ ರಿಯಾಯಿತಿ 50%", "ಜಾತ್ರೆಗೆ ಸ್ವಾಗತ", "ಹೊಸ ಅಂಗಡಿ ಉದ್ಘಾಟನೆ"]), ("AnekTelugu", ["సంక్రాంతి శుభాకాంక్షలు", "భారీ తగ్గింపు 50%", "జాతరకు స్వాగతం", "కొత్త దుకాణం ప్రారంభం"]), ("AnekDevanagari", ["दीपावली की शुभकामनाएँ", "भारी छूट 50%", "मेले में आपका स्वागत है", "नई दुकान का उद्घाटन"])]
INK = [("#f3c21a", "#a30d12"), ("#c4151b", "#fff3cf"), ("#f07d12", "#3b0b0b"), ("#fbf6e6", "#0d5a2a")]
css = "".join(f"@font-face{{font-family:{f};src:url(data:font/ttf;base64,{__import__('base64').b64encode((F / (f + '.ttf')).read_bytes()).decode()})}}" for f, _ in ROWS)
html = f"<style>{css}*{{margin:0;box-sizing:border-box}}body{{width:2048px;display:flex;flex-wrap:wrap}}div{{width:1024px;height:128px;display:flex;align-items:center;justify-content:center;font-weight:800;white-space:nowrap;border-top:9px solid;border-bottom:9px solid}}</style>" + "".join(f"<div style='font-family:{f};background:{INK[i][0]};color:{INK[i][1]};font-size:{min(62 if f == "AnekTamil" else 68, 1500 // len(t))}px'>❀&nbsp;{t}&nbsp;❀</div>" for f, L in ROWS for i, t in enumerate(L))
d = Path(tempfile.mkdtemp()); (d / "b.html").write_text("<meta charset=utf-8>" + html)
subprocess.run(["/opt/pw-browsers/chromium", "--headless", "--no-sandbox", "--hide-scrollbars", "--window-size=2048,1280", "--virtual-time-budget=2000", f"--screenshot={d / 'b.png'}", (d / "b.html").as_uri()], check=True, capture_output=True)
from PIL import Image; Image.open(d / "b.png").convert("RGB").save(sys.argv[1], quality=88)

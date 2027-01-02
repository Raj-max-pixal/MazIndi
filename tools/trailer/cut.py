"""Cuts the trailer: shots filmed by game/tests/reel.gd (24 pictures a second), a Tamil voice, captions in English, our own songs and the sounds of the game.
python cut.py <folder with the shots> <folder with the voice .wav> out.mp4 [shot shot ...]"""
import sys, os, glob, subprocess, wave
from PIL import Image, ImageDraw, ImageFont, ImageFilter
here = os.path.dirname(os.path.abspath(__file__)); A = here + '/../../game/assets/'; shots, vo, out = sys.argv[1:4]; W, H, F = 1920, 1080, 24; FADE = 0.4
ORDER = sys.argv[4:] or ['city', 'crowd', 'faces', 'ways', 'fleet', 'five', 'drive', 'hall', 'pooram', 'dal', 'manali', 'searoad', 'stadium', 'wet', 'fair']
AIR = {'faces': ('crowd', .3), 'ways': ('crowd', .35), 'fleet': ('wind', .3), 'five': ('eng_eight_r', .45), 'city': ('wind', .25), 'crowd': ('crowd', .35), 'drive': ('eng_eight_r', .40), 'pooram': ('../audio/melam', .75), 'dal': ('waves', .45), 'manali': ('wind', .6), 'searoad': ('waves', .8), 'stadium': ('cheer', .9), 'wet': ('rain', .8), 'fair': ('crowd', .7)}
L = {}
for l in open(here + '/lines.txt', encoding='utf8'):
    if l.count('|') == 2: k, t, e = l.strip().split('|'); L[k] = (t, e)
tmp = out + '.parts'; os.makedirs(tmp, exist_ok=True)
def font(n, s, w=None):
    f = ImageFont.truetype(A + 'fonts/' + n, s)
    if w:
        try: f.set_variation_by_axes([w, 100][:len(f.get_variation_axes())] if f.get_variation_axes()[0]['name'] in (b'Weight', 'Weight') else [100, w])
        except Exception: pass
    return f
def caption(k):
    im = Image.new('RGBA', (W, H), (0, 0, 0, 0)); t, e = L[k]; sh = Image.new('RGBA', (W, H), (0, 0, 0, 0))
    for pas in (sh, im):
        d = ImageDraw.Draw(pas); c = (0, 0, 0, 210) if pas is sh else None
        z = 54      # a long line gets smaller letters, so that it stays in the picture
        while d.textlength(t, font=font('AnekTamil.ttf', z, 700)) > (900 if k == 'ways' else W - 230): z -= 1
        d.text((110, H - 196 + (54 - z)), t, font=font('AnekTamil.ttf', z, 700), fill=c or (255, 255, 255, 255)); d.text((112, H - 122), e, font=font('AnekTamil.ttf', 34, 500), fill=c or (255, 214, 120, 255)); d.rectangle((84, H - 186, 90, H - 84), fill=c or (255, 190, 60, 255))
    im = Image.alpha_composite(sh.filter(ImageFilter.GaussianBlur(9)), im); im.save(f'{tmp}/c_{k}.png')
def card(name, big, small, tamil):
    im = Image.new('RGB', (W, H), (7, 8, 14)); g = Image.new('RGB', (W, H), (7, 8, 14)); d = ImageDraw.Draw(g); d.ellipse((W/2-760, H/2-420, W/2+760, H/2+380), fill=(58, 30, 12)); im = g.filter(ImageFilter.GaussianBlur(170))
    if big: lg = Image.open(here + '/../../assets 2/logo/mazindi_1280.png').convert('RGBA'); k = 700 / lg.height; lg = lg.resize((int(lg.width * k), 700), Image.LANCZOS); im.paste(lg, ((W - lg.width) // 2, 60), lg)
    d = ImageDraw.Draw(im); y = 800 if big else 450
    for s, f, c in ((tamil, font('AnekTamil.ttf', 54 if big else 84, 700), (255, 255, 255)), (small, font('AnekTamil.ttf', 38 if big else 46, 500), (255, 206, 110))): w = d.textlength(s, font=f); d.text(((W - w) / 2, y), s, font=f, fill=c); y += 92 if big else 124
    im.save(f'{tmp}/{name}.png')
def dur(p): return float(subprocess.check_output(['ffprobe', '-v', 'error', '-show_entries', 'format=duration', '-of', 'csv=p=0', p]))
card('open', False, L['00'][1], L['00'][0]); card('last', True, L['end'][1], L['end'][0])
def long(k):      # a shot lasts as long as its line; then it runs in slow motion, never slower than two thirds
    n = len(glob.glob(f'{shots}/{k}/*.jpg')); v = f'{vo}/{k}.wav'; return min(max(n / F, (dur(v) + 1.25) if os.path.exists(v) else 0), n / 15.0)
parts = [('open', 3.6)] + [(k, long(k)) for k in ORDER if glob.glob(f'{shots}/{k}/*.jpg')] + [('last', 6.2)]
inp = []; fl = []; n = 0; starts = []; t = 0.0
for k, d in parts:
    if k in ('open', 'last'): inp += ['-loop', '1', '-framerate', str(F), '-t', str(d), '-i', f'{tmp}/{k}.png']; fl.append(f'[{n}:v]format=yuv420p,setsar=1,fade=t=in:d=0.6[v{len(starts)}]'); n += 1
    else:
        caption(k); inp += ['-framerate', f'{len(glob.glob(shots + "/" + k + "/*.jpg")) / d:.4f}', '-i', f'{shots}/{k}/%04d.jpg', '-loop', '1', '-framerate', str(F), '-t', str(d), '-i', f'{tmp}/c_{k}.png']
        fl.append(f'[{n}:v]framerate=fps={F},scale={W}:{H}:flags=lanczos,unsharp=5:5:0.35,eq=contrast=1.04:saturation=1.08,vignette=PI/7[b{n}];[{n+1}:v]format=rgba,fade=t=in:st=0.5:d=0.4:alpha=1,fade=t=out:st={d-0.8:.2f}:d=0.4:alpha=1[t{n}];[b{n}][t{n}]overlay=shortest=1,format=yuv420p,setsar=1,fps={F}[v{len(starts)}]'); n += 2
    starts.append(t); t += d - FADE
total = t + FADE; last = 'v0'; acc = parts[0][1]
for i in range(1, len(parts)): fl.append(f'[{last}][v{i}]xfade=transition=fade:duration={FADE}:offset={acc - FADE:.3f}[x{i}]'); last = f'x{i}'; acc += parts[i][1] - FADE
# the sound
au = []; half = starts[len(starts) // 2]
def add(path, filt, name): global n; inp.extend(['-stream_loop', '-1', '-i', path] if 'LOOP' in filt else ['-i', path]); fl.append(f'[{n}:a]aformat=sample_rates=48000:channel_layouts=stereo,{filt.replace("LOOP,", "")}[{name}]'); n += 1
add(A + 'audio/song_dawn.wav', f'LOOP,atrim=0:{half+1.5:.2f},afade=t=in:d=1.2,afade=t=out:st={half-0.5:.2f}:d=2,volume=0.55', 'm1'); add(A + 'audio/song_beat.wav', f'LOOP,atrim=0:{total-half:.2f},afade=t=in:d=0.6,afade=t=out:st={total-half-3.5:.2f}:d=3.4,volume=0.55,adelay={int(half*1000)}:all=1', 'm2'); fl.append(f'[m1][m2]amix=inputs=2:normalize=0,apad=whole_dur={total:.2f}[mus]')
for (k, d), s in zip(parts, starts):
    v = {'open': '00', 'last': 'end'}.get(k, k); p = f'{vo}/{v}.wav'
    if os.path.exists(p): add(p, f'highpass=f=80,loudnorm=I=-15:TP=-1.5,aresample=48000,adelay={int((s + 0.75) * 1000)}:all=1', f'o{len(au)}'); au.append(f'o{len(au)}')
fl.append(''.join(f'[{a}]' for a in au) + f'amix=inputs={len(au)}:normalize=0,apad=whole_dur={total:.2f},asplit=2[say][key]'); fx = []
for (k, d), s in zip(parts, starts):
    if k in AIR:
        q = A + 'audio/' + AIR[k][0]; q += '.ogg' if os.path.exists(q + '.ogg') else '.wav'; add(q, f'LOOP,atrim=0:{d:.2f},afade=t=in:d=0.4,afade=t=out:st={d-0.5:.2f}:d=0.5,volume={AIR[k][1] * 0.5},adelay={int(s * 1000)}:all=1', f'f{len(fx)}'); fx.append(f'f{len(fx)}')
fl.append(''.join(f'[{a}]' for a in fx) + f'[mus]amix=inputs={len(fx) + 1}:normalize=0[bed];[bed][key]sidechaincompress=threshold=0.03:ratio=5:attack=40:release=450[duck];[duck][say]amix=inputs=2:normalize=0,alimiter=limit=0.94,loudnorm=I=-14:TP=-1.2,aresample=48000,atrim=0:{total:.2f}[a]')
subprocess.run(['ffmpeg', '-v', 'error', '-y'] + inp + ['-filter_complex', ';'.join(fl), '-map', f'[{last}]', '-map', '[a]', '-c:v', 'libx264', '-preset', os.environ.get('X', 'slow'), '-crf', os.environ.get('CRF', '17'), '-pix_fmt', 'yuv420p', '-r', str(F), '-c:a', 'aac', '-b:a', '256k', '-movflags', '+faststart', out], check=True)
import shutil; shutil.rmtree(tmp); print(out, round(total, 1), 's', os.path.getsize(out) // 1024, 'KB')

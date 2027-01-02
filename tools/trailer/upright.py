"""An upright film for phones (1080x1920), cut on the beat of our own song, from the filmed trailer and the pictures of the story.
python upright.py <trailer.mp4> out.mp4"""
import sys, os, glob, subprocess, math
from PIL import Image, ImageDraw, ImageFont, ImageFilter
here = os.path.dirname(os.path.abspath(__file__)); G = here + '/../../game/assets/'; src, out = sys.argv[1:3]; W, H, F = 1080, 1920, 24; B = 0.455
def font(s, w=800):
    f = ImageFont.truetype(G + 'fonts/AnekTamil.ttf', s)
    try: f.set_variation_by_axes([w, 100][:len(f.get_variation_axes())] if f.get_variation_axes()[0]['name'] in (b'Weight', 'Weight') else [100, w])
    except Exception: pass
    return f
GOLD, WHITE = (255, 196, 84), (255, 255, 255)
def text(im, s, y, size, c=WHITE, w=800):
    f = font(size, w); d = ImageDraw.Draw(im)
    while d.textlength(s, font=f) > W - 110: size -= 3; f = font(size, w)
    x = (W - d.textlength(s, font=f)) / 2; d.text((x, y), s, font=f, fill=c, stroke_width=max(2, size // 22), stroke_fill=(0, 0, 0))
# the film: (beats, what, place in the trailer, big words, small words)
CLIP = [(3, 5.0, 'CHENNAI', 'six in the morning'), (3, 39.6, 'KERALA', 'temple festival'), (3, 43.0, 'KASHMIR', 'a boat on the lake'), (3, 48.2, 'MANALI', 'snow on every roof'), (3, 57.6, 'CRICKET', 'the whole stadium shouts'), (3, 64.6, 'FAIR', 'until late at night'), (3, 9.0, 'EVERY PERSON', 'has a life of their own'), (3, 24.0, 'HUNDREDS OF VEHICLES', 'drive anything'), (3, 61.0, 'RAIN', 'the road becomes a mirror')]
FOUR = [('rushan', 'RUSHAN', 'lost a file, and a friend'), ('yalini', 'YALINI', 'never sent the letter'), ('arjun', 'ARJUN', 'his oldest friend'), ('surya', 'SURYA', 'sees everything')]
MOM = [0, 6, 3, 2, 5]
def cover(a, w, h, z=1.0, cx=.5, cy=.5):
    k = max(w / a.width, h / a.height) * z; a = a.resize((math.ceil(a.width * k), math.ceil(a.height * k)), Image.BICUBIC); x = int((a.width - w) * cx); y = int((a.height - h) * cy); return a.crop((x, y, x + w, y + h))
def dim(a): return a.resize((54, 96), Image.BOX).filter(ImageFilter.GaussianBlur(3)).resize((W, H), Image.BICUBIC).point(lambda v: int(v * .42))
def punch(u): return 1.0 + 0.09 * math.exp(-u * 9)      # every cut lands on the beat and comes a little nearer
fr = []      # (seconds, drawing)
def black(s, c=WHITE, size=170, sub='', subc=GOLD):
    def g(u, d):
        im = Image.new('RGB', (W, H), (6, 6, 10)); text(im, s, 800, int(size * punch(u)), c)
        if sub: text(im, sub, 1010, 62, subc, 600)
        return im
    return g
def game(at, big, small, n):
    t = out + '.parts/%05d' % int(at * 100); os.makedirs(t, exist_ok=True)
    if not glob.glob(t + '/*.jpg'): subprocess.check_call(['ffmpeg', '-v', 'error', '-ss', str(at), '-t', str(n * B + .2), '-i', src, '-vf', f'crop=iw:860:0:0,fps={F}', '-q:v', '2', t + '/%03d.jpg'])
    L = sorted(glob.glob(t + '/*.jpg'))
    def g(u, d):
        a = Image.open(L[min(int(u * F), len(L) - 1)]).convert('RGB'); im = dim(cover(a, 270, 480)); im.paste(cover(a, W, 1290, punch(u) + u * .02, .42 + .10 * u / d), (0, 330)); text(im, big, 130, 130, GOLD); text(im, small, 1660, 62, WHITE, 600); return im
    return g
def face(k, name, small):
    a = Image.open(G + f'story/{k}.jpg').convert('RGB'); bg = dim(a)
    def g(u, d): im = bg.copy(); im.paste(cover(a, W, 1389, punch(u) + u * .05, .5, .3), (0, 210)); text(im, name, 1490, 170, GOLD); text(im, small, 1690, 60, WHITE, 600); text(im, 'artwork', 1790, 40, (200, 200, 205), 500); return im
    return g
def moment(i, s):
    a = Image.open(G + f'story/album_{i:02d}.jpg').convert('RGB'); bg = dim(a)
    def g(u, d): im = bg.copy(); im.paste(cover(a, W, 1000, punch(u) + u * .05), (0, 420)); text(im, s, 1500, 96, WHITE); text(im, 'the story  ·  artwork', 1660, 44, (200, 200, 205), 500); return im
    return g
def last(u, d):
    im = Image.new('RGB', (W, H), (10, 7, 9)); lg = Image.open(here + '/../../assets 2/logo/mazindi_1280.png').convert('RGBA'); w = int(900 * punch(u)); lg = lg.resize((w, int(lg.height * w / lg.width)), Image.LANCZOS); im.paste(lg, ((W - w) // 2, 250), lg)
    text(im, 'சாதாரண கணினிக்காக. இலவசம்.', 1250, 78); text(im, 'Made for ordinary PCs. Free.', 1365, 58, GOLD, 600)
    if u > 1.8: text(im, 'Which city should we build next?', 1560, 66); text(im, 'Write it in the comments', 1650, 52, (210, 210, 215), 500)
    return im
P = [(2, black('NEW YORK.')), (2, black('TOKYO.')), (2, black('MIAMI.')), (4, black('நம்ம ஊரு எங்க?', GOLD, 150, 'Every game has their city. Where is OURS?', WHITE))]
P += [(c[0], game(c[1], c[2], c[3], c[0])) for c in CLIP] + [(2, face(*q)) for q in FOUR] + [(2, moment(i, s)) for i, s in zip(MOM, ['One friendship.', 'One love.', 'One secret.', 'One festival night.', 'And one lie.'])] + [(11, last)]
if __name__ == '__main__':
    T = sum(p[0] for p in P) * B; print('seconds', round(T, 1))
    ff = subprocess.Popen(['ffmpeg', '-v', 'error', '-y', '-f', 'rawvideo', '-pix_fmt', 'rgb24', '-s', f'{W}x{H}', '-r', str(F), '-i', '-', '-stream_loop', '2', '-i', G + 'audio/song_beat.wav', '-t', str(T), '-af', f'loudnorm=I=-14:TP=-1.5,afade=t=out:st={T-1.2}:d=1.2', '-c:v', 'libx264', '-preset', 'fast', '-crf', '19', '-pix_fmt', 'yuv420p', '-movflags', '+faststart', '-c:a', 'aac', '-b:a', '192k', '-ar', '48000', out], stdin=subprocess.PIPE)
    t0 = 0.0; n = 0
    for b, g in P:
        d = b * B
        while n / F < t0 + d - 1e-6: ff.stdin.write(g(n / F - t0, d).tobytes()); n += 1
        t0 += d
    ff.stdin.close(); sys.exit(ff.wait())

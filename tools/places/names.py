"""Every named shop and business of the open map (Overture Maps places) for all towns of the game: name, true spot, trade.
usage: python names.py <raw dir> <out folder>      Private people, unsafe words and closed places are left out. Names only, never a logo."""
import json, math, re, sys, time
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
import pyarrow.compute as pc, pyarrow.parquet as pq, shapely
import overture as O
from bake import CFG, SELLS, SAYS

FIRM = r"(?i)academy|institute|coaching|tuition|studio|photograph|travels?\b|\btours\b|enterprise|agenc|motors|automobile|\bauto\b|computers?|software|technolog|\btech\b|solutions|associates|builders|construction|architect|interior|optical|opticians?|diagnostic|\blabs?\b|clinic|dental|insurance|consult|furnitur|furnishing|courier|logistic|press\b|graphics|advertis|digital|music|dance|yoga|fitness|driving|property|realt|estates?\b|engineering|industries|exports?|international|centre|center|agro|solar|security|bank\b|finance|lodge|residency|mahal\b|hall\b|sales|service|works?\b|company|\bco\b|corporation|group|marketing|distribut|dealers?"

# trade in the street (systems/world/shops.gd) from the kind of shop; first match wins
TRADE = [("tea", r"\btea\b|chai|tiffin stall"), ("coffee", r"coffee|\bcafe\b"), ("icecream", r"ice ?cream|kulfi|gelato"), ("juice", r"juice|cool ?bar|cool drinks"), ("sweets", r"sweet|mithai|halwa"), ("bakery", r"baker|cake|bakes"), ("tailor", r"tailor|stitch"), ("vessels", r"vessel|steel|metal mart|utensil"),
         ("hardware", r"hardware|paint|plywood|electricals?\b|sanitary|cement|tiles"), ("xerox", r"xerox|photo ?copy|print|browsing|stationer"), ("rice", r"\brice\b|flour|\bmandi\b"), ("cycle", r"cycle|tyre|puncture|battery"), ("salon", r"salon|saloon|beauty|hair|parlou?r"), ("medical", r"medical|pharma|chemist|drug"),
         ("chicken", r"chicken|mutton|meat|broiler"), ("fish", r"\bfish|sea ?food"), ("vegetables", r"vegetable|fruit"), ("sports", r"sport|cricket|gym"), ("toys", r"\btoys?\b|gift|fancy"), ("silks", r"silk|saree|sari\b|textile"), ("readymade", r"fashion|garment|dress|wear\b|boutique|collection|jeans|tex\b"),
         ("grocery", r"store|provision|super ?market|mart\b|maligai|kirana|grocer|traders"), ("mess", r"hotel|restaurant|mess\b|biriyani|biryani|bhavan|foods?\b|dhaba|parotta")]
OF = {"tea": "tea", "food": "mess", "grocery": "grocery", "books": "books", "pharmacy": "medical", "clothes": "readymade", "mobile": "mobile", "flower": "flower", "bakery": "bakery", "cakes": "bakery", "market": "vegetables", "jewel": "jewel", "salon": "salon", "electric": "electronics", "shoes": "footwear", "gift": "toys", "meat": "chicken", "sports": "sports", "access": "bags", "cinema": "", "fishshop": "fish", "vegetables": "vegetables"}
CAT = {"pharmacy_and_drug_store": "medical", "restaurant": "mess", "casual_eatery": "mess", "cafe": "coffee", "food_and_beverage_store": "grocery", "convenience_store": "grocery", "personal_or_beauty_service": "salon", "fashion_and_apparel_store": "readymade", "electronics_store": "electronics", "books_music_and_video_store": "books", "sporting_goods_store": "sports", "toy_store": "toys", "flowers_and_gifts_store": "flower", "beauty_salon": "salon", "bakery": "bakery", "hardware_store": "hardware"}
OUT = r"(?i)\bdr\b|\bdr\.|\bmr\b|\bmrs\b|\bsmt\b|\bhouse\b|\bhome\b|\billam\b|\bvilla\b|residen|apartment|\bflats?\b|hostel|permanently|closed|\bnear\b|adult|sex|escort|massage|\bspa\b|love|astro|black magic|casino|\bbet(ting)?\b|wine|\bbar\b|liquor|tasmac|gun\b|party office|\bbjp\b|\bdmk\b|\baiadmk\b|congress|police|army|naval|military|temple|kovil|koil|church|masjid|mosque|dargah|mandir|gurudwara|jesus|allah|school|college|hospital|\.com|www|http|@|#|_|\d{5,}|bus ?stop|bus ?stand|railway|junction|street|\broad\b|nagar$|colony$|^the$|sexolog|abortion|funeral|cremat|suicide|loan"
GOOD = r"^[A-Za-z0-9][A-Za-z0-9 .,&'()/+\-]{2,33}$"


def trade(n, c, tax):
    for t, x in TRADE:
        if re.search("(?i)" + x, n): return t
    for t, x in SAYS:
        if re.search("(?i)" + x, n): return OF.get(t, "")
    return OF.get(SELLS.get(tax, ""), "") or CAT.get(c, "")


def pick(rows):
    """[name, x, z, trade] of every place that may stand on a board; trade "x" is an office or a workshop, not a shop with goods."""
    seen, o = {}, []
    for r in sorted(rows, key=lambda r: -(r.get("confidence") or 0)):
        n = re.sub(r"\s+", " ", r["n"]).strip(" .,-")
        if (r.get("confidence") or 0) < .4 or r.get("operating_status") in ("permanently_closed", "temporarily_closed") or not re.match(GOOD, n) or re.search(OUT, n) or not re.search("[A-Za-z]{3}", n): continue
        t = trade(n, r.get("basic_category"), (r.get("taxonomy") or {}).get("primary")) or ("x" if re.search(FIRM, n) else ""); key = re.sub("[^a-z]", "", n.lower())
        if not t or any(math.hypot(r["x"] - p[0], r["z"] - p[1]) < 60 for p in seen.get(key, [])): continue
        seen.setdefault(key, []).append((r["x"], r["z"])); o.append([n.title() if n.isupper() and len(n) > 5 else n, round(r["x"]), round(r["z"]), t])
    return o


def boxes():
    out = {}
    for k, c in CFG.items():
        la, lo = c["at"]; r = c["r"]; sx, sy = 111320 * math.cos(math.radians(la)), 110574; out[k] = (la, lo, r, sx, sy, (lo - r / sx, la - r / sy, lo + r / sx, la + r / sy))
    return out


def main(raw, dst):
    raw = Path(raw); raw.mkdir(parents=True, exist_ok=True); T = boxes(); ix = O.index(Path(__file__).with_name("map_index.json")); base = f"overturemaps-us-west-2/release/{ix['release']}/theme=places/type=place/"
    jobs = [(f, g[0], [k for k, b in T.items() if O.hit(g[1:], b[5])]) for f, gs in ix["types"]["place"].items() for g in gs]; jobs = [j for j in jobs if j[2]]; print(len(jobs), "pieces", flush=True); t0 = time.time()

    def one(j):
        for t in range(5):
            try:
                R = O.Remote(base + j[0]); f = pq.ParquetFile(R); names = f.schema_arrow.names; cols = [c for c in ("names", "basic_category", "taxonomy", "confidence", "operating_status", "geometry", "bbox") if c in names]
                q = O._table(R, f, j[1], cols); b = q["bbox"].combine_chunks(); o = []
                for k in j[2]:
                    x = T[k][5]; m = pc.and_(pc.and_(pc.greater_equal(b.field("xmin"), x[0]), pc.less_equal(b.field("xmax"), x[2])), pc.and_(pc.greater_equal(b.field("ymin"), x[1]), pc.less_equal(b.field("ymax"), x[3])))
                    for r in q.filter(m).drop(["bbox"]).to_pylist(): o.append((k, r))
                return o
            except Exception as e: err = e; time.sleep(1 + 2 * t)
        print("ERR", j[0][-40:], str(err)[:120], flush=True); return []
    A = {k: [] for k in T}
    with ThreadPoolExecutor(6) as ex:
        for o in ex.map(one, jobs):
            for k, r in o: A[k].append(r)
    out = {}
    for k, L in A.items():
        la, lo, r_, sx, sy, _ = T[k]
        def flat(r): nm = r.get("names") or {}; c = nm.get("common") or []; c = c if isinstance(c, dict) else dict(c); n = nm.get("primary") or ""; g = shapely.from_wkb(r["geometry"]); return {**r, "n": n if n.isascii() else (c.get("en") or ""), "x": (g.x - lo) * sx, "z": -(g.y - la) * sy}
        out[k] = pick(map(flat, L)); print(k, len(L), len(out[k]), sum(1 for q in out[k] if q[3] != "x"), flush=True)
    dst = Path(dst); dst.mkdir(parents=True, exist_ok=True)
    for k, o in out.items(): (dst / f"{k}.json").write_text(json.dumps(o, separators=(",", ":")))
    print("all", sum(map(len, A.values())), "kept", sum(map(len, out.values())), round(time.time() - t0), "s")


if __name__ == "__main__": main(sys.argv[1], sys.argv[2])

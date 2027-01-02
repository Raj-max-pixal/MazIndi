class_name HeroChoice extends Node3D
## Who you are: Rayan, his friend Arjun, or Yazhini. Everything else stays - money, missions, friends, licence. Each of them has a face, hair and clothes of their own.
## And how the street looks at somebody known: strangers want a picture together, children ask for a coin.
const WOMEN := [
	["Coral T-shirt, blue jeans", Color(0.88, 0.36, 0.30), Color(0.32, 0.40, 0.56), 0, "woman_tee", {"k": "Everyday", "w": 1, "d": "denim"}],
	["Teal kurta, cream leggings", Color(0.16, 0.50, 0.50), Color(0.95, 0.92, 0.86), 900, "woman_kurta", {"k": "Everyday", "w": 1, "ac": Color(0.95, 0.80, 0.42), "a": "buti", "ai": 1}],
	["Indigo salwar with a yellow shawl", Color(0.18, 0.22, 0.52), Color(0.16, 0.18, 0.40), 1250, "woman_salwar", {"k": "Everyday", "w": 1, "ac": Color(0.96, 0.74, 0.20), "a": "dots", "ai": 0}],
	["Black T-shirt, black jeans", Color(0.07, 0.07, 0.08), Color(0.12, 0.12, 0.15), 480, "woman_tee", {"k": "Modern", "w": 1, "d": "denim"}],
	["Mint T-shirt, washed jeans", Color(0.52, 0.76, 0.66), Color(0.52, 0.60, 0.74), 520, "woman_tee", {"k": "Modern", "w": 1, "d": "denim"}],
	["Maroon T-shirt, dark denim", Color(0.42, 0.08, 0.14), Color(0.18, 0.22, 0.36), 520, "woman_tee", {"k": "Modern", "w": 1, "d": "denim"}],
	["White kurta, black leggings", Color(0.95, 0.94, 0.90), Color(0.10, 0.10, 0.12), 1100, "woman_kurta", {"k": "Modern", "w": 1, "ac": Color(0.75, 0.14, 0.20), "a": "zigzag", "ai": 1}],
	["Red salwar with gold", Color(0.72, 0.08, 0.14), Color(0.90, 0.66, 0.22), 2400, "woman_salwar", {"k": "Traditional", "w": 1, "ac": Color(0.95, 0.72, 0.24), "a": "paisley", "ai": 1}],
	["Green silk sari, red border", Color(0.70, 0.12, 0.16), Color(0.06, 0.40, 0.28), 6500, "woman_sari", {"k": "Traditional", "w": 1, "ac": Color(0.90, 0.68, 0.20), "a": "buti", "ai": 1}],
	["Blue cotton sari", Color(0.92, 0.70, 0.24), Color(0.12, 0.26, 0.56), 1400, "woman_sari", {"k": "Traditional", "w": 1, "ac": Color(0.86, 0.84, 0.76), "a": "check", "ai": 0}],
	["Magenta wedding sari", Color(0.93, 0.70, 0.22), Color(0.66, 0.06, 0.34), 9800, "woman_sari", {"k": "Traditional", "w": 1, "ac": Color(0.95, 0.74, 0.22), "a": "temple", "ai": 1}]]
## Added later: always at the very end of the list of clothes, so the numbers in old saves stay right.
const LATE := [
	["Black jacket with a peacock", Color(0.90, 0.88, 0.82), Color(0.13, 0.13, 0.16), 7200, "woman_tee", {"k": "Heroes", "w": 1, "d": "denim", "jacket": "peacock", "with": [["bangles", Color(0.93, 0.70, 0.22)], ["jhumka", Color(0.93, 0.70, 0.22)]]}],
	["Rider's mustard shirt, black jeans", Color(0.66, 0.40, 0.06), Color(0.045, 0.045, 0.055), 850, "hero", {"grow": 0.016, "len": 0.15, "sleeve": 0.05, "bottom": "man_shirt", "patb": "denim", "baggy": 0.3, "cuff": 0.5, "k": "Everyday"}],
	["Oversized Made in Madras tee, wide jeans", Color(0.93, 0.91, 0.86), Color(0.30, 0.38, 0.54), 849, "hero", {"grow": 0.020, "len": 0.15, "sleeve": 0.06, "print": "madras", "bottom": "man_shirt", "patb": "denim", "baggy": 0.8, "cuff": 0.9, "k": "Gen Z"}],
	["Night Shift tee, black jeans", Color(0.06, 0.08, 0.14), Color(0.07, 0.07, 0.09), 849, "hero", {"grow": 0.020, "len": 0.15, "sleeve": 0.06, "print": "night", "bottom": "man_shirt", "patb": "denim", "baggy": 0.3, "cuff": 0.5, "k": "Gen Z"}],
	["Biryani First tee, washed jeans", Color(0.95, 0.90, 0.78), Color(0.46, 0.55, 0.70), 799, "hero", {"grow": 0.020, "len": 0.15, "sleeve": 0.06, "print": "biryani", "bottom": "man_shirt", "patb": "denim", "baggy": 0.8, "cuff": 0.9, "k": "Gen Z"}],
	["City at dusk tee, black baggies", Color(0.10, 0.09, 0.14), Color(0.09, 0.09, 0.10), 899, "hero", {"grow": 0.020, "len": 0.15, "sleeve": 0.06, "print": "city", "bottom": "man_shirt", "baggy": 0.9, "cuff": 1.0, "k": "Gen Z"}],
	["Jersey with the number 07, track pants", Color(0.07, 0.14, 0.34), Color(0.06, 0.07, 0.12), 1199, "hero", {"grow": 0.014, "len": 0.14, "sleeve": 0.05, "print": "rayan07", "bottom": "man_shirt", "baggy": 0.5, "cuff": 0.5, "k": "Modern"}],
	["Office: sky blue shirt, charcoal trousers", Color(0.62, 0.76, 0.90), Color(0.13, 0.14, 0.16), 1900, "hero", {"top": "man_shirt", "accent": "man_shirt", "grow": 0.008, "bottom": "man_shirt", "baggy": 0.15, "cuff": 0.3, "k": "Modern"}],
	["Office: white shirt, navy trousers", Color(0.95, 0.95, 0.94), Color(0.08, 0.11, 0.22), 1900, "hero", {"top": "man_shirt", "accent": "man_shirt", "grow": 0.008, "pat": "pin", "ink": Color(0.55, 0.64, 0.80), "bottom": "man_shirt", "baggy": 0.15, "cuff": 0.3, "k": "Modern"}],
	["Black petal shirt, cream trousers", Color(0.07, 0.07, 0.08), Color(0.84, 0.79, 0.68), 1450, "hero", {"top": "man_shirt", "accent": "man_shirt", "grow": 0.008, "pat": "petals", "ink": Color(0.80, 0.30, 0.34), "bottom": "man_shirt", "baggy": 0.35, "cuff": 0.5, "k": "Modern"}],
	["Sand plaid shirt, olive cargos", Color(0.74, 0.62, 0.44), Color(0.24, 0.26, 0.17), 1350, "hero", {"top": "man_shirt", "accent": "man_shirt", "grow": 0.008, "pat": "plaid", "ink": Color(0.32, 0.18, 0.10), "bottom": "man_shirt", "baggy": 0.6, "cuff": 0.5, "cargo": 1, "k": "Everyday"}],
	["Lilac summer shirt, white trousers", Color(0.72, 0.66, 0.86), Color(0.92, 0.91, 0.88), 1250, "hero", {"top": "man_shirt", "accent": "man_shirt", "grow": 0.008, "pat": "window", "ink": Color(0.95, 0.94, 0.98), "bottom": "man_shirt", "baggy": 0.3, "cuff": 0.4, "k": "Modern"}],
	["Long dress, sage with petals", Color(0.50, 0.62, 0.48), Color(0.50, 0.62, 0.48), 1900, "woman_tee", {"k": "Modern", "w": 1, "o": "maxi", "oc": Color(0.36, 0.46, 0.34), "ac": Color(0.36, 0.46, 0.34), "a": "petals", "ai": 1, "x": ["hoops"]}],
	["Long dress, black with white dots", Color(0.06, 0.06, 0.07), Color(0.06, 0.06, 0.07), 1850, "woman_tee", {"k": "Modern", "w": 1, "o": "maxi", "oc": Color(0.20, 0.20, 0.22), "ac": Color(0.20, 0.20, 0.22), "a": "dots", "ai": 0, "x": ["hoops"]}],
	["Long dress, sunset orange", Color(0.90, 0.42, 0.18), Color(0.90, 0.42, 0.18), 2100, "woman_tee", {"k": "Modern", "w": 1, "o": "maxi", "oc": Color(0.66, 0.24, 0.10), "ac": Color(0.66, 0.24, 0.10), "a": "leaf", "ai": 1, "x": ["jhumka"]}],
	["Block print skirt, white top", Color(0.95, 0.94, 0.90), Color(0.10, 0.20, 0.46), 1650, "woman_tee", {"k": "Everyday", "w": 1, "o": "longskirt", "oc": Color(0.92, 0.70, 0.26), "ac": Color(0.92, 0.70, 0.26), "a": "buti", "ai": 1, "x": ["jhumka"]}],
	["Bandhani skirt, black top", Color(0.08, 0.08, 0.09), Color(0.70, 0.08, 0.16), 1750, "woman_tee", {"k": "Festive", "w": 1, "o": "longskirt", "oc": Color(0.95, 0.72, 0.22), "ac": Color(0.95, 0.72, 0.22), "a": "bandhani", "ai": 1, "x": ["jhumka", "nath"]}],
	["Mirror-work festival skirt, teal and gold", Color(0.95, 0.90, 0.78), Color(0.03, 0.40, 0.42), 3600, "woman_tee", {"k": "Festive", "w": 1, "o": "rara", "oc": Color(0.93, 0.68, 0.20), "ac": Color(0.93, 0.68, 0.20), "a": "bandhani", "ai": 0, "x": ["jhumka", "gold"]}],
	["Mustard kurti with jeans", Color(0.80, 0.56, 0.12), Color(0.20, 0.24, 0.36), 1150, "woman_kurta", {"k": "Everyday", "w": 1, "o": "kurti", "oc": Color(0.95, 0.93, 0.88), "ac": Color(0.95, 0.93, 0.88), "a": "ikat", "ai": 1, "x": ["hoops"]}],
	["Ruby anarkali, gold churidar", Color(0.62, 0.04, 0.16), Color(0.86, 0.66, 0.26), 3100, "woman_salwar", {"k": "Festive", "w": 1, "o": "anarkali", "oc": Color(0.93, 0.72, 0.28), "ac": Color(0.93, 0.72, 0.28), "a": "paisley", "ai": 1, "x": ["jhumka"]}],
	["White cotton vest, blue jeans", Color(0.93, 0.92, 0.88), Color(0.24, 0.34, 0.55), 190, "hero", {"vest": 1, "grow": 0.003, "len": 0.13, "plain": 1, "bottom": "man_shirt", "patb": "denim", "k": "Heroes"}],
	["Black gym vest, grey joggers", Color(0.06, 0.06, 0.07), Color(0.34, 0.35, 0.38), 420, "hero", {"vest": 1, "grow": 0.005, "len": 0.13, "plain": 1, "bottom": "man_shirt", "baggy": 0.5, "cuff": 0.3, "k": "Sport"}],
	["White vest and checked lungi", Color(0.95, 0.94, 0.90), Color(0.16, 0.26, 0.46), 310, "hero", {"vest": 1, "grow": 0.003, "len": 0.06, "plain": 1, "bottom": "man_lungi", "patb": "plaid", "k": "Traditional"}],
	["Sky blue salwar, white shawl", Color(0.42, 0.66, 0.86), Color(0.42, 0.66, 0.86), 1150, "woman_salwar", {"k": "Everyday", "w": 1, "ac": Color(0.95, 0.95, 0.94), "a": "bloom", "ai": 1, "x": ["jhumka"]}],
	["Parrot green salwar, pink shawl", Color(0.34, 0.62, 0.16), Color(0.34, 0.62, 0.16), 1300, "woman_salwar", {"k": "Everyday", "w": 1, "ac": Color(0.92, 0.36, 0.54), "a": "buti", "ai": 1, "x": ["jhumka"]}],
	["Black salwar with silver", Color(0.06, 0.06, 0.07), Color(0.06, 0.06, 0.07), 1900, "woman_salwar", {"k": "Everyday", "w": 1, "ac": Color(0.74, 0.76, 0.80), "a": "paisley", "ai": 1, "x": ["jhumka"]}],
	["Peach chudidar, mint shawl", Color(0.95, 0.66, 0.52), Color(0.50, 0.74, 0.63), 1250, "woman_salwar", {"k": "Everyday", "w": 1, "ac": Color(0.56, 0.82, 0.70), "a": "petals", "ai": 0, "x": ["jhumka"]}],
	["Violet chudidar with gold", Color(0.34, 0.12, 0.46), Color(0.34, 0.12, 0.46), 2200, "woman_salwar", {"k": "Everyday", "w": 1, "ac": Color(0.94, 0.74, 0.28), "a": "temple", "ai": 1, "x": ["jhumka"]}],
	["White chudidar, rainbow dots", Color(0.95, 0.94, 0.91), Color(0.81, 0.27, 0.22), 980, "woman_salwar", {"k": "Everyday", "w": 1, "ac": Color(0.90, 0.30, 0.24), "a": "dots", "ai": 0, "x": ["jhumka"]}],
	["Maroon and mustard salwar", Color(0.44, 0.05, 0.12), Color(0.44, 0.05, 0.12), 1450, "woman_salwar", {"k": "Everyday", "w": 1, "ac": Color(0.86, 0.62, 0.12), "a": "ikat", "ai": 1, "x": ["jhumka"]}],
	["Sea green salwar, coral shawl", Color(0.06, 0.44, 0.42), Color(0.06, 0.44, 0.42), 1350, "woman_salwar", {"k": "Everyday", "w": 1, "ac": Color(0.96, 0.46, 0.36), "a": "leaf", "ai": 1, "x": ["jhumka"]}],
	["Black purdah", Color(0.04, 0.04, 0.05), Color(0.04, 0.04, 0.05), 1600, "woman_elder", {"k": "Traditional", "w": 1, "wrap": "burqa", "ac": Color(0.04, 0.04, 0.05)}],
	["Navy purdah", Color(0.06, 0.07, 0.16), Color(0.06, 0.07, 0.16), 1700, "woman_elder", {"k": "Traditional", "w": 1, "wrap": "burqa", "ac": Color(0.06, 0.07, 0.16)}],
	["Maroon purdah", Color(0.26, 0.05, 0.09), Color(0.26, 0.05, 0.09), 1700, "woman_elder", {"k": "Traditional", "w": 1, "wrap": "burqa", "ac": Color(0.26, 0.05, 0.09)}],
	["Bottle green purdah", Color(0.05, 0.20, 0.17), Color(0.05, 0.20, 0.17), 1700, "woman_elder", {"k": "Traditional", "w": 1, "wrap": "burqa", "ac": Color(0.05, 0.20, 0.17)}],
	["Plum purdah", Color(0.24, 0.10, 0.26), Color(0.24, 0.10, 0.26), 1750, "woman_elder", {"k": "Traditional", "w": 1, "wrap": "burqa", "ac": Color(0.24, 0.10, 0.26)}],
	["Sand purdah", Color(0.40, 0.34, 0.27), Color(0.40, 0.34, 0.27), 1750, "woman_elder", {"k": "Traditional", "w": 1, "wrap": "burqa", "ac": Color(0.40, 0.34, 0.27)}],
	["Dusty rose purdah", Color(0.58, 0.36, 0.38), Color(0.58, 0.36, 0.38), 1800, "woman_elder", {"k": "Traditional", "w": 1, "wrap": "burqa", "ac": Color(0.58, 0.36, 0.38)}],
	["Petrol blue purdah", Color(0.10, 0.26, 0.34), Color(0.10, 0.26, 0.34), 1800, "woman_elder", {"k": "Traditional", "w": 1, "wrap": "burqa", "ac": Color(0.10, 0.26, 0.34)}],
	["Coral beach shirt, sand trousers", Color(0.93, 0.45, 0.36), Color(0.80, 0.70, 0.54), 1150, "hero", {"top": "man_shirt", "accent": "man_shirt", "grow": 0.008, "pat": "palms", "ink": Color(0.98, 0.86, 0.70), "bottom": "man_shirt", "baggy": 0.35, "cuff": 0.5, "k": "Modern"}],
	["Forest plaid shirt, black jeans", Color(0.10, 0.28, 0.18), Color(0.07, 0.07, 0.09), 1290, "hero", {"top": "man_shirt", "accent": "man_shirt", "grow": 0.008, "pat": "plaid", "ink": Color(0.86, 0.76, 0.50), "bottom": "man_shirt", "baggy": 0.30, "cuff": 0.5, "k": "Everyday", "patb": "denim"}],
	["Ink blue leaf shirt, white trousers", Color(0.07, 0.12, 0.30), Color(0.93, 0.92, 0.88), 1480, "hero", {"top": "man_shirt", "accent": "man_shirt", "grow": 0.008, "pat": "leaf", "ink": Color(0.62, 0.76, 0.92), "bottom": "man_shirt", "baggy": 0.35, "cuff": 0.5, "k": "Modern"}],
	["Wine shirt with dots, charcoal trousers", Color(0.34, 0.05, 0.12), Color(0.14, 0.14, 0.17), 1390, "hero", {"top": "man_shirt", "accent": "man_shirt", "grow": 0.008, "pat": "dots", "ink": Color(0.92, 0.80, 0.70), "bottom": "man_shirt", "baggy": 0.35, "cuff": 0.5, "k": "Modern"}],
	["Lemon gingham shirt, blue jeans", Color(0.95, 0.88, 0.52), Color(0.26, 0.36, 0.56), 990, "hero", {"top": "man_shirt", "accent": "man_shirt", "grow": 0.008, "pat": "gingham", "ink": Color(0.98, 0.97, 0.90), "bottom": "man_shirt", "baggy": 0.45, "cuff": 0.5, "k": "Everyday", "patb": "denim"}],
	["Ikat shirt from Pochampally, cream trousers", Color(0.60, 0.10, 0.10), Color(0.90, 0.86, 0.74), 1850, "hero", {"top": "man_shirt", "accent": "man_shirt", "grow": 0.008, "pat": "ikat", "ink": Color(0.97, 0.90, 0.72), "bottom": "man_shirt", "baggy": 0.35, "cuff": 0.5, "k": "Festive"}],
	["Batik shirt, indigo and white, jeans", Color(0.10, 0.16, 0.42), Color(0.30, 0.38, 0.56), 1650, "hero", {"top": "man_shirt", "accent": "man_shirt", "grow": 0.008, "pat": "bandhani", "ink": Color(0.92, 0.94, 0.98), "bottom": "man_shirt", "baggy": 0.50, "cuff": 0.5, "k": "Everyday", "patb": "denim"}],
	["Steel grey stripe shirt, navy trousers", Color(0.56, 0.60, 0.66), Color(0.08, 0.10, 0.20), 1750, "hero", {"top": "man_shirt", "accent": "man_shirt", "grow": 0.008, "pat": "stripe", "ink": Color(0.88, 0.90, 0.94), "bottom": "man_shirt", "baggy": 0.15, "cuff": 0.5, "k": "Modern"}],
	["Festival set: copper silk shirt, cream veshti", Color(0.58, 0.28, 0.12), Color(0.96, 0.92, 0.80), 2700, "hero", {"top": "man_lungi", "bottom": "man_lungi", "accent": "man_lungi", "grow": 0.006, "ac": Color(0.95, 0.74, 0.22), "k": "Traditional"}],
	["Ice blue kurta pyjama", Color(0.70, 0.84, 0.92), Color(0.95, 0.94, 0.91), 1600, "hero", {"top": "man_kurta", "bottom": "man_kurta", "accent": "man_kurta", "print": "buttons", "k": "Traditional"}],
	["Black kurta with zari, white pyjama", Color(0.05, 0.05, 0.06), Color(0.95, 0.94, 0.91), 2800, "hero", {"top": "man_kurta", "bottom": "man_kurta", "accent": "man_kurta", "print": "zari", "k": "Festive"}],
	["Long dress, midnight with roses", Color(0.06, 0.07, 0.18), Color(0.06, 0.07, 0.18), 2200, "woman_tee", {"k": "Modern", "w": 1, "o": "maxi", "oc": Color(0.80, 0.30, 0.40), "ac": Color(0.80, 0.30, 0.40), "a": "bloom", "ai": 0, "x": ["hoops"]}],
	["Long dress, lemon with leaves", Color(0.94, 0.82, 0.40), Color(0.94, 0.82, 0.40), 1950, "woman_tee", {"k": "Modern", "w": 1, "o": "maxi", "oc": Color(0.36, 0.48, 0.20), "ac": Color(0.36, 0.48, 0.20), "a": "leaf", "ai": 1, "x": ["hoops"]}],
	["Coffee skirt, cream top", Color(0.95, 0.91, 0.82), Color(0.34, 0.20, 0.13), 1550, "woman_tee", {"k": "Everyday", "w": 1, "o": "longskirt", "oc": Color(0.80, 0.58, 0.30), "ac": Color(0.80, 0.58, 0.30), "a": "ikat", "ai": 1, "x": ["jhumka"]}],
	["Peacock skirt, mustard top", Color(0.88, 0.64, 0.14), Color(0.02, 0.30, 0.40), 1850, "woman_tee", {"k": "Festive", "w": 1, "o": "longskirt", "oc": Color(0.95, 0.74, 0.22), "ac": Color(0.95, 0.74, 0.22), "a": "paisley", "ai": 1, "x": ["jhumka"]}],
	["White kurti with blue vines, jeans", Color(0.95, 0.95, 0.94), Color(0.24, 0.32, 0.50), 1250, "woman_kurta", {"k": "Everyday", "w": 1, "o": "kurti", "oc": Color(0.20, 0.34, 0.62), "ac": Color(0.20, 0.34, 0.62), "a": "leaf", "ai": 1, "x": ["hoops"]}],
	["Plum kurti with jeans", Color(0.40, 0.12, 0.34), Color(0.16, 0.18, 0.26), 1200, "woman_kurta", {"k": "Everyday", "w": 1, "o": "kurti", "oc": Color(0.92, 0.76, 0.60), "ac": Color(0.92, 0.76, 0.60), "a": "buti", "ai": 1, "x": ["hoops"]}],
	["Ivory anarkali, gold churidar", Color(0.94, 0.91, 0.82), Color(0.84, 0.64, 0.26), 3300, "woman_salwar", {"k": "Festive", "w": 1, "o": "anarkali", "oc": Color(0.95, 0.74, 0.22), "ac": Color(0.95, 0.74, 0.22), "a": "buti", "ai": 1, "x": ["jhumka"]}],
	["Lehenga, emerald and pink", Color(0.90, 0.66, 0.20), Color(0.02, 0.34, 0.22), 13500, "woman_sari", {"k": "Festive", "w": 1, "o": "lehenga", "oc": Color(0.94, 0.44, 0.62), "ac": Color(0.02, 0.28, 0.18), "a": "bloom", "ai": 1, "x": ["jhumka", "gold", "tikka"]}],
	["Kanjivaram sari, parrot green and ruby", Color(0.66, 0.06, 0.16), Color(0.22, 0.52, 0.14), 8900, "woman_sari", {"k": "Festive", "w": 1, "ac": Color(0.95, 0.74, 0.22), "a": "temple", "ai": 1, "x": ["jhumka", "gold"]}],
	["Cotton sari, indigo with white dots", Color(0.93, 0.92, 0.88), Color(0.10, 0.17, 0.42), 1450, "woman_sari", {"k": "Everyday", "w": 1, "ac": Color(0.90, 0.88, 0.82), "a": "dots", "ai": 0}],
	["Lavender sari, silver border", Color(0.84, 0.84, 0.88), Color(0.66, 0.56, 0.82), 3100, "woman_sari", {"k": "Traditional", "w": 1, "ac": Color(0.40, 0.20, 0.48), "a": "buti", "ai": 2}]]
## [saved as, name on the board, who that is]
const WHO := [["", "Rayan", "Quick, stubborn, loyal"], ["arjun", "Arjun", "Rayan's friend since the first day of school"], ["woman", "Yazhini", "The black jacket with the peacock is hers"]]
const ARJUN := {"face": {"tone": 7, "wide": 0.35, "long": -0.25, "jaw": 0.45, "cheek": 0.25, "eye": -0.15}, "cut": "short03", "beard": "stubble", "hair": ""}
const HAIR := {"high": "High ponytail, gold band", "ponytail01": "Ponytail", "long01": "Long and open", "braid01": "Braid", "plait": "Long plait", "bun": "Bun", "bob01": "Short bob", "bob02": "Soft bob"}
const MARK := {"": "No bindi", "small": "Small bindi", "dot": "Round bindi", "big": "Big bindi", "kajal": "Kajal", "lips": "Lipstick"}
var main: Node
static func woman() -> bool: return String(GameState.more.get("hero", "")) == "woman"
static func hers(i: int) -> bool: return i >= 0 and i < Goods.OUTFITS.size() and (Goods.OUTFITS[i] as Array).size() > 5 and Goods.OUTFITS[i][5].has("w")
static func fits(i: int) -> bool: return hers(i) == woman()
static func first() -> int: return Goods.OUTFITS.size() - WOMEN.size() - Wardrobe.heroes().size() - Wardrobe.latest().size() - LATE.size()
static func jacket() -> int: return Goods.OUTFITS.size() - LATE.size()
static func now() -> String: return String(GameState.more.get("hero", ""))
static func title() -> String:
	for q in WHO: if q[0] == now(): return q[1]
	return "Rayan"
## What is in the wardrobe for the one you are now.
static func closet() -> Array: return GameState.wardrobe.filter(func(i): return fits(int(i)))
static func her() -> Dictionary:
	var H: Dictionary = GameState.more.get_or_add("her", {}); for q in [["f", 2], ["p", "f0"], ["t", 5], ["h", "high"], ["m", "small"]]: if not H.has(q[0]): H[q[0]] = q[1]
	return H
static func choose(w: bool, P: Player) -> void: be("woman" if w else "", P)
## Changes who you are. What each of them wears, and the face, hair and beard of the men, are kept for the next time.
static func be(id: String, P: Player) -> void:
	var old := now(); if id == old: return
	var K: Dictionary = GameState.more.get_or_add("outfits", {}); var L: Dictionary = GameState.more.get_or_add("looks", {}); var key := func(k: String) -> String: return {"": "m", "woman": "w"}.get(k, k)
	K[key.call(old)] = GameState.outfit; if old != "woman": L[key.call(old)] = {"face": (GameState.more.get("face", {}) as Dictionary).duplicate(), "cut": String(GameState.more.get("cut", "")), "beard": String(GameState.more.get("beard", "")), "hair": String(GameState.worn.get("hair", ""))}
	GameState.more["hero"] = id; var w := id == "woman"
	if not w:
		var q: Dictionary = L.get(key.call(id), ARJUN if id == "arjun" else {}); GameState.more["face"] = (q.get("face", {}) as Dictionary).duplicate(); GameState.more["cut"] = q.get("cut", ""); GameState.more["beard"] = q.get("beard", "")
		if q.get("hair", "") != "": GameState.worn["hair"] = q.hair
		else: GameState.worn.erase("hair")
	var i := int(K.get(key.call(id), jacket() if w else (arjuns() if id == "arjun" else 0))); if not fits(i): i = jacket() if w else 0
	if not i in GameState.wardrobe: GameState.wardrobe.append(i)
	if w: for g in 3: if not first() + g in GameState.wardrobe: GameState.wardrobe.append(first() + g)
	if w and not jacket() in GameState.wardrobe: GameState.wardrobe.append(jacket())
	GameState.outfit = i; if P: Goods.dress(P); GameState.toast.emit("You are %s now" % title(), "Your clothes hang in the wardrobe. Everything else stays as it was."); GameState.count("hero")
## What Arjun wears at first: the rust hoodie of the two hero sets.
static func arjuns() -> int: return Goods.OUTFITS.size() - LATE.size() - Wardrobe.latest().size() - 1
## Called by Goods.dress for the woman: the townspeople's bodies, but with a face, hair and clothes that are hers alone.
static func dress(P: Player) -> void:
	if not hers(GameState.outfit): GameState.outfit = first()
	if not GameState.outfit in GameState.wardrobe: GameState.wardrobe.append(GameState.outfit)
	var o: Array = Goods.OUTFITS[GameState.outfit]; var R: Dictionary = o[5]; var H := her(); var skin: Color = People.TONES[clampi(int(H.t), 0, People.TONES.size() - 1)]; var hc: Color = Goods.ITEMS.get(GameState.worn.get("hair", "hair_black"), Goods.ITEMS.hair_black).c; var hair := People.BLACK if hc.r >= 1.0 and hc.r < 5 or hc == Color.WHITE else People.BLACK * hc
	var cap: bool = GameState.worn.get("cap", "") != ""; var h: String = H.h; if cap and not h in ["bob01", "bob02"]: h = "ponytail01"
	var high := h == "high"; if high: h = "ponytail01"
	var t := {"skin": skin, "feet": skin, "top": o[1], "bottom": o[2], "accent": R.get("ac", Color(0.80, 0.62, 0.25)), "hair": hair, "who": {"k": o[4], "f": clampi(int(H.f), 0, People.FACES - 1), "p": H.p, "t": int(H.t), "c": hair, "h": h, "m": H.m, "fl": false, "hc": Color.TRANSPARENT, "g": 0, "w": [1.0, 1.0, 0.0, 1.0, 1.0], "a": R.get("a", ""), "ai": int(R.get("ai", 0)), "d": R.get("d", ""), "n": 7}}
	if R.has("o"): t.who["o"] = R.o; t.who["oc"] = R.get("oc", t.accent); t.who["x"] = R.get("x", []); t.who.fl = h in ["bun", "plait", "ponytail01"] and R.o in ["half", "lehenga", "mekhela"]
	if R.has("wrap"): t.who.h = R.wrap; t.who.hc = o[1]; t.who.m = ""; t.who.fl = false; high = false
	var sig := str(t); var rig := P.rig
	if P.look != o[4] or not rig.has_meta("her") or rig.get_meta("her") != sig:
		var held := rig._held_n; P.set_look(o[4], t); rig = P.rig; rig.set_meta("her", sig); if held != "": rig.hold(held)
	Sway.off(rig); var sh: Dictionary = Goods.ITEMS.get(GameState.worn.get("shoes", "sneaker"), Goods.ITEMS.sneaker)
	for i in rig.mesh.mesh.get_surface_count():
		var n: String = rig.mesh.mesh.surface_get_material(i).resource_name; var m := rig.mesh.get_surface_override_material(i) as StandardMaterial3D; if m == null: continue
		if not m.has_meta("own"): m = m.duplicate(); m.set_meta("own", true); rig.mesh.set_surface_override_material(i, m)
		if n == "shoes": m.albedo_color = sh.c
	if rig.lite: rig.lite.queue_free(); rig.lite = null; rig.until(0.0)
	for c in rig.skel.get_children(): if c.has_meta("worn"): rig.skel.remove_child(c); c.queue_free()
	for s in ["cap", "eyes", "wrist", "back", "neck", "ears"]: var id: String = GameState.worn.get(s, ""); if Goods.ITEMS.has(id) and not (R.has("jacket") and s in ["back", "neck"]): Goods._attach(rig, Goods.ITEMS[id].m, Goods.ITEMS[id].c)
	if high: HerLook.ponytail(rig, hair)
	if R.has("jacket"): HerLook.jacket(rig)
	for q in R.get("with", []): HerLook.gold(rig, q[0], q[1])
	rig.phone_col = Goods.ITEMS.get(GameState.worn.get("phone", "phone_a"), Goods.ITEMS.phone_a).c; if P.body: P.body._seen = ""; P.body._show()
# --- her page at the mirror, drawn by Salon.fill --------------------------------------------------------------------
static func page(S: Store, v: VBoxContainer) -> void:
	S._sub.text = "Look in the mirror. A and D turn you round. Here it costs nothing."; var H := her(); var P: Player = S.main.player
	var pick := func(title: String, L: Array, now: Variant, key: String) -> void:
		v.add_child(Style.label(title, 17, Style.MARI)); var f := HFlowContainer.new(); v.add_child(f)
		for q in L: var b := Style.button(q[1], 16, func(): H[key] = q[0]; Goods.dress(P); S.fill()); f.add_child(b); if str(q[0]) == str(now): b.add_theme_stylebox_override("normal", Style.box(Style.VERM, 5, 10))
	pick.call("Face", range(People.FACES).map(func(i): return [i, str(i + 1)]), int(H.f), "f"); pick.call("Skin", [["f0", "Even"], ["f1", "Soft"], ["f2", "Freckles"], ["f3", "Strong"], ["f4", "Warm"]], H.p, "p"); pick.call("Tone", range(People.TONES.size()).map(func(i): return [i, str(i + 1)]), int(H.t), "t")
	pick.call("Hair", HAIR.keys().map(func(k): return [k, HAIR[k]]), H.h, "h"); pick.call("Make-up", MARK.keys().map(func(k): return [k, MARK[k]]), H.m, "m")
	for q in WHO: if q[0] != "woman": v.add_child(Style.button("Play as " + q[1], 18, func(): be(q[0], P); S.fill()))
# --- the street ---------------------------------------------------------------------------------------------------
var fan: Interior.Person = null
var kids: Array = []                 # [walker, place beside you]
var stats := {"selfies": 0, "given": 0, "asked": 0}
var _f := 45.0
var _k := 110.0
var _age := 0.0
var _bub: Bubble
var _kst := ""                       # come, wait, happy, off
var _kt := 0.0
var _spot: Fair.Spot
var _off := Vector3.ZERO
func arrive() -> void: _fan_off(); _kids_off(); _f = randf_range(40, 90); _k = randf_range(90, 180)
func tick() -> bool: return false
func calm() -> bool:
	var P: Player = main.player; return main.state == main.PLAY and main.life.room == null and P.vehicle == null and not P.air and P.riding == null and P.rig.rag == null and not main.missions.talking() and not main.life.asking() and main.life.busy.is_empty() and main.traffic.law.stars() == 0 and not main.race.active() and Arena.now == null and P._swim < 0.1 and not main.arms.drawn()
func known() -> bool: return GameState.done.size() >= 2
func _near(d0: float, d1: float) -> Vector3:
	var p: Vector3 = main.player.global_position; var cy: float = main.cam.yaw; for i in 14: var a := cy + randf_range(-1.1, 1.1); var q := World.P.roadside(p + Vector3(sin(a), 0, cos(a)) * randf_range(d0, d1), 1.0 if i % 2 else -1.0, 1.0); var d := q.distance_to(p); if d > d0 * 0.8 and d < d1 * 1.3 and absf(World.P.height(q.x, q.z) - p.y) < 2.0: q.y = World.ground(q); return q
	return Vector3.INF
func come_fan() -> bool:
	var q := _near(11, 20); if q == Vector3.INF: return false
	var L: String = ["woman_tee", "man_tee", "woman_kurta", "man_shirt"][randi() % 4]; fan = Tales.who(self, null, q, 0.0, L); fan.rig.until(80); fan.pace = 2.4; _bub = Bubble.on(fan, 2.05); _age = 0.0; stats.asked += 1; _spot = Tales.use(fan, Vector3(0, 0.2, 0), "Take a selfie together", selfie); return true
func selfie() -> void:
	if fan == null or _age > 100.0: return
	_age = 100.0; var P: Player = main.player; var r := Vector3(cos(P.heading), 0, -sin(P.heading)); fan.position = P.global_position + r * 0.62; fan.go = Vector3.INF; fan.yaw = P.heading; fan.rotation.y = P.heading; fan.act = "greet"; fan.rig.speed = 0.0; P.rig.hold("phone"); P.play_act("selfie", 3.2); _bub.put("One, two, three!", 2.6); Sfx.play("click", -2, 1.4); stats.selfies += 1; GameState.count("selfie"); Deeds.add(1)
	get_tree().create_timer(3.3, false).timeout.connect(_after)
func _after() -> void:
	var r: CharacterRig = main.player.rig; if r._held_n == "phone": r.hold("")
	if is_instance_valid(_bub): _bub.put(["My mother will never believe this!", "Thank you! You are taller than on television."][randi() % 2], 3.0)
	if Settings.persist and randf() < 0.45: get_tree().create_timer(4.0, false).timeout.connect(func(): main.crowd_scenes.begin())      # the friends of the friend
func _fan_off() -> void:
	if fan and is_instance_valid(fan): fan.queue_free()
	fan = null
func come_kids() -> bool:
	var q := _near(12, 22); if q == Vector3.INF: return false
	for i in 2: var w: Kids.Walker = main.kids._walker(["man_tee", "woman_tee"][i], true, Color.WHITE, false); add_child(w); w.global_position = q + Vector3(i * 0.7, 0, 0); kids.append([w, 0.9 + i * 0.5])
	_kst = "come"; _kt = 0.0; _bub = Bubble.on(kids[0][0], 1.55); _spot = Tales.use(kids[0][0], Vector3(0, 0.2, 0), "Talk to the children", ask); return true
func ask() -> void:
	if kids.is_empty() or _kst in ["happy", "off"]: return
	main.life.ask("Two children", "Anna, akka, some money? We have not eaten since the morning.", [["Give them ₹20", give.bind(20)], ["Buy bread and bananas for them · ₹60", give.bind(60)], ["Bring them to the free school lunch", give.bind(0)], ["Not today", func(): main.life.close(); _kst = "off"; _kt = 0.0]])
func give(n: int) -> void:
	main.life.close(); if n > 0 and not main.life.pay(n, "For the children"): return
	stats.given += 1; Deeds.add({20: 1, 60: 3, 0: 3}[n]); GameState.count("give"); _kst = "happy"; _kt = 0.0; _bub.put({20: "Thank you! We share it!", 60: "Bananas! Real ones!", 0: "Rice and sambar? Every day? Truly?"}[n], 3.0); Sfx.play("coin", -6)
func _kids_off() -> void:
	for q in kids: if is_instance_valid(q[0]): q[0].queue_free()
	kids.clear(); _kst = ""
func _process(dt: float) -> void:
	if World.P == null or main.state != main.PLAY: return
	var P: Player = main.player; var p := P.global_position
	if fan == null: _f -= dt
	if fan == null and _f <= 0: _f = 20.0; if calm() and known() and GameState.hour > 7 and GameState.hour < 22 and come_fan(): _f = randf_range(170, 340)
	if fan:
		_age += dt; var d := fan.global_position.distance_to(p)
		if _age < 100.0:
			if d > 2.0 and _age < 40.0 and P.vehicle == null: fan.go = p + (fan.global_position - p).normalized() * 1.5; fan.pace = 2.6 if d > 5 else 1.4
			elif fan.go == Vector3.INF or d < 1.9: fan.go = Vector3.INF; fan.yaw = atan2(p.x - fan.position.x, p.z - fan.position.z); if _bub.text == "": _bub.put(["Excuse me! One selfie, please?", "It is you! It is really you! One photo?"][randi() % 2], 5.0); Voice.say(_bub.text, 44, fan.rig.tints.who.k.begins_with("woman"), 0.9, false)
		if _age < 100.0 and (_age > 26.0 or d > 45): _age = 104.0; _bub.put("Another time, then.", 2.5)
		if _age > 104.5 and fan.go == Vector3.INF: fan.go = fan.position + (fan.position - p).normalized() * 25.0; fan.pace = 1.4; fan.act = ""
		fan.position.y = lerpf(fan.position.y, _floor(fan.position), 1 - exp(-10 * dt)); if _age > 104.0 and (d > 28.0 or _age > 130.0): _fan_off()
	if kids.is_empty(): _k -= dt
	if kids.is_empty() and _k <= 0: _k = 30.0; if calm() and fan == null and GameState.hour > 8 and GameState.hour < 18.5 and not main.kids.danger(p) and come_kids(): _k = randf_range(300, 600)
	if kids.size() > 0:
		_kt += dt; if _kst != "off" and (main.kids.danger(kids[0][0].global_position) or P.vehicle or P.rig.punching()): _kst = "off"; _kt = 0.0
		for i in kids.size():
			var w: Kids.Walker = kids[i][0]; var a: float = main.cam.yaw + PI + (0.75 if i else -0.75); var to: Vector3 = p + Vector3(sin(a), 0, cos(a)) * 1.7; var v := 2.6; if _kst == "off" or _kst == "happy" and _kt > 3.2: to = w.global_position + (w.global_position - p) * Vector3(1, 0, 1).normalized() * 8.0; v = 3.4
			if _kst == "happy" and _kt <= 3.2: to = w.global_position
			var g := (to - w.global_position) * Vector3(1, 0, 1); var go := g.length() > 0.5; if go: w.global_position += g.limit_length(v * dt)
			w.global_position.y = lerpf(w.global_position.y, _floor(w.global_position), 1 - exp(-10 * dt)); var f := g if go else p - w.global_position; w.rotation.y = lerp_angle(w.rotation.y, atan2(f.x, f.z), 1 - exp(-8 * dt)); w.rig.speed = v if go else 0.0; w.rig.act = "" if go else ("cheer" if _kst == "happy" else "offer"); w.rig.animate(dt)
			if not go and _kst == "come": _kst = "wait"; _kt = 0.0; stats.asked += 1; _bub.put("Some money, please? For food?", 4.0)
		if _kst == "wait" and _kt > 22.0: _kst = "off"; _kt = 0.0
		if _kst in ["off", "happy"] and _kt > 9.0 or kids[0][0].global_position.distance_to(p) > 45: _kids_off()
func _floor(p: Vector3) -> float: var g := World.surface(p + Vector3.UP * 0.5, 0.8, 3.0); return g if g != INF and absf(g - p.y) < 1.2 else World.ground(p)

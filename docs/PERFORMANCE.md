# Performance

## Measured on a real PC, 1 January 2027, version 0.18.3
Ryzen 5 3400G with built-in Radeon Vega 11, 13.9 GB, 1920x1080, adaptive resolution and V-Sync off. Version 0.20.0 (towers, clearer faces) is not measured there yet.

| Place | Preset | Mode | Average FPS | Slowest second | 1% low | Longest picture (ms) | Seconds | Metres | Notes |
|---|---|---|---:|---:|---:|---:|---:|---:|---|
| chennai | LOW | standing | 55.0 | 43.7 | 17.1 | 258 | 60 | 0 | paused |
| chennai | LOW | walking | 52.0 | 37.9 | 19.7 | 140 | 60 | 254 |  |
| chennai | LOW | driving | 54.2 | 32.4 | 17.2 | 405 | 60 | 693 |  |
| chennai | MEDIUM | standing | 44.5 | 8.2 | 4.6 | 2361 | 60 | 0 | paused, window lost focus |
| chennai | MEDIUM | walking | 41.4 | 26.0 | 12.0 | 368 | 60 | 243 |  |
| chennai | MEDIUM | driving | 44.9 | 28.4 | 15.0 | 156 | 60 | 749 |  |
| kanyakumari | LOW | standing | 54.1 | 41.8 | 19.9 | 132 | 60 | 0 | window lost focus |
| kanyakumari | LOW | walking | 53.7 | 44.9 | 17.1 | 137 | 60 | 190 | route ended, new route, stuck, put back on the street |
| kanyakumari | LOW | driving | 50.0 | 10.9 | 7.6 | 1421 | 60 | 178 | route ended, new route, stuck, put back on the street |
| kanyakumari | MEDIUM | standing | 45.8 | 36.5 | 15.8 | 140 | 60 | 0 |  |
| kanyakumari | MEDIUM | walking | 40.9 | 15.8 | 11.3 | 279 | 60 | 174 | route ended, new route, window lost focus |
| kanyakumari | MEDIUM | driving | 36.6 | 23.7 | 11.2 | 160 | 60 | 164 | route ended, new route, stuck, put back on the street |
| nagercoil | LOW | standing | 55.4 | 43.5 | 21.7 | 156 | 60 | 0 |  |
| nagercoil | LOW | walking | 47.7 | 16.8 | 9.8 | 552 | 60 | 240 |  |
| nagercoil | LOW | driving | 66.9 | 52.9 | 22.3 | 218 | 60 | 753 |  |
| nagercoil | MEDIUM | standing | 47.7 | 34.7 | 19.0 | 144 | 60 | 0 |  |
| nagercoil | MEDIUM | walking | 55.1 | 37.2 | 25.0 | 140 | 60 | 437 | window lost focus, stuck, put back on the street |
| nagercoil | MEDIUM | driving | 57.2 | 43.7 | 28.9 | 98 | 60 | 668 |  |

## Measured frame rates

Target: a Ryzen 5 laptop without a graphics card, LOW at 30 FPS or more.

**Not measured yet.** Only numbers from a report of that laptop go here, never estimates or numbers from another computer.

## How to measure

Double-click `Measure FPS.bat` next to `INDIAVERSE.exe`. Close other programs, plug in the charger and leave mouse and keyboard alone.
It writes `INDIAVERSE-FPS.txt` beside the game after every run, so a test that is stopped early still leaves its finished runs.

By hand, for a part of it: `INDIAVERSE.exe -- --script=fps --places=chennai --presets=LOW --seconds=60`. The report is then in `%APPDATA%\Godot\app_userdata\INDIAVERSE\fps`, or in the folder given with `--out=`.

What `game/tests/fps.gd` does:

- Chennai, Kanyakumari and Nagercoil, each at LOW and MEDIUM, standing, walking and driving: 18 runs of 60 seconds, 5 seconds of settling before each.
- Adaptive resolution, automatic quality and V-Sync are off, because they hide a slow picture. Fullscreen, 10 in the morning, no rain, no attacks.
- Walking uses the normal pace of the W key. Driving is a car at up to 50 km/h that keeps its distance to traffic. The route of a place is always the same; traffic and people are not. Parked vehicles on the route are taken away first.
- It has its own save file. The player's save and settings are not written.

How to read the report: "Slowest second" is the lowest FPS over any full second. "1% low" is the FPS of the slowest hundredth of all pictures. "Metres" shows that the run really moved, and "Notes" says when something disturbed it, such as another window taking the focus.

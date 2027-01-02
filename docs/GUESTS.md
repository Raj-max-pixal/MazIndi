# People and cars from models made elsewhere

The owner of the project downloaded rigged people and cars himself (cgtrader) and says that their licences allow use in the game.
That was not checked again here. The raw files and the converted ones are **not** in this public repository, because such licences usually forbid passing the files on.
Where the files are missing, the game still runs: everybody keeps our own figure, and the cars fall back to our own models.

| What | Made by | Goes to |
|---|---|---|
| People | `tools/guest_people.py` with `guest_joints.py`, `guest_rig.py`, `guest_raster.py` | `game/assets/guests/<name>.glb` |
| Cars | `tools/guest_car.py` | `game/assets/guests/cars/<name>.glb` |
| Dolls in the clothes shop (an evening dress, a suit): figures without bones or painted faces | `tools/guest_doll.py` | `game/assets/guests/dolls/<name>.glb` |
| Who wears which | `game/scripts/guests.gd` | |

- Every person is put on our own skeleton, so that it walks, talks, sits and fights like everybody else. Skin and cloth change their colour.
- No face of a real person is used. One file had the face of an actor: only its clothes are used, with another head.
- The cars have no badges and no names of real makers. Their shape still looks like the real cars. Before the game is ever sold, somebody has to check that.

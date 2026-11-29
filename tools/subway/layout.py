"""Subway's layout as data: a closed deep-level metro station (the owner's concept v2, 2026-11-10;
/mnt/project-files/concepts/metro/v2/). Dev content until the owner makes it public.

Asymmetric. The Street team (end 0) starts in the ticket hall; the Tunnel team (end 1) starts in a cross-passage
between the two running tunnels east of the platforms. Teams swap ends at half time.

Metres, x west to east, z north (-) to south (+), y up. The levels are written as the concept has them (concourse
-10, platforms -18, track bed -18.9; the street level at 0 went in SW1, the owner 2026-11-15: "Ticket hall and
concourse should be one single level now"); build_map.py lifts them all by LIFT so the track bed is the game's floor
at 0.

ROOMS are walkable volumes: a box of air from its floor up `h` m (a ramp room's floor runs from `ya` at x0 to `yb` at
x1). Rooms that touch along an edge, with their air overlapping at least OPEN m, open into each other there; every
other edge of a room gets a wall, and every room a floor and a ceiling. A sealed edge (a train's side, the spiral
stair's well) is walled from the inside but for its `gaps` (from, to; or from, to, height: a doorway walled over).
BLOCKS are the cover, `h` m over the floor they stand on.
The links between the two levels: two escalators (-10 to -18), one spiral stair and one ordinary stair (a half
landing on the way), and two lifts (LIFTS) in a pair of shafts in the ticket hall.

Edit this file, then run `python3 tools/subway/build_map.py` to write data/maps/subway.json.
"""
from __future__ import annotations

G, C, P, T = 0.0, -10.0, -18.0, -18.9
LANDING = -14.0
TRAIN_IN = 2.4    # a car's height inside
TUNNEL_H = 3.2    # platform tunnels and running tunnels: 0.5 m over a car's roof
RUN_SPRING = 2.7  # where a running tunnel's arch springs over the track bed (RUN_VAULTS)
rooms: list[dict] = []
blocks: list[dict] = []


def room(name: str, area: str, x0: float, x1: float, z0: float, z1: float, y: float, yb: float | None = None,
         h: float = 3.0, seal: dict | None = None, ceil: bool = True, floor: bool = True, flat: bool = False,
         dress: str = "", vault: bool = False, opens: bool = False, doors: dict | None = None) -> None:
    """A room; a ramp room's ceiling follows its floor down in steps, or with `flat` stays level, `h` over its higher
    end (a short flight of steps under a tunnel's roof). A ramp room's `dress` names the model laid over its ramps
    (PropDressConfig, SET; SM2: an escalator bank or a stair), build_map.py writing it on each. A `vault` room has no
    ceiling of its own: its walls stop `h` over its floor, where its platform tunnel's vault (VAULTS) springs. One that
    `opens` (a space under a train's end) opens into its neighbours however low it is, where other rooms are walled off
    from those they overlap by less than a door. `doors` are doorways in an outer wall, by edge: (from, to, height),
    the wall going on over each (the street entrance: what stands in it is a block's)."""
    rooms.append(dict(name=name, area=area, x0=x0, x1=x1, z0=z0, z1=z1, ya=y, yb=y if yb is None else yb, h=h,
                      seal=seal or {}, ceil=ceil, floor=floor, flat=flat, dress=dress, vault=vault, opens=opens,
                      doors=doors or {}))


def block(kind: str, y: float, x0: float, x1: float, z0: float, z1: float, h: float, colour: int = 0,
          dress: str = "", facing: str = "", squeeze: bool = False, noise: str = "") -> None:
    """A cover block; `dress` names the model drawn in its box (PropDressConfig.models; SD1), else its box is drawn
    in its room's finish; `facing` (+x, -x, +z or -z) the world direction its model's front faces, else the field's
    middle (SM3: a bench's seat to the track; SM4: a booth's window to the platform's edge). Look only: the box
    stays what BBs, bodies and the bots meet. One bodies `squeeze` past (AUD2: the works wagons, a body's width and a
    few centimetres from the tunnel wall) is kept only a body's radius off the bots' grid (MapData.Block.squeeze).
    `noise` names the noisy prop it sounds as where that is not its kind's (NoiseConfig.SOUND_NAMES: the steel lockers
    are cabinets, which knock as hollow plastic; MapData.Block.noise, AUD1)."""
    assert facing in ("", "+x", "-x", "+z", "-z"), facing
    blocks.append(dict(kind=kind, y=y, x0=x0, x1=x1, z0=z0, z1=z1, h=h, colour=colour, dress=dress, facing=facing,
                       squeeze=squeeze, noise=noise))


# ---------------- The ticket hall and concourse, -10 m: one level (SW1) ----------------
# The owner (2026-11-15): "Ticket hall and concourse should be one single level now". The ticket hall stands on the
# concourse's level at its west end (the Street team's start): no street level, no escalators down to it, the old
# booking hall and west passage taken into the hall. From the street end, east: the spawns and the ticket office,
# the lifts' shafts, the gate line, the spiral stair's hole, then the concourse (upper) with the lower escalators.
HALL_H = 4.5
# The street entrance (the owner, 2026-11-21: "a station entrance/exit door just behind where the players start in the
# ticket hall ... an escalator/stairs going up to an outside street. The player shouldn't be able to go out to the
# street so maybe add a gate"): a doorway in the hall's street-end wall behind the Street team's spawns, shut by a
# folding gate. The stairs and escalator up to the street behind it are one model in a solid block (look only: the
# gate's plane is the block's face, so nothing passes it), lit by two lamps of its own (build_map.py lamps).
ENTRANCE = dict(x0=-66.5, x1=-55.0, z0=-2.4, z1=2.4, door_h=3.2, h=5.0)
room("hall", "Ticket hall", -55, -18, -10, 10, C, h=HALL_H,  # 20 m: seven gates a side
     doors={"w": [(ENTRANCE["z0"], ENTRANCE["z1"], ENTRANCE["door_h"])]})
block("wall", C, ENTRANCE["x0"], ENTRANCE["x1"], ENTRANCE["z0"], ENTRANCE["z1"], ENTRANCE["h"],
      dress="station_entrance", facing="+x")
ENTRANCE_LAMPS = [(-59.0, 0.0), (-63.9, 0.0)]   # (x, z) under its ceiling: over the stairs, inside the exit
block("wall", C, -55, -49, -10, -6.5, 3.0, dress="ticket_office")  # closed ticket office
block("container", C, -49, -46, 7.4, 10, 2.5, 0x8a8478, dress="kiosk")  # shuttered kiosk
block("cabinet", C, -55.0, -54.4, 2.5, 8.0, 2.0, dress="ticket_machine")
block("furniture", C, -48.5, -42.5, -10, -9.1, 1.1, dress="booking_counter")  # the old ticket counter, waist high
# Benches along the hall's walls, backs to the wall, out of the lanes (the owner, 2026-11-17: "add some more benches"):
# one by the spawn, one each side of the gate line's south end, one on the north wall past the gates.
HALL_BENCHES = [((-55.0, -54.4), (-6.3, -3.3), "+x"), ((-43.1, -40.1), (9.4, 10.0), "-z"),
                ((-37.4, -34.4), (9.4, 10.0), "-z"), ((-36.5, -33.5), (-10.0, -9.4), "+z")]
for (bx0, bx1), (bz0, bz1), bface in HALL_BENCHES:
    block("furniture", C, bx0, bx1, bz0, bz1, 0.8, dress="station_bench_long", facing=bface)
# Cable drums left from the works where the west passage was: cover along the hall's north wall (the concourse's
# pier and the north passage's mouth pier keep the line down it out of the passage).
block("crate", C, -31, -29, -10, -8.6, 1.8, dress="cable_drum")
block("crate", C, -25, -23, -8.4, -7.0, 1.8, dress="cable_drum")
# Ticket gates (the owner: lanes one person wide, paddle doors each side): a slim pedestal 0.49 m wide and 1.4 m along
# the lane, its reader at the street end, seven a side from the hall column to the wall with a 1 m lane between each
# two (the paddles across it are GatePaddles', look only: they swing open as anyone walks up).
# The gate line stands east of the lifts' shafts, between the hall and the spiral stair.
GATE_W, GATE_LANE = 0.49, 1.0
GATE_X = (-39.4, -38.0)
for zs in (-1, 1):
    for k in range(7):
        near = 0.5 + k * (GATE_W + GATE_LANE)
        block("cabinet", C, *GATE_X, *sorted((zs * near, zs * (near + GATE_W))), 1.0, dress="ticket_gate",
              facing="+x")
block("pillar", C, -39.2, -38.2, -0.5, 0.5, HALL_H)        # hall column in the gate line

# The spiral stair's well: 5 x 5 m in the hall floor past the gates, down to the south platform (the owner,
# 2026-11-15: "fix that so players can use it to get down to the platform"). Eight flights of a metre, one up each
# side in turn (build_map.py, SPIRAL): its foot opens south onto the platform at its south-east corner, its top
# lands in the same corner, where the rail round the hole has its gap.
SPIRAL = dict(x0=-33.0, x1=-28.0, z0=0.5, z1=5.5, flight=1.3, y0=P, y1=C, sides=8, top=HALL_H,
              dress="spiral_stair")  # the model over its flights and landings, not the core (SM2)
SPIRAL_WAY = (-29.4, -28.0)   # the gap at its foot onto the platform, and in the rail at its top (both south)
# The gap at its foot is a doorway as high as the platform's back wall (TUNNEL_H, under the vault's springing), the
# well's wall going on over it (the owner, 2026-11-17: "wall is glitched showing the below platform").
room("spiral", "Spiral stair", -33, -28, 0.5, 5.5, P, h=C - P + 0.01, ceil=False,
     seal={"n": [], "e": [], "w": [], "s": [(*SPIRAL_WAY, TUNNEL_H)]})
# Its foot walled off from the space under its flights (the owner, 2026-11-17: "at the bottom level there is an open
# space under the stairs, block this off"): a wall across the east side under the last flight, up to its underside.
block("wall", P, -29.45, -28.15, 3.9, 4.05, 3.0)
block("railing", C, -33.12, -27.88, 0.38, 0.5, 1.1)
block("railing", C, -33.12, -33.0, 0.5, 5.62, 1.1)
block("railing", C, -28.0, -27.88, 0.5, 5.62, 1.1)
block("railing", C, -33.0, SPIRAL_WAY[0], 5.5, 5.62, 1.1)
# The top landing's west edge, over the well (the south flights 3 to 4 m down): the owner, 2026-11-15, SW1.
block("railing", C, -29.57, -29.45, 4.05, 5.5, 1.1)
ESC_MID = 0.6     # an escalator bank's middle deck's half width: as wide as an escalator, as in the photos
ESC_LANE = 1.2    # each escalator, 1.2 m between its balustrades (two abreast, the owner 2026-11-12)

room("upper", "Concourse", -18, -6, -9.5, 9.5, C, h=4.0)
block("barrier", C, -14.0, -13.4, -5.6, -3.6, 1.1, dress="crowd_barrier")
block("barrier", C, -14.0, -13.4, 3.6, 5.6, 1.1, dress="crowd_barrier")
block("cabinet", C, -9.0, -7.6, -8.4, -7.0, 2.2, dress="help_point")  # help points / map boards
block("cabinet", C, -9.0, -7.6, 7.0, 8.4, 2.2, dress="help_point")
block("furniture", C, -17.4, -16.8, 5.5, 8.5, 0.8, dress="station_bench_long", facing="+x")  # bench
block("wall", C, -12.6, -11.4, -9.5, -6.9, 4.0)            # piers: break the passage-to-passage line
block("wall", C, -12.6, -11.4, 6.9, 9.5, 4.0)
block("container", C, -12.4, -10.4, -2.6, 2.6, 2.8, 0x8a8478, dress="kiosk_long")  # shut newsagent's kiosk between the
#                                                                escalator banks:
#                                                                no line from the lower hall up both flights
# Lower escalators: 8 m down to the lower hall between the platform tunnels.
room("esc_low", "Low escalators", -6, 10, -3, 3, C, P, h=2.8, dress="escalator_lower")
for z0, z1 in ((-3.0, -ESC_MID - ESC_LANE), (-ESC_MID, ESC_MID), (ESC_MID + ESC_LANE, 3.0)):
    block("barrier", None, -6, 10, z0, z1, 1.0, dress="escalator_lower")
room("npass", "North passage", -6, 20, -9.5, -6.5, C, h=3.0)
room("spass", "South passage", -6, 20, 6.5, 9.5, C, h=3.0)
# A pier at each passage's mouth on its inner side (SW1): with the mouths' lockers gone, it keeps the hall's west end
# from seeing down the passage past the mouth's corner; the mouth stays 2.2 m wide.
block("wall", C, -6.0, -5.4, -7.3, -6.5, 3.0)
block("wall", C, -6.0, -5.4, 6.5, 7.3, 3.0)
for zs in (-1, 1):
    a, b = sorted((zs * 9.5, zs * 7.7))
    c, d = sorted((zs * 8.3, zs * 6.5))
    # Lockers down each passage, one on each side (the owner, 2026-11-15: "remove some of the metal lockers to give
    # longer sight lines"; SW1 took out the pair at the passages' mouths and the pair at their east ends).
    block("cabinet", C, 1, 2.2, a, b, 2.0, dress="locker", noise="clank")
    block("cabinet", C, 7, 8.2, c, d, 2.0, dress="locker", noise="clank")
    block("crate", C, 16.5, 18, c, d, 1.2, dress="crate")
room("plant", "Plant room", 4, 18, -4, 4, C, h=3.5)
room("pdoor_n", "Plant room", 9.5, 11.5, -6.5, -4, C, h=2.2)
room("pdoor_s", "Plant room", 9.5, 11.5, 4, 6.5, C, h=2.2)
block("generator", C, 6, 8.5, -2.5, 0.5, 2.2, dress="fan_housing")             # fan housings
block("generator", C, 13, 15.5, -0.5, 2.5, 2.2, dress="fan_housing")
block("cabinet", C, 17.2, 18, -4, -2, 2.0, dress="switch_cabinet")
room("east", "Stair top", 20, 27, -9.5, 9.5, C, h=4.0)
block("crate", C, 22, 23.4, -4.8, -3.4, 1.4, dress="crate")
block("crate", C, 22, 23.4, 3.4, 4.8, 1.4, dress="crate")
block("barrier", C, 24.6, 25.2, -9.5, -7.5, 1.1, dress="crowd_barrier")
block("barrier", C, 24.6, 25.2, 7.5, 9.5, 1.1, dress="crowd_barrier")
# The stair: one ordinary staircase, -10 to -18, two flights and a half landing.
room("stair1", "Stair", 27, 35, -1.6, 1.6, C, LANDING, h=3.0, dress="platform_stair")
room("landing", "Stair landing", 35, 37.5, -1.6, 1.6, LANDING, h=3.0)
room("stair2", "Stair", 37.5, 45.5, -1.6, 1.6, LANDING, P, h=3.0, dress="platform_stair")

# ---------------- Platforms, -18 m, and the track bed, -18.9 m ----------------
# Each platform shares one deep-level tunnel with its track, London style (owner, 2026-11-12: "curved ceilings for the
# platforms"): the platform's back wall and the trackside wall rise to TUNNEL_H over the platform, and a barrel vault
# VAULT_RISE m high spans the two (VAULTS; build_map.py builds it, StationSurface draws it curved). Each vault's `y`
# is where it springs, its `low` a standing car's ceiling: the air over a car's roof is the vault's too.
VAULT_RISE = 2.5
VAULTS = [dict(name="north", x0=-52, x1=50, z0=-12.5, z1=-5.5, y=P + TUNNEL_H, low=P + TRAIN_IN, rise=VAULT_RISE,
               style="track"),
          dict(name="south", x0=-52, x1=50, z0=5.5, z1=12.5, y=P + TUNNEL_H, low=P + TRAIN_IN, rise=VAULT_RISE,
               style="track")]
# Both platforms level all the way to their tunnel's end (the owner, 2026-11-17: "Platforms have ramps. remove them";
# the north one ran down a ramp to the track at its east end): onto the track a body drops over the edge and climbs
# back up, as anywhere along it.
room("plat_n", "North platform", -52, 50, -9, -5.5, P, h=TUNNEL_H, vault=True)
room("plat_s", "South platform", -52, 50, 5.5, 9, P, h=TUNNEL_H, vault=True)
# The track pits, 0.9 m under the platforms: no steps up (owner, 2026-11-10, CL1: "remove the trackside stairs"), a
# body climbs out over a platform's edge (VaultConfig climb_depth) and drops back down; bots take the same links.
TRACK_H = TUNNEL_H + 0.9
TRACK_Z = 10.75      # each track's middle line (z, the south one; the north one at -TRACK_Z): station_dress.LINES
TRACK_WALL_Z = 12.5  # the tunnel wall's face beside each track (z, the south one; the north one at -TRACK_WALL_Z)
# How much further a track bed's floor runs in under its tunnel wall than build_map.py's GROW (AUD2, unseen): with
# GROW alone the north track's floor edge lies on a row of the bots' grid's cell centres, and the grid's 32-bit
# rounding left that row without floor, so it stamped a drop 9 cm inside the wall's face, whose clearance shut the
# one-cell lane past the works wagons. Both tracks alike (the south edge stays between two rows either way).
UNDER_WALL = 0.01


def track(name: str, area: str, x0: float, x1: float, z_edge: float, z_wall: float) -> None:
    """A stretch of track from x0 to x1 between the platform's edge (z_edge) and the tunnel wall (z_wall)."""
    lo, hi = sorted((z_edge, z_wall))
    room(name, area, x0, x1, lo, hi, T, h=TRACK_H, vault=True)


track("track_n_w", "North track", -52, -44, -9, -TRACK_WALL_Z)
track("track_n_e", "North track", 16, 50, -9, -TRACK_WALL_Z)
track("trench", "South track", -52, 30, 9, TRACK_WALL_Z)
# A car's door holes' half width (train.py DOOR_HW): wide doors, as the owner's photos (1.6 m).
DOOR_HW = 0.8
# North train: four cars standing at the north platform, five doors open; the middle pair not coupled through.
NDOORS = [-38.3, -19.7, -11.8, -1.2, 10.3]
room("train_n", "North train", -44, 16, -12.5, -9, P, h=TRAIN_IN,
     seal={"n": [], "e": [], "w": [], "s": [(x - DOOR_HW, x + DOOR_HW) for x in NDOORS]})
TRAIN = 0x8c8e8a
GANGWAY = 1.2    # the open gangway between coupled cars, on the train's middle line (as wide as the cab's door)
for x in (-29, 1):
    block("container", P, x - 0.15, x + 0.15, -12.5, -10.75 - GANGWAY / 2, TRAIN_IN, TRAIN)   # car ends, a gangway
    block("container", P, x - 0.15, x + 0.15, -10.75 + GANGWAY / 2, -9.0, TRAIN_IN, TRAIN)
block("container", P, -14.15, -13.85, -12.5, -9.0, TRAIN_IN, TRAIN)             # not coupled through
# South train: two cars standing half in the south running tunnel; its east cab door is the way through.
SDOORS = [35.7, 47.2]
room("train_s", "South train", 30, 60, 9, 12.5, P, h=TRAIN_IN,
     seal={"n": [(x - DOOR_HW, x + DOOR_HW) for x in SDOORS], "s": [], "w": [], "e": [(10.15, 11.35)]})
block("container", P, 44.85, 45.15, 9.0, 10.15, TRAIN_IN, TRAIN)
block("container", P, 44.85, 45.15, 11.35, 12.5, TRAIN_IN, TRAIN)
block("cabinet", P, 39, 40.5, 10.15, 11.35, 1.7, dress="tool_cart")   # tool carts in the aisle
block("cabinet", P, 52, 53.5, 10.15, 11.35, 1.7, dress="tool_cart")

# The trains' cars (SM1, tools/blender/maps/train.py): each train's room in 15 m cars from its west end, its platform
# side, and what stands at each joint from west to east: a cab front ("cab", "cab_open": its door the way out), an open
# gangway, a blank car end ("blank") or, where a train stands uncoupled, a blank end with its outside drawn ("outer").
# Each car's doors stand DOOR_AT along it, those in NDOORS and SDOORS open; the rest are shut.
CAR = 15.0
DOOR_AT = (2.2, 5.7, 9.3, 12.8)
TRAINS = [
    dict(room="train_n", platform="s", doors=NDOORS, joints=("cab", "gangway", "blank", "gangway", "cab")),
    dict(room="train_s", platform="n", doors=SDOORS, joints=("outer", "gangway", "cab_open")),
]
# The trains' worn ceiling lamps that flicker (the owner, 2026-11-12: "some of the lights flicker"), by their order
# along each train's room (build_map.py lamps(): one over each half car): the north train's second car's west half and
# third car's east half, the south train's first car's east half. Their cars' strips flicker with them (TrainView).
FLICKER = {"train_n": (2, 5), "train_s": (1,)}
# The platform side's windows are see-through glass (the owner, 2026-11-12: "can the player see through them?"): a
# `glass` block in each window's hole in the side (build_map.py cuts it from the wall), which stops BBs and bodies but
# not the eye, so bots see through it too; the far side's stay dark, the cars standing against the tunnel wall. As
# train.py draws them, along a car from its middle: a window a bay between the doors (WIN_Y over the floor), and in
# each shut door a window a leaf (DOOR_WIN_Y), DOOR_WIN from its door's middle.
WIN_Y = (0.85, 1.95)
DOOR_WIN_Y = (0.95, 2.0)
DOOR_WIN = ((-0.67, -0.096), (0.096, 0.67))


def car_windows() -> list[tuple[float, float]]:
    """The windows between a car's doors, (x0, x1) from its middle (train.py windows())."""
    half = CAR / 2 - 0.15
    edges = [-half] + [e for d in DOOR_AT for e in (d - CAR / 2 - DOOR_HW, d - CAR / 2 + DOOR_HW)] + [half]
    out = []
    for a, b in zip(edges[::2], edges[1::2]):
        inset = 0.22 if b - a > 1.8 else 0.18
        out.append((round(a + inset, 3), round(b - inset, 3)))
    return out

# Longitudinal seats under each side's windows, a block a bay (the stretches between the doors), as low cover: what
# you see is what you hit. A bay with a tool cart in it has none (the cars are being worked on), so the aisle past the
# cart stays a metre wide each side.
SEAT_H = 0.45
SEAT_D = 0.52   # deeper seats, the backrest the same (the owner, 2026-11-12: "slightly longer")
SEAT_IN = 0.06       # a seat's ends stand this far in from its bay's (the screens and poles by the doors)
CART_CLEAR = 0.3     # no seats in a bay a cart stands within this of


def seat_bays() -> list[tuple[float, float]]:
    """The stretches of a car's sides between its door holes and its ends (from its west end)."""
    edges = [0.15] + [e for d in DOOR_AT for e in (d - DOOR_HW, d + DOOR_HW)] + [CAR - 0.15]
    return [(edges[i], edges[i + 1]) for i in range(0, len(edges), 2)]


def _seats() -> None:
    carts = [b for b in blocks if b["dress"] == "tool_cart"]
    for tr in TRAINS:
        rm = next(r for r in rooms if r["name"] == tr["room"])
        n = round((rm["x1"] - rm["x0"]) / CAR)
        for k in range(n):
            x0 = rm["x0"] + k * CAR
            for a, b in seat_bays():
                xa, xb = x0 + a + SEAT_IN, x0 + b - SEAT_IN
                if any(c["x0"] < xb + CART_CLEAR and c["x1"] > xa - CART_CLEAR and rm["z0"] < c["z0"] < rm["z1"]
                       for c in carts):
                    continue
                for z_wall, inward in ((rm["z0"] + 0.15, 1), (rm["z1"] - 0.15, -1)):
                    za, zb = sorted((z_wall, z_wall + inward * SEAT_D))
                    dress = "train_seat" if xb - xa > 1.6 else "train_seat_short"
                    block("furniture", P, round(xa, 3), round(xb, 3), round(za, 3), round(zb, 3), SEAT_H,
                          dress=dress)


_seats()
# Under each end of a train (owner, 2026-11-12: "model the wheels"): the car's floor stands on its underframe, a space
# UNDER_H tall over the track runs in under it to the first bogie, which stands on the rails as a block of its own
# (low cover nobody walks into; BBs fly in under the coupler); the floor slab goes on past it. The space is a track
# room of its own, no ceiling (the car's floor is its roof), its area the track's beyond the end.
UNDER_H = 0.75       # the underframe's foot over the track bed (a 0.6 m wheel on its rail stands under it)
COUPLER_ZONE = 0.9   # from the train's end in to its bogie: the coupler's
BOGIE_L = 2.7        # a bogie's length (its 1.9 m wheelbase and its wheels) and width
BOGIE_W = 2.4
BOGIE_FOOT = 0.11    # its wheels' flanges, 3 cm under the rails' top (station_dress: rails 0.14 over the bed)
UNDER_D = COUPLER_ZONE + BOGIE_L + 0.25
UNDER_ENDS = [("train_n", "w", "North track"), ("train_n", "e", "North track"), ("train_s", "w", "South track"),
              ("train_s", "e", "South tunnel")]
for name, side, area in UNDER_ENDS:
    rm = next(r for r in rooms if r["name"] == name)
    zc = (rm["z0"] + rm["z1"]) * 0.5
    s = 1 if side == "w" else -1
    end = rm["x0"] if side == "w" else rm["x1"]
    room(name + "_under_" + side, area, *sorted((end, end + s * UNDER_D)), rm["z0"], rm["z1"], T, h=UNDER_H,
         ceil=False, opens=True)
    bx0, bx1 = sorted((end + s * COUPLER_ZONE, end + s * (COUPLER_ZONE + BOGIE_L)))
    block("cabinet", T + BOGIE_FOOT, bx0, bx1, zc - BOGIE_W / 2, zc + BOGIE_W / 2, UNDER_H - BOGIE_FOOT,
          dress="train_bogie")
# Between the platform tunnels.
room("lowc", "Lower hall", 10, 22, -4, 4, P, h=3.5)
for x in (11.5, 18.5):
    room("lcdoor", "Lower hall", x, x + 2.5, -5.5, -4, P, h=2.4)
    room("lcdoor", "Lower hall", x, x + 2.5, 4, 5.5, P, h=2.4)
block("furniture", P, 15, 17, -0.4, 0.4, 0.8, dress="station_bench")
block("cabinet", P, 21.2, 22, -1, 1, 2.0, dress="switch_cabinet")
room("midp", "Mid passage", -22, -19, -5.5, 5.5, P, h=3.0)
room("ecross", "East passage", 45.5, 48.5, -5.5, 5.5, P, h=3.0)
room("liftp", "Lift landing", -50, -38, -5.0, -1.2, P, h=3.0)
room("liftp_door", "Lift landing", -46, -42, -5.5, -5.0, P, h=2.6)
room("liftp_w", "Lift landing", -50, -46.5, -1.2, 5.5, P, h=3.0)
# Platform cover: break the 100 m platforms into lanes; the long lines live on this level only.
for zs in (-1, 1):
    edge = sorted((zs * 9, zs * 7.1))
    back = sorted((zs * 7.7, zs * 5.5))
    wall = sorted((zs * 6.1, zs * 5.5))
    face = "+z" if zs > 0 else "-z"                         # the booths' windows look out to the platform's edge
    block("hoarding", P, -4, -1, *edge, 2.4, dress="works_hoarding")  # works chicane at the platform middle
    block("shed", P, 4, 6, *back, 2.6, dress="staff_booth", facing=face)  # booth
    block("crate", P, 28, 29.4, *sorted((zs * 9, zs * 7.8)), 1.4, dress="crate")
    # The south one stands west of the spiral stair's foot (SPIRAL_WAY), the doorway between it and the booth.
    block("crate", P, *((-31.8, -30.4) if zs > 0 else (-30, -28.6)), *back, 1.4, dress="crate")
    block("hoarding", P, -34, -32, *edge, 2.4, dress="works_hoarding_short")
    block("shed", P, -27, -25.4, *back, 2.6, dress="staff_booth_mid", facing=face)
    block("hoarding", P, 30, 32, *sorted((zs * 9, zs * 6.6)), 2.4, dress="works_hoarding_deep")
    block("shed", P, 34, 35.6, *sorted((zs * 6.5, zs * 5.5)), 2.6, dress="staff_booth_small", facing=face)
    for x in (-40, -10, 24):
        block("furniture", P, x - 1, x + 1, *wall, 0.8,    # benches, backs to the wall, seats to the track
              dress="station_bench", facing=face)
block("barrier", P, 38, 40, -7.4, -5.5, 1.3, dress="tunnel_segments")  # stacked tunnel lining segments
block("cabinet", P, 48.6, 49.4, -7.5, -6.6, 2.2, dress="signal_cabinet")  # signal cabinet at the tunnel mouth
# The works vehicles and the buffer stops stand centred on their track (TRACK_Z), their wheels on the running rails
# (owner, 2026-11-12), leaving a way past each side.
block("skip", T, -18, -16, TRACK_Z - 1.0, TRACK_Z + 1.0, 2.7, dress="skip_wagon", squeeze=True)  # spoil skips on wagons
block("skip", T, -2, 0, TRACK_Z - 1.0, TRACK_Z + 1.0, 2.7, dress="skip_wagon", squeeze=True)
block("skip", T, 6, 8, TRACK_Z - 1.0, TRACK_Z + 1.0, 2.7, dress="skip_wagon", squeeze=True)
# Signal cabinets beside the south track's skips, so no way past them is an 80 m sight line (the field's 60 m rule,
# which the old staggered skips kept): the track's middle stays open between them. The west pair stands clear of the
# wide poster on the wall behind (x -20.05..-13.95).
block("cabinet", T, -13.7, -12.9, 9.0, 9.9, 2.2, dress="signal_cabinet", facing="+z")
block("cabinet", T, -13.7, -12.9, 11.6, 12.5, 2.2, dress="signal_cabinet", facing="-z")
block("cabinet", T, 8.2, 9.0, 9.0, 9.9, 2.2, dress="signal_cabinet", facing="+z")
block("cabinet", T, -46.5, -45, -TRACK_Z - 0.85, -TRACK_Z + 0.85, 1.2, dress="platelayer_trolley",
      squeeze=True)  # trolley
block("container", T, 36, 40, -TRACK_Z - 1.0, -TRACK_Z + 1.0, 2.6, 0x7d7a72,
      dress="engineering_wagon", squeeze=True)  # left on the north track
block("cabinet", T, 44.6, 45.4, -9.9, -9.0, 2.2, dress="signal_cabinet", facing="-z")  # either side of the north
block("cabinet", T, 44.6, 45.4, -12.5, -11.6, 2.2, dress="signal_cabinet", facing="+z")  # track: no 80 m line past
block("barrier", T, -52, -51.5, -TRACK_Z - 1.15, -TRACK_Z + 1.15, 1.2, dress="buffer_stop",
      facing="+x")  # the west end is a dead end
block("barrier", T, -52, -51.5, TRACK_Z - 1.15, TRACK_Z + 1.15, 1.2, dress="buffer_stop", facing="+x")

# ---------------- Running tunnels east, -18.9 m (Tunnel team's start) ----------------
# Each running tunnel is arched to follow a car's rounded roof (owner, 2026-11-12: "curved/arched to closely match the
# shape of the trains"): straight sides to RUN_SPRING over the track bed, 1.8 m over a car's floor where its sides
# lean in, then an arch to the old roof, 0.5 m over a car's crown and about 0.15 m clear of its shoulders (SM1's car:
# 1.55 m from its middle at 1.95 m over its floor, 1.3 m at 2.4 m). Its west end opens onto its platform tunnel.
# Past their east ends both run on round a curve out of sight, away from each other (the owner, 2026-11-17: "create a
# tunnel that curves into the distance and continues the train tunnels instead of having just a wall"), look only: a
# steel grille shuts each where its wall stood (StationDressing.TunnelBend, fixtures.bend_ends).
BEND = dict(radius=40.0, angle=60.0)
# Each running tunnel's sides (z, the south one's; the north one's mirrored): 3.9 m across, centred on its track, so a
# car (1.72 m a side) has about 0.23 m clear each side through the mouth and along it (the owner, 2026-11-17: "the
# tunnel mouth needs to have slightly more gap on the sides between it and the train"; it was 3.6 m, 5 cm on the
# platform side).
RUN_Z0, RUN_Z1 = TRACK_Z - 1.95, TRACK_Z + 1.95
RUN_VAULTS = [dict(name="north_run", x0=50, x1=82, z0=-RUN_Z1, z1=-RUN_Z0, y=T + RUN_SPRING, low=P + TRAIN_IN,
                   rise=TUNNEL_H + 0.9 - RUN_SPRING, style="tunnel", finish="lining", mouth="west",
                   bend=dict(BEND, turn=-1)),
              dict(name="south_run", x0=50, x1=82, z0=RUN_Z0, z1=RUN_Z1, y=T + RUN_SPRING, low=P + TRAIN_IN,
                   rise=TUNNEL_H + 0.9 - RUN_SPRING, style="tunnel", finish="lining", mouth="west",
                   bend=dict(BEND, turn=1))]
VAULTS += RUN_VAULTS
room("run_n", "North tunnel", 50, 82, -RUN_Z1, -RUN_Z0, T, h=RUN_SPRING, vault=True)
# The south train's open cab door stands 0.9 m over the track: no steps, a body climbs up into it from the track
# (VaultConfig climb_depth: the car's floor runs on behind the doorway) and drops back down (owner, 2026-11-12).
room("run_s", "South tunnel", 60, 82, RUN_Z0, RUN_Z1, T, h=RUN_SPRING, vault=True)
# Where the south train stands half in its tunnel, the tunnel's sides clear of the car's: a slot each side of it.
room("run_s_in", "South tunnel", 50, 60, RUN_Z0, 9, T, h=RUN_SPRING, vault=True)
room("run_s_out", "South tunnel", 50, 60, 12.5, RUN_Z1, T, h=RUN_SPRING, vault=True)
room("xpass", "Cross passage", 74, 77, -RUN_Z0, RUN_Z0, T, h=2.6)
block("cabinet", T, 60.5, 61.8, -TRACK_Z - 0.85, -TRACK_Z + 0.85, 1.2, dress="platelayer_trolley_short",
      squeeze=True)  # trolley
block("crate", T, 69.5, 70.9, -TRACK_Z - 0.7, -TRACK_Z + 0.7, 1.4, dress="cable_drum_small")  # between the rails
block("container", T, 55, 59, -TRACK_Z - 0.9, -TRACK_Z + 0.9, 2.2, 0x7d7a72, dress="ballast_wagon",
      squeeze=True)  # ballast wagons
block("container", T, 64.5, 68.5, -TRACK_Z - 0.9, -TRACK_Z + 0.9, 2.2, 0x7d7a72, dress="ballast_wagon", squeeze=True)
block("cabinet", T, 66, 68, TRACK_Z - 0.85, TRACK_Z + 0.85, 1.2, dress="platelayer_trolley_long", squeeze=True)

# ---------------- The lifts (MT2) ----------------
# Two shafts side by side, x -46.3 to -40.8 and z -1.2 to 1.2, their walls SHAFT_T thick and a partition between,
# from a pit under the platforms up to the ticket hall's ceiling; build_map.py cuts them out of the shell and walls
# them, a door in the north wall at each stop. Each car runs in its well (inside the walls), its doors facing north
# (-z) onto the ticket hall and the lift landing. Two stops since SW1 (the owner, 2026-11-15: "adjust the elevator so
# it only goes between two levels"): 8 m in LiftConfig.floor_time, 4 s, 2 m/s as a station lift runs. One car waits
# at the hall, the other at the platforms.
SHAFT = dict(x0=-46.3, x1=-40.8, z0=-1.2, z1=1.2, pit=0.5, top=C + HALL_H)
SHAFT_T = 0.3
LIFT_DOOR_W = 1.1    # each car's door, centred on its well
LIFT_DOOR_H = 2.1
LIFTS = [dict(name="west", x0=-46.0, x1=-43.7, start=C), dict(name="east", x0=-43.4, x1=-41.1, start=P)]
LIFT_STOPS = [P, C]
LIFT_STOP_NAMES = ["Platforms", "Ticket hall"]

# ---------------- Ends, flags, lanes ----------------
SPAWN_Y_W = C                                         # the Street team starts in the ticket hall (SW1)
SPAWNS_W = [(x, z) for x in (-52.6, -50.6) for z in (-4.5, -1.5, 1.5, 4.5)]
SPAWNS_E = [(75.5, z) for z in (-7.5, -5.4, -3.2, -1.1, 1.1, 3.2, 5.4, 7.5)]
DEAD_W = [(x, z) for x in (-53.6, -52.8) for z in (6.4, 7.2, 8.0, 8.8)]          # the hall's south-west corner
DEAD_E = [(x, z) for x in (80.4, 81.2) for z in (-12.0, -11.2, -10.4, -9.6)]    # the north tunnel's blocked end
# Forward spawns (RS1, 2026-11-17): where a hit player may come back mid-round besides the start, by name and floor
# (the level's height the floor is found nearest): the Street team's concourse and lift landing, the Tunnel team's
# east passage, the south train's east end and the north tunnel. A place may carry its spots' half spacing (x, z m;
# 0.5 each, 1 m apart, when it doesn't). BS1 (the owner, 2026-11-29): the Tunnel team's three spread round both bomb
# sites, 2 m apart where the floor allows, so respawned defenders don't come back as one bunch (the north platform's
# east end, 1 m apart beside the east passage, sent both back to the same two posts).
FORWARD_W = [("Concourse", -15.0, 0.0, C), ("Lift landing", -44.0, -3.2, P)]
FORWARD_E = [("East passage", 47.4, -0.2, P, 0.5, 2.5), ("South train east", 49.9, 10.8, P, 1.0, 0.5),
             ("North tunnel", 52.9, -10.7, T, 1.0, 1.0)]
# MB1: flag B stands on the north platform, between its east hoarding and booth (it stood on the stair's half landing,
# 8 m from A: one fight at the stair top decided every round). The two poles are now a platform apart, each 12 m from
# a lower-hall door, the east passage the defenders' way between them and the stair the attackers' way in behind both.
FLAGS = [(33.5, 10.75, P), (33.0, -7.8, P)]    # A in the south train's first car, B on the north platform
POLE_HEIGHT = 2.1                                     # the poles drawn this tall: a car is 2.4 m inside
# Plant The Bomb, the sites, A first, each (x, z, floor, radius m). BS1 (the owner's pick, 2026-11-29): A inside the
# south train's first car beside flag A, its ring the car's width (in at the car's open door from the platform or along
# the train from the second car's), and B on the north track bed
# west of the engineering wagon, a step down off the platform. Until BS1 both stood on the platforms just east of the
# lower hall's doors, their 3.5 m rings out over the platform edge, one short walk apart for the defenders: they held
# both from one huddle and the bots' attackers took 58 % of rounds. (Also tried: A in the first car, whose one door was
# a funnel no carrier got through; both in the hoardings' chicane in sight of the tunnel mouths, 26 %; the stair top and
# the south train, 63 %; the platforms' far ends, 32 %.)
BOMB_SITES = [(37.0, 10.75, P, 1.6), (32.5, -10.75, T, 1.75)]
OT_FLAG = (12.0, 2.4, P)                              # the lower hall's west end
# Bots' lanes, Street end to Tunnel end: (x, z, y) points on the floor. Each ends by the flags, not in the tunnel: a
# defender (Attack / Defend, the Tunnel team) holds its lane's last point or the one before (RoundPlanner), so the last
# two are its posts. The Tunnel team walks out of the tunnel to its lanes' ends.
# A point on a flight's ramp stands on a cell's centre of the bots' grid (x on an odd tenth: the grid's 0.2 m cells sit
# on whole cells), or the field's on-floor check reads the ramp's height a tenth of a metre along.
# MB1: n takes the lifts to the lift landing and the north platform's whole length past the north train to flag B
# (posts: the lower hall's north doors and B's east side); m the lower escalators, the lower hall and the south
# platform to train A's doors (its posts); s the south passage and the stair (posts: the half landing and the stair's
# foot, between the two flags).
# SW1 (the owner, 2026-11-15, his pick of concept A): two more, through the parts nobody walked. np down the north
# passage to the stair and the east passage (posts: the stair's lower flight and the east passage); sp down the spiral
# stair to the south platform's west end, through the mid passage to the north platform and the lower hall to flag B.
# Each lane has a point either side of the field's middle (x 11.95, between the two ends' spawns), about equally deep.
# BS1 (2026-11-29): the posts spread round both bomb sites, no two lanes ending on one spot (n, sp and the old s ended
# on B's east side or the stair's foot, so the defenders stood in two huddles): n the lower hall's north door and the
# platform west of B; m the lower hall's south door and the south train east of A; s the half landing and the east
# passage's south side; sp the north platform east of B and the track bed beyond it; np as before.
LANES = {
    "n": [(-50, -3, C), (-44.85, -2.6, C), (-44.85, -2.8, P), (-44, -5.25, P), (-44, -7.3, P), (-20.5, -7.0, P),
          (-7, -6.3, P), (7.5, -7.0, P), (16.4, -7.3, P), (19.9, -4.7, P), (27.5, -7.0, P)],
    "m": [(-50, 0, C), (-44, 2.5, C), (-38.7, 1.49, C), (-24, 1.2, C), (-19, 1.2, C), (-10, 0, C), (-5, 1.2, C),
          (1.9, 1.2, -14.0), (9, 1.2, -17.5), (13, 2, P), (19.7, 4.7, P), (26, 7.2, P), (24.0, 7.3, P), (44.0, 10.75, P)],
    "s": [(-50, 3, C), (-44, 4.5, C), (-38.7, 4.47, C), (-30, 7.5, C), (-10, 6, C), (-5, 8, C), (4, 7.2, C),
          (11, 7.8, C), (19, 7.5, C), (23.5, 6.5, C), (26, 0.5, C), (30.9, -0.5, -12.0), (36.2, -1.0, LANDING),
          (47.0, 4.0, P)],
    "np": [(-50, -4.5, C), (-38.7, -4.47, C), (-24, -6.0, C), (-14, -8.0, C), (-4, -7.2, C), (4.5, -7.2, C),
           (10, -8.5, C), (16, -8.0, C), (23.5, -6.5, C), (26, 0.5, C), (30.9, -0.5, -12.0), (36.2, -1.0, LANDING),
           (41.5, 0, -16.0), (46.5, -4.0, P)],
    "sp": [(-50, 1.5, C), (-38.7, 2.98, C), (-28.7, 6.6, C), (-28.7, 6.6, P), (-21, 7.2, P), (-20.5, 0, P),
           (-20.5, -6.8, P), (-8, -6.5, P), (7.5, -6.8, P), (16.4, -3.0, P), (20, -1.0, P), (42.5, -7.3, P),
           (41.5, -10.75, T)],
}

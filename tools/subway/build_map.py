"""Writes data/maps/subway.json from tools/subway/layout.py (the layout as data). Run from anywhere:

    python3 tools/subway/build_map.py

The rooms become the station's shell: a floor slab under each (a ramp room's floor as wedges a SEG m long), a
ceiling over it, and a wall along every edge that opens into no other room, lintels and risers where two rooms of
different heights meet. Every shell box is then cut back out of every room's air, and no box is left inside another.
The lift shafts (layout.SHAFT, MT2) are cut out of the shell whole and walled, a door at each stop; their cars are
the map's `lifts`, which the game moves.
The JSON is the map file the game reads (game/map/map_data.gd).
"""
from __future__ import annotations

import json
import math
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import layout as L  # noqa: E402
import fixtures  # noqa: E402
import station_dress  # noqa: E402

OUT = os.path.join(HERE, "..", "..", "data", "maps", "subway.json")
LIFT = -L.T          # the track bed is the game's floor at 0
FT = 0.3             # slab and wall thickness
SEAL_T = 0.15        # a sealed edge's wall (a train's side, the spiral's well), inside its room
OPEN = 1.9           # rooms whose air overlaps this much along a shared edge open into each other
SEG = 2.0            # a ramp room's floor and ceiling in pieces this long
EPS = 1e-6
SLACK = 0.02         # boxes overlapping less than this on an axis don't clash
GROW = 0.01          # each floor and ramp grown this much a side
EYE_FACING_EAST = -math.pi / 2
EYE_FACING_WEST = math.pi / 2

FORWARD_SPOTS = [(-0.5, -0.5), (0.5, -0.5), (-0.5, 0.5), (0.5, 0.5)]   # a forward spawn's four spots, 1 m apart (RS1)
SHAFT_COLOUR = 0x9c978d   # the shafts' walls, as MT1's shut shaft
# Nothing hung on a shaft's face this near a lift's door (m beside each jamb: its call button 0.3 m out, LiftConfig
# .call_beside, and its plate), nor this far out from the face (the owner, 2026-11-17: a poster over a lift door).
LIFT_DOOR_CLEAR = 0.45
LIFT_DOOR_FRONT = 0.1
HEMI_SKY = 0xdfe6ec       # the fill's colours (sRGB, LightingConfig.override_fill_*): a cool white, no warm bounce
HEMI_GROUND = 0xc9cdd0


def r(v: float) -> float:
    return round(v + 0.0, 3)


# ---------------- Room geometry ----------------

def floor_at(rm: dict, x: float) -> float:
    if rm["ya"] == rm["yb"]:
        return rm["ya"]
    t = (x - rm["x0"]) / (rm["x1"] - rm["x0"])
    return rm["ya"] + (rm["yb"] - rm["ya"]) * min(1.0, max(0.0, t))


def is_ramp(rm: dict) -> bool:
    return rm["ya"] != rm["yb"]


def floor_span(rm: dict, a: float, b: float, axis: str) -> tuple[float, float]:
    """The room's floor's lowest and highest over [a, b] along `axis` (x or z)."""
    if axis == "z" or not is_ramp(rm):
        if axis == "z" and is_ramp(rm):
            raise ValueError("a z edge piece of a ramp room needs its x")
        return rm["ya"], rm["ya"]
    fa, fb = floor_at(rm, a), floor_at(rm, b)
    return min(fa, fb), max(fa, fb)


def edge_floor(rm: dict, edge: str, a: float, b: float) -> tuple[float, float]:
    """Floor low and high along an edge piece: on a ramp's n/s edges it varies with x, on w/e it is the end's."""
    if edge in "ns":
        return floor_span(rm, a, b, "x")
    x = rm["x0"] if edge == "w" else rm["x1"]
    f = floor_at(rm, x)
    return f, f


def ceil_at(rm: dict, f: float) -> float:
    """The ceiling's underside over floor height `f`: `h` over it, or a ramp's level ceiling (`flat`) at `h` over its
    higher end."""
    return max(rm["ya"], rm["yb"]) + rm["h"] if rm.get("flat") else f + rm["h"]


def air_boxes(rm: dict) -> list[list[float]]:
    """The room's air as boxes [x0, x1, y0, y1, z0, z1]: one for a flat room, a slab of each 1 m of a ramp (from its
    floor's highest to its ceiling's lowest there)."""
    if not is_ramp(rm):
        return [[rm["x0"], rm["x1"], rm["ya"], rm["ya"] + rm["h"], rm["z0"], rm["z1"]]]
    out = []
    n = max(1, round((rm["x1"] - rm["x0"]) / 1.0))
    for i in range(n):
        a = rm["x0"] + (rm["x1"] - rm["x0"]) * i / n
        b = rm["x0"] + (rm["x1"] - rm["x0"]) * (i + 1) / n
        lo, hi = floor_span(rm, a, b, "x")
        out.append([a, b, hi, ceil_at(rm, lo), rm["z0"], rm["z1"]])
    return out


# ---------------- Box helpers ----------------

def overlap(a: list[float], b: list[float], slack: float = EPS) -> bool:
    return all(min(a[2 * k + 1], b[2 * k + 1]) - max(a[2 * k], b[2 * k]) > slack for k in range(3))


def subtract(a: list[float], b: list[float]) -> list[list[float]]:
    """Box a minus box b, as up to six boxes."""
    if not overlap(a, b):
        return [a]
    out = []
    rest = list(a)
    for k in range(3):
        lo, hi = 2 * k, 2 * k + 1
        if b[lo] > rest[lo] + EPS:
            piece = list(rest)
            piece[hi] = b[lo]
            out.append(piece)
            rest[lo] = b[lo]
        if b[hi] < rest[hi] - EPS:
            piece = list(rest)
            piece[lo] = b[hi]
            out.append(piece)
            rest[hi] = b[hi]
    return [p for p in out if all(p[2 * k + 1] - p[2 * k] > 0.01 for k in range(3))]


def cut(boxes: list[list[float]], holes: list[list[float]]) -> list[list[float]]:
    for h in holes:
        nxt = []
        for bx in boxes:
            nxt.extend(subtract(bx, h))
        boxes = nxt
    return boxes


def at_mouths(boxes: list[list[float]]) -> list[list[float]]:
    """`boxes` split where they cross a running tunnel's sides (z0, z1) or springing over its lid (its end walls, its
    mouth's): the steps cut round its arch then lie whole under the lid, which the game leaves undrawn, and the smooth
    mouth and arch show instead of a stair poking past them (the owner's playtest, 2026-11-17: "tunnel wall is
    glitching around the train")."""
    for v in L.RUN_VAULTS:
        nxt = []
        for bx in boxes:
            if bx[1] <= v["x0"] - FT + EPS or bx[0] >= v["x1"] + FT - EPS or bx[3] <= v["y"] + EPS:
                nxt.append(bx)
                continue
            pieces = [bx]
            for axis, at in ((4, v["z0"]), (4, v["z1"]), (2, v["y"])):
                split = []
                for q in pieces:
                    inside = q[4] >= v["z0"] - EPS and q[5] <= v["z1"] + EPS
                    if q[axis] + EPS < at < q[axis + 1] - EPS and (axis == 4 or inside):
                        lo, hi = list(q), list(q)
                        lo[axis + 1], hi[axis] = at, at
                        split += [lo, hi]
                    else:
                        split.append(q)
                pieces = split
            nxt += pieces
        boxes = nxt
    return boxes


def joined(boxes: list[list[float]]) -> list[list[float]]:
    """`boxes` (the pieces of one box, cut round others) with each two that meet face to face, the same on their other
    two axes, made one again, where that would not cross a mouth's split (at_mouths): fewer pieces, so fewer seams on
    a wall's face (the owner's playtest, 2026-11-17: "tunnel wall is glitching around the train")."""
    out = [list(b) for b in boxes]
    again = True
    while again:
        again = False
        for i in range(len(out)):
            for j in range(i + 1, len(out)):
                a, b = out[i], out[j]
                for k in range(3):
                    lo, hi = 2 * k, 2 * k + 1
                    if any(abs(a[2 * o] - b[2 * o]) > EPS or abs(a[2 * o + 1] - b[2 * o + 1]) > EPS
                           for o in range(3) if o != k):
                        continue
                    if abs(a[hi] - b[lo]) > EPS and abs(b[hi] - a[lo]) > EPS:
                        continue
                    m = list(a)
                    m[lo], m[hi] = min(a[lo], b[lo]), max(a[hi], b[hi])
                    if len(at_mouths([m])) != 1:
                        continue
                    out[i] = m
                    del out[j]
                    again = True
                    break
                if again:
                    break
            if again:
                break
    return out


# ---------------- The shell ----------------

def edge_line(rm: dict, edge: str) -> tuple[str, float, float, float]:
    """(axis the edge runs along, its fixed coordinate, its start, its end)."""
    if edge == "n":
        return "x", rm["z0"], rm["x0"], rm["x1"]
    if edge == "s":
        return "x", rm["z1"], rm["x0"], rm["x1"]
    if edge == "w":
        return "z", rm["x0"], rm["z0"], rm["z1"]
    return "z", rm["x1"], rm["z0"], rm["z1"]


OPPOSITE = {"n": "s", "s": "n", "w": "e", "e": "w"}


def neighbours(i: int, edge: str) -> list[tuple[int, float, float]]:
    """The rooms touching room i's edge from outside, with the stretch of the edge each covers."""
    rm = L.rooms[i]
    axis, at, a, b = edge_line(rm, edge)
    out = []
    for j, other in enumerate(L.rooms):
        if j == i:
            continue
        o_axis, o_at, oa, ob = edge_line(other, OPPOSITE[edge])
        if abs(o_at - at) > EPS:
            continue
        lo, hi = max(a, oa), min(b, ob)
        if hi - lo > EPS:
            out.append((j, lo, hi))
    return out


def pieces_of(a: float, b: float, cuts: list[float]) -> list[tuple[float, float]]:
    pts = sorted({a, b, *[c for c in cuts if a + EPS < c < b - EPS]})
    return [(pts[k], pts[k + 1]) for k in range(len(pts) - 1)]


def in_gap(gaps: list[tuple], a: float, b: float) -> bool:
    return gap_of(gaps, a, b) is not None


def gap_of(gaps: list[tuple], a: float, b: float) -> tuple | None:
    """The gap of a sealed edge's `gaps` that a..b lies in, or None."""
    return next((g for g in gaps if g[0] - EPS <= a and b <= g[1] + EPS), None)


def wall_box(rm: dict, edge: str, a: float, b: float, y0: float, y1: float, inside: bool,
             thick: float = FT) -> list[float]:
    axis, at, _, _ = edge_line(rm, edge)
    outward = {"n": -1, "w": -1, "s": 1, "e": 1}[edge]
    d = -outward if inside else outward
    c0, c1 = sorted((at, at + d * thick))
    if axis == "x":
        return [a, b, y0, y1, c0, c1]
    return [c0, c1, y0, y1, a, b]


def ramp_cells(rm: dict) -> list[tuple[float, float]]:
    """A ramp room's length in 1 m cells, each with a ceiling step of its own."""
    n = max(1, round((rm["x1"] - rm["x0"]) / 1.0))
    return [(rm["x0"] + (rm["x1"] - rm["x0"]) * k / n, rm["x0"] + (rm["x1"] - rm["x0"]) * (k + 1) / n)
            for k in range(n)]


def ceil_under(rm: dict, a: float, b: float) -> float:
    """A ramp cell's ceiling's underside: its room's height over the cell's highest floor."""
    return floor_span(rm, a, b, "x")[1] + rm["h"]


def ceil_over(rm: dict, a: float, b: float) -> float:
    """A ramp cell's ceiling's top: a slab over its underside and down to the next step's, closing the riser."""
    lo, hi = floor_span(rm, a, b, "x")
    return hi + rm["h"] + FT + (hi - lo)


def barriers_in(rm: dict) -> list[tuple[float, float]]:
    """The z stretches of the balustrades down ramp room `rm` (blocks with no level)."""
    return sorted((b["z0"], b["z1"]) for b in L.blocks if b["y"] is None and rm["x0"] - EPS <= b["x0"]
                  and b["x1"] <= rm["x1"] + EPS and rm["z0"] <= b["z0"] and b["z1"] <= rm["z1"])


def z_pieces(rm: dict) -> list[tuple[float, float]]:
    """The ramp room's width, less its balustrades."""
    out, at = [], rm["z0"]
    for a, b in barriers_in(rm):
        if a > at + EPS:
            out.append((at, a))
        at = b
    if rm["z1"] > at + EPS:
        out.append((at, rm["z1"]))
    return out


def shell() -> tuple[list[tuple[list[float], int, str]], list[dict]]:
    """Every shell box with the room it may stand inside (a sealed room's own walls; -1 none) and its kind (a floor
    is walked on; a ceiling or a wall is not, so the bots' grid never takes a ceiling's top for a floor), and the
    ramps."""
    boxes: list[tuple[list[float], int, str]] = []
    ramps: list[dict] = []
    warnings: list[str] = []
    for i, rm in enumerate(L.rooms):
        # The floor: down to the lowest floor it opens onto (a platform's edge over the track).
        if rm["floor"]:
            low = min(rm["ya"], rm["yb"])
            for edge in "nsew":
                for j, lo, hi in neighbours(i, edge):
                    nf, _ = edge_floor(L.rooms[j], OPPOSITE[edge], lo, hi)
                    if nf < low - EPS and nf > low - 1.5:
                        low = nf
            if is_ramp(rm):
                n = max(1, round((rm["x1"] - rm["x0"]) / SEG))
                for k in range(n):
                    a = rm["x0"] + (rm["x1"] - rm["x0"]) * k / n
                    b = rm["x0"] + (rm["x1"] - rm["x0"]) * (k + 1) / n
                    fa, fb = floor_at(rm, a), floor_at(rm, b)
                    for z0, z1 in z_pieces(rm):
                        ramps.append(dict(x0=a, x1=b, z0=z0, z1=z1, y0=min(fa, fb), y1=max(fa, fb),
                                          rise="+x" if fb > fa else "-x", dress=rm.get("dress", "")))
            else:
                boxes.append(([rm["x0"], rm["x1"], low - FT, rm["ya"], rm["z0"], rm["z1"]], -1, "floor"))
        # The ceiling, a ramp's stepped down with it (each step closing the riser to the one above); a vault room's
        # is its platform tunnel's vault (vault_boxes).
        if rm["ceil"] and not rm["vault"]:
            if is_ramp(rm) and rm.get("flat"):
                y = ceil_at(rm, 0.0)
                boxes.append(([rm["x0"], rm["x1"], y, y + FT, rm["z0"], rm["z1"]], -1, "wall"))
            elif is_ramp(rm):
                for a, b in ramp_cells(rm):
                    boxes.append(([a, b, ceil_under(rm, a, b), ceil_over(rm, a, b), rm["z0"], rm["z1"]], -1,
                                  "wall"))
            else:
                y = rm["ya"] + rm["h"]
                boxes.append(([rm["x0"], rm["x1"], y, y + FT, rm["z0"], rm["z1"]], -1, "wall"))
        # The walls, edge by edge.
        for edge in "nsew":
            axis, at, a, b = edge_line(rm, edge)
            nbs = neighbours(i, edge)
            cuts = [c for _, lo, hi in nbs for c in (lo, hi)]
            gaps = rm["seal"].get(edge)
            sealed = gaps is not None
            if sealed:
                cuts += [c for g in gaps for c in g[:2]]
            # A doorway in an outer wall (the street entrance, the owner 2026-11-21): (from, to, height), walled over.
            doors = rm.get("doors", {}).get(edge, [])
            cuts += [c for g in doors for c in g[:2]]
            if axis == "x" and is_ramp(rm):
                n = max(1, round((b - a) / 1.0))
                cuts += [a + (b - a) * k / n for k in range(1, n)]
            for pa, pb in pieces_of(a, b, cuts):
                f_lo, f_hi = edge_floor(rm, edge, pa, pb)
                c_lo, c_hi = ceil_at(rm, f_lo), ceil_at(rm, f_hi)
                top = c_hi if rm["vault"] else c_hi + FT if rm["ceil"] else c_hi - 0.01
                if rm["ceil"] and is_ramp(rm) and not rm.get("flat") and edge in "ns":
                    # Up to the stepped ceiling's top over this stretch, so no gap opens between them.
                    ca, cb = next(c for c in ramp_cells(rm) if c[0] - EPS <= (pa + pb) / 2 <= c[1] + EPS)
                    top = max(top, ceil_over(rm, ca, cb))
                bottom = f_lo - FT
                nb = next(((j, lo, hi) for j, lo, hi in nbs if lo - EPS <= pa and pb <= hi + EPS), None)
                # Stretch the ends of the edge by a wall's thickness to close the room's corners.
                ea = pa - (FT if abs(pa - a) < EPS else 0.0)
                eb = pb + (FT if abs(pb - b) < EPS else 0.0)
                if sealed and not in_gap(gaps, pa, pb):
                    boxes.append((wall_box(rm, edge, pa, pb, bottom, top, True, SEAL_T), i, "wall"))
                    continue
                gap = gap_of(gaps, pa, pb) if sealed else None
                if gap is not None and len(gap) > 2:
                    # A doorway gap[2] m high: the seal's wall goes on over it (the spiral stair's foot: open to the
                    # top, it showed the void behind the platform's vault, the owner 2026-11-17).
                    boxes.append((wall_box(rm, edge, pa, pb, f_lo + gap[2], top, True, SEAL_T), i, "wall"))
                if nb is None:
                    door = gap_of(doors, pa, pb)
                    if door is not None:
                        boxes.append((wall_box(rm, edge, ea, eb, f_lo + door[2], top, False), -1, "wall"))
                    elif not sealed:
                        boxes.append((wall_box(rm, edge, ea, eb, bottom, top, False), -1, "wall"))
                    continue
                j = nb[0]
                other = L.rooms[j]
                of_lo, of_hi = edge_floor(other, OPPOSITE[edge], pa, pb)
                oc_lo = ceil_at(other, of_lo)
                o_gaps = other["seal"].get(OPPOSITE[edge])
                o_sealed = o_gaps is not None and not in_gap(o_gaps, pa, pb)
                open_lo, open_hi = max(f_hi, of_hi), min(c_lo, oc_lo)
                if rm["vault"] and other["vault"] and vault_of(rm) is vault_of(other):
                    # Both under one arch (a vault room's walls stop at its springing): open up to it.
                    open_hi = vault_top(vault_of(rm))
                elif edge in ("e", "w") and (rm["vault"] or other["vault"]):
                    # Into a vault room's end (the south train's cab door, onto its running tunnel's track): its walls
                    # stop at its springing, but its air goes on up under the arch over the opening.
                    open_hi = min(arch_over(rm, pa, pb, c_lo), arch_over(other, pa, pb, oc_lo))
                thick = SEAL_T if o_gaps is not None else FT
                if open_hi - open_lo < OPEN and not o_sealed and not (rm.get("opens") or other.get("opens")):
                    if open_hi - open_lo > 0.05:
                        warnings.append(f"{rm['name']} and {other['name']} overlap {open_hi - open_lo:.2f} m at "
                                        f"{edge} {pa:.1f}..{pb:.1f}: walled")
                    boxes.append((wall_box(rm, edge, pa, pb, bottom, top, False, thick), -1, "wall"))
                    continue
                if o_sealed:
                    # A sealed neighbour (a train's side) walls itself in: open to this room's floor, up to the lower
                    # ceiling, with the lintel over it (the tunnel's wall down to a car's roof).
                    open_lo, open_hi = f_hi, min(c_lo, oc_lo)
                # Risers under the opening and lintels over it.
                # A riser only where the neighbour's floor stands higher (its own slab is the rest), its top a floor.
                if open_lo - f_hi > 0.01 and not is_ramp(other):
                    boxes.append((wall_box(rm, edge, pa, pb, bottom, open_lo, False, thick),
                                  j if thick == SEAL_T else -1, "floor"))
                if top - open_hi > 0.01:
                    boxes.append((wall_box(rm, edge, pa, pb, open_hi, top, False, thick),
                                  j if thick == SEAL_T else -1, "wall"))
    for w in warnings:
        print("warning:", w)
    return boxes, ramps


def spiral() -> tuple[list[dict], list[list[float]]]:
    """The spiral stair (layout.SPIRAL): a square well, flights round a core, each side a ramp, a landing at each
    corner; the core runs up to the hall's ceiling."""
    s = L.SPIRAL
    x0, x1, z0, z1 = s["x0"] + SEAL_T, s["x1"] - SEAL_T, s["z0"] + SEAL_T, s["z1"] - SEAL_T
    f = s["flight"]
    rise = (s["y1"] - s["y0"]) / s["sides"]
    corners = {"se": (x1 - f, x1, z1 - f, z1), "sw": (x0, x0 + f, z1 - f, z1),
               "nw": (x0, x0 + f, z0, z0 + f), "ne": (x1 - f, x1, z0, z0 + f)}
    sides = [("s", (x0 + f, x1 - f, z1 - f, z1), "-x", "sw"), ("w", (x0, x0 + f, z0 + f, z1 - f), "-z", "nw"),
             ("n", (x0 + f, x1 - f, z0, z0 + f), "+x", "ne"), ("e", (x1 - f, x1, z0 + f, z1 - f), "+z", "se")]
    ramps, boxes = [], []
    for k in range(s["sides"]):
        _, (a, b, c, d), way, corner = sides[k % 4]
        y = s["y0"] + rise * k
        ramps.append(dict(x0=a, x1=b, z0=c, z1=d, y0=y, y1=y + rise, rise=way, dress=s.get("dress", "")))
        ca, cb, cc, cd = corners[corner]
        top = y + rise
        if k == s["sides"] - 1:
            # The top landing runs out under the well's walls to its edges, flush with the floor round the hole: the
            # way in through the rail's gap has no slot in it (SW1: the bots' grid took the wall's 15 cm for a drop
            # and never walked the stair).
            ca, cb = (s["x0"], cb) if ca == x0 else (ca, s["x1"])
            cc, cd = (s["z0"], cd) if cc == z0 else (cc, s["z1"])
        boxes.append([ca, cb, top - FT, top, cc, cd])
    boxes.append([x0 + f, x1 - f, s["y0"], s["y1"] + s["top"], z0 + f, z1 - f])  # the core
    return ramps, boxes


# ---------------- The tunnels' vaults (platform tunnels and running tunnels) ----------------

VAULT_PROUD = 0.08   # a vault's collider boxes stand at most this far (m) in front of its drawn arc


def vault_circle(v: dict) -> tuple[float, float, float]:
    """A vault's arc: the circle (its middle's z and y, its radius) through both springings and the crown."""
    half = (v["z1"] - v["z0"]) / 2
    radius = (half * half + v["rise"] * v["rise"]) / (2 * v["rise"])
    return (v["z0"] + v["z1"]) / 2, v["y"] + v["rise"] - radius, radius


def vault_y(v: dict, z: float) -> float:
    """The vault's underside over z (its springing's height at or past a wall)."""
    zc, yc, radius = vault_circle(v)
    d = min(abs(z - zc), (v["z1"] - v["z0"]) / 2)
    return yc + math.sqrt(radius * radius - d * d)


def arch_over(rm: dict, za: float, zb: float, ceil: float) -> float:
    """A room's ceiling over za..zb: a vault room's arch there (its lower end), else `ceil`."""
    if not rm["vault"]:
        return ceil
    v = vault_of(rm)
    return max(ceil, min(vault_y(v, za), vault_y(v, zb)))


def vault_top(v: dict) -> float:
    return v["y"] + v["rise"] + FT


def vault_air(v: dict) -> list[float]:
    """The air a vault holds: its tunnel from a car's roof up, cut out of the shell (the lintels over a car)."""
    return [v["x0"], v["x1"], v["low"] + FT, vault_top(v), v["z0"], v["z1"]]


def vault_inner(v: dict) -> list[list[float]]:
    """The air under a vault's arc, from its springing: under each arc piece (vault_pieces), up to the piece's lower
    end. Nothing but a car's own shell stands in it (a running tunnel's arch springs under a car's roof)."""
    pts = vault_pieces(v)
    return [[v["x0"], v["x1"], v["y"], min(ya, yb), min(za, zb), max(za, zb)]
            for (za, ya), (zb, yb) in zip(pts, pts[1:]) if min(ya, yb) > v["y"] + EPS]


def vault_pieces(v: dict) -> list[tuple[float, float]]:
    """The arc's points (z, y) from one springing to the other, each piece as long as its bounds' corner inside the arc
    (at the lower end's height and the z nearest the crown's) stays within VAULT_PROUD of it: short
    pieces where the arc is steep, long ones over the crown."""
    zc, yc, radius = vault_circle(v)
    alpha = math.asin((v["z1"] - v["z0"]) / 2 / radius)

    def point(a: float) -> tuple[float, float]:
        return zc + radius * math.sin(a), yc + radius * math.cos(a)

    def proud(a: float, b: float) -> float:
        (za, ya), (zb, yb) = point(a), point(b)
        inner = zc if (za - zc) * (zb - zc) < 0 else za if abs(za - zc) < abs(zb - zc) else zb
        return radius - math.hypot(inner - zc, min(ya, yb) - yc)

    out = [point(-alpha)]
    a = -alpha
    while a < alpha - EPS:
        lo, hi = 0.0, alpha - a
        if proud(a, a + hi) > VAULT_PROUD:
            for _ in range(40):
                mid = (lo + hi) / 2
                lo, hi = (mid, hi) if proud(a, a + mid) <= VAULT_PROUD else (lo, mid)
            hi = lo
        a += hi
        out.append(point(a))
    return out


CAR_CLEAR = 0.12     # a car's roof stays this far (m) inside a running tunnel's arch, behind its colliders (TB2)
SHOULDER_STEP = 0.1  # a car's shoulders under the arch, in steps this wide across it


def car_rooms() -> list[dict]:
    """The trains' rooms: a car's shell and air are shaped to a running tunnel's arch where it stands under one."""
    return [rm for rm in L.rooms if rm["area"].endswith("train")]


def in_car(bx: list[float]) -> bool:
    """Whether a shell box is a car's own (inside a train room's footprint: its sealed walls, roof and floor)."""
    return any(rm["x0"] - EPS <= bx[0] and bx[1] <= rm["x1"] + EPS and rm["z0"] - EPS <= bx[4] and bx[5] <= rm["z1"] + EPS
               for rm in car_rooms())


def arch_under(v: dict, z: float) -> float:
    """The highest a car may stand at z under a running tunnel's arch: CAR_CLEAR inside the arc, measured from its
    middle (so the steep part near the springing keeps its distance too), or that under the springing by its walls."""
    zc, yc, radius = vault_circle(v)
    inner = radius - CAR_CLEAR
    d = abs(z - zc)
    spring = v["y"] - CAR_CLEAR
    return max(spring, yc + math.sqrt(inner * inner - d * d)) if d < inner else spring


def arch_steps(v: dict, z0: float, z1: float) -> list[tuple[float, float, float]]:
    """A running tunnel's arch over z0..z1 in SHOULDER_STEP steps (on a grid from the tunnel's wall), each with the
    highest a car may stand there (arch_under at its outer edge, the lower one): (za, zb, y)."""
    zc = (v["z0"] + v["z1"]) / 2
    grid = sorted({z0, z1} | {v["z0"] + k * SHOULDER_STEP for k in range(1, round((v["z1"] - v["z0"]) / SHOULDER_STEP))
                              if z0 + EPS < v["z0"] + k * SHOULDER_STEP < z1 - EPS})
    out = []
    for za, zb in zip(grid, grid[1:]):
        outer = za if abs(za - zc) > abs(zb - zc) else zb
        out.append((za, zb, arch_under(v, outer)))
    return out


def under_arch(bx: list[float], drop: float = 0.0) -> list[list[float]]:
    """A car's box kept under any running tunnel's arch it stands under: its part in the tunnel cut into steps across it
    (arch_steps), each no higher than a car may stand there less `drop`; steps of one height merged."""
    out = [bx]
    for v in L.VAULTS:
        if v["style"] != "tunnel":
            continue
        nxt = []
        for b in out:
            if b[1] <= v["x0"] + EPS or b[0] >= v["x1"] - EPS or b[5] <= v["z0"] + EPS or b[4] >= v["z1"] - EPS \
                    or b[3] <= v["y"] - CAR_CLEAR - drop + EPS:
                nxt.append(b)
                continue
            xa, xb = max(b[0], v["x0"]), min(b[1], v["x1"])
            nxt += [p for p in ([b[0], xa] + b[2:], [xb, b[1]] + b[2:]) if p[1] - p[0] > EPS]
            steps: list[list[float]] = []
            for za, zb, y in arch_steps(v, max(b[4], v["z0"]), min(b[5], v["z1"])):
                top = min(b[3], y - drop)
                if top <= b[2] + EPS:
                    continue
                if steps and abs(steps[-1][3] - top) < EPS and abs(steps[-1][5] - za) < EPS:
                    steps[-1][5] = zb
                else:
                    steps.append([xa, xb, b[2], top, za, zb])
            nxt += steps + [p for p in ([xa, xb] + b[2:4] + [b[4], v["z0"]], [xa, xb] + b[2:4] + [v["z1"], b[5]])
                            if p[5] - p[4] > EPS]
        out = nxt
    return out


def car_shoulders() -> list[list[float]]:
    """A car's roof where a running tunnel's arch comes down over it: a slab FT thick as high as a car may stand
    (arch_under) in each of arch_steps where its roof would stand higher, as a real car's shoulders curve in (SM1's)."""
    out = []
    for rm in car_rooms():
        roof = ceil_at(rm, rm["ya"]) + FT
        for v in L.VAULTS:
            if v["style"] != "tunnel" or rm["x1"] <= v["x0"] or rm["x0"] >= v["x1"] or rm["z1"] <= v["z0"] \
                    or rm["z0"] >= v["z1"]:
                continue
            xa, xb = max(rm["x0"], v["x0"]), min(rm["x1"], v["x1"])
            for za, zb, y in arch_steps(v, max(rm["z0"], v["z0"]), min(rm["z1"], v["z1"])):
                if y < roof - EPS:
                    out.append([xa, xb, max(rm["ya"], y - FT), y, za, zb])
    return out


def vault_boxes(v: dict) -> list[list[float]]:
    """A vault's colliders: each arc piece's bounds up to the vault's top, which sit on the drawn arc (never short of
    it, at most VAULT_PROUD in front of it: vault_pieces); its walls from a car's roof up to the springing (the
    trackside wall over a car, none when a car's roof stands over the springing); and its ends, under the springing and
    over it (none at a `mouth`, the end opening onto a wider tunnel)."""
    top = vault_top(v)
    low = v["low"] + FT
    out = []
    pts = vault_pieces(v)
    for (za, ya), (zb, yb) in zip(pts, pts[1:]):
        out.append([v["x0"], v["x1"], min(ya, yb), top, min(za, zb), max(za, zb)])
    walled = low < v["y"] - EPS
    if walled:
        out.append([v["x0"] - FT, v["x1"] + FT, low, v["y"], v["z0"] - FT, v["z0"]])
        out.append([v["x0"] - FT, v["x1"] + FT, low, v["y"], v["z1"], v["z1"] + FT])
    ends = [(v["x0"] - FT, v["x0"])] if v.get("mouth") != "west" else []
    for xa, xb in ends + [(v["x1"], v["x1"] + FT)]:
        if walled:
            out.append([xa, xb, low, v["y"], v["z0"], v["z1"]])
        out.append([xa, xb, v["y"], top, v["z0"], v["z1"]])
    return [[r(c) for c in bx] for bx in out]


def ramp_barrier(bl: dict) -> list[tuple[list[float], str]]:
    """A balustrade down an escalator (`y` None), SEG m at a time: a box `h` m tall from the floor's low end, and on
    it a wedge rising with the floor, so its top runs `h` m over the floor all the way."""
    rm = next(r_ for r_ in L.rooms if is_ramp(r_) and r_["x0"] <= bl["x0"] + EPS and bl["x1"] <= r_["x1"] + EPS
              and r_["z0"] <= bl["z0"] and bl["z1"] <= r_["z1"])
    out = []
    n = max(1, round((bl["x1"] - bl["x0"]) / SEG))
    for k in range(n):
        a = bl["x0"] + (bl["x1"] - bl["x0"]) * k / n
        b = bl["x0"] + (bl["x1"] - bl["x0"]) * (k + 1) / n
        fa, fb = floor_at(rm, a), floor_at(rm, b)
        lo, hi = min(fa, fb), max(fa, fb)
        out.append(([a, b, lo, lo + bl["h"], bl["z0"], bl["z1"]], ""))
        out.append(([a, b, lo + bl["h"], hi + bl["h"], bl["z0"], bl["z1"]], "+x" if fb > fa else "-x"))
    return out


def shaft_hole() -> list[float]:
    """The lift shafts' whole volume, walls and all: nothing of the shell stands in it."""
    s = L.SHAFT
    return [s["x0"], s["x1"], L.P - s["pit"] - FT, s["top"], s["z0"], s["z1"]]


def lift_door_fronts() -> list[list[float]]:
    """Each car's doorway at every stop, its button beside it, and a little air in front of it on the shaft's face:
    no fixture stands there (a poster on the landing's wall over a door)."""
    s = L.SHAFT
    out = []
    for lf in L.LIFTS:
        mid = (lf["x0"] + lf["x1"]) / 2
        half = L.LIFT_DOOR_W / 2 + LIFT_DOOR_CLEAR
        for y in L.LIFT_STOPS:
            out.append([mid - half, mid + half, y, y + L.LIFT_DOOR_H, s["z0"] - LIFT_DOOR_FRONT, s["z0"]])
    return out


def shaft_boxes() -> list[tuple[list[float], str]]:
    """The shafts' walls (north, south, west, east and a partition between each two wells), each car's door cut out of
    the north wall at every stop, and the pit's floor under the lowest stop (a wall's kind: the bots' grid walks no
    floor in a shaft, MT2)."""
    s, t = L.SHAFT, L.SHAFT_T
    y0, y1 = L.P - s["pit"] - FT, s["top"]
    walls = [[s["x0"], s["x1"], y0, y1, s["z0"], s["z0"] + t], [s["x0"], s["x1"], y0, y1, s["z1"] - t, s["z1"]],
             [s["x0"], s["x0"] + t, y0, y1, s["z0"] + t, s["z1"] - t],
             [s["x1"] - t, s["x1"], y0, y1, s["z0"] + t, s["z1"] - t]]
    for a, b in zip(L.LIFTS, L.LIFTS[1:]):
        walls.append([a["x1"], b["x0"], y0 + FT, y1, s["z0"] + t, s["z1"] - t])  # on the pit's floor
    doors = []
    for lf in L.LIFTS:
        mid = (lf["x0"] + lf["x1"]) / 2
        for y in L.LIFT_STOPS:
            doors.append([mid - L.LIFT_DOOR_W / 2, mid + L.LIFT_DOOR_W / 2, y, y + L.LIFT_DOOR_H, s["z0"], s["z0"] + t])
    out = [(p, "wall") for p in cut(walls, doors)]
    out.append(([s["x0"] + t, s["x1"] - t, y0, y0 + FT, s["z0"] + t, s["z1"] - t], "wall"))
    return out


def lifts() -> list[dict]:
    """The cars (MT2): each one's well inside the shaft's walls, its door on the north face, its stops' floor heights
    and names, the stop it waits at as each round starts."""
    s, t = L.SHAFT, L.SHAFT_T
    out = []
    for lf in L.LIFTS:
        mid = (lf["x0"] + lf["x1"]) / 2
        out.append({"name": lf["name"],
                    "well": {"x0": lf["x0"], "x1": lf["x1"], "z0": r(s["z0"] + t), "z1": r(s["z1"] - t)},
                    "door": {"face": "n", "from": r(mid - L.LIFT_DOOR_W / 2), "to": r(mid + L.LIFT_DOOR_W / 2),
                             "height": L.LIFT_DOOR_H},
                    "stops": [r(y + LIFT) for y in L.LIFT_STOPS], "stopNames": L.LIFT_STOP_NAMES,
                    "start": L.LIFT_STOPS.index(lf["start"])})
    return out


# ---------------- Writing ----------------

def span(lo: float, hi: float) -> tuple[float, float]:
    """A box's centre and size along one axis from its two faces, each face on the millimetre: two boxes that meet
    meet exactly, where rounding the centre and the size each to the millimetre left a hairline between them (the
    dotted seams on the walls round the tunnels' mouths)."""
    a, b = r(lo), r(hi)
    return round((a + b) / 2 + 0.0, 4), r(b - a)


def as_block(kind: str, bx: list[float], rise: str = "", colour: int = 0, dress: str = "", facing: str = "",
             squeeze: bool = False, noise: str = "") -> dict:
    x0, x1, y0, y1, z0, z1 = bx
    if kind in ("floor", "ramp"):
        # Floors drawn edge to edge are grown a centimetre a side to meet (as Depot's): an edge on a grid cell's middle
        # never leaves the bots' grid a row of cells with no floor.
        x0, x1, z0, z1 = x0 - GROW, x1 + GROW, z0 - GROW, z1 + GROW
    (cx, sx), (cy, sy), (cz, sz) = span(x0, x1), span(y0 + LIFT, y1 + LIFT), span(z0, z1)
    b = {"kind": kind, "center": {"x": cx, "y": cy, "z": cz}, "size": {"x": sx, "y": sy, "z": sz}}
    if rise:
        b["rise"] = rise
    if colour:
        b["colour"] = colour
    if dress:
        b["dress"] = dress
    if facing:
        b["facing"] = facing
    if squeeze:
        b["squeeze"] = True
    if noise:
        b["noise"] = noise
    return b


def beside_slot(x0: float, x1: float, z: float, side: float) -> bool:
    """Whether a running tunnel's slot (run_s_out, past the south train's end) runs beside a floor's edge at z,
    where the tunnel wall would be: no wall to run in under there, and the two floors overlap by their growth only."""
    return any(rm["name"].startswith("run_") and abs((rm["z0"] if side > 0 else rm["z1"]) - z) < EPS
               and rm["x0"] - EPS <= x0 and x1 <= rm["x1"] + EPS for rm in L.rooms)


def under_wall(bx: list[float]) -> list[float]:
    """A track bed's floor run on L.UNDER_WALL in under its tunnel wall (AUD2); any other floor as it is."""
    x0, x1, y0, y1, z0, z1 = bx
    if abs(y1 - L.T) > EPS:
        return bx
    if abs(z0 + L.TRACK_WALL_Z) < EPS and not beside_slot(x0, x1, z0, -1.0):
        z0 -= L.UNDER_WALL
    if abs(z1 - L.TRACK_WALL_Z) < EPS and not beside_slot(x0, x1, z1, 1.0):
        z1 += L.UNDER_WALL
    return [x0, x1, y0, y1, z0, z1]


def floor_y(x: float, z: float, near: float) -> float:
    """The floor under (x, z) nearest the height `near` (concept levels): a room's, or the spiral's."""
    best = None
    for rm in L.rooms:
        if rm["x0"] - EPS <= x <= rm["x1"] + EPS and rm["z0"] - EPS <= z <= rm["z1"] + EPS and rm["floor"]:
            y = floor_at(rm, x)
            if best is None or abs(y - near) < abs(best - near):
                best = y
    if best is None:
        raise ValueError(f"no floor under {x}, {z}")
    return best


def spot(x: float, z: float, y: float, yaw: float) -> dict:
    return {"position": {"x": x, "y": r(floor_y(x, z, y) + LIFT), "z": z}, "yaw": yaw}


def forward(places: list[tuple], yaw: float) -> list[dict]:
    """An end's forward spawns (RS1): each named place's four spots round it (1 m apart, or 2 x its half spacing when the
    place gives one: BS1), on the floor nearest its level."""
    out: list[dict] = []
    for name, x, z, y, *step in places:
        sx, sz = (step[0] / 0.5, step[1] / 0.5) if step else (1.0, 1.0)
        out.append({"name": name, "spots": [spot(x + dx * sx, z + dz * sz, y, yaw) for dx, dz in FORWARD_SPOTS]})
    return out


def build() -> dict:
    shell_boxes, ramps = shell()
    sp_ramps, sp_boxes = spiral()
    ramps = sp_ramps + ramps
    blocks: list[dict] = []
    solid: list[list[float]] = []
    # The ramps first (never cut), then the cover, then the shell cut out of every room's air and of what stands.
    for rp in ramps:
        bx = [rp["x0"], rp["x1"], rp["y0"], rp["y1"], rp["z0"], rp["z1"]]
        blocks.append(as_block("ramp", bx, rp["rise"], dress=rp.get("dress", "")))
        solid.append(bx)
    for bx in sp_boxes:
        # The landings take the spiral's model (SM2); the core stays the station's tiled pillar.
        kind = "pillar" if bx[3] - bx[2] > 3 else "floor"
        blocks.append(as_block(kind, bx, dress=L.SPIRAL.get("dress", "") if kind == "floor" else ""))
        solid.append(bx)
    for bl in L.blocks:
        if bl["y"] is None:
            for bx, rise in ramp_barrier(bl):
                blocks.append(as_block(bl["kind"], bx, rise, colour=bl["colour"], dress=bl["dress"],
                                       facing=bl["facing"]))
                solid.append(bx)
            continue
        bx = [bl["x0"], bl["x1"], bl["y"], bl["y"] + bl["h"], bl["z0"], bl["z1"]]
        for other in solid:
            if overlap(bx, other, SLACK):
                print("warning: cover", bl["kind"], bx, "overlaps", other)
        blocks.append(as_block(bl["kind"], bx, colour=bl["colour"], dress=bl["dress"], facing=bl["facing"],
                               squeeze=bl["squeeze"], noise=bl["noise"]))
        solid.append(bx)
    # A car's air keeps a roof's thickness under its shoulders (car_shoulders) where it stands under an arch.
    air = [(i, p) for i, rm in enumerate(L.rooms) for a in air_boxes(rm)
           for p in (under_arch(a, FT) if rm in car_rooms() else [a])]
    shaft = shaft_hole()
    for bx in solid:
        if overlap(bx, shaft, SLACK):
            print("warning: a ramp or cover", bx, "stands in the lift shafts")
    for bx, kind in shaft_boxes():
        blocks.append(as_block(kind, bx, colour=SHAFT_COLOUR))
        solid.append(bx)
    vaults = [vault_air(v) for v in L.VAULTS]
    for bx in train_glass():
        blocks.append(as_block("glass", bx))
        solid.append(bx)
    inner = [bx for v in L.VAULTS for bx in vault_inner(v)]
    for bx, owner, kind in shell_boxes + [(bx, -1, "wall") for bx in car_shoulders()]:
        # A car's shell stands under a running tunnel's arch, shaped to it (under_arch); nothing else does.
        car = in_car(bx)
        holes = [a for i, a in air if i != owner] + [shaft] + vaults + ([] if car else inner)
        parts = cut(under_arch(bx) if car else [bx], holes)
        parts = joined(at_mouths(cut(parts, [s for s in solid if overlap(s, bx)])))
        for p in parts:
            blocks.append(as_block(kind, under_wall(p) if kind == "floor" else p))
            solid.append(p)
    # The vaults over the tunnels, round the shell already standing and clear of every room's air and every arch's
    # (a platform tunnel's end round a running tunnel's mouth).
    for v in L.VAULTS:
        others = [bx for o in L.VAULTS if o is not v for bx in vault_inner(o)]
        for bx in vault_boxes(v):
            parts = joined(at_mouths(cut(cut(cut([bx], [a for _, a in air]), others), [s for s in solid if overlap(s, bx)])))
            for p in parts:
                blocks.append(as_block("wall", p))
                solid.append(p)
    # The cover must stand clear of every room's walls: none inside another's air but its own room's.
    sx = L.SPIRAL
    m = {
        "name": "Subway",
        "blocks": blocks,
        "killY": -5,
        "storeys": [0, r(L.C + LIFT)],
        "spawns": [[spot(x, z, L.SPAWN_Y_W, EYE_FACING_EAST) for x, z in L.SPAWNS_W],
                   [spot(x, z, L.T, EYE_FACING_WEST) for x, z in L.SPAWNS_E]],
        "deadZones": [[spot(x, z, L.SPAWN_Y_W, EYE_FACING_EAST) for x, z in L.DEAD_W],
                      [spot(x, z, L.T, EYE_FACING_WEST) for x, z in L.DEAD_E]],
        "forwardSpawns": [forward(L.FORWARD_W, EYE_FACING_EAST), forward(L.FORWARD_E, EYE_FACING_WEST)],
        "lanes": [[lane_point(*p) for p in lane] for lane in L.LANES.values()],
        "flags": [{"x": x, "y": r(y + LIFT), "z": z} for x, z, y in L.FLAGS],
        "bombSites": [{"x": x, "y": r(y + LIFT), "z": z, "radius": radius} for x, z, y, radius in L.BOMB_SITES],
        "overtimeFlag": {"x": L.OT_FLAG[0], "y": r(L.OT_FLAG[2] + LIFT), "z": L.OT_FLAG[1]},
        "botSight": 50,
        # BS1: its Plant The Bomb defenders spread round both sites (MapData.bomb_defenders_spread)
        "bombDefendersSpread": True,
        "poleHeight": L.POLE_HEIGHT,
        "ambience": "tunnel",  # his tunnel recording (2026-11-11)
        # Depot's overhead light: the lamps' stand-in on Low and Medium (RoofConfig); the fill a cool white, as a
        # station's fluorescent tubes light white tiles (owner, 2026-11-12: "a more white/grey look", TB1).
        "lighting": {"presets": ["day"], "overrides": {"day": {"key": {"elevation": 76, "heading": 25, "intensity": 1.1},
                                                             "hemi": {"intensity": 0.55, "sky": HEMI_SKY,
                                                                      "ground": HEMI_GROUND},
                                                             "exposureScale": 0.85}}},
        "roof": {"height": r(max(ceil_at(rm, max(rm["ya"], rm["yb"])) for rm in L.rooms if rm["ceil"]) + FT + ROOF_OVER
                             + LIFT), "plain": True,
                 # UL1: no sky down here; the sun standing in for the lamps (Low, Medium) casts no shadow.
                 "underground": True, "lamps": lamps()},
        "areas": areas(),
        "lifts": lifts(),
        # UL1: the grey puff feet kick up off the station's dusty floors (white without a tint).
        "dressing": {"station": station_dress.dress(L, floor_at, ceil_at, LIFT, FT), "trains": trains(),
                     "kickedDust": {"tint": 0xB0AEA8, "scale": 0.9}},
    }
    # nothing in the shafts or over their doors, nor in a balustrade down an escalator (its pieces' whole boxes, as the
    # game's tests take them)
    holes = [shaft_hole()] + lift_door_fronts() + [box for bl in L.blocks if bl["y"] is None
                                                   for box, _ in ramp_barrier(bl)]
    m["dressing"]["station"]["fixtures"] = fixtures.place(L, floor_at, ceil_at, air_boxes, LIFT, holes)
    m["dressing"]["station"]["fixtures"] += fixtures.bend_ends(L.RUN_VAULTS, L.T, LIFT)
    m["dressing"]["station"]["fixtures"] += fixtures.entrance(L, LIFT)
    m["dressing"]["station"]["trims"] += drop_rods(m["dressing"]["station"]["fixtures"])
    del sx
    return m


def train_glass() -> list[list[float]]:
    """The see-through glass in each train's platform side (layout.WIN_Y, layout.car_windows, layout.DOOR_WIN): a box a
    window through the side's wall, which the shell is cut round. The open doors' holes have none; a train's windows
    are symmetric about each car's and door's middle, so a turned car's stand where an unturned one's would."""
    out = []
    for tr in L.TRAINS:
        rm = next(r for r in L.rooms if r["name"] == tr["room"])
        z0, z1 = (rm["z1"] - SEAL_T, rm["z1"]) if tr["platform"] == "s" else (rm["z0"], rm["z0"] + SEAL_T)
        floor = rm["ya"]
        for k in range(round((rm["x1"] - rm["x0"]) / L.CAR)):
            x0 = rm["x0"] + k * L.CAR
            mid = x0 + L.CAR / 2
            for a, b in L.car_windows():
                out.append([r(mid + a), r(mid + b), r(floor + L.WIN_Y[0]), r(floor + L.WIN_Y[1]), z0, z1])
            for d in L.DOOR_AT:
                if any(abs(x0 + d - o) < EPS for o in tr["doors"]):
                    continue
                for a, b in L.DOOR_WIN:
                    out.append([r(x0 + d + a), r(x0 + d + b), r(floor + L.DOOR_WIN_Y[0]), r(floor + L.DOOR_WIN_Y[1]),
                                z0, z1])
    return out


def trains() -> list[dict]:
    """Each train's cars for TrainView (SM1): the box its walls, slabs and car ends fill (StationSurface leaves them to
    the models), each car's middle on its floor, whether it is turned (a train whose platform is to its north: the
    models' platform side is +z), its open door holes (by slot, in the model's own order along it) and the models at
    its ends (its own -x end, then +x), and the open gangways' joints."""
    out = []
    for tr in L.TRAINS:
        rm = next(r for r in L.rooms if r["name"] == tr["room"])
        n = round((rm["x1"] - rm["x0"]) / L.CAR)
        if abs(n * L.CAR - (rm["x1"] - rm["x0"])) > EPS or len(tr["joints"]) != n + 1:
            raise SystemExit(f"{tr['room']}: {rm['x1'] - rm['x0']} m is not {len(tr['joints']) - 1} cars")
        turn = tr["platform"] == "n"
        y, zc = rm["ya"] + LIFT, (rm["z0"] + rm["z1"]) / 2
        cars, joints = [], []
        for k in range(n):
            x0 = rm["x0"] + k * L.CAR
            slots = []
            for d in tr["doors"]:
                if x0 < d < x0 + L.CAR:
                    i = min(range(len(L.DOOR_AT)), key=lambda j: abs(x0 + L.DOOR_AT[j] - d))
                    if abs(x0 + L.DOOR_AT[i] - d) > EPS:
                        raise SystemExit(f"{tr['room']}: the door at {d} is at no door slot")
                    slots.append(len(L.DOOR_AT) - 1 - i if turn else i)
            west, east = tr["joints"][k], tr["joints"][k + 1]
            ends = [east, west] if turn else [west, east]
            cars.append({"x": r(x0 + L.CAR / 2), "y": r(y), "z": r(zc), "turn": 1 if turn else 0,
                         "open": sorted(slots), "ends": ends})
        for k, kind in enumerate(tr["joints"]):
            if kind == "gangway":
                joints.append({"x": r(rm["x0"] + k * L.CAR), "y": r(y), "z": r(zc)})
        box = [rm["x0"], rm["x1"], r(L.T - FT + LIFT), r(rm["ya"] + rm["h"] + FT + LIFT), rm["z0"], rm["z1"]]
        out.append({"box": box, "cars": cars, "gangways": joints})
    return out


LAMP_STEP = 8.0      # m between a room's ceiling lamps along it
LAMP_ROOM_MIN = 3.0  # a smaller room (a doorway, a short flight) is lit by its neighbours' lamps
LAMP_ROWS_OVER = 8.0  # a room wider than this gets two rows of lamps
ROOF_OVER = 0.4      # the roof's height (m) over the highest ceiling's top: an unseen lid; its lamps hang lower
ROD = 0.025            # a drop rod's half thickness (m)
ROD_IN = 0.15          # each rod in from its hung model's end
ROD_INTO = 0.05        # and run this far up into the arc, hidden behind it


def drop_rods(placed: list[dict]) -> list[dict]:
    """Two look-only rods (trims) holding each model hung under a vault (fixtures.VAULT_DROP), from its top up into
    the arc over each rod (TB1 x SM5: the platforms' departure boards)."""
    out = []
    for f in placed:
        b, how = fixtures.MODELS[f["model"]]
        y = f["y"] - LIFT
        v = next((v for v in L.VAULTS if v["x0"] <= f["x"] <= v["x1"] and v["z0"] <= f["z"] <= v["z1"]
                  and v["y"] - fixtures.VAULT_DROP - EPS <= y < v["y"]), None)
        if how != "hung" or v is None:
            continue
        c, s = math.cos(math.radians(f["yaw"])), math.sin(math.radians(f["yaw"]))
        for px in (b[0] + ROD_IN, b[1] - ROD_IN):
            x, z = f["x"] + px * c, f["z"] - px * s
            top = vault_y(v, z) + ROD_INTO + LIFT
            out.append({"finish": "steel", "box": [r(x - ROD), r(x + ROD), r(f["y"]), r(top), r(z - ROD), r(z + ROD)]})
    return out


LAMP_HALF_DEPTH = 0.3  # a lamp panel's half depth (RoofConfig.lamp_size.y) and a little: hung clear of a vault
LAMP_CLEAR = 1.0      # a lamp hangs this far (m) along its room clear of a model standing under it (AUD2 row 19)
LAMP_CLEAR_H = 1.5    # ... one at least this tall (a fan housing, a locker); a low one's sides are lit by the floor's bounce


def vault_of(rm: dict) -> dict | None:
    """The vault over a vault room (the one whose tunnel holds it)."""
    if not rm["vault"]:
        return None
    return next(v for v in L.VAULTS if v["x0"] - EPS <= rm["x0"] and rm["x1"] <= v["x1"] + EPS
                and v["z0"] - EPS <= rm["z0"] and rm["z1"] <= v["z1"] + EPS)


def lamps() -> list[dict]:
    """A strip lamp on each room's own ceiling (but a doorway's), every LAMP_STEP m along its longer side (two rows across a wide room),
    its `y` the ceiling's underside there, turned (`turn` 90) to run along a room longer in z than in x."""
    out = []
    for rm in L.rooms:
        if not rm["ceil"] or max(rm["x1"] - rm["x0"], rm["z1"] - rm["z0"]) < LAMP_ROOM_MIN:
            continue
        along_x = rm["x1"] - rm["x0"] >= rm["z1"] - rm["z0"]
        a0, a1 = (rm["x0"], rm["x1"]) if along_x else (rm["z0"], rm["z1"])
        b0, b1 = (rm["z0"], rm["z1"]) if along_x else (rm["x0"], rm["x1"])
        n = max(1, round((a1 - a0) / LAMP_STEP))
        rows = [0.25, 0.75] if b1 - b0 > LAMP_ROWS_OVER else [0.5]
        for i in range(n):
            a = a0 + (a1 - a0) * (i + 0.5) / n
            for t in rows:
                b = b0 + (b1 - b0) * t
                la = clear_of_models(rm, along_x, a, b, a0, a1)
                x, z = (la, b) if along_x else (b, la)
                v = vault_of(rm)
                if v is not None:
                    # Under the vault, low enough that the panel's side nearer the wall clears the curve.
                    zc = (v["z0"] + v["z1"]) / 2
                    y = vault_y(v, zc + math.copysign(abs(z - zc) + LAMP_HALF_DEPTH, z - zc))
                elif is_ramp(rm) and not rm.get("flat"):
                    cell = next(c for c in ramp_cells(rm) if c[0] - EPS <= x <= c[1] + EPS)
                    y = ceil_under(rm, *cell)
                else:
                    y = ceil_at(rm, floor_at(rm, x))
                lamp = {"x": r(x), "z": r(z), "y": r(y + LIFT)}
                if not along_x:
                    lamp["turn"] = 90   # the strip lamp (SM5) runs along its room
                if len(rows) == 1 and i in L.FLICKER.get(rm["name"], ()):
                    lamp["state"] = "flicker"
                out.append(lamp)
    # The street entrance's own two (its stairs are a model in a block, not a room): under the model's ceiling.
    e = L.ENTRANCE
    for x, z in L.ENTRANCE_LAMPS:
        out.append({"x": r(x), "z": r(z), "y": r(L.C + e["h"] - 0.05 + LIFT), "floor": r(L.C + LIFT)})
    return out


def clear_of_models(rm: dict, along_x: bool, a: float, b: float, a0: float, a1: float) -> float:
    """`a` along room `rm` (x where `along_x`, else z), moved the least way along it that hangs a lamp at (a, b)
    LAMP_CLEAR m clear of every model standing on the room's floor under it: a lamp straight over a fan housing or
    a booth lit only its roof, its sides turned away from it and out of the other lamps' reach (AUD2 row 19). A vault
    room's lamps (the platforms') keep their places."""
    if rm["vault"]:
        return a
    for blk in L.blocks:
        if not blk["dress"] or blk["y"] is None or blk["h"] < LAMP_CLEAR_H \
                or abs(blk["y"] - min(rm["ya"], rm["yb"])) > EPS:
            continue
        lo, hi = (blk["x0"], blk["x1"]) if along_x else (blk["z0"], blk["z1"])
        c0, c1 = (blk["z0"], blk["z1"]) if along_x else (blk["x0"], blk["x1"])
        if not (c0 - EPS <= b <= c1 + EPS and lo - EPS <= a <= hi + EPS):
            continue
        ways = [x for x in (lo - LAMP_CLEAR, hi + LAMP_CLEAR) if a0 + LAMP_CLEAR <= x <= a1 - LAMP_CLEAR]
        if ways:
            a = min(ways, key=lambda x: abs(x - a))
    return a


def spiral_floor(x: float, z: float, near: float) -> float | None:
    """The spiral's floor under (x, z) nearest `near`, or None off its flights."""
    s = L.SPIRAL
    if not (s["x0"] <= x <= s["x1"] and s["z0"] <= z <= s["z1"]):
        return None
    ramps, boxes = spiral()
    best = None
    for rp in ramps:
        if rp["x0"] <= x <= rp["x1"] and rp["z0"] <= z <= rp["z1"]:
            if rp["rise"] in ("+x", "-x"):
                t = (x - rp["x0"]) / (rp["x1"] - rp["x0"])
                t = t if rp["rise"] == "+x" else 1 - t
            else:
                t = (z - rp["z0"]) / (rp["z1"] - rp["z0"])
                t = t if rp["rise"] == "+z" else 1 - t
            y = rp["y0"] + (rp["y1"] - rp["y0"]) * t
            if best is None or abs(y - near) < abs(best - near):
                best = y
    for bx in boxes[:-1]:
        if bx[0] <= x <= bx[1] and bx[4] <= z <= bx[5]:
            if best is None or abs(bx[3] - near) < abs(best - near):
                best = bx[3]
    return best


def lane_point(x: float, z: float, near: float) -> dict:
    y = spiral_floor(x, z, near)
    if y is None:
        y = floor_y(x, z, near)
    return {"x": x, "y": r(y + LIFT), "z": z}


def areas() -> list[dict]:
    # Each lift's car (MT2) first, over its well's whole height: a body in it is "Lift" at every stop, never the room
    # round the shaft (MapAreas.area_at takes the first area that holds a point).
    s, t = L.SHAFT, L.SHAFT_T
    out = [{"name": "Lift", "box": [lf["x0"], lf["x1"], r(s["z0"] + t), r(s["z1"] - t)],
            "floor": [r(min(L.LIFT_STOPS) + LIFT - 0.5), r(s["top"] + LIFT)]} for lf in L.LIFTS]
    seen = set()
    for rm in sorted(L.rooms, key=lambda q: 0 if q["name"] == "spiral" or is_ramp(q) else 1):
        lo = min(rm["ya"], rm["yb"]) + LIFT
        hi = max(rm["ya"], rm["yb"]) + LIFT + rm["h"] - (0.5 if rm["name"] == "spiral" else 0.0)
        key = (rm["area"], rm["x0"], rm["z0"], lo)
        if key in seen:
            continue
        seen.add(key)
        out.append({"name": rm["area"], "box": [rm["x0"], rm["x1"], rm["z0"], rm["z1"]],
                    "floor": [r(lo - 0.5), r(hi)]})
    return out


def main() -> None:
    data = build()
    for a in data["areas"]:
        assert len(a["name"]) <= 14, a["name"]
    with open(OUT, "w") as f:
        json.dump(data, f, indent=1)
        f.write("\n")
    print(f"{os.path.relpath(OUT)}: {len(data['blocks'])} blocks, {len(data['areas'])} areas")
    if len(sys.argv) > 1:
        # Each room's middle on its floor, for a probe of where the bots' grid reaches.
        pts = [{"name": rm["name"], "x": (rm["x0"] + rm["x1"]) / 2, "z": (rm["z0"] + rm["z1"]) / 2,
                "y": floor_at(rm, (rm["x0"] + rm["x1"]) / 2) + LIFT} for rm in L.rooms]
        with open(sys.argv[1], "w") as f:
            json.dump(pts, f)


if __name__ == "__main__":
    main()

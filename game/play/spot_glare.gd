class_name SpotGlare
extends RefCounted
## The lit torch glare under the crosshair for a Spotted (ZS1), as the player's screen draws it: the glare sits at the
## torch drawn on the holder's figure (TorchBeams.torch_at), wherever its walk, sprint, reload or raise at a wall has
## put it, so the play scene reads it off the figures when the tap is sent and the command carries it
## (PlayerCommand.spot_glare_*, with the camera's eye and aim it was met on). The simulation takes it only while the
## holder is lit, within reach and in sight (Spots._first_under). Presentation only; allocation-free.


## Fills `cmd`'s glare for its Spotted: of everyone in `cast` but `spotter` with a lit torch, the nearest whose glare
## (a ball of PingConfig.spot_lens_radius about the torch as `figure_of` draws it, by id) `dir` (unit) meets from
## `eye` within spot_reach, carried with `eye` and `dir`; none (-1) when nobody's.
static func pick(cmd: PlayerCommand, spotter: Character, cast: Array[Character], figure_of: Array[FigureView],
		eye: Vector3, dir: Vector3, tuning: SimTuning) -> void:
	cmd.spot_glare_id = -1
	cmd.spot_glare_at = Vector3.ZERO
	cmd.spot_glare_from = Vector3.ZERO
	cmd.spot_glare_dir = Vector3.ZERO
	var cfg := tuning.pings
	var best := cfg.spot_reach
	for c in cast:
		if c == spotter or not Torch.lit(c) or not Elimination.is_in_play(c):
			continue
		var f: FigureView = figure_of[c.id] if c.id < figure_of.size() else null
		var at := TorchBeams.torch_at(c, f, TorchBeams.aim_of(c, 1.0), 1.0, tuning.body)
		var t := Spots.ball_t(eye, dir, at, cfg.spot_lens_radius, best)
		if t < best:
			best = t
			cmd.spot_glare_id = c.id
			cmd.spot_glare_at = at
			cmd.spot_glare_from = eye
			cmd.spot_glare_dir = dir

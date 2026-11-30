## G1 city: the country round Rome out to the horizon, so the city never ends in a void
## (docs/plans/briefs/g1_purpose.md, "No edge to the world").
##
## The modelled ground (terrain.gd) is a 5 km square round the Forum. Beyond it:
##   - `far_height(x, z)`: the ground carried on. At the square's edge it is the edge itself; over
##     the next 1.5 km it settles into a low-detail Campagna: rolling ground (noise), the Tiber's
##     valley and channel along its real course to the sea and up past the Pons Mulvius, the
##     ridge of Monte Mario, the Sabatini hills, Soracte, the Alban hills and the Tiburtine and
##     Praenestine mountains on the skyline, and the coast of Latium with the sea beyond.
##     UrbsTerrain.height_at uses it outside the square, so the chunks the loader asks for
##     beyond it (to 4.25 km), the roads and anything standing there agree with it.
##   - `build(urbs, year, streets)`: one low-detail ground under everything, out to 96 km in
##     square rings of doubling cell size, drawn a little LOWER than the chunks (under the city
##     at the 50 m minimum of the field) so wherever a chunk is loaded the chunk wins and
##     wherever none is (street level, 1.5 km off) the far ground is there. It uses the chunks'
##     own ground material (terrain.gd), whose countryside colours, field parcels and haze (it
##     fades into the sky's horizon colour from 15 km) carry on past the square. With it: the
##     Tiber's water as one ribbon from the hills to the sea, the sea, the consular roads of
##     the year carried on from where the city's street data ends towards their real
##     destinations, and scattered farmsteads and copses.
## Geography: general atlas positions of rivers, coast, hills and towns (no dataset copied); the
## roads' destinations from their names (Tibur, Praeneste, Ostia...). Deterministic: no random.
class_name UrbsHorizon
extends RefCounted

const EDGE_BLEND := 1500.0      ## the square's edge settles into the country over this
const LEVELS := 6               ## square rings: half-size 3 km, 6, 12, 24, 48, 96 km
const CELL0 := 50.0             ## cell of the innermost ring (the field's 50 m blocks)
const HALF0 := 3000.0
const DROP := 2.0               ## the far ground lies this far under the chunks where they can load
const CHUNK_REACH := 4300.0     ## chunks load out to here (UrbsGeo.RADIUS_M + a chunk)
const RIBBON_EXTRA := 40.0      ## the water ribbon reaches this far past the channel's half-width
const ROAD_W := 12.0            ## the road's gravel ...
const VERGE_W := 36.0           ## ... and the trodden verge either side (what shows from far off)
const BUCKET := 1000.0          ## river/coast spatial index cell
const RIVER_REACH := 1600.0     ## the river shapes the ground this far off
const COARSE := 200.0           ## the river's distance, level and width on this grid within RIVER_REACH
const FINE := 25.0              ## ... and its distance on this grid within FINE_REACH (the channel)
const FINE_REACH := 160.0
const COUNTRY_CELL := 200.0     ## country() is baked on this grid ...
const COUNTRY_HALF := 16000.0   ## ... out to here (computed directly beyond)

## The Tiber beyond the city data (lat, lon): upstream of the Pons Mulvius, far end first, then
## downstream from the data's south end to the mouth by Ostia.
const TIBER_UP := [[42.13, 12.56], [42.07, 12.535], [42.025, 12.515], [41.995, 12.497], [41.968, 12.499],
	[41.950, 12.489], [41.940, 12.476]]
const TIBER_DOWN := [[41.860, 12.468], [41.851, 12.457], [41.843, 12.443], [41.835, 12.428],
	[41.826, 12.410], [41.812, 12.388], [41.797, 12.363], [41.782, 12.338], [41.768, 12.308],
	[41.757, 12.282], [41.747, 12.257], [41.738, 12.232], [41.733, 12.215]]
## The coast of Latium, north-west to south-east (lat, lon).
const COAST := [[42.10, 11.70], [42.03, 11.83], [41.95, 12.07], [41.90, 12.14], [41.83, 12.19],
	[41.77, 12.215], [41.738, 12.228], [41.70, 12.32], [41.63, 12.43], [41.56, 12.53],
	[41.45, 12.63], [41.30, 12.85]]
## The ranges on the skyline: [lat, lon, height m, radius m] (round hills) ...
const HILLS := [
	[41.925, 12.452, 105.0, 900.0],     # Monte Mario (a ridge: see _country)
	[42.10, 12.20, 420.0, 9000.0],      # the Sabatini hills round Lake Bracciano
	[42.24, 12.50, 600.0, 1700.0],      # Soracte
	[41.75, 12.70, 820.0, 7500.0],      # the Alban hills
	[41.76, 12.69, 140.0, 2500.0],      # ... Monte Cavo
]
## ... and the Apennine front east of the Campagna as a ridge line [lat, lon].
const RANGE := [[42.25, 12.62], [42.10, 12.76], [42.00, 12.84], [41.93, 12.86], [41.86, 12.95],
	[41.78, 13.05], [41.65, 13.15]]
const RANGE_H := 1000.0
const RANGE_R := 6000.0
## The consular roads carried on beyond the city data: street id -> waypoints (lat, lon).
const ROADS := {
	"via_lata": [[41.965, 12.478], [42.03, 12.488], [42.15, 12.44], [42.30, 12.42]],      # Flaminia
	"via_salaria": [[41.95, 12.52], [42.03, 12.585], [42.15, 12.66], [42.30, 12.75]],
	"via_nomentana": [[41.95, 12.565], [42.035, 12.65], [42.12, 12.70]],                  # Nomentum
	"via_tiburtina": [[41.935, 12.63], [41.963, 12.798], [42.02, 12.95]],                 # Tibur
	"via_praenestina": [[41.875, 12.67], [41.84, 12.89]],                                 # Praeneste
	"via_labicana": [[41.85, 12.67], [41.80, 12.80]],                                     # Labici
	"via_latina": [[41.80, 12.66], [41.70, 12.86], [41.60, 13.05]],
	"via_appia_outer": [[41.78, 12.62], [41.715, 12.665], [41.55, 12.90]],                # Aricia, the Pontine road
	"via_ostiensis": [[41.825, 12.44], [41.757, 12.292]],                                 # Ostia
	"via_aurelia": [[41.895, 12.40], [41.92, 12.25], [41.95, 12.07], [42.03, 11.85]],
}

static var _is_setup := false
static var _river := PackedVector2Array()     ## the whole Tiber, far upstream to the sea
static var _river_s := PackedFloat32Array()   ## distance along it, 0 at the city data's north end
static var _river_lv := PackedFloat32Array()  ## water level at each point
static var _rbuckets := {}                    ## Vector2i -> segment indices of _rq
static var _rq := PackedVector2Array()        ## the river resampled every 100 m, for distance queries
static var _rq_lv := PackedFloat32Array()
static var _rq_s := PackedFloat32Array()
static var _coarse := {}                      ## Vector2i (COARSE m cell corner) -> Vector3(distance, level, half-width)
static var _fine := {}                        ## Vector2i (FINE m vertex) -> distance to the centre line
static var _country := PackedFloat32Array()   ## country() on a COUNTRY_CELL grid over +-COUNTRY_HALF
static var _coast := PackedVector2Array()
static var _coast_sign := 1.0
static var _range := PackedVector2Array()
static var _hills: Array = []                 ## [Vector2 centre, height, radius]
static var _n1: FastNoiseLite = null
static var _n2: FastNoiseLite = null
static var _n3: FastNoiseLite = null
static var _blockmin := PackedFloat32Array()   ## the field's 50 m blocks, their lowest height
static var _block_n := 0
static var _ground_meshes: Array = []          ## [ArrayMesh] cached (the same every year)
static var _water_mesh: ArrayMesh = null
static var _sea_mesh: ArrayMesh = null
static var _scatter: Array = []                ## [[ArrayMesh/Mesh, Array[Transform3D], Color]]
static var _sea_material: ShaderMaterial = null
static var haze := Color(0.70, 0.78, 0.86)     ## the sky's horizon colour (set_haze)


# --- the ground beyond the field ------------------------------------------------------------

static func _setup() -> void:
	if _is_setup:
		return
	_is_setup = true
	_n1 = FastNoiseLite.new()
	_n1.seed = 509
	_n1.frequency = 1.0 / 7000.0
	_n1.fractal_octaves = 2
	_n2 = FastNoiseLite.new()
	_n2.seed = 390
	_n2.frequency = 1.0 / 1800.0
	_n2.fractal_octaves = 2
	_n3 = FastNoiseLite.new()
	_n3.seed = 264
	_n3.frequency = 1.0 / 2600.0
	_n3.fractal_type = FastNoiseLite.FRACTAL_RIDGED
	_n3.fractal_octaves = 3
	# the Tiber: upstream extension, the city's own course, downstream extension
	var up := PackedVector2Array()
	for p: Array in TIBER_UP:
		up.append(UrbsGeo.to_local(p[0], p[1]))
	var down := PackedVector2Array()
	for p: Array in TIBER_DOWN:
		down.append(UrbsGeo.to_local(p[0], p[1]))
	var course := UrbsTiber.course()
	var length := UrbsTiber.length()
	up = _chaikin(up + PackedVector2Array([course[0]]), 3)
	down = _chaikin(PackedVector2Array([course[course.size() - 1]]) + down, 3)
	var pts := PackedVector2Array()
	for i in up.size() - 1:
		pts.append(up[i])
	var first := pts.size()
	pts.append_array(course)
	for i in range(1, down.size()):
		pts.append(down[i])
	_river = pts
	_river_s.resize(pts.size())
	var acc := 0.0
	for i in range(first - 1, -1, -1):   # upstream: negative distances
		acc -= pts[i].distance_to(pts[i + 1])
		_river_s[i] = acc
	acc = 0.0
	for i in range(first, pts.size()):
		if i > first:
			acc += pts[i].distance_to(pts[i - 1])
		_river_s[i] = acc
	var s_end := acc
	var lv_end := UrbsTiber.water_level_at_s(length)
	_river_lv.resize(pts.size())
	for i in pts.size():
		var s := _river_s[i]
		if s < 0.0:
			_river_lv[i] = UrbsTiber.water_level_at_s(0.0) - s * 0.00008   # 8 cm a km upstream
		elif s <= length:
			_river_lv[i] = UrbsTiber.water_level_at_s(s)
		else:
			_river_lv[i] = lerpf(lv_end, 0.25, (s - length) / maxf(s_end - length, 1.0))
	_rq = _resample(_river, 100.0)
	_rq_lv.resize(_rq.size())
	_rq_s.resize(_rq.size())
	var k := 0
	var walked := _river_s[0]
	for i in _rq.size():
		# the level and distance along at each query point, from the nearest fine point
		while k < _river.size() - 2 and _river[k + 1].distance_to(_rq[i]) <= _river[k].distance_to(_rq[i]):
			k += 1
		_rq_lv[i] = _river_lv[k]
		_rq_s[i] = _river_s[k]
	_rbuckets = _index(_rq, RIVER_REACH + 100.0)
	_bake_river()
	for p: Array in COAST:
		_coast.append(UrbsGeo.to_local(p[0], p[1]))
	_coast_sign = 1.0
	_coast_sign = signf(_coast_side(Vector2.ZERO))   # the city is inland
	for p: Array in RANGE:
		_range.append(UrbsGeo.to_local(p[0], p[1]))
	for h: Array in HILLS:
		_hills.append([UrbsGeo.to_local(h[0], h[1]), float(h[2]), float(h[3])])


static func _chaikin(pts: PackedVector2Array, rounds: int) -> PackedVector2Array:
	var out := pts
	for r in rounds:
		var next := PackedVector2Array([out[0]])
		for i in out.size() - 1:
			next.append(out[i].lerp(out[i + 1], 0.25))
			next.append(out[i].lerp(out[i + 1], 0.75))
		next.append(out[out.size() - 1])
		out = next
	return out


## Segment indices of a polyline by BUCKET cell, each segment entered in every cell within `reach`.
static func _index(pts: PackedVector2Array, reach: float) -> Dictionary:
	var out := {}
	for i in pts.size() - 1:
		var a := pts[i]
		var b := pts[i + 1]
		var lo := Vector2i(floori((minf(a.x, b.x) - reach) / BUCKET), floori((minf(a.y, b.y) - reach) / BUCKET))
		var hi := Vector2i(floori((maxf(a.x, b.x) + reach) / BUCKET), floori((maxf(a.y, b.y) + reach) / BUCKET))
		for kx in range(lo.x, hi.x + 1):
			for kz in range(lo.y, hi.y + 1):
				var key := Vector2i(kx, kz)
				var list: PackedInt32Array = out.get(key, PackedInt32Array())
				list.append(i)   # (a packed array is a value: put it back)
				out[key] = list
	return out


## The Tiber nearest (x, z), exactly (on the 100 m query line): Vector3(distance to the centre
## line, water level, channel half-width); distance INF beyond RIVER_REACH.
static func _river_exact(x: float, z: float) -> Vector3:
	var key := Vector2i(floori(x / BUCKET), floori(z / BUCKET))
	if not _rbuckets.has(key):
		return Vector3(INF, 0.0, 0.0)
	var p := Vector2(x, z)
	var best := INF
	var best_lv := 0.0
	var best_s := 0.0
	for i: int in _rbuckets[key]:
		var a := _rq[i]
		var ab := _rq[i + 1] - a
		var t := clampf((p - a).dot(ab) / maxf(ab.length_squared(), 0.001), 0.0, 1.0)
		var d := p.distance_to(a + ab * t)
		if d < best:
			best = d
			best_lv = lerpf(_rq_lv[i], _rq_lv[i + 1], t)
			best_s = lerpf(_rq_s[i], _rq_s[i + 1], t)
	return Vector3(best, best_lv, _half_width(best_s))


static func _half_width(s: float) -> float:
	return UrbsTiber.half_width() * (1.0 + clampf(s / 30000.0, 0.0, 0.5))   # wider towards the sea


## The river's distance, level and width baked on two grids (the exact query is too slow for
## every vertex of the far ground and the chunks beyond the field): COARSE within RIVER_REACH,
## and the distance alone on FINE within FINE_REACH, where the channel's banks are.
static func _bake_river() -> void:
	var reach := RIVER_REACH + 2.0 * COARSE
	for i in _rq.size() - 1:
		var a := _rq[i]
		var b := _rq[i + 1]
		var lo := Vector2i(floori((minf(a.x, b.x) - reach) / COARSE), floori((minf(a.y, b.y) - reach) / COARSE))
		var hi := Vector2i(ceili((maxf(a.x, b.x) + reach) / COARSE), ceili((maxf(a.y, b.y) + reach) / COARSE))
		for kz in range(lo.y, hi.y + 1):
			for kx in range(lo.x, hi.x + 1):
				var key := Vector2i(kx, kz)
				if _coarse.has(key):
					continue
				var q := Vector2(kx, kz) * COARSE
				var ab := b - a
				var t := clampf((q - a).dot(ab) / maxf(ab.length_squared(), 0.001), 0.0, 1.0)
				if q.distance_to(a + ab * t) > reach:
					continue
				_coarse[key] = _river_exact(q.x, q.y)
	for i in _rq.size() - 1:
		var a := _rq[i]
		var b := _rq[i + 1]
		var ab := b - a
		var lo := Vector2i(floori((minf(a.x, b.x) - FINE_REACH) / FINE), floori((minf(a.y, b.y) - FINE_REACH) / FINE))
		var hi := Vector2i(ceili((maxf(a.x, b.x) + FINE_REACH) / FINE), ceili((maxf(a.y, b.y) + FINE_REACH) / FINE))
		for kz in range(lo.y, hi.y + 1):
			for kx in range(lo.x, hi.x + 1):
				var q := Vector2(kx, kz) * FINE
				var t := clampf((q - a).dot(ab) / maxf(ab.length_squared(), 0.001), 0.0, 1.0)
				var d := q.distance_to(a + ab * t)
				var key := Vector2i(kx, kz)
				if d < _fine.get(key, INF):
					_fine[key] = d


## The Tiber near (x, z): [distance to the centre line, water level, channel half-width]
## (distance INF beyond RIVER_REACH). From the baked grids: cheap.
static func river_at(x: float, z: float) -> Array:
	_setup()
	var fx := x / COARSE
	var fz := z / COARSE
	var i := floori(fx)
	var j := floori(fz)
	var u := fx - i
	var v := fz - j
	var c00: Vector3 = _coarse.get(Vector2i(i, j), Vector3(INF, 0, 0))
	var c10: Vector3 = _coarse.get(Vector2i(i + 1, j), Vector3(INF, 0, 0))
	var c01: Vector3 = _coarse.get(Vector2i(i, j + 1), Vector3(INF, 0, 0))
	var c11: Vector3 = _coarse.get(Vector2i(i + 1, j + 1), Vector3(INF, 0, 0))
	if is_inf(c00.x) or is_inf(c10.x) or is_inf(c01.x) or is_inf(c11.x):
		return [INF, 0.0, 0.0]
	var c := c00.lerp(c10, u).lerp(c01.lerp(c11, u), v)
	var d := c.x
	var f := _fine_distance(x, z)
	if f < FINE_REACH:
		d = minf(d, f)
	return [d, c.y, c.z]


static func _fine_distance(x: float, z: float) -> float:
	var fx := x / FINE
	var fz := z / FINE
	var i := floori(fx)
	var j := floori(fz)
	var u := fx - i
	var v := fz - j
	var d00: float = _fine.get(Vector2i(i, j), FINE_REACH)
	var d10: float = _fine.get(Vector2i(i + 1, j), FINE_REACH)
	var d01: float = _fine.get(Vector2i(i, j + 1), FINE_REACH)
	var d11: float = _fine.get(Vector2i(i + 1, j + 1), FINE_REACH)
	return lerpf(lerpf(d00, d10, u), lerpf(d01, d11, u), v)


static func _resample(pts: PackedVector2Array, step: float) -> PackedVector2Array:
	var out := PackedVector2Array([pts[0]])
	var next := step
	var acc := 0.0
	for i in pts.size() - 1:
		var a := pts[i]
		var b := pts[i + 1]
		var seg := a.distance_to(b)
		while next <= acc + seg:
			out.append(a.lerp(b, (next - acc) / seg))
			next += step
		acc += seg
	out.append(pts[pts.size() - 1])
	return out


## Signed distance to the coast (positive inland), metres.
static func coast_distance(x: float, z: float) -> float:
	_setup()
	return _coast_side(Vector2(x, z)) * _coast_sign


static func _coast_side(p: Vector2) -> float:
	var best := INF
	var side := 1.0
	for i in _coast.size() - 1:
		var a := _coast[i]
		var b := _coast[i + 1]
		var ab := b - a
		var t := clampf((p - a).dot(ab) / ab.length_squared(), 0.0, 1.0)
		var d := p.distance_to(a + ab * t)
		if d < best:
			best = d
			side = signf(ab.cross(p - a)) if ab.cross(p - a) != 0.0 else 1.0
	return best * side


static func _range_distance(p: Vector2) -> float:
	var best := INF
	for i in _range.size() - 1:
		var a := _range[i]
		var ab := _range[i + 1] - a
		var t := clampf((p - a).dot(ab) / ab.length_squared(), 0.0, 1.0)
		best = minf(best, p.distance_to(a + ab * t))
	return best


## The countryside's own height at (x, z), before the river: rolling ground, the hills on the
## skyline, the coast.
static func country(x: float, z: float) -> float:
	_setup()
	var p := Vector2(x, z)
	var h := 32.0 + 22.0 * _n1.get_noise_2d(x, z) + 7.0 * _n2.get_noise_2d(x, z)
	# Monte Mario: a ridge running north-south over the river's west bank
	var mm: Vector2 = _hills[0][0]
	h += 105.0 * exp(-(pow((x - mm.x) / 650.0, 2.0) + pow((z - mm.y) / 1900.0, 2.0)))
	for k in range(1, _hills.size()):
		var c: Vector2 = _hills[k][0]
		var r: float = _hills[k][2]
		h += float(_hills[k][1]) * exp(-p.distance_squared_to(c) / (r * r)) * (0.85 + 0.3 * _n2.get_noise_2d(x * 2.0, z * 2.0))
	var dr := _range_distance(p)
	if dr < RANGE_R * 3.0:
		h += RANGE_H * exp(-pow(dr / RANGE_R, 2.0)) * (0.55 + 0.6 * (_n3.get_noise_2d(x, z) * 0.5 + 0.5))
	var cd := coast_distance(x, z)
	if cd < 8000.0:
		h *= smoothstep(-300.0, 7000.0, cd)
		if cd < 0.0:
			h = minf(h, -2.0 + cd * 0.004)
	return h


## country() from its baked grid within COUNTRY_HALF (it is smooth), directly beyond.
static func country_fast(x: float, z: float) -> float:
	_setup()
	if absf(x) >= COUNTRY_HALF or absf(z) >= COUNTRY_HALF:
		return country(x, z)
	var n := roundi(2.0 * COUNTRY_HALF / COUNTRY_CELL)
	if _country.is_empty():
		_country.resize((n + 1) * (n + 1))
		for j in n + 1:
			for i in n + 1:
				_country[j * (n + 1) + i] = country(-COUNTRY_HALF + i * COUNTRY_CELL, -COUNTRY_HALF + j * COUNTRY_CELL)
	var fx := (x + COUNTRY_HALF) / COUNTRY_CELL
	var fz := (z + COUNTRY_HALF) / COUNTRY_CELL
	var i := mini(int(fx), n - 1)
	var j := mini(int(fz), n - 1)
	var k := j * (n + 1) + i
	return lerpf(lerpf(_country[k], _country[k + 1], fx - i), lerpf(_country[k + n + 1], _country[k + n + 2], fx - i), fz - j)


## The river's mark on height `h` at (x, z): its valley floor and its channel. `slack` (m)
## widens the channel (the far ground's coarse cells must never stand over the water).
static func carve(x: float, z: float, h: float, slack := 0.0) -> float:
	var r := river_at(x, z)
	var d: float = r[0]
	if d >= RIVER_REACH:
		return h
	var lv: float = r[1]
	var hw: float = r[2]
	var plain := lv + 3.0 + d * 0.003
	h = lerpf(minf(plain, h), h, smoothstep(hw + 250.0, RIVER_REACH, d))
	var bank := lerpf(lv - 2.2, lv + 3.0, smoothstep(hw - 5.0, hw + 45.0, maxf(d - slack, 0.0)))
	return minf(h, bank)


## The ground beyond the modelled field (UrbsTerrain.height_at outside its square): the edge
## carried on, settling into the countryside over EDGE_BLEND, with the Tiber cut into it.
static func far_height(x: float, z: float, edge: float, slack := 0.0) -> float:
	var outside := maxf(absf(x), absf(z)) - UrbsTerrain.HALF_M
	var t := smoothstep(0.0, EDGE_BLEND, outside)
	var h := lerpf(edge, country_fast(x, z), t)
	var cut := carve(x, z, h, slack)
	return lerpf(h, cut, smoothstep(0.0, 200.0, outside))


# --- the far ground, water and life ---------------------------------------------------------

## Add the far country under `urbs` for `year`; `streets` (UrbsStreets, built) gives the roads.
## Returns the node holding it all (urbs.gd frees it with the year's other nodes).
static func build(urbs: Node3D, year: int, streets: Object) -> Node3D:
	_setup()
	var t0 := Time.get_ticks_msec()
	var root := Node3D.new()
	root.name = "UrbsHorizon"
	urbs.add_child(root)
	if _ground_meshes.is_empty():
		_build_ground()
	var mat := UrbsTerrain._ground_material()
	for m: ArrayMesh in _ground_meshes:
		var mi := MeshInstance3D.new()
		mi.mesh = m
		mi.material_override = mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(mi)
	if _water_mesh == null:
		_water_mesh = _build_river()
		_sea_mesh = _build_sea()
	var wmi := MeshInstance3D.new()
	wmi.name = "Tiber"
	wmi.mesh = _water_mesh
	wmi.material_override = UrbsMaterials.get_material("tiber_water")
	wmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(wmi)
	var smi := MeshInstance3D.new()
	smi.name = "Sea"
	smi.mesh = _sea_mesh
	smi.material_override = sea_material()
	smi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(smi)
	var roads := _build_roads(streets)
	if roads != null:
		root.add_child(roads)
	if _scatter.is_empty():
		_build_scatter()
	for item: Array in _scatter:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.mesh = item[0]
		var xfs: Array = item[1]
		mm.instance_count = xfs.size()
		for i in xfs.size():
			mm.set_instance_transform(i, xfs[i])
			mm.set_instance_color(i, item[2])
		var inst := MultiMeshInstance3D.new()
		inst.multimesh = mm
		inst.material_override = _scatter_material()
		inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(inst)
	print("HORIZON built in %d ms" % (Time.get_ticks_msec() - t0))
	return root


## The field's lowest height in each 50 m block (the far ground under the city never stands
## over the chunks' own).
static func _prepare_blockmin() -> void:
	if not _blockmin.is_empty():
		return
	var h := UrbsTerrain.field()
	var per := int(CELL0 / UrbsTerrain.CELL_M)
	_block_n = UrbsTerrain.CELLS / per
	_blockmin.resize(_block_n * _block_n)
	for bj in _block_n:
		for bi in _block_n:
			var lo := INF
			for j in range(bj * per, bj * per + per + 1):
				var row := j * UrbsTerrain.VERTS
				for i in range(bi * per, bi * per + per + 1):
					lo = minf(lo, h[row + i])
			_blockmin[bj * _block_n + bi] = lo


## The far ground's height at a vertex of `cell` metres (lower than anything the chunks draw).
static func _under_height(x: float, z: float, cell: float) -> float:
	var half := UrbsTerrain.HALF_M
	if absf(x) <= half + 0.01 and absf(z) <= half + 0.01:
		var per := CELL0
		var bi := floori((x + half) / per + 0.5)
		var bj := floori((z + half) / per + 0.5)
		var lo := INF
		for dj in [-1, 0]:
			for di in [-1, 0]:
				var i := clampi(bi + di, 0, _block_n - 1)
				var j := clampi(bj + dj, 0, _block_n - 1)
				lo = minf(lo, _blockmin[j * _block_n + i])
		return lo - DROP
	var y := UrbsTerrain.height_at_slack(x, z, cell)
	var r := Vector2(x, z).length()
	return y - DROP * (1.0 - smoothstep(CHUNK_REACH, CHUNK_REACH + 800.0, r))


static func _build_ground() -> void:
	_prepare_blockmin()
	for level in LEVELS:
		var cell := CELL0 * pow(2.0, level)
		var half := HALF0 * pow(2.0, level)
		var inner := 0.0 if level == 0 else half * 0.5
		var n := roundi(2.0 * half / cell)
		# heights on the level's grid
		var hs := PackedFloat32Array()
		hs.resize((n + 1) * (n + 1))
		for j in n + 1:
			for i in n + 1:
				var x := -half + i * cell
				var z := -half + j * cell
				if level > 0 and absf(x) < inner - 0.1 and absf(z) < inner - 0.1:
					hs[j * (n + 1) + i] = 0.0
					continue
				hs[j * (n + 1) + i] = _under_height(x, z, cell)
		# pieces: the innermost level in 4 x 4 tiles, the rings in 4 strips each, for culling
		var pieces: Array = []
		if level == 0:
			var q := n / 4
			for tj in 4:
				for ti in 4:
					pieces.append(Rect2i(ti * q, tj * q, q, q))
		else:
			var a := roundi((half - inner) / cell)   # cells across the ring's band
			pieces.append(Rect2i(0, 0, n, a))
			pieces.append(Rect2i(0, n - a, n, a))
			pieces.append(Rect2i(0, a, a, n - 2 * a))
			pieces.append(Rect2i(n - a, a, a, n - 2 * a))
		for r: Rect2i in pieces:
			_ground_meshes.append(_grid_mesh(hs, n, half, cell, r, level > 0))


## One piece of a level's grid as a mesh (with a skirt round it hiding the seams between levels).
static func _grid_mesh(hs: PackedFloat32Array, n: int, half: float, cell: float, r: Rect2i, skirt: bool) -> ArrayMesh:
	var pp := PackedVector3Array()
	var pn := PackedVector3Array()
	var idx := PackedInt32Array()
	var w := r.size.x + 1
	for j in range(r.position.y, r.end.y + 1):
		for i in range(r.position.x, r.end.x + 1):
			var k := j * (n + 1) + i
			var x := -half + i * cell
			var z := -half + j * cell
			pp.append(Vector3(x, hs[k], z))
			var hl := hs[j * (n + 1) + maxi(i - 1, 0)]
			var hr := hs[j * (n + 1) + mini(i + 1, n)]
			var hu := hs[maxi(j - 1, 0) * (n + 1) + i]
			var hd := hs[mini(j + 1, n) * (n + 1) + i]
			pn.append(Vector3(hl - hr, 2.0 * cell, hu - hd).normalized())
	for j in r.size.y:
		for i in r.size.x:
			var a := j * w + i
			idx.append_array([a, a + 1, a + w, a + 1, a + w + 1, a + w])
	if skirt:
		var ring: Array = []
		for i in w:
			ring.append(i)
		for j in range(1, r.size.y + 1):
			ring.append(j * w + w - 1)
		for i in range(w - 2, -1, -1):
			ring.append(r.size.y * w + i)
		for j in range(r.size.y - 1, 0, -1):
			ring.append(j * w)
		var base := pp.size()
		for k: int in ring:
			pp.append(pp[k] - Vector3(0, 6.0 + cell * 0.05, 0))
			pn.append(pn[k])
		for k in ring.size():
			var t0: int = ring[k]
			var t1: int = ring[(k + 1) % ring.size()]
			var s0 := base + k
			var s1 := base + (k + 1) % ring.size()
			idx.append_array([t0, t1, s0, t1, s1, s0, t0, s0, t1, t1, s0, s1])
	var arr: Array = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = pp
	arr[Mesh.ARRAY_NORMAL] = pn
	arr[Mesh.ARRAY_INDEX] = idx
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return mesh


## The Tiber as one ribbon of water from the hills to the sea. Inside the modelled field it lies
## under the chunks' own water (seen only where no chunk is loaded).
static func _build_river() -> ArrayMesh:
	var pp := PackedVector3Array()
	var idx := PackedInt32Array()
	var half := UrbsTerrain.HALF_M
	var step := 0
	for i in _river.size():
		var prev := _river[maxi(i - 1, 0)]
		var next := _river[mini(i + 1, _river.size() - 1)]
		var t := (next - prev).normalized()
		var nrm := Vector2(-t.y, t.x)
		var p := _river[i]
		var r := river_at(p.x, p.y)
		var hw: float = r[2] + RIBBON_EXTRA
		var inside := maxf(absf(p.x), absf(p.y)) - half
		var lv := _river_lv[i] - 0.6 * (1.0 - smoothstep(-60.0, 0.0, inside))
		pp.append(Vector3(p.x + nrm.x * hw, lv, p.y + nrm.y * hw))
		pp.append(Vector3(p.x - nrm.x * hw, lv, p.y - nrm.y * hw))
		if i > 0:
			var a := (i - 1) * 2
			idx.append_array([a, a + 2, a + 1, a + 1, a + 2, a + 3])
		step += 1
	var nn := PackedVector3Array()
	nn.resize(pp.size())
	nn.fill(Vector3.UP)
	var arr: Array = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = pp
	arr[Mesh.ARRAY_NORMAL] = nn
	arr[Mesh.ARRAY_INDEX] = idx
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return mesh


## The sea: a plane at sea level over the coast's far side, out to the horizon.
static func _build_sea() -> ArrayMesh:
	var far := HALF0 * pow(2.0, LEVELS - 1)
	var n := 48
	var c := 2.0 * far / n
	var pp := PackedVector3Array()
	var idx := PackedInt32Array()
	for j in n:
		for i in n:
			var x0 := -far + i * c
			var z0 := -far + j * c
			var wet := false
			for v: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(0, 1), Vector2(1, 1)]:
				if coast_distance(x0 + v.x * c, z0 + v.y * c) < 3000.0:
					wet = true
			if not wet:
				continue
			var b := pp.size()
			pp.append(Vector3(x0, 0.0, z0))
			pp.append(Vector3(x0 + c, 0.0, z0))
			pp.append(Vector3(x0 + c, 0.0, z0 + c))
			pp.append(Vector3(x0, 0.0, z0 + c))
			idx.append_array([b, b + 1, b + 3, b + 1, b + 2, b + 3])
	var nn := PackedVector3Array()
	nn.resize(pp.size())
	nn.fill(Vector3.UP)
	var arr: Array = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = pp
	arr[Mesh.ARRAY_NORMAL] = nn
	arr[Mesh.ARRAY_INDEX] = idx
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return mesh


## The sea's look: a deep blue-green that takes the sky's sheen and fades into the haze.
static func sea_material() -> ShaderMaterial:
	if _sea_material != null:
		return _sea_material
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode cull_disabled;
uniform vec4 haze_col : source_color = vec4(0.7, 0.78, 0.86, 1.0);
uniform float far_begin = 15000.0;
uniform float far_end = 70000.0;
varying vec3 wpos;
void vertex() { wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float ff = smoothstep(far_begin, far_end, length(wpos - CAMERA_POSITION_WORLD));
	ALBEDO = vec3(0.05, 0.13, 0.16) * (1.0 - ff);
	ROUGHNESS = 0.15;
	SPECULAR = 0.5;
	EMISSION = haze_col.rgb * ff;
}
"""
	_sea_material = ShaderMaterial.new()
	_sea_material.shader = sh
	return _sea_material


## The haze colour the far country and the sea fade into (atmosphere.gd: the sky's horizon).
static func set_haze(colour: Color) -> void:
	haze = colour
	if UrbsTerrain._material != null:
		UrbsTerrain._material.set_shader_parameter("haze_col", colour)
	sea_material().set_shader_parameter("haze_col", colour)


## The consular roads standing in the year, carried on beyond the street data's end towards
## their destinations: gravel strips on the far ground.
static func _build_roads(streets: Object) -> Node3D:
	if streets == null:
		return null
	var ids: Array = streets.call("street_ids")
	var lines: Array = []
	for id: String in ROADS:
		if not ids.has(id):
			continue
		var s: Dictionary = {}
		for st: Dictionary in streets.get("streets"):
			if str(st.get("id", "")) == id:
				s = st
		if s.is_empty():
			continue
		var pts: PackedVector2Array = s["pts"]
		var a: Vector2 = pts[0]
		var b: Vector2 = pts[pts.size() - 1]
		var start := b if b.length() >= a.length() else a
		var line := PackedVector2Array([start])
		for w: Array in ROADS[id]:
			line.append(UrbsGeo.to_local(w[0], w[1]))
		line = _chaikin(line, 2)
		line[0] = start
		var dense := PackedVector2Array()
		for i in line.size() - 1:
			var seg := line[i].distance_to(line[i + 1])
			var k := maxi(1, ceili(seg / 60.0))
			for m in k:
				dense.append(line[i].lerp(line[i + 1], float(m) / k))
		dense.append(line[line.size() - 1])
		lines.append(dense)
	if lines.is_empty():
		return null
	var node := Node3D.new()
	node.name = "Roads"
	for layer: Array in [[VERGE_W, 0.35, Color(0.70, 0.64, 0.49)], [ROAD_W, 0.6, Color(0.88, 0.82, 0.70)]]:
		var pp := PackedVector3Array()
		var pn := PackedVector3Array()
		var idx := PackedInt32Array()
		for dense: PackedVector2Array in lines:
			var base := pp.size()
			for i in dense.size():
				var p := dense[i]
				var t := (dense[mini(i + 1, dense.size() - 1)] - dense[maxi(i - 1, 0)]).normalized()
				var nrm := Vector2(-t.y, t.x) * float(layer[0]) * 0.5
				var y := UrbsTerrain.height_at(p.x, p.y)
				var r := river_at(p.x, p.y)
				if float(r[0]) < float(r[2]) + 60.0:
					y = maxf(y, float(r[1]) + 2.5)   # a bridge over the Tiber
				y = maxf(y, 0.5)
				var lift: float = float(layer[1]) * (1.0 if p.length() < CHUNK_REACH + 300.0 else 2.5)
				for side in [1.0, -1.0]:
					var q: Vector2 = p + nrm * side
					pp.append(Vector3(q.x, maxf(y, UrbsTerrain.height_at(q.x, q.y)) + lift, q.y))
					pn.append(Vector3.UP)
				if i > 0:
					var c := base + (i - 1) * 2
					idx.append_array([c, c + 2, c + 1, c + 1, c + 2, c + 3])
		var arr: Array = []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = pp
		arr[Mesh.ARRAY_NORMAL] = pn
		arr[Mesh.ARRAY_INDEX] = idx
		var mesh := ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		var mat := StandardMaterial3D.new()
		mat.albedo_color = layer[2]
		mat.roughness = 1.0
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		var mi := MeshInstance3D.new()
		mi.mesh = mesh
		mi.material_override = mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.add_child(mi)
	return node


static var _scatter_mat: StandardMaterial3D = null


static func _scatter_material() -> StandardMaterial3D:
	if _scatter_mat == null:
		_scatter_mat = StandardMaterial3D.new()
		_scatter_mat.vertex_color_use_as_albedo = true
		_scatter_mat.vertex_color_is_srgb = true
		_scatter_mat.roughness = 1.0
		_scatter_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	return _scatter_mat


static func _hash(a: int, b: int, s: int) -> float:
	return UrbsSite.ihash(a, b, s)


## Farmsteads and copses over the country beyond the field, out to 13 km: a 120 m grid, each
## cell holding a clump of trees or a farmstead by hashes and the lie of the land (none in the
## river, the sea, on steep slopes or on the roads' line).
static func _build_scatter() -> void:
	var crown := SphereMesh.new()
	crown.radius = 1.0
	crown.height = 1.6
	crown.radial_segments = 7
	crown.rings = 3
	var house := BoxMesh.new()
	house.size = Vector3(1, 1, 1)
	var roof := PrismMesh.new()
	roof.size = Vector3(1, 1, 1)
	var trees: Array = []
	var houses: Array = []
	var roofs: Array = []
	var cell := 120.0
	var reach := 13000.0
	var n := int(reach / cell)
	var half := UrbsTerrain.HALF_M + 60.0
	var wood := FastNoiseLite.new()
	wood.seed = 133
	wood.frequency = 1.0 / 2200.0
	for j in range(-n, n):
		for i in range(-n, n):
			var x := (i + 0.5) * cell
			var z := (j + 0.5) * cell
			if absf(x) < half and absf(z) < half:
				continue
			var r := Vector2(x, z).length()
			if r > reach:
				continue
			x += (_hash(i, j, 1) - 0.5) * cell * 0.7
			z += (_hash(i, j, 2) - 0.5) * cell * 0.7
			if coast_distance(x, z) < 300.0:
				continue
			var rv := river_at(x, z)
			if float(rv[0]) < float(rv[2]) + 80.0:
				continue
			var y := UrbsTerrain.height_at(x, z)
			var slope := absf(UrbsTerrain.height_at(x + 20.0, z) - UrbsTerrain.height_at(x - 20.0, z)) + absf(UrbsTerrain.height_at(x, z + 20.0) - UrbsTerrain.height_at(x, z - 20.0))
			var w := wood.get_noise_2d(x, z) * 0.5 + 0.5
			var roll := _hash(i, j, 3)
			if roll < 0.05 + 0.5 * smoothstep(0.55, 0.8, w) + 0.25 * smoothstep(8.0, 20.0, slope):
				var count := 1 + int(_hash(i, j, 4) * 3.0)
				for c in count:
					var tx := x + (_hash(i * 7 + c, j, 5) - 0.5) * 40.0
					var tz := z + (_hash(i, j * 7 + c, 6) - 0.5) * 40.0
					var s := 5.0 + 6.0 * _hash(i + c, j - c, 7)
					var ty := UrbsTerrain.height_at(tx, tz)
					trees.append(Transform3D(Basis().scaled(Vector3(s, s * 0.9, s)), Vector3(tx, ty + s * 0.55, tz)))
			elif roll > 0.955 and slope < 10.0 and r > half + 200.0:
				var yaw := _hash(i, j, 8) * PI
				var size := Vector3(16.0 + 10.0 * _hash(i, j, 9), 6.0, 11.0)
				var b := Basis(Vector3.UP, yaw)
				houses.append(Transform3D(b.scaled(size), Vector3(x, y + size.y * 0.5 - 0.5, z)))
				roofs.append(Transform3D(b.scaled(Vector3(size.x * 1.08, 3.0, size.z * 1.1)), Vector3(x, y + size.y - 0.5 + 1.5, z)))
	_scatter = [[crown, trees, Color(0.20, 0.27, 0.13)], [house, houses, Color(0.86, 0.80, 0.68)],
		[_roof_mesh(roof), roofs, Color(0.72, 0.36, 0.22)]]


## A gabled roof whose ridge runs along x (PrismMesh's ridge runs along z).
static func _roof_mesh(prism: PrismMesh) -> ArrayMesh:
	var arrays := prism.get_mesh_arrays()
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var norms: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	for i in verts.size():
		verts[i] = Vector3(verts[i].z, verts[i].y, verts[i].x)
		norms[i] = Vector3(norms[i].z, norms[i].y, norms[i].x)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = norms
	arrays[Mesh.ARRAY_TANGENT] = null
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh

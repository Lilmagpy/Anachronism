## G1 city: finding your way round Rome (docs/plans/briefs/g1_purpose.md, "Rome that makes sense").
##
##   - Markers: every place with an action this year (view["places"], places.gd) and every open
##     objective's place (view["campaign"].objectives[].where, kind "place") floats an icon by its
##     role (the Senate, a temple, the treasury, an assembly, the games, the harbour, the army,
##     other) over its building, the same size on screen whatever the distance, pushed apart and
##     tied to the building by a thin line where they would overlap. The name shows on hover,
##     when the camera is near, and always for the current objective. Click: fly there and open
##     the card. Nothing else in the city carries a marker.
##   - Objectives: their place gets a beacon (a shaft of light over the building) and, while it
##     is off the screen, an arrow at the screen's edge pointing to it (click: fly there).
##   - The mini-map (bottom right): the relief, the Tiber, the Servian circuit, the markers, and
##     where the camera is and which way it looks; click to go there. A compass on it turns with
##     the view; click it to face north. Under it, the previous / next place ([ and ] keys).
## It reads Urbs every frame (the camera, the monuments, the places) and keeps no game state.
class_name UrbsNav
extends CanvasLayer

signal place_clicked(id: String)        ## a marker, an edge arrow or the next/previous button
signal ground_clicked(at: Vector3)      ## the mini-map: a local point
signal north_clicked                    ## the compass

## places.gd roles -> marker roles
const ROLE_OF := {"senate_house": "senate", "rostra": "assembly", "assembly": "assembly", "campus": "army",
	"treasury": "treasury", "temple": "temple", "circus": "games", "arena": "games", "theatre": "games",
	"harbour": "harbour", "workshop": "other", "gate": "army", "domus": "other", "anachronism": "other"}
const COLOURS := {"senate": Color(0.66, 0.14, 0.12), "assembly": Color(0.16, 0.38, 0.66),
	"treasury": Color(0.80, 0.56, 0.10), "temple": Color(0.50, 0.26, 0.60), "games": Color(0.18, 0.52, 0.26),
	"harbour": Color(0.10, 0.47, 0.55), "army": Color(0.44, 0.24, 0.14), "other": Color(0.42, 0.40, 0.36)}
const ICONS := {"senate": "column", "treasury": "scales", "temple": "fire", "games": "horse",
	"harbour": "anchor", "army": "helm", "other": "star"}
const ROLE_WORDS := {"senate": "The Senate", "assembly": "The people's assembly", "treasury": "The treasury",
	"temple": "A temple", "games": "The games", "harbour": "The harbour", "army": "The army", "other": "A place"}
const MAP_R := 3000.0          ## the mini-map shows +-this many metres round the Forum
const MAP_PX := 196.0
const RELIEF_N := 140
const NEAR_CITY := 520.0       ## names show when the camera is this near (city view) ...
const NEAR_STREET := 140.0     ## ... or on the street
const STREET_REACH := 1400.0   ## on the street, markers further than this hide (objectives stay)

var urbs: Node                 ## Urbs
var entries: Array = []        ## [{id, role, title, objective, current}] in list order
var _markers := {}             ## id -> Marker
var _arrows := {}              ## id -> Marker (arrow mode)
var _beacons := {}             ## id -> MeshInstance3D
var _root := Control.new()
var _mark_layer := Control.new()
var _map: MiniMap
var _prev := Button.new()
var _next := Button.new()
var _which := Label.new()
var _cursor := -1
var _textures := {}
var _beacon_mat: ShaderMaterial
var _year := 999999


func _ready() -> void:
	layer = 15   # under the HUD's cards (20) and dialogs
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.theme = UiStyle.theme()
	add_child(_root)
	_mark_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	_mark_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_mark_layer)
	_map = MiniMap.new()
	_map.nav = self
	_map.custom_minimum_size = Vector2(MAP_PX, MAP_PX)
	_map.size = Vector2(MAP_PX, MAP_PX)
	_map.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_map.offset_left = -MAP_PX - 16.0
	_map.offset_right = -16.0
	_map.offset_top = -MAP_PX - 52.0
	_map.offset_bottom = -52.0
	_root.add_child(_map)
	# previous / next place under the map
	var row := HBoxContainer.new()
	row.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	row.offset_left = -MAP_PX - 16.0
	row.offset_right = -16.0
	row.offset_top = -46.0
	row.offset_bottom = -14.0
	row.add_theme_constant_override("separation", 4)
	for b: Button in [_prev, _next]:
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size = Vector2(34, 30)
		b.add_theme_font_size_override("font_size", 18)
	_prev.text = "‹"
	_next.text = "›"
	_prev.tooltip_text = "The previous place ( [ )"
	_next.tooltip_text = "The next place ( ] )"
	_prev.pressed.connect(func() -> void: step(-1))
	_next.pressed.connect(func() -> void: step(1))
	var pill := PanelContainer.new()
	pill.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var ps := StyleBoxFlat.new()
	ps.bg_color = Color(0.99, 0.96, 0.88, 0.92)
	ps.border_color = Color(UiStyle.GOLD_DARK, 0.7)
	ps.set_border_width_all(1)
	ps.set_corner_radius_all(7)
	ps.content_margin_left = 6
	ps.content_margin_right = 6
	pill.add_theme_stylebox_override("panel", ps)
	_which.add_theme_font_override("font", UiStyle.font("body", 800))
	_which.add_theme_font_size_override("font_size", 13)
	_which.add_theme_color_override("font_color", UiStyle.INK)
	_which.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_which.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_which.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_which.clip_text = true
	_which.custom_minimum_size = Vector2(100, 26)
	pill.add_child(_which)
	pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(_prev)
	row.add_child(pill)
	row.add_child(_next)
	_root.add_child(row)
	_beacon_mat = ShaderMaterial.new()
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
uniform vec4 colour : source_color = vec4(1.0, 0.82, 0.38, 1.0);
varying float up;
void vertex() { up = UV.y; }
void fragment() {
	float edge = pow(1.0 - abs(dot(NORMAL, VIEW)), 1.6);
	float fall = pow(up, 1.6);
	float pulse = 0.78 + 0.22 * sin(TIME * 2.2 - (1.0 - up) * 6.0);
	ALBEDO = colour.rgb;
	ALPHA = (1.0 - edge) * fall * pulse * 0.55;
}
"""
	_beacon_mat.shader = sh


## The places to mark: `todo` (UrbsPlaces.todo: {id, title, role, open}) and the campaign
## (view["campaign"] or null); `standing` the monuments of the year.
func set_places(todo: Array, campaign: Variant, standing: Array, year: int) -> void:
	var list: Array = []
	var seen := {}
	var current_id := ""
	var objective_ids := {}
	if campaign is Dictionary:
		var cur := str(campaign.get("current", ""))
		for o in campaign.get("objectives", []):
			if not (o is Dictionary) or str(o.get("state", "open")) != "open":
				continue
			var w: Variant = o.get("where")
			if not (w is Dictionary) or str(w.get("kind", "")) != "place":
				continue
			var mid := str(w.get("monument_id", ""))
			if not standing.has(mid):
				continue
			objective_ids[mid] = str(o.get("text", ""))
			if str(o.get("id", "")) == cur:
				current_id = mid
	# the objectives first (the current one at the very front), then "Rome this year"
	var titles := {}
	var roles := {}
	for item in todo:
		titles[str(item["id"])] = str(item.get("title", item["id"]))
		roles[str(item["id"])] = str(item.get("role", ""))
	var obj_order: Array = objective_ids.keys()
	obj_order.sort_custom(func(a, b): return (a == current_id) and not (b == current_id))
	for mid in obj_order:
		list.append(_entry(mid, titles.get(mid, ""), roles.get(mid, ""), true, mid == current_id, objective_ids[mid]))
		seen[mid] = true
	for item in todo:
		var id := str(item["id"])
		if seen.has(id):
			continue
		list.append(_entry(id, str(item.get("title", id)), str(item.get("role", "")), false, false, ""))
		seen[id] = true
	entries = list
	if year != _year:
		_year = year
		_map.bake()
	_rebuild()


func _entry(id: String, title: String, role: String, objective: bool, current: bool, why: String) -> Dictionary:
	var info: Dictionary = urbs.monuments.info(id) if urbs != null else {}
	if title == "":
		var latin := str(info.get("latin", ""))
		title = latin if latin != "" else str(info.get("english", id))
	var r := str(ROLE_OF.get(role, ""))
	if r == "":
		r = _role_from_form(str(info.get("form", "")) + " " + str(info.get("english", "")))
	return {"id": id, "title": title, "role": r, "objective": objective, "current": current, "why": why}


static func _role_from_form(words: String) -> String:
	var w := words.to_lower()
	for pair in [["curia", "senate"], ["senate", "senate"], ["temple", "temple"], ["aedes", "temple"],
			["shrine", "temple"], ["treasury", "treasury"], ["circus", "games"], ["theatre", "games"],
			["navalia", "harbour"], ["harbour", "harbour"], ["port", "harbour"], ["gate", "army"],
			["villa publica", "army"], ["comitium", "assembly"], ["rostra", "assembly"], ["forum", "assembly"]]:
		if w.contains(pair[0]):
			return pair[1]
	return "other"


func _rebuild() -> void:
	for d: Dictionary in [_markers, _arrows]:
		for id in d.keys():
			(d[id] as Node).queue_free()
		d.clear()
	for id in _beacons.keys():
		if is_instance_valid(_beacons[id]):
			(_beacons[id] as Node).queue_free()
	_beacons.clear()
	for e: Dictionary in entries:
		var m := _make_marker(e, false)
		_mark_layer.add_child(m)
		_markers[e["id"]] = m
		if e["objective"]:
			var a := _make_marker(e, true)
			_mark_layer.add_child(a)
			_arrows[e["id"]] = a
			_beacons[e["id"]] = _make_beacon(str(e["id"]), bool(e["current"]))
	_cursor = clampi(_cursor, -1, entries.size() - 1)
	_update_which()


func _make_marker(e: Dictionary, arrow: bool) -> Marker:
	var m := Marker.new()
	m.id = e["id"]
	m.title = e["title"]
	m.role = e["role"]
	m.colour = COLOURS.get(e["role"], COLOURS["other"])
	m.icon = _texture(str(ICONS.get(e["role"], "")))
	m.objective = e["objective"]
	m.current = e["current"]
	m.arrow = arrow
	m.tooltip_text = "%s%s\n%s. Click to go there." % [e["title"], ("\nObjective: " + str(e["why"])) if str(e["why"]) != "" else "", ROLE_WORDS.get(e["role"], "A place")]
	m.visible = false
	m.pressed_place.connect(func(id: String) -> void: place_clicked.emit(id))
	return m


func _texture(name: String) -> Texture2D:
	if name == "":
		return null
	if not _textures.has(name):
		var path := "res://assets/symbols/%s.svg" % name
		_textures[name] = load(path) if ResourceLoader.exists(path) else null
	return _textures[name]


## The shaft of light over an objective's building.
func _make_beacon(id: String, current: bool) -> MeshInstance3D:
	if urbs == null or not urbs.monuments.ids().has(id):
		return null
	var b: AABB = urbs.monuments.bounds(id)
	var mesh := CylinderMesh.new()
	var r := clampf(maxf(b.size.x, b.size.z) * 0.18, 5.0, 16.0)
	mesh.top_radius = r
	mesh.bottom_radius = r
	mesh.height = 420.0
	mesh.radial_segments = 20
	mesh.rings = 1
	mesh.cap_top = false
	mesh.cap_bottom = false
	var mi := MeshInstance3D.new()
	mi.name = "Beacon_" + id
	mi.mesh = mesh
	var mat := _beacon_mat.duplicate() as ShaderMaterial
	mat.set_shader_parameter("colour", Color(1.0, 0.82, 0.38) if current else Color(1.0, 0.92, 0.70))
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.position = Vector3(b.get_center().x, b.position.y + b.size.y + 210.0 - 30.0, b.get_center().z)
	urbs.add_child(mi)
	return mi


## The next (+1) or previous (-1) place of the list: fly there.
func step(dir: int) -> void:
	if entries.is_empty():
		return
	_cursor = posmod(_cursor + dir, entries.size()) if _cursor >= 0 else (0 if dir > 0 else entries.size() - 1)
	_update_which()
	place_clicked.emit(str(entries[_cursor]["id"]))


## Mark `id` as the place the camera went to (from a list row, a marker...).
func set_cursor(id: String) -> void:
	for i in entries.size():
		if str(entries[i]["id"]) == id:
			_cursor = i
	_update_which()


func _update_which() -> void:
	if entries.is_empty():
		_which.text = "No places this year"
	elif _cursor < 0:
		_which.text = "%d places · ] next" % entries.size()
	else:
		_which.text = "%d/%d  %s" % [_cursor + 1, entries.size(), str(entries[_cursor]["title"])]
	_prev.disabled = entries.is_empty()
	_next.disabled = entries.is_empty()


func _unhandled_key_input(event: InputEvent) -> void:
	if not visible or not (event is InputEventKey) or not event.pressed or event.echo:
		return
	if event.keycode == KEY_BRACKETRIGHT or event.keycode == KEY_PAGEDOWN:
		step(1)
		get_viewport().set_input_as_handled()
	elif event.keycode == KEY_BRACKETLEFT or event.keycode == KEY_PAGEUP:
		step(-1)
		get_viewport().set_input_as_handled()


func _anchor(id: String) -> Vector3:
	var b: AABB = urbs.monuments.bounds(id)
	return Vector3(b.get_center().x, b.position.y + b.size.y + 4.0, b.get_center().z)


func _process(_delta: float) -> void:
	if urbs == null or not visible:
		return
	var camera: Camera3D = urbs.cam.camera
	var view := _root.get_viewport_rect()
	var street: bool = urbs.cam.mode != UrbsCamera.Mode.CITY
	var near := NEAR_STREET if street else NEAR_CITY
	var placed: Array = []   # Rect2s taken
	var order: Array = entries.duplicate()
	var cam_pos := camera.global_position
	order.sort_custom(func(a, b):
		if a["current"] != b["current"]:
			return a["current"]
		if a["objective"] != b["objective"]:
			return a["objective"]
		return cam_pos.distance_squared_to(_anchor(a["id"])) < cam_pos.distance_squared_to(_anchor(b["id"])))
	var margin := 36.0
	var inner := view.grow(-margin)
	for e: Dictionary in order:
		var id: String = e["id"]
		var m: Marker = _markers.get(id)
		if m == null:
			continue
		var at := _anchor(id)
		var dist := cam_pos.distance_to(at)
		var behind := camera.is_position_behind(at)
		var p := camera.unproject_position(at)
		var onscreen := not behind and inner.has_point(p)
		var far_hide: bool = street and dist > STREET_REACH and not e["objective"]
		var s: float = clampf(remap(dist, 150.0, 3000.0, 46.0, 30.0), 28.0, 46.0) * (1.15 if e["objective"] else 1.0)
		m.visible = onscreen and not far_hide
		if m.visible:
			# above its building; pushed up where an earlier (more important) marker sits
			var box := Rect2(p - Vector2(s * 0.5, s * 1.35), Vector2(s, s))
			var lifts := 0
			while lifts < 5 and placed.any(func(r: Rect2) -> bool: return r.grow(2.0).intersects(box)):
				box.position.y -= s * 0.62
				box.position.x += s * 0.36 * (1.0 if lifts % 2 == 0 else -1.0)
				lifts += 1
			placed.append(box)
			m.size_px = s
			m.position = box.position
			m.size = box.size
			m.tip = p - box.position
			m.show_name = m.hovered or dist < near or e["current"]
			m.queue_redraw()
		var a: Marker = _arrows.get(id)
		if a != null:
			a.visible = not onscreen and visible
			if a.visible:
				var c := view.get_center()
				var d := (p - c) if not behind else (c - p)
				if d.length() < 1.0:
					d = Vector2(0, 1)
				d = d.normalized()
				var lim := view.grow(-48.0)
				var t := INF
				if absf(d.x) > 0.001:
					t = minf(t, ((lim.end.x if d.x > 0 else lim.position.x) - c.x) / d.x)
				if absf(d.y) > 0.001:
					t = minf(t, ((lim.end.y if d.y > 0 else lim.position.y) - c.y) / d.y)
				var q := c + d * t
				a.size_px = 40.0
				a.size = Vector2(40, 40)
				a.position = q - Vector2(20, 20)
				a.arrow_dir = d
				a.show_name = true
				a.queue_redraw()
	for id in _beacons:
		var bm: MeshInstance3D = _beacons[id]
		if bm != null and is_instance_valid(bm):
			bm.visible = visible and urbs.interior == null
	_map.queue_redraw()


func _exit_tree() -> void:
	for id in _beacons.keys():
		if is_instance_valid(_beacons[id]):
			(_beacons[id] as Node).queue_free()


## Show or hide everything (the HUD's visibility, the moments, inside a building).
func set_shown(on: bool) -> void:
	if visible == on:
		return
	visible = on
	for id in _beacons:
		var bm: MeshInstance3D = _beacons[id]
		if bm != null and is_instance_valid(bm):
			bm.visible = on


# --- one marker --------------------------------------------------------------------------------

class Marker:
	extends Control
	signal pressed_place(id: String)
	var id := ""
	var title := ""
	var role := "other"
	var colour := Color.GRAY
	var icon: Texture2D
	var objective := false
	var current := false
	var arrow := false
	var arrow_dir := Vector2.DOWN
	var size_px := 36.0
	var tip := Vector2.ZERO          ## the building's point, relative to this control
	var show_name := false
	var hovered := false

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_STOP
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		mouse_entered.connect(func() -> void:
			hovered = true
			queue_redraw())
		mouse_exited.connect(func() -> void:
			hovered = false
			queue_redraw())

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			pressed_place.emit(id)
			accept_event()

	func _draw() -> void:
		var s := size_px
		var c := Vector2(s, s) * 0.5
		var r := s * 0.5
		var t := Time.get_ticks_msec() / 1000.0
		if arrow and arrow_dir != Vector2.ZERO:
			# a gold arrow pointing off the screen, the place's disc behind it
			var d := arrow_dir
			var n := Vector2(-d.y, d.x)
			var head := c + d * (r + 14.0)
			draw_colored_polygon(PackedVector2Array([head, c + d * (r + 1.0) + n * 9.0, c + d * (r + 1.0) - n * 9.0]), Color(1.0, 0.80, 0.30))
			draw_polyline(PackedVector2Array([head, c + d * (r + 1.0) + n * 9.0, c + d * (r + 1.0) - n * 9.0, head]), Color(0.35, 0.22, 0.08), 1.5, true)
		elif not tip.is_equal_approx(Vector2(c.x, s * 1.35)):
			# the leader line down to the building (and a dot on it)
			draw_line(Vector2(c.x, s - 2.0), tip, Color(0.15, 0.10, 0.05, 0.75), 2.5, true)
			draw_line(Vector2(c.x, s - 2.0), tip, Color(1, 0.97, 0.88, 0.95), 1.2, true)
			draw_circle(tip, 3.0, Color(1, 0.97, 0.88))
			draw_circle(tip, 3.0, Color(0.15, 0.10, 0.05), false, 1.0, true)
		if objective:
			var glow := 0.5 + 0.5 * sin(t * 3.0)
			draw_circle(c, r + 5.0 + 2.0 * glow, Color(1.0, 0.84, 0.35, 0.30 + 0.25 * glow))
		# the pin's tail
		if not arrow:
			draw_colored_polygon(PackedVector2Array([Vector2(c.x - r * 0.42, c.y + r * 0.7), Vector2(c.x + r * 0.42, c.y + r * 0.7), Vector2(c.x, s + r * 0.28)]), Color(0.98, 0.93, 0.80))
		draw_circle(c, r, Color(0.98, 0.93, 0.80))
		draw_circle(c, r - 2.5, colour.lightened(0.15) if hovered else colour)
		draw_circle(c, r, Color(0.30, 0.20, 0.08, 0.9), false, 1.5, true)
		if objective:
			draw_circle(c, r - 1.0, Color(1.0, 0.80, 0.28), false, 2.5, true)
		if icon != null:
			var k := s * 0.58
			draw_texture_rect(icon, Rect2(c - Vector2(k, k) * 0.5, Vector2(k, k)), false, Color(1, 1, 1, 0.97))
		else:
			_people(c, s)
		if show_name or hovered:
			var font := get_theme_default_font()
			var fs := 14
			var text := title
			var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
			var at := Vector2(s + 6.0, c.y - 11.0)
			if arrow:
				at = Vector2(-w * 0.5 + c.x, s + 8.0) if arrow_dir.y < -0.5 else (Vector2(-w - 14.0, c.y - 11.0) if arrow_dir.x > 0.5 else Vector2(s + 6.0, c.y - 11.0))
				if arrow_dir.y > 0.5:
					at = Vector2(-w * 0.5 + c.x, -28.0)
			var box := Rect2(at - Vector2(7, 2), Vector2(w + 14, 22))
			var sb := StyleBoxFlat.new()
			sb.bg_color = Color(0.99, 0.96, 0.88, 0.94) if not objective else Color(1.0, 0.93, 0.70, 0.96)
			sb.border_color = colour.darkened(0.2)
			sb.set_border_width_all(1)
			sb.set_corner_radius_all(6)
			draw_style_box(sb, box)
			draw_string(font, at + Vector2(0, 15), text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, UiStyle.INK)

	## The assembly's sign: three citizens, heads and shoulders.
	func _people(c: Vector2, s: float) -> void:
		var white := Color(1, 1, 1, 0.97)
		for i in 3:
			var x := c.x + (i - 1) * s * 0.2
			var y := c.y + (0.0 if i == 1 else s * 0.05)
			draw_circle(Vector2(x, y - s * 0.1), s * 0.075, white)
			draw_colored_polygon(PackedVector2Array([Vector2(x - s * 0.11, y + s * 0.17), Vector2(x - s * 0.08, y + s * 0.01),
				Vector2(x + s * 0.08, y + s * 0.01), Vector2(x + s * 0.11, y + s * 0.17)]), white)


# --- the mini-map ------------------------------------------------------------------------------

class MiniMap:
	extends Control
	var nav: UrbsNav
	var relief: ImageTexture
	var river := PackedVector2Array()
	var walls := PackedVector2Array()

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_STOP
		clip_contents = true
		tooltip_text = "Rome: click to go there. The compass turns with the view (click it to face north)."

	## The relief, the river and the walls of the year (once a year).
	func bake() -> void:
		var n := RELIEF_N
		var img := Image.create(n, n, false, Image.FORMAT_RGBA8)
		var hs := PackedFloat32Array()
		hs.resize(n * n)
		for j in n:
			for i in n:
				var x := -MAP_R + (i + 0.5) * 2.0 * MAP_R / n
				var z := -MAP_R + (j + 0.5) * 2.0 * MAP_R / n
				hs[j * n + i] = UrbsTerrain.height_at(x, z)
		var circuit := UrbsTerrain.circuit()
		for j in n:
			for i in n:
				var h := hs[j * n + i]
				var hx := hs[j * n + mini(i + 1, n - 1)] - hs[j * n + maxi(i - 1, 0)]
				var hz := hs[mini(j + 1, n - 1) * n + i] - hs[maxi(j - 1, 0) * n + i]
				var shade := clampf(0.5 + (-hx - hz) * 0.035, 0.15, 1.0)
				var col := Color(0.70, 0.72, 0.52).lerp(Color(0.86, 0.80, 0.62), smoothstep(10.0, 60.0, h))
				var x := -MAP_R + (i + 0.5) * 2.0 * MAP_R / n
				var z := -MAP_R + (j + 0.5) * 2.0 * MAP_R / n
				if circuit.size() > 2 and Geometry2D.is_point_in_polygon(Vector2(x, z), circuit):
					col = col.lerp(Color(0.90, 0.74, 0.62), 0.45)
				if UrbsTerrain.in_river(x, z):
					col = Color(0.42, 0.62, 0.72)
				col = col * (0.75 + 0.45 * shade)
				col.a = 1.0
				img.set_pixel(i, j, col)
		relief = ImageTexture.create_from_image(img)
		river = UrbsTiber.course()
		walls = circuit
		queue_redraw()

	func to_map(p: Vector2) -> Vector2:
		return (p + Vector2(MAP_R, MAP_R)) / (2.0 * MAP_R) * size

	func to_world(q: Vector2) -> Vector2:
		return q / size * 2.0 * MAP_R - Vector2(MAP_R, MAP_R)

	func _compass_centre() -> Vector2:
		return Vector2(size.x - 22.0, 22.0)

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			if event.position.distance_to(_compass_centre()) < 20.0:
				nav.north_clicked.emit()
			else:
				var w := to_world(event.position)
				nav.ground_clicked.emit(Vector3(w.x, 0.0, w.y))
			accept_event()

	func _draw() -> void:
		var rect := Rect2(Vector2.ZERO, size)
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.99, 0.96, 0.88, 0.95)
		sb.border_color = UiStyle.GOLD_DARK
		sb.set_border_width_all(2)
		sb.set_corner_radius_all(10)
		sb.shadow_color = Color(0, 0, 0, 0.25)
		sb.shadow_size = 4
		if relief != null:
			draw_texture_rect(relief, rect, false)
		if walls.size() > 2:
			var pts := PackedVector2Array()
			for p in walls:
				pts.append(to_map(p))
			pts.append(pts[0])
			draw_polyline(pts, Color(0.45, 0.30, 0.20, 0.85), 1.6, true)
		if river.size() > 1:
			var pts := PackedVector2Array()
			for p in river:
				pts.append(to_map(p))
			draw_polyline(pts, Color(0.30, 0.52, 0.70), 2.4, true)
		if nav == null or nav.urbs == null:
			return
		# the places
		for e: Dictionary in nav.entries:
			if not nav.urbs.monuments.ids().has(e["id"]):
				continue
			var c: Vector3 = nav.urbs.monuments.bounds(e["id"]).get_center()
			var q := to_map(Vector2(c.x, c.z))
			if not rect.has_point(q):
				continue
			var col: Color = UrbsNav.COLOURS.get(e["role"], UrbsNav.COLOURS["other"])
			if e["objective"]:
				draw_circle(q, 7.0, Color(1.0, 0.84, 0.35, 0.8))
			draw_circle(q, 4.5, col)
			draw_circle(q, 4.5, Color(1, 1, 1, 0.9), false, 1.2, true)
		# the camera: where it looks from and which way
		var cam: UrbsCamera = nav.urbs.cam
		var eye := cam.camera.global_position
		var f := cam.focus()
		var here := to_map(Vector2(eye.x, eye.z)).clamp(Vector2(4, 4), size - Vector2(4, 4))
		var look := Vector2(-sin(cam.yaw), -cos(cam.yaw))
		var span := 0.42
		var reach := 26.0
		var a := here + look.rotated(-span) * reach
		var b := here + look.rotated(span) * reach
		draw_colored_polygon(PackedVector2Array([here, a, b]), Color(1.0, 0.95, 0.75, 0.45))
		draw_polyline(PackedVector2Array([a, here, b]), Color(0.25, 0.15, 0.05, 0.9), 1.5, true)
		if cam.mode == UrbsCamera.Mode.CITY:
			draw_circle(to_map(Vector2(f.x, f.z)), 2.5, Color(0.25, 0.15, 0.05, 0.9))
		draw_circle(here, 5.0, Color(0.85, 0.20, 0.12))
		draw_circle(here, 5.0, Color(1, 1, 1), false, 1.5, true)
		# the compass: N turns with the view
		var cc := _compass_centre()
		draw_circle(cc, 17.0, Color(0.99, 0.96, 0.88, 0.95))
		draw_circle(cc, 17.0, UiStyle.GOLD_DARK, false, 1.5, true)
		var north := Vector2(sin(cam.yaw), -cos(cam.yaw))   # screen direction of north (up = ahead)
		var side := Vector2(-north.y, north.x)
		draw_colored_polygon(PackedVector2Array([cc + north * 13.0, cc + side * 4.5, cc - side * 4.5]), Color(0.75, 0.16, 0.10))
		draw_colored_polygon(PackedVector2Array([cc - north * 13.0, cc + side * 4.5, cc - side * 4.5]), Color(0.35, 0.30, 0.25))
		var font := get_theme_default_font()
		draw_string(font, cc + north * 23.0 - Vector2(4, -5), "N", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0.75, 0.16, 0.10))
		sb.bg_color = Color(0, 0, 0, 0)
		sb.shadow_size = 0
		draw_style_box(sb, rect)

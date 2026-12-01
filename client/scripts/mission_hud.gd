## G1 play (D-307): the game's purpose on the screen - "save the Republic".
##
## - The mission tracker, on the map (top left, under the top bar) and in the city (bottom
##   left): the act and the years left, the Glory and Liberty bars with their last change and
##   why, the current objective first with its one-line how and a Go there button, and the
##   other objectives folded below it with their state and deadlines. Liberty in danger pulses.
## - A popup for every Glory or Liberty change, a fanfare card when an objective is done.
## - The act intro card (an advisor, the situation, the goal, the deadline, and how you win the
##   game), the act result card and the end-of-game grading card (medals, what history did, what
##   you did); the End-year warning when an objective's deadline is this year.
##
## It keeps no game state: every frame it reads view["campaign"] through `source` (main.gd) and
## redraws when it changed. The engine computes the campaign; this only draws it
## (docs/plans/briefs/g1_purpose.md, "The engine contract"). What it remembers is only what it
## has already shown (an act's intro, a popup, a fanfare), so nothing is shown twice.
## `--campaign-fixture[=later]` (main.gd) draws client/data/fixtures/campaign_509.json.
class_name MissionHud
extends CanvasLayer

signal go_there(where: Dictionary)        ## Go there: main.gd moves the camera, crossing map and city
signal outcome_acknowledged(outcome: Dictionary)   ## the act result card's button (the engine's ack_outcome)
signal title_requested                    ## the end-of-game card's "Back to the title"
signal decide_requested                   ## the waiting chapter's Decide: main.gd opens the chapter card

const FIXTURE := "res://data/fixtures/campaign_509.json"   ## the engine's real fixture (tools/campaign_fixture.py)
const WIDTH := 360.0
const MAP_TOP := 92.0                     ## under the map's top bar
const ROMAN := ["", "I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X"]
const GOOD := Color(0.16, 0.48, 0.14)
const BAD := Color(0.72, 0.16, 0.12)
const GLORY_GOLD := Color(0.83, 0.58, 0.10)

## --campaign-fixture: the hand-written campaign block, drawn instead of the view's.
static var fixture: Variant = null
static var fixture_file: Dictionary = {}

var source: Callable          ## main.gd: func() -> Dictionary, the current view
var covered: Callable         ## main.gd: func() -> bool, true while the tracker should hide
var held: Callable            ## main.gd: func() -> bool, true while a card of the map's (a chapter) is open: popups and fanfares wait
var _held_popups: Array = []
var audio: GameAudio
var place := "map"            ## "map" or "city": where the tracker sits
var quiet := false            ## screenshots: no act intro by itself
var top_limit := 0.0          ## main.gd: in the city, the tracker stays below this (the "Rome this year" list)
var bottom_limit := 0.0       ## main.gd: on the map, the tracker stays above this (the speech card's room)
var _others_scroll: ScrollContainer = null
var _others_rows := 0
var _others_fit := 0.0        ## the list's height last fitted (a rebuild starts from it, without a jump)
var _compact := false         ## too little room: the tracker drops its explanations (the whys, the hows)
var _full_height := 0.0       ## the tracker's height before it went compact
var _fanfares: Array = []     ## objectives done waiting for their fanfare (one at a time)
var _fanfare_on := false
var still := false            ## screenshots: cards and popups appear at once, without fading in

var _panel := PanelContainer.new()
var _body := VBoxContainer.new()
var _cards := CanvasLayer.new()       ## the modal cards and popups, above every other screen
var _card_root := Control.new()
var _popups := VBoxContainer.new()
var _key := 0
var _placed := ""
var _folded := false                  ## the whole tracker folded to its header and bars
var _others_open := false             ## the other objectives unfolded
var _liberty_rows: Array = []         ## pulse when Liberty is in danger
var _danger := false
var _seen_act := ""
var _seen_popups := ""
var _seen_seq := -1            ## the last popup `seq` shown (the engine counts them up through the campaign)
var _seen_outcome := ""
var _states := {}                     ## objective id -> the state last drawn (fanfare on open -> done)
var _modal: Control = null
var _queue: Array = []                ## cards waiting for the one open to close
var _time := 0.0


## The campaign block to draw: the fixture's when --campaign-fixture is on, else the view's;
## null in Free Play.
static func campaign_of(view: Dictionary) -> Variant:
	if fixture != null:
		return fixture
	var c: Variant = view.get("campaign")
	return c if c is Dictionary else null


## Load the hand-written fixture (`which`: "campaign" at 509 BC, or "later").
static func load_fixture(which := "campaign") -> void:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(FIXTURE))
	if parsed is Dictionary:
		fixture_file = parsed
		fixture = (parsed as Dictionary).get(which if (parsed as Dictionary).has(which) else "campaign")


static func roman(n: int) -> String:
	return ROMAN[n] if n >= 0 and n < ROMAN.size() else str(n)


func _ready() -> void:
	layer = 1
	_panel.theme = UiStyle.theme()
	var style := UiStyle.panel(Color(0.97, 0.93, 0.84, 0.96), UiStyle.GOLD_DARK, 12)
	style.set_content_margin_all(12)
	style.content_margin_top = 8
	_panel.add_theme_stylebox_override("panel", style)
	_panel.custom_minimum_size.x = WIDTH
	_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_body.add_theme_constant_override("separation", 6)
	_panel.add_child(_body)
	_panel.visible = false
	add_child(_panel)
	_cards.layer = 90   # above the HUDs and their dialogs, below the map-city veil (95)
	add_child(_cards)
	_card_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_card_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_card_root.theme = UiStyle.theme()
	_cards.add_child(_card_root)
	_popups.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_popups.add_theme_constant_override("separation", 6)
	_card_root.add_child(_popups)


func _view() -> Dictionary:
	var v: Variant = source.call() if source.is_valid() else {}
	return v if v is Dictionary else {}


func _process(delta: float) -> void:
	_time += delta
	var view := _view()
	var c: Variant = campaign_of(view)
	var key := hash([c, place, _folded, _others_open, _compact, view.get("year"), view.get("chronicle"), get_viewport().get_visible_rect().size])
	if key != _key:
		_key = key
		if c is Dictionary:
			_rebuild(c, view)
			_notice(c, view)
	var hide: bool = covered.is_valid() and bool(covered.call())
	_panel.visible = c is Dictionary and not hide
	_popups.visible = not hide or place == "city"
	if _placed != place:
		_place_panel()
	_fit_others()
	_fit_compact()
	if place == "map" and _panel.size.y > _panel.get_combined_minimum_size().y + 0.5:
		_panel.reset_size()   # shrink back when the list folds or the tracker goes compact
	if place == "city":   # bottom left: the foot stays put whatever the tracker's height
		_panel.offset_bottom = -16.0
		_panel.offset_top = -16.0 - _panel.get_combined_minimum_size().y
	if _danger:
		var s := (sin(_time * 5.0) + 1.0) / 2.0
		for row in _liberty_rows:
			if is_instance_valid(row):
				(row as Control).modulate = Color(1.0, 0.55 + 0.45 * s, 0.55 + 0.45 * s)
	if not _held_popups.is_empty() and not (held.is_valid() and bool(held.call())) and not is_open():
		var waiting := _held_popups
		_held_popups = []
		show_popups(waiting)
	if not _fanfares.is_empty() and not _fanfare_on and not (held.is_valid() and bool(held.call())):
		show_fanfare(_fanfares.pop_front())
	_popups.position = Vector2(_panel.position.x + WIDTH + 14.0, _panel.position.y + 140.0) if place == "map" else Vector2(_panel.position.x + WIDTH + 30.0, _panel.position.y + 40.0)


## Where the tracker sits: on the map top left under the top bar; in the city bottom left (the
## city's year and "Rome this year" list take the top left, its card the right).
func _place_panel() -> void:
	_placed = place
	layer = 1 if place == "map" else 19   # under each mode's own HUD dialogs (urbs_hud is 20)
	if place == "map":
		_panel.set_anchors_preset(Control.PRESET_TOP_LEFT)
		_panel.grow_vertical = Control.GROW_DIRECTION_END
		_panel.position = Vector2(8.0, MAP_TOP)
	else:
		_panel.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
		_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
		_panel.offset_left = 16.0
		_panel.offset_bottom = -16.0
		_panel.offset_top = -16.0
	_panel.reset_size()


## The bottom of the tracker on the map, in layout units (hud.gd keeps the province card under it).
func tracker_bottom() -> float:
	if not _panel.visible or place != "map":
		return 0.0
	return _panel.position.y + _panel.size.y


func is_open() -> bool:
	return _modal != null and is_instance_valid(_modal)


## Fold or unfold the tracker's objectives (the top bar's Glory and Liberty press it).
func toggle() -> void:
	_folded = not _folded


## Screenshots: unfold the other objectives.
func open_others() -> void:
	_others_open = true


# --- the tracker -----------------------------------------------------------------------------

func _rebuild(c: Dictionary, view: Dictionary) -> void:
	for child in _body.get_children():
		_body.remove_child(child)
		child.queue_free()
	_liberty_rows = []
	var act: Dictionary = c.get("act", {})
	var year := int(view.get("year", act.get("from", 0)))
	# the act and its years left, then its title; the title folds the tracker
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 6)
	var which := UiStyle.label("ACT %s OF %s  ·  %s – %s" % [roman(int(act.get("n", 1))), roman(int(act.get("of", 6))),
		GameHud.year_text(int(act.get("from", 0))), GameHud.year_text(int(act.get("to", 0)))], 12, UiStyle.GOLD_DARK, "body", 900)
	which.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(which)
	var left := int(act.get("years_left", 0))
	var years := UiStyle.label("%d year%s left" % [left, "" if left == 1 else "s"], 13, UiStyle.RED if left <= 5 else UiStyle.INK_SOFT, "body", 900)
	years.tooltip_text = "The act ends in %s: its main objectives must be done by then." % GameHud.year_text(int(act.get("to", 0)))
	years.mouse_filter = Control.MOUSE_FILTER_STOP
	head.add_child(years)
	_body.add_child(head)
	# the act's title wraps rather than being cut; the small arrow beside it folds the tracker
	var title_row := HBoxContainer.new()
	title_row.add_theme_constant_override("separation", 4)
	var title := UiStyle.label(str(act.get("title", "")), 19, UiStyle.RED, "title", 900)
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.custom_minimum_size.x = WIDTH - 70.0
	title.tooltip_text = "Your mission in Act %s." % roman(int(act.get("n", 1)))
	title.mouse_filter = Control.MOUSE_FILTER_STOP
	title_row.add_child(title)
	var fold_all := Button.new()
	fold_all.flat = true
	fold_all.focus_mode = Control.FOCUS_NONE
	fold_all.text = "▸" if _folded else "▾"
	fold_all.add_theme_font_size_override("font_size", 18)
	fold_all.add_theme_color_override("font_color", UiStyle.RED)
	fold_all.tooltip_text = "Fold or unfold the objectives"
	fold_all.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	fold_all.pressed.connect(func() -> void: _folded = not _folded)
	title_row.add_child(fold_all)
	_body.add_child(title_row)
	_body.add_child(_glory_row(c.get("glory", {})))
	var liberty := _liberty_row(c.get("liberty", {}))
	_body.add_child(liberty)
	if _folded:
		return
	var objectives: Array = c.get("objectives", [])
	var current: Dictionary = {}
	for o in objectives:
		if str(o.get("id", "")) == str(c.get("current", "")):
			current = o
	if current.is_empty():
		for o in objectives:
			if str(o.get("state", "")) == "open":
				current = o
				break
	var chronicle: Variant = view.get("chronicle")
	var chapter: Variant = chronicle.get("chapter") if chronicle is Dictionary else null
	if chapter is Dictionary:   # a decision of history waits: it is NOW, the objective comes next
		_body.add_child(_decision_box(chapter))
		if not current.is_empty():
			_body.add_child(_next_row(current))
	elif not current.is_empty():
		_body.add_child(_current_box(current, year))
	var others: Array = objectives.filter(func(o): return o != current)
	if others.is_empty():
		return
	var done := others.filter(func(o): return str(o.get("state", "")) == "done").size()
	var fold := Button.new()
	fold.flat = true
	fold.focus_mode = Control.FOCUS_NONE
	fold.alignment = HORIZONTAL_ALIGNMENT_LEFT
	fold.text = "%s  Other objectives · %d of %d done" % ["▾" if _others_open else "▸", done, others.size()]
	fold.add_theme_font_override("font", UiStyle.font("body", 800))
	fold.add_theme_font_size_override("font_size", 14)
	fold.add_theme_color_override("font_color", UiStyle.INK_SOFT)
	fold.add_theme_color_override("font_hover_color", UiStyle.INK)
	fold.pressed.connect(func() -> void: _others_open = not _others_open)
	_body.add_child(fold)
	if _others_open:   # a long list scrolls rather than run under the panels below
		var scroll := ScrollContainer.new()
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		var rows := VBoxContainer.new()
		rows.add_theme_constant_override("separation", 2)
		rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		for o in others:
			rows.add_child(_other_row(o, year))
		scroll.add_child(rows)
		_others_rows = others.size()
		scroll.custom_minimum_size.y = minf(others.size() * 30.0, _others_fit if _others_fit > 0.0 else (190.0 if place == "map" else 150.0))
		_body.add_child(scroll)
		_others_scroll = scroll
	else:
		_others_scroll = null


## Keep the tracker clear of the cards round it: the unfolded list shrinks (it scrolls) until the
## tracker fits between the limits main.gd gives (the speech card below it on the map, the "Rome
## this year" list above it in the city).
func _fit_others() -> void:
	if _others_scroll == null or not is_instance_valid(_others_scroll) or not _panel.visible:
		return
	var view_h := get_viewport().get_visible_rect().size.y
	var want := minf(_others_rows * 30.0, 190.0 if place == "map" else 150.0)
	var rest := _panel.size.y - _others_scroll.size.y   # the tracker without the list
	var room: float
	if place == "map":
		room = (bottom_limit if bottom_limit > 0.0 else view_h - 8.0) - MAP_TOP - rest
	else:
		room = (view_h - 16.0) - maxf(top_limit, 8.0) - rest
	var height := clampf(minf(want, room), 30.0, want)
	if absf(height - _others_scroll.custom_minimum_size.y) > 0.5:
		_others_scroll.custom_minimum_size.y = height
		_others_fit = height
		if place == "map":
			_panel.reset_size()


## The room the tracker has: under the map's top bar down to the speech card's room, or in the
## city between the "Rome this year" list and the screen's foot.
func _room() -> float:
	var view_h := get_viewport().get_visible_rect().size.y
	if place == "map":
		return (bottom_limit if bottom_limit > 0.0 else view_h - 8.0) - MAP_TOP
	return (view_h - 16.0) - maxf(top_limit, 8.0)


## When even a short list does not fit, the tracker drops its explanations (they stay in the
## hover texts); with room again, it shows them again.
func _fit_compact() -> void:
	if not _panel.visible:
		return
	var room := _room()
	if not _compact and _panel.size.y > room + 1.0:
		_full_height = _panel.size.y
		_compact = true
	elif _compact and _others_open and _panel.size.y > room + 1.0:
		_others_open = false   # still too tall: the list folds back to its one line
	elif _compact and _full_height > 0.0 and _full_height <= room:
		_compact = false


## A chapter of history waiting for the player's answer: what, the situation in a line, Decide.
func _decision_box(chapter: Dictionary) -> Control:
	var box := PanelContainer.new()
	var style := UiStyle.panel(Color(0.99, 0.93, 0.80), UiStyle.RED, 10)
	style.set_content_margin_all(10)
	style.shadow_size = 0
	style.set_border_width_all(2)
	box.add_theme_stylebox_override("panel", style)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 3)
	box.add_child(col)
	var top := HBoxContainer.new()
	var tag := UiStyle.label("NOW · A DECISION OF HISTORY", 12, UiStyle.RED, "body", 900)
	tag.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(tag)
	top.add_child(UiStyle.label(str(chapter.get("year", "")), 12, UiStyle.INK_SOFT, "body", 900))
	col.add_child(top)
	var title := UiStyle.wrapped(str(chapter.get("title", "")), 18, UiStyle.INK, WIDTH - 44.0)
	title.add_theme_font_override("font", UiStyle.font("body", 900))
	col.add_child(title)
	var story: Variant = chapter.get("story", [])
	var first := str(story[0]) if story is Array and not (story as Array).is_empty() else ""
	var stop := first.find(". ")
	if stop > 0:
		first = first.substr(0, stop + 1)
	if first.length() > 150:
		first = first.substr(0, 147).strip_edges() + "…"
	if first != "" and not _compact:
		col.add_child(UiStyle.wrapped(first, 14, UiStyle.INK_SOFT, WIDTH - 44.0))
	box.tooltip_text = first
	var foot := HBoxContainer.new()
	var note := UiStyle.label("The year waits for your answer", 13, UiStyle.RED.darkened(0.1), "body", 800)
	note.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	note.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	foot.add_child(note)
	var decide := _slim_button("Decide ▸", 16)
	decide.tooltip_text = "Open the chapter and choose what Rome does"
	decide.pressed.connect(func() -> void: decide_requested.emit())
	foot.add_child(decide)
	col.add_child(foot)
	return box


## The current objective in one line, under a waiting decision.
func _next_row(o: Dictionary) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	var tag := UiStyle.label("NEXT", 12, UiStyle.GOLD_DARK, "body", 900)
	tag.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(tag)
	var text := UiStyle.label(str(o.get("text", "")), 15, UiStyle.INK, "body", 800)
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text.clip_text = true
	text.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	text.custom_minimum_size.x = 120
	text.tooltip_text = str(o.get("how", ""))
	text.mouse_filter = Control.MOUSE_FILTER_STOP
	row.add_child(text)
	var go := _go_button(o, 13)
	if go != null:
		row.add_child(go)
	return row


func _slim_button(text: String, size: int) -> Button:
	var b := UiStyle.big_button(text, size)
	b.custom_minimum_size.y = 36 if size >= 16 else 28
	for state in ["normal", "hover", "pressed", "disabled", "focus"]:
		var slim := UiStyle.button_box(state)
		slim.content_margin_left = 12
		slim.content_margin_right = 12
		slim.content_margin_top = 3 if state != "pressed" else 5
		slim.content_margin_bottom = 3
		slim.border_width_bottom = 4 if state != "pressed" else 2
		b.add_theme_stylebox_override(state, slim)
	return b


## Glory, the score: a bar against history's par, the value, and the last change and why.
func _glory_row(glory: Dictionary) -> Control:
	var value := int(glory.get("value", 0))
	var par := int(glory.get("par", 0))
	var top := maxf(maxf(par * 1.5, value * 1.15), 100.0)
	var tip := "Glory is your score: Rome's renown, won by victories, laws and great works.\nHistory's Rome had %s Glory by this year (the par, the marker on the bar). Finish above history's %s at 27 BC to earn Bronze." % [
		GameHud.number(par), GameHud.number(int(glory.get("par_at_end", 0)))]
	var row := _meter_row("Glory", GameHud.number(value), value / top, par / top, GLORY_GOLD,
		int(glory.get("change", 0)), true, tip + _why_tip(glory))
	return _with_why(row, glory, "Glory")


## Liberty, the Republic's health, 0-100: at 0 one man takes Rome and the game is lost.
func _liberty_row(liberty: Dictionary) -> Control:
	var value := int(liberty.get("value", 0))
	_danger = bool(liberty.get("danger", false))
	var colour := GOOD if value >= 50 else (Color(0.85, 0.55, 0.10) if value >= 25 else BAD)
	if _danger:
		colour = BAD
	var tip := "Liberty is the Republic's health, from 0 to 100. Dictators, armies loyal to their generals, bribes and mobs wear it down; laws, tribunes and fair dealing build it up.\nIf it reaches 0, one man takes Rome and the game is lost."
	if _danger:
		tip = "THE REPUBLIC IS IN DANGER.\n" + tip
	var row := _meter_row("Liberty", "%d/100" % value, value / 100.0, -1.0, colour,
		int(liberty.get("change", 0)), true, tip + _why_tip(liberty))
	var box := _with_why(row, liberty, "Liberty")
	if _danger:
		_liberty_rows.append(box)
	return box


func _why_tip(block: Dictionary) -> String:
	var lines := PackedStringArray()
	for w in block.get("why", []):
		lines.append("%+d  %s" % [int(w.get("delta", 0)), str(w.get("text", ""))])
	return "" if lines.is_empty() else "\n\nLast change:\n" + "\n".join(lines)


## The row, and under it the last change's first reason ("+40 Porsenna turned back from Rome").
func _with_why(row: Control, block: Dictionary, _name: String) -> Control:
	var whys: Array = block.get("why", [])
	if int(block.get("change", 0)) == 0 or whys.is_empty() or _compact:
		return row
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 0)
	box.add_child(row)
	var first: Dictionary = whys[0]
	var more := "" if whys.size() == 1 else "  (+%d more)" % (whys.size() - 1)
	var line := UiStyle.label("      %+d  %s%s" % [int(first.get("delta", 0)), str(first.get("text", "")), more], 12, UiStyle.INK_SOFT, "body", 700)
	line.clip_text = true
	line.custom_minimum_size.x = WIDTH - 24.0
	line.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	line.tooltip_text = row.tooltip_text
	line.mouse_filter = Control.MOUSE_FILTER_STOP
	box.add_child(line)
	return box


func _meter_row(name: String, value: String, fraction: float, mark: float, colour: Color, change: int, up_is_good: bool, tip: String) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	row.tooltip_text = tip
	row.mouse_filter = Control.MOUSE_FILTER_STOP
	var label := UiStyle.label(name, 15, UiStyle.INK, "title", 900)
	label.custom_minimum_size.x = 62
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(label)
	var meter := Meter.new()
	meter.fraction = clampf(fraction, 0.0, 1.0)
	meter.mark = mark
	meter.colour = colour
	meter.custom_minimum_size = Vector2(0, 14)
	meter.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	meter.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	meter.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(meter)
	var figure := UiStyle.label(value, 16, UiStyle.INK, "body", 900)
	figure.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(figure)
	var delta := UiStyle.label("%+d" % change if change != 0 else "", 14, GOOD if (change > 0) == up_is_good else BAD, "body", 900)
	delta.custom_minimum_size.x = 34
	delta.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(delta)
	return row


## The current objective: what, how, the deadline, the reward and Go there.
func _current_box(o: Dictionary, year: int) -> Control:
	var box := PanelContainer.new()
	var style := UiStyle.panel(Color(1.0, 0.97, 0.88), UiStyle.GOLD, 10)
	style.set_content_margin_all(10)
	style.shadow_size = 0
	style.set_border_width_all(2)
	box.add_theme_stylebox_override("panel", style)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 3)
	box.add_child(col)
	var top := HBoxContainer.new()
	var tag := UiStyle.label("NOW · %s" % _kind_name(o), 12, UiStyle.GOLD_DARK, "body", 900)
	tag.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(tag)
	var due := _deadline_text(o, year)
	if due != "":
		var when := UiStyle.label(due, 12, BAD if _due_soon(o, year) else UiStyle.INK_SOFT, "body", 900)
		top.add_child(when)
	col.add_child(top)
	var text := UiStyle.wrapped(str(o.get("text", "")), 18, UiStyle.INK, WIDTH - 44.0)
	text.add_theme_font_override("font", UiStyle.font("body", 900))
	col.add_child(text)
	if str(o.get("how", "")) != "" and not _compact:
		col.add_child(UiStyle.wrapped(str(o["how"]), 14, UiStyle.INK_SOFT, WIDTH - 44.0))
	var progress := progress_text(o)
	if progress != "":
		col.add_child(UiStyle.wrapped("▸ " + progress, 13, UiStyle.INK, WIDTH - 44.0))
	box.tooltip_text = _history_tip(o)
	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation", 8)
	var reward := UiStyle.label(_reward_text(o.get("reward", {})), 13, GLORY_GOLD.darkened(0.25), "body", 900)
	reward.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	reward.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	foot.add_child(reward)
	var go := _go_button(o, 16)
	if go != null:
		foot.add_child(go)
	col.add_child(foot)
	return box


## Go there (a place or a province), or End the year; null when the objective names nowhere.
func _go_button(o: Dictionary, size: int) -> Button:
	var where: Variant = o.get("where")
	if not (where is Dictionary) or str(o.get("state", "open")) != "open":
		return null
	var kind := str(where.get("kind", ""))
	var words := {"place": "Go there ▸", "province": "Go there ▸", "end_year": "End the year ▸", "panel": "Open it ▸"}
	if not words.has(kind):
		return null
	var b := _slim_button(words[kind], size)
	b.tooltip_text = {"place": "Fly to the place in Rome (entering the city from the map if need be)",
		"province": "Fly to the province on the map (leaving the city if need be)",
		"end_year": "End the year (Enter)",
		"panel": "Open Rome's council on the map, where you whisper ideas"}[kind]
	var target: Dictionary = where
	b.pressed.connect(func() -> void: go_there.emit(target))
	return b


func _other_row(o: Dictionary, year: int) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	var state := str(o.get("state", "open"))
	var glyph: String = {"done": "✓", "failed": "✗"}.get(state, "○")
	var colour: Color = {"done": GOOD, "failed": BAD}.get(state, UiStyle.INK_SOFT)
	var mark := UiStyle.label(glyph, 15, colour, "body", 900)
	mark.custom_minimum_size.x = 16
	row.add_child(mark)
	var text := UiStyle.label(str(o.get("text", "")), 14, UiStyle.INK if state == "open" else colour, "body", 700 if state == "open" else 600)
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text.clip_text = true
	text.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	text.custom_minimum_size.x = 120
	row.add_child(text)
	var right: String = (("by " + GameHud.year_text(int(o["deadline"]))) if o.get("deadline") != null else "") if state == "open" else str({"done": "done", "failed": "failed"}.get(state, ""))
	if str(o.get("kind", "")) == "bonus" and state == "open":
		right = ("bonus · " + right) if right != "" else "bonus"
	var when := UiStyle.label(right, 12, BAD if state == "open" and _due_soon(o, year) else UiStyle.INK_SOFT, "body", 800)
	row.add_child(when)
	var go := _go_button(o, 12)
	if go != null:
		go.text = "▸"
		go.custom_minimum_size = Vector2(30, 26)
		row.add_child(go)
	row.tooltip_text = ("%s\n\n" % _history_tip(o) if _history_tip(o) != "" else "") + "%s (%s%s)%s%s" % [str(o.get("text", "")), _kind_name(o).to_lower(), (", " + _deadline_text(o, year)) if state == "open" and o.get("deadline") != null else "",
		("\n" + str(o["how"])) if str(o.get("how", "")) != "" else "", "\n" + _reward_text(o.get("reward", {}))]
	row.mouse_filter = Control.MOUSE_FILTER_STOP
	return row


## `progress`: {value, target} from the engine (or a line of text): "2 of 4".
static func progress_text(o: Dictionary) -> String:
	var p: Variant = o.get("progress")
	if p is Dictionary:
		return "%s of %s so far" % [GameHud.number(int(p.get("value", 0))), GameHud.number(int(p.get("target", 0)))]
	return "" if p == null else str(p)


## The objective's history (`note`) and its sources, for hover texts.
func _history_tip(o: Dictionary) -> String:
	var lines := PackedStringArray()
	if str(o.get("note", "")) != "":
		lines.append(str(o["note"]))
	var sources: Variant = o.get("sources", [])
	if sources is Array and not (sources as Array).is_empty():
		lines.append("Sources: " + "; ".join(PackedStringArray((sources as Array).map(func(x): return str(x)))))
	return "\n".join(lines)


func _kind_name(o: Dictionary) -> String:
	return {"tutorial": "FIRST STEPS", "main": "MAIN OBJECTIVE", "bonus": "BONUS"}.get(str(o.get("kind", "")), "OBJECTIVE")


func _deadline_text(o: Dictionary, year: int) -> String:
	if o.get("deadline") == null:
		return ""
	var deadline := int(o["deadline"])
	var left := deadline - year
	if left < 0:
		return "by " + GameHud.year_text(deadline)
	if left == 0:
		return "THIS YEAR"
	return "by %s · %d yr%s" % [GameHud.year_text(deadline), left, "" if left == 1 else "s"]


func _due_soon(o: Dictionary, year: int) -> bool:
	return o.get("deadline") != null and int(o["deadline"]) - year <= 2


func _reward_text(reward: Variant) -> String:
	if not (reward is Dictionary):
		return ""
	var parts := PackedStringArray()
	if int(reward.get("glory", 0)) != 0:
		parts.append("%+d Glory" % int(reward["glory"]))
	if int(reward.get("liberty", 0)) != 0:
		parts.append("%+d Liberty" % int(reward["liberty"]))
	return "" if parts.is_empty() else "Reward: " + ", ".join(parts)


## Open objectives whose deadline falls before the next turn begins (End year warns of them).
func due_objectives() -> Array:
	var view := _view()
	var c: Variant = campaign_of(view)
	if not (c is Dictionary):
		return []
	var year := int(view.get("year", 0))
	var span := maxi(1, int(view.get("years_per_turn", 1)))
	var due: Array = []
	for o in c.get("objectives", []):
		if str(o.get("state", "")) == "open" and o.get("deadline") != null and int(o["deadline"]) < year + span:
			due.append(o)
	return due


# --- what changed: intro, popups, fanfares, outcomes -----------------------------------------

func _notice(c: Dictionary, view: Dictionary) -> void:
	var act: Dictionary = c.get("act", {})
	var act_id := str(act.get("id", ""))
	var fresh_act := act_id != _seen_act
	if fresh_act:
		_seen_act = act_id
		_states = {}
		if not quiet and c.get("outcome") == null:
			show_intro(c)
	# a fanfare for every objective that was open when last drawn and is done now
	for o in c.get("objectives", []):
		var id := str(o.get("id", ""))
		var state := str(o.get("state", ""))
		if _states.get(id, "") == "open" and state == "done":
			show_fanfare(o)
		_states[id] = state
	var popups: Array = c.get("popups", [])
	var fresh: Array = []
	for p in popups:   # each `seq` once; popups without one, once per turn and wording
		if p.get("seq") != null:
			if int(p["seq"]) > _seen_seq:
				fresh.append(p)
				_seen_seq = int(p["seq"])
	var pkey := "%s|%s" % [view.get("turn", ""), JSON.stringify(popups)]
	if fresh.is_empty() and pkey != _seen_popups and popups.all(func(p): return p.get("seq") == null):
		fresh = popups
	_seen_popups = pkey
	if not fresh.is_empty():
		show_popups(fresh)
	var outcome: Variant = c.get("outcome")
	if outcome is Dictionary:
		var okey := JSON.stringify(outcome)
		if okey != _seen_outcome:
			_seen_outcome = okey
			show_outcome(outcome, c)


## A short line for each Glory or Liberty change, floating beside the bars.
func show_popups(popups: Array) -> void:
	if held.is_valid() and bool(held.call()):   # after the chapter's card closes
		_held_popups.append_array(popups)
		return
	var delay := 0.0
	for p in popups:
		var glory := int(p.get("glory", 0))
		var liberty := int(p.get("liberty", 0))
		var colour := UiStyle.GOLD if glory != 0 else (Color(0.55, 0.95, 0.5) if liberty > 0 else Color(1.0, 0.45, 0.38))
		var chip := PanelContainer.new()
		var style := UiStyle.panel(Color(0.13, 0.09, 0.06, 0.92), colour.darkened(0.2), 10)
		style.set_content_margin_all(6)
		style.content_margin_left = 14
		style.content_margin_right = 14
		style.shadow_size = 4
		chip.add_theme_stylebox_override("panel", style)
		chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var words := UiStyle.label(str(p.get("text", "")), 17, colour, "body", 900)
		chip.add_child(words)
		chip.modulate.a = 1.0 if still else 0.0
		_popups.add_child(chip)
		if still:
			continue
		var tween := chip.create_tween()
		tween.tween_interval(delay)
		tween.tween_property(chip, "modulate:a", 1.0, 0.3)
		tween.tween_interval(4.5)
		tween.tween_property(chip, "modulate:a", 0.0, 0.8)
		tween.tween_callback(chip.queue_free)
		delay += 0.5


## "Objective complete": a small card at the top that goes by itself.
func show_fanfare(o: Dictionary) -> void:
	if _fanfare_on or (held.is_valid() and bool(held.call())):   # one at a time, and not over a chapter's card
		if not still or not _fanfare_on:
			_fanfares.append(o)
		return
	_fanfare_on = true
	if audio != null:
		audio.play("victory")
	var holder := CenterContainer.new()
	holder.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	holder.grow_horizontal = Control.GROW_DIRECTION_BOTH
	holder.offset_top = get_viewport().get_visible_rect().size.y * 0.5 + 40.0   # below the popups beside the bars
	holder.tree_exited.connect(func() -> void:
		_fanfare_on = false
		if not _fanfares.is_empty() and is_inside_tree():
			show_fanfare.call_deferred(_fanfares.pop_front()))
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_card_root.add_child(holder)
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", UiStyle.ornate_panel())
	card.mouse_filter = Control.MOUSE_FILTER_STOP
	holder.add_child(card)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 4)
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	card.add_child(col)
	var head := UiStyle.label("✦  OBJECTIVE COMPLETE  ✦", 15, UiStyle.GOLD_DARK, "title", 900)
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(head)
	var text := UiStyle.label(str(o.get("text", "")), 28, UiStyle.RED, "title", 900)
	text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(text)
	var reward := UiStyle.label(_reward_text(o.get("reward", {})).trim_prefix("Reward: "), 18, GLORY_GOLD.darkened(0.2), "body", 900)
	reward.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(reward)
	card.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.pressed:
			holder.queue_free())
	card.pivot_offset = Vector2(220, 50)
	card.resized.connect(func() -> void: card.pivot_offset = card.size / 2.0)
	if still:
		return
	card.scale = Vector2(0.6, 0.6)
	card.modulate.a = 0.0
	var tween := card.create_tween()
	tween.tween_property(card, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(card, "modulate:a", 1.0, 0.2)
	tween.tween_interval(3.2)
	tween.tween_property(card, "modulate:a", 0.0, 0.6)
	tween.tween_callback(holder.queue_free)


## A modal card on a dimmed screen; waits its turn if another is open.
func _modal_frame(width: float, build: Callable) -> void:
	if is_open():
		_queue.append(func() -> void: _modal_frame(width, build))
		return
	var shade := ColorRect.new()
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.05, 0.03, 0.02, 0.62)
	shade.mouse_filter = Control.MOUSE_FILTER_STOP
	_card_root.add_child(shade)   # above the popups, which wait dimmed under it
	var centre := CenterContainer.new()
	centre.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.add_child(centre)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", UiStyle.ornate_panel())
	panel.custom_minimum_size = Vector2(width, 0)
	centre.add_child(panel)
	var margin := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 14)
	panel.add_child(margin)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	margin.add_child(column)
	_modal = shade
	build.call(column)
	if not still:
		shade.modulate.a = 0.0
		shade.create_tween().tween_property(shade, "modulate:a", 1.0, 0.25)


func close_card() -> void:
	if _modal != null and is_instance_valid(_modal):
		_modal.queue_free()
	_modal = null
	if not _queue.is_empty():
		var next: Callable = _queue.pop_front()
		next.call_deferred()


## Keys while a card is open (before the map's and the city's own keys): Enter takes the card's
## main button, Esc its way back; every other key waits.
func _input(event: InputEvent) -> void:
	if not is_open() or not (event is InputEventKey):
		return
	if not event.pressed or event.echo:
		get_viewport().set_input_as_handled()
		return
	var key := (event as InputEventKey).keycode
	if key in [KEY_ENTER, KEY_KP_ENTER, KEY_ESCAPE, KEY_SPACE]:
		var main_button: Variant = _modal.get_meta("enter", null)
		var back_button: Variant = _modal.get_meta("escape", null)
		var pick: Variant = back_button if key == KEY_ESCAPE and back_button != null else main_button
		if pick is Button and is_instance_valid(pick):
			(pick as Button).pressed.emit()
	get_viewport().set_input_as_handled()


func _button_row(column: VBoxContainer, buttons: Array) -> void:
	## buttons: [[text, callable, colour, is_enter, is_escape], ...] laid out right to left.
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	var push := Control.new()
	push.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(push)
	for b in buttons:
		var button := UiStyle.big_button(str(b[0]), 20 if b[3] else 17, b[2])
		button.custom_minimum_size.y = 52 if b[3] else 46
		var act: Callable = b[1]
		button.pressed.connect(act)
		row.add_child(button)
		if b[3]:
			_modal.set_meta("enter", button)
		if b.size() > 4 and b[4]:
			_modal.set_meta("escape", button)
	column.add_child(row)


## The advisor's portrait for a speaker ("Augur", "Consul", ...), painted like the court's.
func _portrait(speaker: String, size: Vector2) -> Portrait:
	var roles := {"augur": "diviner", "pontifex": "diviner", "priest": "diviner", "haruspex": "diviner",
		"general": "general", "legate": "general", "consul": "general", "dictator": "general",
		"scholar": "scholar", "philosopher": "scholar", "historian": "scholar"}
	var portrait := Portrait.new()
	portrait.custom_minimum_size = size
	portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var colour := "#9b1b1e"
	for civ in _view().get("civs", []):
		if str(civ.get("id", "")) == str(_view().get("player", "rome")):
			colour = str(civ["colour"])
	var who := speaker.to_lower().trim_prefix("the ").strip_edges()
	portrait.setup({"colour": colour, "portrait": roles.get(who, "steward"), "culture": "roman",
		"id": "campaign_" + who})
	return portrait


## The act intro: an advisor speaks the situation, the goal and the deadline, and once, how
## you win the game.
func show_intro(c: Dictionary) -> void:
	var act: Dictionary = c.get("act", {})
	var intro: Dictionary = act.get("intro", {}) if act.get("intro") is Dictionary else {}
	_modal_frame(1000.0, func(column: VBoxContainer) -> void:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 22)
		column.add_child(row)
		var who := VBoxContainer.new()
		who.add_theme_constant_override("separation", 2)
		var speaker := str(intro.get("speaker", "Augur"))
		who.add_child(_portrait(speaker, Vector2(200, 250)))
		who.add_child(UiStyle.label(speaker if speaker.to_lower().begins_with("the ") else "The " + speaker, 17, UiStyle.INK, "body", 900))
		who.add_child(UiStyle.label("speaks to you", 13, UiStyle.INK_SOFT))
		row.add_child(who)
		var text := VBoxContainer.new()
		text.add_theme_constant_override("separation", 8)
		text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(text)
		text.add_child(UiStyle.label("ACT %s OF %s  ·  %s TO %s" % [roman(int(act.get("n", 1))), roman(int(act.get("of", 6))),
			GameHud.year_text(int(act.get("from", 0))), GameHud.year_text(int(act.get("to", 0)))], 14, UiStyle.GOLD_DARK, "body", 900))
		text.add_child(UiStyle.label(str(act.get("title", "")), 40, UiStyle.RED, "title", 900))
		if str(intro.get("text", "")) != "":
			text.add_child(UiStyle.wrapped(str(intro["text"]), 18, UiStyle.INK, 720))
		if str(intro.get("goal", "")) != "":
			text.add_child(UiStyle.label("YOUR GOAL IN THIS ACT", 13, UiStyle.GOLD_DARK, "body", 900))
			var goal := UiStyle.wrapped(str(intro["goal"]), 18, UiStyle.INK, 720)
			goal.add_theme_font_override("font", UiStyle.font("body", 800))
			text.add_child(goal)
		var left := int(act.get("years_left", 0))
		text.add_child(UiStyle.label("Deadline: %s · %d years" % [GameHud.year_text(int(act.get("to", 0))), left], 15, UiStyle.RED, "body", 900))
		if str(intro.get("how_to_win", "")) != "":
			var win := PanelContainer.new()
			var style := UiStyle.panel(Color(0.20, 0.13, 0.08), UiStyle.GOLD, 10)
			style.set_content_margin_all(14)
			style.shadow_size = 0
			win.add_theme_stylebox_override("panel", style)
			var inner := VBoxContainer.new()
			inner.add_theme_constant_override("separation", 4)
			inner.add_child(UiStyle.label("HOW YOU WIN THE GAME", 15, UiStyle.GOLD, "title", 900))
			inner.add_child(UiStyle.wrapped(str(intro["how_to_win"]), 16, UiStyle.CREAM, 690))
			win.add_child(inner)
			column.add_child(win)
		_button_row(column, [["BEGIN THE ACT  ▸", close_card, UiStyle.GOLD, true, true]]))


## The act's result (objectives, Glory against par, Liberty), or the end of the game.
func show_outcome(outcome: Dictionary, c: Dictionary) -> void:
	var kind := str(outcome.get("kind", ""))
	if kind in ["won", "lost"]:
		show_end(outcome, c)
		return
	if audio != null:
		audio.play("victory" if kind == "act_won" else "defeat")
	var act: Dictionary = c.get("act", {})
	var summary: Dictionary = outcome.get("summary", {}) if outcome.get("summary") is Dictionary else {}
	var won := kind == "act_won"
	_modal_frame(780.0, func(column: VBoxContainer) -> void:
		column.add_child(UiStyle.label("ACT %s  ·  %s" % [roman(int(act.get("n", 1))), str(act.get("title", "")).to_upper()], 14, UiStyle.GOLD_DARK, "body", 900))
		var verdict := UiStyle.label("ACT WON" if won else "ACT LOST", 48, GOOD if won else BAD, "title", 900)
		column.add_child(verdict)
		column.add_child(UiStyle.label(str(outcome.get("title", "")), 26, UiStyle.RED, "title", 900))
		column.add_child(UiStyle.wrapped(str(outcome.get("text", "")), 17, UiStyle.INK, 740))
		column.add_child(HSeparator.new())
		for o in c.get("objectives", []):
			if str(o.get("kind", "")) == "tutorial":
				continue
			var state := str(o.get("state", "open"))
			var line := HBoxContainer.new()
			line.add_theme_constant_override("separation", 8)
			var mark := UiStyle.label({"done": "✓", "failed": "✗"}.get(state, "○"), 17, {"done": GOOD, "failed": BAD}.get(state, UiStyle.INK_SOFT), "body", 900)
			mark.custom_minimum_size.x = 20
			line.add_child(mark)
			var words := UiStyle.label(str(o.get("text", "")), 16, UiStyle.INK, "body", 700)
			words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			line.add_child(words)
			line.add_child(UiStyle.label(_kind_name(o).to_lower(), 13, UiStyle.INK_SOFT, "body", 700))
			column.add_child(line)
		column.add_child(HSeparator.new())
		var glory := int(summary.get("glory", c.get("glory", {}).get("value", 0)))
		var par := int(summary.get("par", c.get("glory", {}).get("par", 0)))
		var liberty := int(summary.get("liberty", c.get("liberty", {}).get("value", 0)))
		var figures := HBoxContainer.new()
		figures.add_theme_constant_override("separation", 30)
		figures.add_child(_figure("Glory", GameHud.number(glory), "history's Rome: %s" % GameHud.number(par), GOOD if glory >= par else BAD))
		figures.add_child(_figure("Liberty", "%d/100" % liberty, "0 loses the game", GOOD if liberty >= 50 else BAD))
		if summary.has("main_total"):
			figures.add_child(_figure("Main missions", "%d of %d" % [int(summary.get("main_done", 0)), int(summary["main_total"])], "done", GOOD if int(summary.get("main_done", 0)) >= int(summary["main_total"]) else BAD))
		if summary.has("bonus_total") and int(summary["bonus_total"]) > 0:
			figures.add_child(_figure("Bonus", "%d of %d" % [int(summary.get("bonus_done", 0)), int(summary["bonus_total"])], "done", UiStyle.INK))
		elif summary.has("objectives"):
			figures.add_child(_figure("Objectives", "%d of %d" % [int(summary.get("objectives_done", 0)), int(summary["objectives"])], "done", UiStyle.INK))
		column.add_child(figures)
		if summary.get("next") != null and str(summary.get("next", "")) != "":
			column.add_child(UiStyle.wrapped("Next: " + str(summary["next"]), 16, UiStyle.INK_SOFT, 740))
		var next := str(outcome.get("next_act", "")) if outcome.get("next_act") != null else ""
		var label := ("ON TO ACT %s  ▸" % roman(int(next.trim_prefix("act")))) if next.begins_with("act") and next.trim_prefix("act").is_valid_int() else "CONTINUE  ▸"
		_button_row(column, [[label, func() -> void:
			close_card()
			outcome_acknowledged.emit(outcome), UiStyle.GOLD, true]]))


func _figure(name: String, value: String, under: String, colour: Color) -> Control:
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", -2)
	col.add_child(UiStyle.label(name.to_upper(), 13, UiStyle.GOLD_DARK, "body", 900))
	col.add_child(UiStyle.label(value, 30, colour, "title", 900))
	col.add_child(UiStyle.label(under, 13, UiStyle.INK_SOFT, "body", 700))
	return col


## The end of the game: the medals, what history did and what you did.
func show_end(outcome: Dictionary, c: Dictionary) -> void:
	var won := str(outcome.get("kind", "")) == "won"
	if audio != null:
		audio.play("victory" if won else "defeat")
	var grade := str(outcome.get("grade", "")) if outcome.get("grade") != null else ""
	var earned: int = int({"gold": 3, "silver": 2, "bronze": 1}.get(grade, 0)) if won else 0
	var summary: Dictionary = outcome.get("summary", {}) if outcome.get("summary") is Dictionary else {}
	_modal_frame(980.0, func(column: VBoxContainer) -> void:
		var head := UiStyle.label("27 BC  ·  THE END OF THE CAMPAIGN" if won else "THE END OF THE REPUBLIC", 14, UiStyle.GOLD_DARK, "body", 900)
		head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		column.add_child(head)
		var title := UiStyle.label(str(outcome.get("title", "")).to_upper(), 42, GOOD.darkened(0.1) if won else BAD, "title", 900)
		title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		column.add_child(title)
		var text := UiStyle.wrapped(str(outcome.get("text", "")), 18, UiStyle.INK, 940)
		text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		column.add_child(text)
		var medals := HBoxContainer.new()
		medals.alignment = BoxContainer.ALIGNMENT_CENTER
		medals.add_theme_constant_override("separation", 40)
		var conditions := [["BRONZE", "Glory at or above history's", Color(0.78, 0.48, 0.22)],
			["SILVER", "Bronze, and no civil war fought", Color(0.80, 0.82, 0.86)],
			["GOLD", "Silver, and Rome holds the Mediterranean's coasts", Color(1.0, 0.80, 0.28)]]
		for i in conditions.size():
			var cell := VBoxContainer.new()
			cell.add_theme_constant_override("separation", 2)
			var medal := Medal.new()
			medal.colour = conditions[i][2]
			medal.lit = i < earned
			medal.custom_minimum_size = Vector2(96, 110)
			medal.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			cell.add_child(medal)
			var name := UiStyle.label(conditions[i][0], 18, UiStyle.INK if i < earned else Color(UiStyle.INK, 0.4), "title", 900)
			name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			cell.add_child(name)
			var why := UiStyle.wrapped(conditions[i][1], 13, UiStyle.INK_SOFT if i < earned else Color(UiStyle.INK_SOFT, 0.5), 200)
			why.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			cell.add_child(why)
			medals.add_child(cell)
		column.add_child(medals)
		var figures := HBoxContainer.new()
		figures.alignment = BoxContainer.ALIGNMENT_CENTER
		figures.add_theme_constant_override("separation", 40)
		var glory := int(summary.get("glory", c.get("glory", {}).get("value", 0)))
		var par := int(summary.get("history_glory", summary.get("par", c.get("glory", {}).get("par_at_end", 0))))
		figures.add_child(_figure("Glory", GameHud.number(glory), "history's Rome: %s" % GameHud.number(par), GOOD if glory >= par else BAD))
		figures.add_child(_figure("Liberty", "%d/100" % int(summary.get("liberty", c.get("liberty", {}).get("value", 0))), "0 loses the game", GOOD if won else BAD))
		if summary.has("civil_wars"):
			figures.add_child(_figure("Civil wars", str(int(summary["civil_wars"])), "fought", GOOD if int(summary["civil_wars"]) == 0 else BAD))
		if summary.has("coasts_held"):
			figures.add_child(_figure("Coasts", "%d of %d" % [int(summary["coasts_held"]), int(summary.get("coasts_needed", 0))], "held by Rome", UiStyle.INK))
		column.add_child(figures)
		var stories := HBoxContainer.new()
		stories.add_theme_constant_override("separation", 24)
		for pair in [["WHAT HISTORY DID", str(summary.get("history", "")) if summary.get("history") != null else ""], ["WHAT YOU DID", _what_you_did(summary, won)]]:
			if pair[1] == "":
				continue
			var col := VBoxContainer.new()
			col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			col.add_child(UiStyle.label(pair[0], 14, UiStyle.RED, "title", 900))
			col.add_child(UiStyle.wrapped(pair[1], 16, UiStyle.INK, 440))
			stories.add_child(col)
		column.add_child(stories)
		_button_row(column, [["KEEP LOOKING", func() -> void:
				close_card()
				outcome_acknowledged.emit(outcome), UiStyle.PARCHMENT, false, true],
			["BACK TO THE TITLE  ▸", func() -> void:
				close_card()
				outcome_acknowledged.emit(outcome)
				title_requested.emit(), UiStyle.GOLD, true]]))


## "What you did", from the engine's summary: the year Rome reached, the acts, the figures.
func _what_you_did(summary: Dictionary, won: bool) -> String:
	if str(summary.get("you", "")) != "":
		return str(summary["you"])
	var parts := PackedStringArray()
	var year := int(summary.get("year", -27))
	parts.append("You kept Rome free to %s." % GameHud.year_text(year) if won else "Rome lost its freedom in %s." % GameHud.year_text(year))
	var acts: Array = summary.get("acts", []) if summary.get("acts") is Array else []
	if not acts.is_empty():
		var names := PackedStringArray()
		for a in acts:
			if bool(a.get("won", false)):
				names.append(str(a.get("title", a.get("act", ""))))
		parts.append("Acts won: %d of %d%s." % [names.size(), acts.size(), (" (" + ", ".join(names) + ")") if not names.is_empty() else ""])
	parts.append("Glory %s against history's %s; %d civil war%s fought." % [GameHud.number(int(summary.get("glory", 0))),
		GameHud.number(int(summary.get("history_glory", summary.get("par", 0)))), int(summary.get("civil_wars", 0)), "" if int(summary.get("civil_wars", 0)) == 1 else "s"])
	if summary.has("coasts_held"):
		parts.append("Rome held %d of the %d coasts." % [int(summary["coasts_held"]), int(summary.get("coasts_needed", 0))])
	return " ".join(parts)


## End year with an objective due: "Do it now" (Go there) or "End the year anyway". Never blocks.
func warn_end_year(due: Array, end_anyway: Callable) -> void:
	_modal_frame(620.0, func(column: VBoxContainer) -> void:
		column.add_child(UiStyle.label("This objective ends this year" if due.size() == 1 else "These objectives end this year", 26, UiStyle.RED, "title", 900))
		for o in due:
			var line := UiStyle.wrapped("○  " + str(o.get("text", "")), 18, UiStyle.INK, 580)
			line.add_theme_font_override("font", UiStyle.font("body", 900))
			column.add_child(line)
			if str(o.get("how", "")) != "":
				column.add_child(UiStyle.wrapped("    " + str(o["how"]), 15, UiStyle.INK_SOFT, 580))
		column.add_child(UiStyle.wrapped("If the year ends with it undone, it is failed%s." % (" and the act may be lost" if due.any(func(o): return str(o.get("kind", "")) == "main") else ""), 15, UiStyle.INK_SOFT, 580))
		var first: Dictionary = due[0]
		var buttons: Array = [["END THE YEAR ANYWAY", func() -> void:
			close_card()
			end_anyway.call(), UiStyle.PARCHMENT, false, true]]
		if first.get("where") is Dictionary and str(first["where"].get("kind", "")) in ["place", "province"]:
			buttons.append(["DO IT NOW  ▸", func() -> void:
				close_card()
				go_there.emit(first["where"]), UiStyle.GOLD, true])
		else:
			buttons[0][3] = true
		_button_row(column, buttons))


## A bar: the fill, and a tick for the par (history's Glory) when `mark` >= 0.
class Meter extends Control:
	var fraction := 0.0
	var mark := -1.0
	var colour := UiStyle.GOLD

	func _draw() -> void:
		var back := StyleBoxFlat.new()
		back.bg_color = Color(0.30, 0.22, 0.14, 0.22)
		back.border_color = Color(0.45, 0.32, 0.18, 0.7)
		back.set_border_width_all(1)
		back.set_corner_radius_all(int(size.y / 2.0))
		draw_style_box(back, Rect2(Vector2.ZERO, size))
		if fraction > 0.0:
			var fill := StyleBoxFlat.new()
			fill.bg_color = colour
			fill.set_corner_radius_all(int(size.y / 2.0))
			draw_style_box(fill, Rect2(Vector2.ZERO, Vector2(maxf(size.x * fraction, size.y), size.y)))
			draw_rect(Rect2(Vector2(size.y * 0.4, 2), Vector2(maxf(size.x * fraction - size.y * 0.8, 0.0), size.y * 0.25)), Color(1, 1, 1, 0.25))
		if mark >= 0.0:
			var x := clampf(size.x * mark, 1.0, size.x - 1.0)
			draw_line(Vector2(x, -3), Vector2(x, size.y + 3), UiStyle.INK, 2.0)


## A medal on its ribbon; grey when not earned.
class Medal extends Control:
	var colour := UiStyle.GOLD
	var lit := false

	func _draw() -> void:
		var c := Vector2(size.x / 2.0, size.y * 0.62)
		var r := minf(size.x, size.y) * 0.36
		var metal := colour if lit else Color(0.62, 0.60, 0.56, 0.45)
		var ribbon := Color(0.62, 0.10, 0.10) if lit else Color(0.55, 0.52, 0.48, 0.4)
		draw_colored_polygon(PackedVector2Array([Vector2(c.x - r * 0.9, 0), Vector2(c.x - r * 0.2, 0), Vector2(c.x + r * 0.15, c.y - r * 0.6), Vector2(c.x - r * 0.45, c.y - r * 0.5)]), ribbon)
		draw_colored_polygon(PackedVector2Array([Vector2(c.x + r * 0.9, 0), Vector2(c.x + r * 0.2, 0), Vector2(c.x - r * 0.15, c.y - r * 0.6), Vector2(c.x + r * 0.45, c.y - r * 0.5)]), ribbon.darkened(0.2))
		draw_circle(c, r + 3.0, metal.darkened(0.35))
		draw_circle(c, r, metal)
		draw_circle(c, r * 0.72, metal.lightened(0.18) if lit else metal)
		draw_arc(c, r * 0.72, 0, TAU, 40, metal.darkened(0.3), 2.0)
		if lit:   # a laurel: two arcs of leaves
			for side: float in [-1.0, 1.0]:
				for i in 6:
					var a := PI / 2.0 + side * (0.5 + i * 0.32)
					var p := c + Vector2(cos(a), sin(a)) * r * 0.52
					draw_circle(p, r * 0.09, metal.darkened(0.4))
			draw_circle(c + Vector2(r * 0.25, -r * 0.3), r * 0.12, Color(1, 1, 1, 0.5))

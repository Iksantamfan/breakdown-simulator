extends ColorRect

const HEAD = preload("res://assets/Barlow-Bold.ttf")
const BODY = preload("res://assets/Barlow-SemiBold.ttf")
# Palet UI mengikuti dunia bengkel: petrol gelap, mint lampu bengkel,
# krem cahaya lampu gantung, kuningan untuk bayaran. Bukan hitam abu generik.
const INK := Color("fff3d6")
const SOFT := Color("d7e6dc")
const MINT := Color("5ef2c8")
const CREAM := Color("ffe7ad")
const BRASS := Color("f0be4a")
const DANGER := Color("e0785f")
const PETROL := Color("17302c")
var eyebrow: Label
var title: Label
var subtitle: Label
var icon: TextureRect
var command: Button
var indicator: Control
var count := 8
var filled := 0

func _init(bounds: Rect2, dark := false, radius := 19.0, backdrop := false) -> void:
	position = bounds.position
	size = bounds.size
	mouse_filter = MOUSE_FILTER_STOP if backdrop else MOUSE_FILTER_IGNORE
	var glass := ShaderMaterial.new()
	glass.shader = preload("res://game/glass.gdshader")
	glass.set_shader_parameter("dimensions",size)
	glass.set_shader_parameter("radius",radius)
	glass.set_shader_parameter("backdrop",backdrop)
	material = glass
	set_dark(dark)

func set_dark(dark: bool) -> void:
	material.set_shader_parameter("black",dark)

static func text_node(parent: Control, value: String, bounds: Rect2, px: int, bold := false) -> Label:
	var node := Label.new()
	node.add_theme_font_override("font",HEAD if bold else BODY)
	node.add_theme_font_size_override("font_size",px)
	node.add_theme_color_override("font_color",INK if bold else SOFT)
	node.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	node.text = value
	parent.add_child(node)
	node.position = bounds.position
	node.size = bounds.size
	return node

static func border(alpha: float, fill: float) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(MINT, fill * 0.55)
	style.set_corner_radius_all(8)
	style.set_border_width_all(1)
	style.border_color = Color(MINT, alpha * 0.72)
	return style

static func accent_button(parent: Control, value: String, bounds: Rect2, px := 15, filled := false) -> Button:
	var b := button(parent, value, bounds, px, true)
	if filled:
		var normal := StyleBoxFlat.new()
		normal.bg_color = Color(MINT, 0.88)
		normal.set_corner_radius_all(8)
		normal.set_border_width_all(1)
		normal.border_color = Color(CREAM, 0.9)
		b.add_theme_stylebox_override("normal", normal)
		for state in ["hover", "pressed"]:
			var active := normal.duplicate() as StyleBoxFlat
			active.bg_color = MINT.lightened(0.15) if state == "hover" else MINT.darkened(0.12)
			b.add_theme_stylebox_override(state, active)
		b.add_theme_color_override("font_color", Color("0d2420"))
		b.add_theme_color_override("font_hover_color", Color("0d2420"))
		b.add_theme_color_override("font_pressed_color", Color("0d2420"))
	else:
		b.add_theme_color_override("font_color", CREAM)
		b.add_theme_color_override("font_hover_color", INK)
	return b

static func button(parent: Control, value: String, bounds: Rect2, px := 16, outline := true) -> Button:
	var b := Button.new()
	b.text = value
	b.add_theme_font_override("font",BODY)
	b.add_theme_font_size_override("font_size",px)
	b.add_theme_stylebox_override("normal",border(0.78 if outline else 0.0,0))
	b.add_theme_stylebox_override("focus",border(1 if outline else 0.0,0.07))
	b.add_theme_stylebox_override("hover",border(1 if outline else 0.0,0.12))
	b.add_theme_stylebox_override("pressed",border(1 if outline else 0.0,0.21))
	b.add_theme_stylebox_override("disabled",border(0.38 if outline else 0.0,0))
	b.add_theme_color_override("font_color",INK)
	b.add_theme_color_override("font_hover_color",CREAM)
	b.add_theme_color_override("font_disabled_color",Color("8fa89c"))
	parent.add_child(b)
	b.position = bounds.position
	b.size = bounds.size
	return b

func build(tag: String, heading: String, info: String, pictogram: String, action: String) -> Button:
	var spaced := FontVariation.new()
	spaced.base_font = BODY
	spaced.spacing_glyph = 1
	eyebrow = text_node(self,tag,Rect2(21,15,size.x-70,20),14)
	eyebrow.add_theme_color_override("font_color", MINT)
	eyebrow.add_theme_font_override("font",spaced)
	title = text_node(self,heading,Rect2(20,36,size.x-84,37),29,true)
	subtitle = text_node(self,"",Rect2(21,75,size.x-39,22),17)
	subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	subtitle.size = Vector2(size.x-39,size.y-127)
	subtitle.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	subtitle.text = info
	icon = TextureRect.new()
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.size = Vector2(42,42)
	icon.position = Vector2(size.x-62,24)
	icon.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(icon)
	set_icon(pictogram)
	command = button(self,action,Rect2(size.x-121,size.y-51,102,35))
	indicator = Control.new()
	indicator.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(indicator)
	indicator.draw.connect(draw_progress)
	set_progress(0)
	return command

func set_icon(key: String) -> void:
	icon.texture = load("res://assets/icons/"+key+".svg")

func set_progress(done: int, total := 8) -> void:
	filled = done
	count = total
	indicator.queue_redraw()

func draw_progress() -> void:
	if not command:
		return
	var pitch := (size.x-157)/count
	for i in range(count):
		var tint := MINT if i < filled else Color(CREAM, 0.20)
		var segment := StyleBoxFlat.new()
		segment.set_corner_radius_all(2)
		segment.bg_color = tint
		indicator.draw_style_box(segment,Rect2(21+pitch*i,size.y-35,pitch-3,4))

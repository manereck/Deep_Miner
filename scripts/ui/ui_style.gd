class_name UiStyle
extends RefCounted
## Aparência comum das telas: fonte, cores e caixas. Tudo em pixels inteiros.

const FONT: FontFile = preload("res://assets/fonts/deep_miner.fnt")
const TEXT_SIZE: int = 13
const TITLE_SIZE: int = 26
const TEXT: Color = Color("f4ecd8")
const MUTED: Color = Color("a99fb8")
const ACCENT: Color = Color("ffd75e")
const BAD: Color = Color("ff7a6b")

static var _theme: Theme


static func theme() -> Theme:
	if _theme != null:
		return _theme
	_theme = Theme.new()
	_theme.default_font = FONT
	_theme.default_font_size = TEXT_SIZE
	_theme.set_color("font_color", "Label", TEXT)
	_theme.set_constant("line_spacing", "Label", 0)
	_theme.set_stylebox("panel", "PanelContainer", box(Color("1d1728", 0.92), Color("5b4a78"), 5))
	_theme.set_stylebox("normal", "Button", box(Color("43345f"), Color("7d68a8"), 3, 7))
	_theme.set_stylebox("hover", "Button", box(Color("5a4680"), ACCENT, 3, 7))
	_theme.set_stylebox("pressed", "Button", box(Color("8a5a2c"), ACCENT, 3, 7))
	_theme.set_stylebox("hover_pressed", "Button", box(Color("8a5a2c"), ACCENT, 3, 7))
	_theme.set_stylebox("disabled", "Button", box(Color("2a2338"), Color("3d3450"), 3, 7))
	_theme.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	for state: String in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color"]:
		_theme.set_color(state, "Button", TEXT)
	_theme.set_color("font_disabled_color", "Button", Color("7a7088"))
	_theme.set_stylebox("normal", "LineEdit", box(Color("120e1a"), Color("7d68a8"), 3, 4))
	_theme.set_stylebox("focus", "LineEdit", box(Color("120e1a"), ACCENT, 3, 4))
	_theme.set_color("font_color", "LineEdit", TEXT)
	_theme.set_color("caret_color", "LineEdit", ACCENT)
	_theme.set_color("selection_color", "LineEdit", Color("8a5a2c"))
	_theme.set_color("font_selected_color", "LineEdit", TEXT)
	_theme.set_constant("minimum_character_width", "LineEdit", 0)
	_theme.set_stylebox("slider", "HSlider", box(Color("120e1a"), Color("5b4a78"), 2))
	_theme.set_stylebox("grabber_area", "HSlider", box(Color("c98f2c"), Color("5b4a78"), 2))
	_theme.set_stylebox("grabber_area_highlight", "HSlider", box(ACCENT, Color("5b4a78"), 2))
	var knob: Image = Image.create_empty(5, 11, false, Image.FORMAT_RGBA8)
	knob.fill(Color("17121f"))
	knob.fill_rect(Rect2i(1, 1, 3, 9), TEXT)
	for grabber: String in ["grabber", "grabber_highlight", "grabber_disabled"]:
		_theme.set_icon(grabber, "HSlider", ImageTexture.create_from_image(knob))
	_theme.set_stylebox("scroll", "VScrollBar", box(Color("120e1a"), Color("120e1a"), 2))
	for grabber: String in ["grabber", "grabber_highlight", "grabber_pressed"]:
		_theme.set_stylebox(grabber, "VScrollBar", box(Color("7d68a8"), Color("7d68a8"), 2))
	return _theme


static func box(fill: Color, border: Color, margin: int, side: int = -1) -> StyleBoxFlat:
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(1)
	style.anti_aliasing = false
	style.set_content_margin_all(margin)
	if side >= 0:
		style.content_margin_left = side
		style.content_margin_right = side
	return style


static func label(text: String, color: Color = TEXT, size: int = TEXT_SIZE) -> Label:
	var node: Label = Label.new()
	node.text = text
	node.add_theme_font_size_override("font_size", size)
	node.add_theme_color_override("font_color", color)
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return node


static func icon(texture: Texture2D) -> TextureRect:
	var node: TextureRect = TextureRect.new()
	node.texture = texture
	node.custom_minimum_size = Vector2(16, 16)
	node.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return node


static func button(text: String, action: Callable) -> Button:
	var node: Button = Button.new()
	node.text = text
	node.focus_mode = Control.FOCUS_NONE
	node.pressed.connect(action)
	return node


## Escala a camada em passos inteiros e devolve a área útil em pixels da interface.
static func fit(layer: CanvasLayer, root: Control) -> Vector2:
	var window: Vector2 = layer.get_viewport().get_visible_rect().size
	var factor: int = ViewScale.hud(window)
	layer.scale = Vector2.ONE * factor
	root.size = (window / factor).floor()
	return root.size

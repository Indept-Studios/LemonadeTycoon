class_name ThemeFactory
extends RefCounted

const BODY_SIZE: int = 24
const SMALL_SIZE: int = 20
const HEADING_SIZE: int = 32
const TITLE_SIZE: int = 60
const INK: Color = Color("4a2c17")
const CREAM: Color = Color("fff6dc")
const LEMON: Color = Color("ffd23f")


static func create() -> Theme:
	var theme := Theme.new()
	for variation: StringName in [&"SmallLabel", &"HeadingLabel", &"TitleLabel"]:
		theme.set_type_variation(variation, &"Label")
	for variation: StringName in [&"HeadingLabel", &"TitleLabel"]:
		theme.set_font(&"font", variation, _create_bold_font())
	theme.set_type_variation(&"RowPanel", &"PanelContainer")
	theme.set_color(&"font_color", &"Label", INK)
	theme.set_stylebox(&"panel", &"PanelContainer", _box(CREAM, 4, 18, 18))
	theme.set_stylebox(&"panel", &"RowPanel", _box(Color("ffeab0"), 2, 12, 10))
	theme.set_stylebox(&"panel", &"TooltipPanel", _box(CREAM, 3, 8, 10))
	theme.set_color(&"font_color", &"TooltipLabel", INK)
	for type: StringName in [&"Button", &"OptionButton", &"CheckButton"]:
		_style_button(theme, type)
	theme.set_stylebox(&"background", &"ProgressBar", _box(Color("e6d3a3"), 3, 10, 0))
	theme.set_stylebox(&"fill", &"ProgressBar", _box(Color("5fa845"), 3, 10, 0))
	theme.set_stylebox(&"panel", &"PopupMenu", _box(CREAM, 3, 8, 10))
	theme.set_stylebox(&"hover", &"PopupMenu", _box(LEMON, 0, 6, 4))
	theme.set_color(&"font_color", &"PopupMenu", INK)
	theme.set_color(&"font_hover_color", &"PopupMenu", INK)
	theme.set_stylebox(&"slider", &"HSlider", _box(Color("e6d3a3"), 3, 6, 5))
	theme.set_stylebox(&"grabber_area", &"HSlider", _box(Color("5fa845"), 3, 6, 5))
	theme.set_stylebox(&"grabber_area_highlight", &"HSlider", _box(Color("7cc75f"), 3, 6, 5))
	theme.set_stylebox(&"focus", &"HSlider", _focus_box())
	for type: StringName in [&"VBoxContainer", &"HBoxContainer"]:
		theme.set_constant(&"separation", type, 12)
	_add_icons(theme)
	apply_text_scale(theme, 1.0)
	return theme


static func apply_text_scale(theme: Theme, scale: float) -> void:
	theme.default_font_size = roundi(BODY_SIZE * scale)
	for type: StringName in [&"Label", &"Button", &"OptionButton", &"CheckButton", &"PopupMenu"]:
		theme.set_font_size(&"font_size", type, roundi(BODY_SIZE * scale))
	theme.set_font_size(&"font_size", &"SmallLabel", roundi(SMALL_SIZE * scale))
	theme.set_font_size(&"font_size", &"TooltipLabel", roundi(SMALL_SIZE * scale))
	theme.set_font_size(&"font_size", &"HeadingLabel", roundi(HEADING_SIZE * scale))
	theme.set_font_size(&"font_size", &"TitleLabel", roundi(TITLE_SIZE * scale))


static func _style_button(theme: Theme, type: StringName) -> void:
	theme.set_stylebox(&"normal", type, _box(LEMON, 4, 14, 14))
	theme.set_stylebox(&"hover", type, _box(Color("ffe27a"), 4, 14, 14))
	theme.set_stylebox(&"pressed", type, _box(Color("f2a900"), 8, 14, 14))
	theme.set_stylebox(&"hover_pressed", type, _box(Color("f7b92a"), 8, 14, 14))
	theme.set_stylebox(&"disabled", type, _box(Color("e4d9bf"), 2, 14, 14))
	theme.set_stylebox(&"focus", type, _focus_box())
	for color_name: StringName in [
		&"font_color", &"font_hover_color", &"font_pressed_color",
		&"font_focus_color", &"font_hover_pressed_color"
	]:
		theme.set_color(color_name, type, INK)
	theme.set_color(&"font_disabled_color", type, Color("6b5b4b"))


static func _box(color: Color, border: int, radius: int, margin: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.border_color = INK
	style.set_border_width_all(border)
	style.set_corner_radius_all(radius)
	style.set_content_margin_all(margin)
	return style


static func _focus_box() -> StyleBoxFlat:
	var style := _box(Color.TRANSPARENT, 5, 16, 0)
	style.draw_center = false
	style.border_color = Color("1d5fa8")
	style.set_expand_margin_all(4)
	return style


static func _create_bold_font() -> FontVariation:
	var font := FontVariation.new()
	font.base_font = ThemeDB.fallback_font
	font.variation_embolden = 0.9
	return font


static func _add_icons(theme: Theme) -> void:
	var grabber := _create_icon(36, 36, '<circle cx="18" cy="18" r="15" fill="#ffd23f" stroke="#4a2c17" stroke-width="4"/>')
	for icon_name: StringName in [&"grabber", &"grabber_highlight"]:
		theme.set_icon(icon_name, &"HSlider", grabber)
	var switch_off := _create_icon(76, 40, '<rect x="3" y="3" width="70" height="34" rx="17" fill="#fff6dc" stroke="#4a2c17" stroke-width="4"/><circle cx="20" cy="20" r="10" fill="#4a2c17"/>')
	var switch_on := _create_icon(76, 40, '<rect x="3" y="3" width="70" height="34" rx="17" fill="#5fa845" stroke="#4a2c17" stroke-width="4"/><circle cx="56" cy="20" r="10" fill="#fff6dc"/><path d="M14 20 L22 28 L36 12" fill="none" stroke="#fff6dc" stroke-width="5"/>')
	theme.set_icon(&"unchecked", &"CheckButton", switch_off)
	theme.set_icon(&"checked", &"CheckButton", switch_on)
	theme.set_icon(&"arrow", &"OptionButton", _create_icon(24, 24, '<path d="M4 8 L12 17 L20 8" fill="none" stroke="#4a2c17" stroke-width="4"/>'))
	theme.set_constant(&"arrow_margin", &"OptionButton", 14)


static func _create_icon(width: int, height: int, content: String) -> ImageTexture:
	var image := Image.new()
	var source := '<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d">%s</svg>' % [width, height, content]
	if image.load_svg_from_string(source, 2.0) != OK:
		push_error("An interface icon could not be created.")
	var texture := ImageTexture.create_from_image(image)
	texture.set_size_override(Vector2i(width, height))
	return texture

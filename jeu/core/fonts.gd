class_name Fonts
const TITLE: Font = preload("res://fonts/bowlby-one.woff2")
const TEXT: Font = preload("res://fonts/barlow-600.woff2")

# Espaces insécables devant la ponctuation, pour ne jamais voir un « ! » tout seul à la ligne.
static func french(s: String) -> String:
	for p in ["!", "?", ":", ";", "»", "€"]:
		s = s.replace(" " + p, "\u00a0" + p)
	return s.replace("« ", "«\u00a0")

# Étiquette 3D prête à poser.
static func label(text: String, size := 0.05, color := Pal.INK, font: Font = TEXT, width := 0.0) -> Label3D:
	var l := Label3D.new()
	l.font = font
	l.text = text
	l.font_size = 64
	l.pixel_size = size / 64.0
	l.modulate = color
	l.outline_size = 0
	l.no_depth_test = false
	l.shaded = false
	l.double_sided = false
	l.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	if width > 0.0:
		l.width = width / l.pixel_size
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l

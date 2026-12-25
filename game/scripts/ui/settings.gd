extends Screen
## Settings (Tyler M2.3): text size. Applies immediately, persists
## in Store.settings, screens rebuild at the new scale.

const SIZES := [["Small", 0.9], ["Default", 1.0], ["Large", 1.15],
	["Extra Large", 1.3]]

func _ready() -> void:
	bg()
	var root := UI.screen_root()
	add_child(root)
	var v := UI.vbox(14)
	root.add_child(UI.scroll(v))
	v.add_child(header("Settings", "main_menu", {}, "← Main Menu"))
	var card := UI.panel()
	v.add_child(card)
	var cv := UI.vbox(10)
	card.add_child(cv)
	cv.add_child(UI.title("Text Size", 27))
	var row := UI.hbox(9)
	for spec in SIZES:
		var b := UI.seg_button(str(spec[0]))
		b.name = "TextSize_" + str(spec[0]).replace(" ", "")
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.button_pressed = absf(UI.text_scale - float(spec[1])) < 0.01
		var scale := float(spec[1])
		b.pressed.connect(func():
			Store.set_text_scale(scale)
			goto("settings", params))
		row.add_child(b)
	cv.add_child(row)
	cv.add_child(UI.label("The quick brown fox jumps over the lazy dog. 0123456789", 16))

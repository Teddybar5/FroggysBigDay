extends RichTextLabel

signal option_selected(index: int)

@onready var dialogue: RichTextLabel = $"../dialogue"

var _options: Array[String] = []


func _ready() -> void:
	bbcode_enabled = true
	meta_clicked.connect(_on_meta_clicked)


func show_options(options: Array[String]) -> void:
	_options = options
	text = ""
	for i in options.size():
		append_text("[url=%d]%d. %s[/url]\n" % [i, i + 1, options[i]])
	

func _on_meta_clicked(meta: Variant) -> void:
	var image = load("res://assets/art/sprites/Frog_portrait.png")
	var index := int(meta)
	dialogue.append_text("\n")
	dialogue.add_image(image)
	dialogue.append_text(" " + _options[index] + "\n")
	text = ""
	dialogue.on_option()
	option_selected.emit(index)

func ask(options: Array[String]) -> int:
	show_options(options)
	var index: int = await option_selected
	return index

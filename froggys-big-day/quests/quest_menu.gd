extends CanvasLayer

@onready var panel: Control = $Panel
@onready var quest_list: ItemList = $Panel/TextureRect/MarginContainer/VBoxContainer/HSplitContainer/MainMarginContainer/MainVBoxContainer/MainQuests/QuestList
@onready var close_button: TextureButton = $Panel/CloseButton


# New: details panel references
@onready var quest_name_label: Label = $Panel/TextureRect/MarginContainer/VBoxContainer/HSplitContainer/MainMarginContainer/MainVBoxContainer/MainQuests/Button/QuestDetails/QuestName
@onready var description_label: RichTextLabel = $Panel/TextureRect/MarginContainer/VBoxContainer/HSplitContainer/MainMarginContainer/MainVBoxContainer/MainQuests/Button/QuestDetails/Description
@onready var objectives_box: VBoxContainer = $Panel/TextureRect/MarginContainer/VBoxContainer/HSplitContainer/MainMarginContainer/MainVBoxContainer/MainQuests/Button/QuestDetails/Objectives

func _ready() -> void:
	#Keep working while the game is paused
	process_mode = Node.PROCESS_MODE_ALWAYS
	panel.hide()
	close_button.pressed.connect(close_menu)
	quest_list.item_selected.connect(_on_quest_selected)

	# Make the description visible and sized properly
	description_label.fit_content = true
	description_label.scroll_active = false
	description_label.custom_minimum_size = Vector2(0, 60)

	var desc_font = FontVariation.new()
	desc_font.base_font = load("res://assets/fonts/PixelifySans-VariableFont_wght.ttf")
	description_label.add_theme_font_override("normal_font", desc_font)
	description_label.add_theme_font_size_override("normal_font_size", 24)
	description_label.add_theme_color_override("default_color", Color(0.25, 0.15, 0.05)) # dark brown

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_quest_menu"):
		toggle_menu()
		get_viewport().set_input_as_handled()

func toggle_menu() -> void:
	if panel.visible:
		close_menu()
	else:
		open_menu()

func open_menu() -> void:
	refresh_quest_list()
	panel.show()
	await get_tree().process_frame
	print("List size: ", quest_list.size)
	print("Max columns: ", quest_list.max_columns)
	print("Row 0 rect: ", quest_list.get_item_rect(0))
	#print("Row 1 rect: ", quest_list.get_item_rect(1))
	get_tree().paused = true

func close_menu() -> void:
	panel.hide()
	get_tree().paused = false

#rebuild the list from QuestManager
func refresh_quest_list() -> void:
	quest_list.clear()
	for quest in QuestManager.active_quests:
		var image = load(quest.image_path)
		var index := quest_list.add_item(quest.title, image)
		quest_list.set_item_metadata(index, quest)
	clear_details()
		
	#Auto-select the first quest if there is one
	if quest_list.item_count > 0:
		quest_list.select(0)
		_on_quest_selected(0)

#shows the selected quest instead of just printing
func _on_quest_selected(index: int) -> void:
	var quest: Quest = quest_list.get_item_metadata(index)
	show_quest(quest)

#fill in the details panel
func show_quest(quest: Quest) -> void:
	quest_name_label.text = quest.title
	description_label.text = quest.description

	#Remove old objective labels
	for child in objectives_box.get_children():
		child.queue_free()
	
	var pixel_font = FontVariation.new()
	pixel_font.base_font = load("res://assets/fonts/PixelifySans-VariableFont_wght.ttf")

	#Add one label per objective
	for objective in quest.objectives:
		var label := Label.new()
		label.text = "• " + objective
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.add_theme_font_override("font", pixel_font)
		label.add_theme_font_size_override("font_size", 24)
		label.add_theme_color_override("font_color", Color(0.42, 0.64, 0.28))
		objectives_box.add_child(label)

#empty the details panel
func clear_details() -> void:
	quest_name_label.text = ""
	description_label.text = ""
	for child in objectives_box.get_children():
		child.queue_free()


func _on_close_button_pressed() -> void:
	pass # Replace with function body.

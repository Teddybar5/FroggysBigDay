extends CanvasLayer

@onready var panel: PanelContainer = $Panel
@onready var label: Label = $Panel/MarginContainer/MarginContainer/Label

var tween: Tween

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS  # still animates if the game is paused
	panel.modulate.a = 0.0                   # start invisible
	QuestManager.quest_accepted.connect(_on_quest_accepted)
	QuestManager.quest_completed.connect(_on_quest_completed)

func _on_quest_accepted(quest: Quest) -> void:
	_show_popup("New Quest: " + quest.title)

func _on_quest_completed(_quest: Quest) -> void:
	_show_popup("Quest Completed")

func _show_popup(text: String) -> void:
	label.text = text

	if tween:
		tween.kill()

	tween = create_tween()
	tween.tween_property(panel, "modulate:a", 1.0, 0.1)
	tween.tween_interval(2.0)
	tween.tween_property(panel, "modulate:a", 0.0, 0.5)
